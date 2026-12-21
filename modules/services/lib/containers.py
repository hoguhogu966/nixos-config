"""Apply one Home Manager container project through the Colima Docker socket."""
import hashlib
import json
import os
import re
import subprocess
import sys
import time
from graphlib import TopologicalSorter
from pathlib import Path

from dotenv import dotenv_values


def docker(*args, env=None, check=True):
    result = subprocess.run(
        [sys.argv[1], *args], check=check, text=True,
        stdout=subprocess.PIPE, env=env,
        stderr=None if check else subprocess.DEVNULL,
    )
    return result.stdout.strip() if result.returncode == 0 else None


def read_env(path):
    if not Path(path).is_file():
        raise FileNotFoundError(path)
    return {k: v for k, v in dotenv_values(path, interpolate=False).items() if v is not None}


def plan(project, network, alias, spec, values):
    def replace(match):
        key, op, default = match.groups()
        if values.get(key):
            return values[key]
        if op == ":-":
            return default
        raise ValueError(f"Missing required variable {key}")

    def expand(value):
        return re.sub(r"\$\{(\w+)(?:(:-|:\?)([^}]*))?\}", replace, value)

    name = spec["name"] or f"{project}-{alias}-1"
    args = ["--network", network, "--network-alias", alias, "--restart", spec["restart"]]
    if spec["user"]:
        args.extend(["--user", expand(spec["user"])])
    for port in spec["ports"]:
        args.extend(["--publish", expand(port)])
    for volume in spec["volumes"]:
        args.extend(["--volume", volume if volume.startswith("/") else f"{project}_{volume}"])
    for key, value in spec["healthcheck"].items():
        args.extend([f"--health-{key}", value])
    env = {}
    for path in spec["environmentFiles"]:
        env.update(read_env(path))
    env.update({k: expand(v) for k, v in spec["environment"].items()})
    # Pass only keys on the command line. Docker inherits values from its environment.
    for key in env:
        args.extend(["--env", key])
    args.extend(spec["extraOptions"])
    args.extend([expand(spec["image"]), *spec["command"]])
    digest = hashlib.sha256(json.dumps([args, env], sort_keys=True).encode()).hexdigest()
    return name, args, env, digest


def inspect(name):
    raw = docker("container", "inspect", name, check=False)
    return json.loads(raw)[0] if raw else None


def apply(project, alias, name, args, env, digest):
    old = inspect(name)
    if old:
        labels = old["Config"]["Labels"] or {}
        owned = labels.get("nix.project") == project and labels.get("nix.service") == alias
        legacy = (labels.get("com.docker.compose.project") == project and
                  labels.get("com.docker.compose.service") == alias)
        if not (owned or legacy):
            raise RuntimeError(f"Unmanaged container: {name}")
        if owned and labels.get("nix.config") == digest:
            if not old["State"]["Running"]:
                docker("start", old["Id"])
            return

    # Validate options and fetch missing images before interrupting the old service.
    new = docker("create", "--label", f"nix.project={project}",
                 "--label", f"nix.service={alias}", "--label", f"nix.config={digest}",
                 *args, env=os.environ | env)
    renamed = False
    try:
        if old:
            docker("stop", old["Id"])
            docker("rename", old["Id"], name + "-previous")
            renamed = True
        docker("rename", new, name)
        docker("start", new)
    except subprocess.CalledProcessError:
        docker("rm", new, check=False)
        if renamed:
            docker("rename", old["Id"], name)
        if old and old["State"]["Running"]:
            docker("start", old["Id"])
        raise
    if old:
        docker("rm", old["Id"])


def main(project, spec):
    os.environ.setdefault("DOCKER_HOST", f"unix://{Path.home()}/.colima/default/docker.sock")
    values = read_env(spec["envFile"]) if spec["envFile"] else {}
    network = project + "_" + spec["network"]
    containers = spec["containers"]
    plans = {k: plan(project, network, k, v, values) for k, v in containers.items()}
    graph = {k: v["dependsOn"] + v["waitHealthy"] for k, v in containers.items()}
    order = list(TopologicalSorter(graph).static_order())
    if set(order) != set(plans):
        raise ValueError("Unknown dependency")
    for path in spec["preDirs"]:
        Path(path).mkdir(parents=True, exist_ok=True)
    for _ in range(60):
        if docker("info", check=False) is not None:
            break
        time.sleep(5)
    else:
        raise TimeoutError("Docker unavailable")
    if docker("network", "inspect", network, check=False) is None:
        docker("network", "create", network)
    for alias in order:
        for dependency in containers[alias]["waitHealthy"]:
            for _ in range(90):
                if inspect(plans[dependency][0])["State"]["Health"]["Status"] == "healthy":
                    break
                time.sleep(2)
            else:
                raise TimeoutError(dependency)
        apply(project, alias, *plans[alias])


if __name__ == "__main__":
    main(sys.argv[2], json.loads(Path(sys.argv[3]).read_text()))

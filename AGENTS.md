# AGENTS.md

Nix Flake monorepo: NixOS + nix-darwin + Home Manager. No single "source" file — config is split across flake entrypoints, per-host dirs, and HM modules.

## Hosts

| Host | OS | Entrypoints |
|------|----|-------------|
| `saffron` | NixOS (primary desktop, x86_64) | `flake/hosts/saffron/`, `home/saffron.nix` |
| `saffron-ci` | NixOS (CI variant, `isCI = true`) | same as saffron, minus nvidia/secureboot/vmware |
| `surface` | NixOS (x86_64) | `flake/hosts/surface/`, `home/surface.nix` |
| `wsl` | NixOS (WSL) | `flake/hosts/wsl/`, `home/wsl.nix` |
| `freesia` | nix-darwin (aarch64) | `flake/hosts/freesia/`, `home/freesia.nix` |
| `zephyr` | nix-darwin (aarch64) | `flake/hosts/zephyr/`, `home/zephyr.nix` |
| `first-linux` | NixOS (bootstrap) | `flake/hosts/first-linux/`, `home/saffron.nix` |
| `first-darwin` | nix-darwin (bootstrap) | `flake/hosts/first-darwin/`, `home/freesia.nix` |

- Per-host config lives in `flake/hosts/<host>/`: `default.nix` (flake entrypoint: `nixosSystem`/`darwinSystem`, inputs, overlays), `configuration.nix` (host module), plus `hardware-configuration.nix` / `brew.nix` where relevant.
- `README.md` is out of date: it lists `desktop` and `home/default.nix`, which do not exist. Trust the flake and filesystem.
- Root `configuration.nix` is the shared NixOS config, imported by `flake/hosts/saffron/configuration.nix` and `flake/hosts/surface/configuration.nix`.
- `first-linux`/`first-darwin` are bootstrap profiles for a fresh machine. Their entrypoints omit sops/mount/secureboot/repro2/cachix and the xremap flake module so the system builds and activates before the host's age key exists. Note `modules/xremap` and `modules/cachix` live in the host entrypoints (`saffron`/`surface`/`freesia`), not the shared root `configuration.nix`.
- `modules/` = shared NixOS modules (`sops/`, `wm/` for niri/sway/noctalia, `xremap/`, `network/`, etc.), selectively imported per-entrypoint.
- `pkgs/` = custom packages, exposed via `nixpkgs.overlays` in each `flake/hosts/<host>/default.nix` (overlay set differs per host — e.g. `buzz-*` only on saffron).
- Nixvim is a flake input evaluated through `nixvim-module = nixvim.homeModules.nixvim` (extraSpecialArgs). It has its own `flake.nix` but is NOT built standalone; edit `home/programs/nixvim/`.

## Developer Workflows

```bash
# Rebuild (preferred)
nh os switch -H <host> .        # NixOS
nh darwin switch -H <host> .    # nix-darwin
nh os switch -n                 # dry-run

# Fallbacks
sudo nixos-rebuild switch --flake .#<host>
darwin-rebuild switch --flake .#<host>

# Verify flake evaluates (run before declaring a Nix change done)
nix eval '.#nixosConfigurations.<host>.config.system.build.toplevel.drvPath'
nix eval '.#darwinConfigurations.<host>.config.system.build.toplevel.drvPath'
```

## Git & Worktree Rules (important)

- **Check task/branch alignment before making changes.** OpenCode's `home/programs/opencode/rules/worktree-policy.md` instructs the agent to verify that the current branch name and purpose match the task, and to ask before editing when they do not. There is no edit-time worktree guard or session/worktree ownership lock.
- Keep `main`/`master` protected. When the current branch is protected or mismatched, agree on a task-specific branch/worktree with the user before editing, staging, committing, or pushing.
- Commit messages: **English only** (enforced by `home/programs/opencode/AGENTS.md`). Use Conventional Commits as in history: `feat(opencode): ...`, `fix(sops): ...`, `chore(nix): ...`, `refactor(git): ...`.
- **`git add` every new file before building/evaluating.** Flakes ignore untracked files, so the evaluator won't see them.
- Flake input updates are automated daily (`.github/workflows/update-flake.yml`, min release age 3 days). Pull requests are merged by the workflow's `merge` job only after the `build` and `build-darwin` checks succeed. Don't hand-edit `flake.lock`.

## Gotchas

- OpenCode config is **generated from `home/programs/opencode/default.nix` into `xdg.configFile`** — there is no checked-in `opencode.json`. Edit the Nix file to change permissions/plugins/skills/providers/agents.
- `my-dotfiles` is a non-flake input (`flake = false`), passed via `extraSpecialArgs`; raw dotfiles live in `configs/` or `home/programs/utils/dotfiles.nix` mapping.
- Secrets use sops-nix: age keys per host in `.sops.yaml`, encrypted files in `secrets/`. No plaintext secrets in the repo.
- Home Manager is embedded as a NixOS/darwin module (`useGlobalPkgs = true`). **Never run standalone `home-manager switch`.**
- Niri config is raw KDL at `configs/niri/config.kdl`; validate with `niri validate -c configs/niri/config.kdl`.
- CI (`.github/workflows/actions.yml`) runs an `eval` job on pushes to `main`, on pull request events, and on manual dispatch; it evaluates `toplevel.drvPath` for all hosts (zephyr excluded: its `color-dis-bot` path input only exists on that machine). The `build`/`build-darwin` jobs run only on pushes to `main`, `workflow_dispatch`, `update-flake-*`/`update-custom-packages` PRs, PRs touching `pkgs/` (auto-labeled `ci:build`), or PRs manually labeled `ci:build` — `build` and `build-darwin` build `saffron-ci` and `freesia-ci` respectively and are the reference build targets (their names are also matched by `update-flake.yml`'s `REQUIRED_CHECKS`).

## Home Manager package modules

- Packages managed through Home Manager belong under `home/programs/<package>/default.nix`.
- Keep each package's `home.packages`, `programs.*`, and related settings in its own module, following existing modules such as `home/programs/vesktop/default.nix` and `home/programs/obsidian/default.nix`.
- Host profiles should enable package modules by importing their directories (for example, in `home/freesia.nix`) rather than placing package definitions inline in the host file.
- On macOS, use `pkgs.brewCasks.<name>` for GUI apps supplied by `brew-nix`; keep system-integrated apps that need privileged components (such as Karabiner-Elements) in the nix-darwin `homebrew.casks` list.
- Do not manage macOS Firefox profile files through Home Manager when the standard profile directory is required; the directory is TCC-protected.

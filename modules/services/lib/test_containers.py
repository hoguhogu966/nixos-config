import subprocess
import unittest
from unittest.mock import call, patch

import containers


class ApplyTest(unittest.TestCase):
    def setUp(self):
        self.old = {
            "Id": "old",
            "State": {"Running": True},
            "Config": {"Labels": {}},
        }
        inspect = patch.object(containers, "inspect", return_value=self.old)
        inspect.start()
        self.addCleanup(inspect.stop)

    @patch.object(containers, "docker")
    def test_unmanaged(self, docker):
        with self.assertRaises(RuntimeError):
            containers.apply("app", "db", "app-db-1", [], {}, "hash")
        docker.assert_not_called()

    @patch.object(containers, "docker")
    def test_unchanged(self, docker):
        self.old["Config"]["Labels"] = {
            "nix.project": "app", "nix.service": "db", "nix.config": "hash"
        }
        containers.apply("app", "db", "app-db-1", [], {}, "hash")
        docker.assert_not_called()

    @patch.object(containers, "docker")
    def test_restore_on_start_failure(self, docker):
        self.old["Config"]["Labels"] = {
            "com.docker.compose.project": "app", "com.docker.compose.service": "db"
        }

        def run(*args, **kwargs):
            if args == ("start", "new"):
                raise subprocess.CalledProcessError(1, args)
            return "new"

        docker.side_effect = run
        with self.assertRaises(subprocess.CalledProcessError):
            containers.apply("app", "db", "app-db-1", [], {}, "hash")
        docker.assert_has_calls([
            call("rm", "new", check=False),
            call("rename", "old", "app-db-1"),
            call("start", "old"),
        ])

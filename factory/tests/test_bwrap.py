import os
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import bwrap, sandbox  # noqa: E402


def groups(argv: list[str], size: int) -> list[list[str]]:
    """Every run of size items in argv that starts with a flag."""
    return [argv[i:i + size] for i, a in enumerate(argv) if a.startswith("--")]


def pairs(argv):
    return groups(argv, 2)


def triples(argv):
    return groups(argv, 3)


class ArgvTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name).resolve()
        self.wt, self.judge, self.home = self.root / "wt", self.root / "judge", self.root / "home"
        for d in (self.wt, self.judge, self.home, self.home / ".ssh"):
            d.mkdir()
        (self.wt / ".git").write_text("gitdir: /real\n")
        (self.home / ".netrc").write_text("secret\n")
        patcher = mock.patch.object(tempfile, "tempdir", str(self.root))  # unrun socket filters
        patcher.start()
        self.addCleanup(patcher.stop)

    def argv(self, profile, cmd=("true",), params_extra=None, cwd=None):
        params = {"WORKTREE": str(self.wt), "JUDGE": str(self.judge), "HOME": str(self.home),
                  "CACHE": str(self.root / "cache"), "SOCKET": str(self.root / "vg0" / "g.sock")}
        params.update(params_extra or {})
        return bwrap.argv(list(cmd), profile, params, cwd)

    def test_offline_profiles_unshare_the_network(self):
        for p in ("checks", "build", "guest"):
            self.assertIn("--unshare-net", self.argv(p), p)
        self.assertNotIn("--unshare-net", self.argv("download"))

    def test_never_starts_a_new_session(self):
        (self.root / "vg0").mkdir()
        for p in bwrap.PROFILES:
            a = self.argv(p)
            self.assertNotIn("--new-session", a)
            self.assertIn("--die-with-parent", a)
            self.assertIn("--unshare-pid", a)

    def test_masks_only_credentials_that_exist(self):
        a = self.argv("checks")
        self.assertIn(["--tmpfs", f"{self.home}/.ssh"], pairs(a))
        self.assertIn(["--ro-bind", "/dev/null", f"{self.home}/.netrc"], triples(a))
        self.assertNotIn(f"{self.home}/.aws", a)

    def test_hides_tmp_and_run_read_only(self):
        a = self.argv("checks")
        for root in ("/tmp", "/var/tmp", "/run"):
            self.assertIn(["--tmpfs", root], pairs(a))
            self.assertIn(["--remount-ro", root], pairs(a))
        last_bind = max(i for i, x in enumerate(a) if x in ("--bind", "--ro-bind"))
        self.assertGreater(a.index("--remount-ro"), last_bind)

    def test_checks_protects_git_pointer_and_module_cache_after_the_writable_binds(self):
        a = self.argv("checks")
        w = a.index(str(self.wt))
        g = a.index(f"{self.wt}/.git")
        m = a.index(f"{self.judge}/mod")
        self.assertLess(w, g)
        self.assertEqual(a[g - 1], "--ro-bind")
        self.assertLess(a.index(str(self.judge)), m)
        self.assertEqual(a[m - 1], "--ro-bind")
        self.assertTrue((self.judge / "mod").is_dir())

    def test_checks_refuses_without_a_git_pointer(self):
        (self.wt / ".git").unlink()
        r = subprocess.run(self.argv("checks", ["true"]), capture_output=True, text=True)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn(".git", r.stderr)
        self.assertFalse((self.wt / ".git").exists())

    def test_guest_binds_the_socket_folder_read_only(self):
        sock = self.root / "vg1" / "g.sock"
        sock.parent.mkdir()
        a = self.argv("guest", params_extra={"SOCKET": str(sock)})
        self.assertIn(["--ro-bind", str(sock.parent), str(sock.parent)], triples(a))

    def test_download_binds_the_resolver_folder(self):
        target = Path("/run/systemd/resolve")
        conf = mock.Mock(**{"resolve.return_value": target / "stub-resolv.conf"})
        with mock.patch.object(bwrap, "RESOLV_CONF", conf):
            self.assertIn(["--ro-bind-try", str(target), str(target)],
                          triples(self.argv("download")))
            self.assertNotIn(str(target), self.argv("checks"))

    def test_cwd_is_bound_and_entered(self):
        a = self.argv("checks", cwd=self.wt / "sub")
        self.assertEqual(a[a.index("--chdir") + 1], str(self.wt / "sub"))
        self.assertIn(["--ro-bind-try", str(self.wt / "sub"), str(self.wt / "sub")], triples(a))

    def test_relative_cwd_is_made_absolute(self):
        (self.wt / "sub").mkdir()
        old = os.getcwd()
        os.chdir(self.wt)
        self.addCleanup(os.chdir, old)
        a = self.argv("checks", cwd=Path("sub"))
        self.assertEqual(a[a.index("--chdir") + 1], str(self.wt / "sub"))

    def test_writable_folders_are_created_under_judge_and_cache(self):
        a = self.argv("build")
        for name in ("go-build", "tmp", "home", "bin"):
            self.assertTrue((self.judge / name).is_dir(), name)
            self.assertIn(["--bind", str(self.judge / name), str(self.judge / name)], triples(a))
        self.argv("download")
        self.assertTrue((self.root / "cache").is_dir())

    def test_credentials_are_masked_after_every_bind(self):
        a = self.argv("checks")
        last_bind = max(i for i, x in enumerate(a) if x in ("--bind", "--ro-bind-try")
                        or (x == "--ro-bind" and a[i + 1] != "/dev/null" and a[i + 1] != "/"))
        self.assertGreater(a.index(f"{self.home}/.ssh"), last_bind)

    def test_param_folders_under_hidden_roots_stay_readable(self):
        # Hide the test's own root: tests don't always get a temp folder under /tmp (the gate
        # gives them one in its judge folder).
        with mock.patch.object(bwrap, "HIDDEN", bwrap.HIDDEN + (str(self.root),)):
            a = self.argv("checks")
        for path in (self.wt, self.judge, self.home):
            self.assertIn(["--ro-bind-try", str(path), str(path)], triples(a))
        reveal = a.index(str(self.home))
        self.assertLess(reveal, a.index(f"{self.home}/.ssh"))  # credentials still masked after

    def test_param_folders_elsewhere_are_not_rebound(self):
        params = {"WORKTREE": "/srv/wt", "JUDGE": str(self.judge), "HOME": str(self.home),
                  "SOCKET": str(self.root / "vg0" / "g.sock")}
        (self.root / "vg0").mkdir()
        self.assertNotIn("/srv/wt", bwrap.argv(["true"], "build", params))

    def test_refuses_a_planted_symlink_at_a_writable_folder(self):
        victim = self.root / "victim"
        victim.mkdir()
        for profile, name in (("guest", "home"), ("build", "go-build"), ("checks", "mod")):
            link = self.judge / name
            if link.exists() or link.is_symlink():
                link.unlink() if link.is_symlink() else link.rmdir()
            link.symlink_to(Path("..") / "victim")          # relative, as branch code would
            r = subprocess.run(self.argv(profile, ["touch", str(link / "x")]),
                               capture_output=True, text=True)
            self.assertNotEqual(r.returncode, 0, profile)
            self.assertIn("symlink", r.stderr, profile)
            self.assertFalse((victim / "x").exists(), profile)
            link.unlink()

    def test_refuses_a_dangling_symlink_without_crashing(self):
        (self.judge / "tmp").symlink_to(self.root / "nowhere")
        a = self.argv("guest")
        self.assertEqual(a[0], "/bin/sh")
        self.assertIn("symlink", a[-1])

    def test_guest_sees_only_system_folders_and_its_own(self):
        a = self.argv("guest")
        self.assertNotIn(["--ro-bind", "/", "/"], triples(a))
        self.assertIn(["--ro-bind", "/usr", "/usr"], triples(a))
        for path in (self.wt, self.judge):
            self.assertIn(["--ro-bind-try", str(path), str(path)], triples(a))
        self.assertNotIn(str(self.home), " ".join(a))

    def test_checks_and_build_load_the_socket_filter(self):
        for profile in ("checks", "build"):
            a = self.argv(profile)
            self.assertEqual(a[a.index("--seccomp") + 1], "3", profile)
            self.assertEqual(a[:2], ["/bin/sh", "-c"], profile)
        for profile in ("guest", "download"):
            self.assertNotIn("--seccomp", self.argv(profile), profile)

    def test_socket_filter_is_a_whole_bpf_program(self):
        prog = bwrap.socket_filter("x86_64")
        self.assertEqual(len(prog) % 8, 0)
        self.assertIn(bwrap.socket_filter("aarch64")[:8], (prog[:8],))  # same first load
        with self.assertRaises(ValueError):
            bwrap.socket_filter("mips")

    def test_credentials_cover_the_macos_list(self):
        text = (sandbox.PROFILES / "checks.sb").read_text()
        mac = set(re.findall(r'\(param "HOME"\) "/([^"]+)"', text))
        self.assertTrue(mac)
        linux = mac - {p for p in mac if p.startswith("Library/")}
        self.assertEqual(linux - set(bwrap.CREDENTIALS), set())
        for extra in (".local/share/keyrings", ".password-store", ".pki", ".mozilla", "snap",
                      ".var/app", ".codex"):
            self.assertIn(extra, bwrap.CREDENTIALS)


if __name__ == "__main__":
    unittest.main()

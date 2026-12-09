import os
import shutil
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import updater


def write_files(root: Path, files: dict[str, str]) -> None:
    for name, content in files.items():
        file = root / name
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(content)


def list_files(root: Path) -> set[str]:
    return {str(p.relative_to(root)) for p in root.rglob("*") if p.is_file()}


class ApplyUpstreamChangesTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)

        # Upstream files at each version
        self.upstream = {
            "old": {
                "kept.zsh": "old content",
                "deleted.zsh": "deleted upstream",
                "lib/deleted.zsh": "deleted upstream with its directory",
                "_comp": "renamed by postcopy",
                ".github/workflow.yml": "ignored",
            },
            "new": {
                "kept.zsh": "new content",
                "added.zsh": "added upstream",
                ".github/workflow.yml": "ignored",
            },
        }

        # Our repository: files vendored from the old version, plus our own
        self.target = self.tmp / "worktree" / "plugins" / "example"
        write_files(
            self.target,
            {
                "kept.zsh": "old content",
                "deleted.zsh": "deleted upstream",
                "lib/deleted.zsh": "deleted upstream with its directory",
                "_c": "renamed by postcopy",
                "example.plugin.zsh": "our own file",
                "README.md": "our own file",
                "functions/ours.zsh": "our own file in our own directory",
            },
        )

        self.dependency = updater.Dependency(
            "plugins/example",
            {
                "repo": "owner/repo",
                "branch": "main",
                "version": "tag:old",
                # The last line fails on the previous version, which is
                # copied without our own files
                "postcopy": "set -e\ntest ! -e _comp || mv _comp _c\ntest -e example.plugin.zsh\n",
            },
        )

        previous_cwd = os.getcwd()
        os.chdir(self.tmp / "worktree")
        self.addCleanup(os.chdir, previous_cwd)

        for patcher in (
            patch.object(updater, "TMP_DIR", str(self.tmp / "tmp")),
            patch.object(updater.Git, "clone", self.fake_clone),
        ):
            patcher.start()
            self.addCleanup(patcher.stop)

    def fake_clone(self, _remote_url, ref, repo_dir, reclone=False):
        if reclone and os.path.exists(repo_dir):
            shutil.rmtree(repo_dir)
        if ref not in self.upstream:
            raise updater.CommandRunner.Exception(
                "Clone command failed", 128, "Clone", "", f"unknown ref {ref}"
            )
        write_files(Path(repo_dir), self.upstream[ref])

    def apply(self, ref: str) -> None:
        self.dependency._Dependency__apply_upstream_changes(ref)

    def test_removes_files_deleted_upstream_and_keeps_our_files(self):
        self.apply("new")

        self.assertEqual(
            list_files(self.target),
            {
                "kept.zsh",
                "added.zsh",
                "example.plugin.zsh",
                "README.md",
                "functions/ours.zsh",
            },
        )
        self.assertEqual((self.target / "kept.zsh").read_text(), "new content")
        self.assertFalse((self.target / "lib").exists())
        self.assertFalse((self.target / ".github").exists())

    def test_keeps_files_if_previous_version_cannot_be_listed(self):
        self.dependency.values["version"] = "tag:missing"

        self.apply("new")

        self.assertEqual(
            list_files(self.target),
            {
                "kept.zsh",
                "added.zsh",
                "deleted.zsh",
                "lib/deleted.zsh",
                "_c",
                "example.plugin.zsh",
                "README.md",
                "functions/ours.zsh",
            },
        )
        self.assertEqual((self.target / "kept.zsh").read_text(), "new content")


if __name__ == "__main__":
    unittest.main()

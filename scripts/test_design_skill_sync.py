"""Test in disposable Git repositories. No browser, account or network access."""
import importlib.util
import os
import subprocess
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import patch

spec=importlib.util.spec_from_file_location("sync",Path(__file__).with_name("design_skill_sync.py"))
sync=importlib.util.module_from_spec(spec)
spec.loader.exec_module(sync)


class SkillSync(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home=Path(tmp.name)
        self.name="design-pass"
        self.base=self.home/"state"
        self.base.mkdir()
        self.repo=self.home/".claude/skills"
        self.src=self.repo/self.name
        self.native=self.home/".gemini/config/skills"/self.name
        self.cloud=self.home/".claude/plugins/synced/fixture"/self.name/"skills"/self.name
        self.remote=self.home/"published.git"
        self.git("init","-q","--bare","--initial-branch=main",str(self.remote),cwd=self.home)
        self.src.mkdir(parents=True)
        self.cloud.mkdir(parents=True)
        (self.home/".agents").mkdir()
        (self.home/".agents/skills").symlink_to(self.repo)
        self.git("init","-q","--initial-branch=main")
        self.git("remote","add","origin",str(self.remote))
        original=sync.git
        def offline(repo,*args,**kwargs):
            if args==("remote","get-url","origin"):
                return b"https://github.com/lovelaceaml-hub/claude-skills.git"
            return original(repo,*args,**kwargs)
        fake=patch.object(sync,"git",offline)
        fake.start();self.addCleanup(fake.stop)
        for folder in [self.src,self.cloud]:
            (folder/"references").mkdir()
            (folder/"SKILL.md").write_text('---\nname: design-pass\ndescription: "Design test."\n---\nOriginal\n')
            for guide in ["app-review","review-record"]:
                (folder/"references"/(guide+".md")).write_text("test\n")
        self.publish("first")
        self.seed=sync.rev(self.repo,"HEAD:design-pass")
        seed=patch.dict(sync.SEED,{self.name:self.seed})
        seed.start();self.addCleanup(seed.stop)
        first=self.run_sync()
        self.assertEqual(first["claude"],"matches")
        self.assertFalse(self.run_sync(ack=first["digest"])["pending"])

    def git(self,*args,cwd=None):
        return subprocess.run(["/usr/bin/git","-c","user.name=Fixture","-c","user.email=fixture@example.invalid",
                               "-c","commit.gpgsign=false","-c","core.hooksPath=/dev/null",*args],
                              cwd=cwd or self.repo,check=True,capture_output=True).stdout

    def publish(self,label):
        self.git("add","--all")
        self.git("commit","-qm",label)
        self.git("push","-q","origin","main")

    def run_sync(self,**kwargs):
        return sync.run_one(self.home,self.base,self.name,**kwargs)

    def test_drafts_are_not_uploaded_and_published_content_is_verified(self):
        guide=self.src/"references/app-review.md"
        dest=self.native/"references/app-review.md"
        guide.write_text("New guidance")
        result=self.run_sync(stage=True)
        self.assertTrue(result["localDraft"])
        self.assertNotIn("zip",result)
        self.assertEqual(dest.read_text(),"test\n")
        self.publish("revision")
        updated=self.run_sync(stage=True)
        self.assertEqual(updated["native"],"updated")
        self.assertEqual(dest.read_text(),"New guidance")
        self.assertEqual(updated["claude"],"upload")
        archive=Path(updated["zip"])
        with zipfile.ZipFile(archive) as z:
            self.assertEqual(len(z.namelist()),3)
            self.assertEqual(z.read("design-pass/references/app-review.md"),b"New guidance")
        with self.assertRaises(sync.Hold):
            self.run_sync(ack=updated["digest"])
        (self.cloud/"references/app-review.md").write_text("New guidance")
        with self.assertRaises(sync.Hold):
            self.run_sync(ack="stale")
        final=self.run_sync(ack=updated["digest"])
        self.assertFalse(final["pending"])
        self.assertFalse(archive.exists())
        self.assertEqual(self.run_sync()["native"],"current")

    def test_unrelated_commit_is_a_noop(self):
        (self.repo/"README.md").write_text("Notes")
        self.publish("docs")
        self.assertFalse(self.run_sync(refresh=True,stage=True)["pending"])

    def test_remote_commit_fast_forward_and_dirty_checkout_protection(self):
        second=self.home/"other"
        self.git("clone","-q",str(self.remote),str(second))
        (second/"design-pass/references/review-record.md").write_text("Updated elsewhere")
        self.git("commit","-qam","Another client",cwd=second)
        self.git("push","-q","origin","main",cwd=second)
        (self.src/"scratch.md").write_text("Local notes")
        with self.assertRaises(sync.Hold):
            self.run_sync(refresh=True)
        self.assertEqual((self.src/"scratch.md").read_text(),"Local notes")
        (self.src/"scratch.md").unlink()
        self.assertEqual(self.run_sync(refresh=True)["native"],"updated")
        self.assertEqual((self.src/"references/review-record.md").read_text(),"Updated elsewhere")

    def test_conflicting_native_edit_survives(self):
        (self.native/"SKILL.md").write_text("Local variant")
        with self.assertRaises(sync.Hold):
            self.run_sync()
        self.assertEqual((self.native/"SKILL.md").read_text(),"Local variant")

    def test_conflicting_account_edit_requires_review(self):
        (self.cloud/"references/app-review.md").write_text("Independent edit")
        self.assertEqual(self.run_sync()["claude"],"inspect")

    def test_versioned_account_cache_is_verified_and_ambiguous_caches_are_held(self):
        package = self.cloud.parents[1]
        package.rename(package.with_name(self.name + "~g2"))
        self.assertEqual(self.run_sync()["claude"], "matches")
        self.cloud.mkdir(parents=True)
        self.assertEqual(self.run_sync()["claude"], "inspect")

    def test_symlink_is_never_published(self):
        (self.src/"extra.md").symlink_to(self.home/"private")
        self.publish("unsafe")
        with self.assertRaises(sync.Hold):
            self.run_sync()
        self.assertFalse((self.native/"extra.md").is_symlink())

    def test_unexpected_content_and_bad_metadata_are_rejected(self):
        files=sync.installed(self.src)
        for key,content in [(".env",b"bogus"),("secrets.json",b"{}"),("file.md",b"/Users/fixture/path"),
                            ("SKILL.md",b"bad format"),("blob.md",b"\0")]:
            with self.assertRaises(sync.Hold):
                sync.validate(self.name,{**files,key:content})

    def test_one_client_cannot_redirect_another(self):
        (self.home/".agents/skills").unlink()
        with self.assertRaises(sync.Hold):
            self.run_sync()

    def test_atomic_swap_rolls_back_on_failure(self):
        (self.src/"references/app-review.md").write_text("Replace")
        self.publish("next")
        original=os.rename
        def failing(old,new):
            if str(old).split("/")[-1].startswith(".design-stage-") and not str(old).endswith("-previous"):
                raise OSError("fixture failure")
            original(old,new)
        with patch.object(sync.os,"rename",failing),self.assertRaises(OSError):
            self.run_sync()
        self.assertEqual((self.native/"references/app-review.md").read_text(),"test\n")
        self.assertEqual(self.run_sync()["native"],"updated")


if __name__=="__main__":
    unittest.main()

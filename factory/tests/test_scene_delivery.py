"""Fake identities and tiny captured artifacts. No workers or network."""
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from test_loop import Script, PASS, GateResult
from factorykit import art_intake, config, loop, scene_delivery as sd


class DeliveryTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.slug = "meridian-gateway"
        self.path = "docs/art/scenes/meridian-gateway/scene.json"
        self.layout = dict(version=1, width=8, height=8, layers=[dict(id="lamp", image="lamp.png")])
        self.pixel = sd.sha(b"expected rgba")
        self.raw = "scene-meridian-gateway-x0-t0.png"
        self.sheet = "sheet-meridian-gateway-x0-0000-raw.png"
        self.gallery = self.root / "frames/gallery.out"
        self.gallery.mkdir(parents=True)
        self.proof = dict(slug=self.slug, layout=self.layout, clips={}, profile=dict(hud="none"),
                          renderer=dict(tools="pinned"), chromium="123", images={
                              self.raw: [sd.sha(b"frame"), self.pixel],
                              self.sheet: [sd.sha(b"sheet"), self.pixel]})
        self.spec = dict(slug=self.slug, revision="rev1", layout="docs/production/layout.json",
                         preview="docs/production/preview.html", manifest="docs/production/reference.json")
        self.delivery = dict(scene_proof=self.spec, files={}, approval="studio decision")
        raw = json.dumps(self.layout).encode()
        studio = dict(self.proof, version=1, revision="rev1", files={"lamp.png": sd.sha(b"lamp")})
        for key, blob in (("layout", raw), ("preview", b"studio"), ("manifest", json.dumps(studio).encode())):
            path = self.root / self.spec[key]
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(blob)
            self.delivery["files"][self.spec[key]] = sd.sha(blob)
        layout = self.root / self.path
        layout.parent.mkdir(parents=True)
        layout.write_bytes(raw)
        (self.root / "lamp.png").write_bytes(b"lamp")
        (self.gallery / self.raw).write_bytes(b"frame")
        (self.gallery / self.sheet).write_bytes(b"sheet")
        with patch.object(config, "REPO", self.root):
            self.record = sd.registered(self.delivery)
        self.capture()

    def capture(self):
        def write(kind, blob):
            path = self.gallery / f"scene-{self.slug}-{kind}.md"
            path.write_bytes(blob)
            return sd.sha(blob)
        index = write("motion", (sd.sha((self.root/self.path).read_bytes()) + "\n" +
                                 self.proof["images"][self.raw][0] + " " + self.raw + "\n").encode())
        sheet = dict(group="x0", start=0, count=1, images=dict(raw=self.proof["images"][self.sheet][0]))
        sheets = write("sheets", json.dumps(dict(index=index, clips={}, sheets=[sheet],
                                                 profile=dict(hud="none"), grid=[2, 2])).encode())
        stamp = write("evidence", json.dumps(self.proof).encode())
        prefix = "PASS gallery " + self.path
        (self.root / "frames/capture.md").write_text(
            f"CAPTURE: PASS\n{prefix} evidence sha256 {stamp}\n{prefix} sheets sha256 {sheets}\n"
            f"{prefix} 1 frames, scene-{self.slug}-motion.md sha256 {index}\n")

    def compare(self):
        return sd.compare(self.record, self.root, self.root)

    def test_registered_comparison_requires_current_pin_inputs_and_preview(self):
        self.assertEqual(self.compare()["images"], 2)
        self.assertEqual(self.record.layout_bytes, (self.root / self.spec["layout"]).read_bytes())
        (self.root / "lamp.png").write_bytes(b"stale")
        with self.assertRaises(sd.IntakeError):
            self.compare()
        with patch.object(config, "REPO", self.root):
            (self.root / self.spec["preview"]).write_bytes(b"other")
            with self.assertRaises(sd.IntakeError):
                sd.registered(self.delivery)

    def test_environment_drift_rejected_before_scene_comparison(self):
        self.proof["chromium"] = "124"
        self.capture()
        with self.assertRaisesRegex(sd.IntakeError, "chromium"):
            self.compare()

    def test_tampering_is_distinct_from_a_new_render(self):
        (self.gallery / self.raw).write_bytes(b"new")
        with self.assertRaisesRegex(ValueError, "changed frame"):
            self.compare()
        self.proof["images"][self.raw][0] = sd.sha(b"new")
        self.capture()
        self.assertEqual(self.compare()["frames"], 1)  # lossless re-encoding
        self.proof["images"][self.raw][1] = sd.sha(b"one pixel")
        self.capture()
        with self.assertRaisesRegex(sd.Difference, self.raw):
            self.compare()

    def test_missing_sheet_and_unbound_evidence_stop_comparison(self):
        (self.gallery / self.sheet).unlink()
        with self.assertRaisesRegex(ValueError, "missing"):
            self.compare()
        self.proof["images"].clear()
        (self.gallery / f"scene-{self.slug}-evidence.md").write_text(json.dumps(self.proof))
        with self.assertRaisesRegex(ValueError, "unbound"):
            self.compare()

    def test_intake_checks_studio_binding_base_and_candidate(self):
        entry = dict(role="compositor", delivery="yard", brief=art_intake.fingerprint("scene", "body"))
        cfg = dict(base_branch="main", art_intake={"12": entry}, art_deliveries={"yard": self.delivery})
        def hold():
            return art_intake.check(cfg, 12, "scene", "body", ["implementer:compositor"], self.root)
        def git(command, **kwargs):
            return (self.root / command[-1].split(":", 1)[1]).read_bytes()
        with patch.object(config, "REPO", self.root), \
                patch.object(art_intake.subprocess, "check_output", side_effect=git):
            self.assertEqual(sd.for_card(cfg, 12), self.record)
            self.assertFalse(hold())
            (self.root / "lamp.png").write_bytes(b"other")
            self.assertIn("art changed", hold())
            self.delivery["files"].pop(self.spec["manifest"])
            self.assertIn("unregistered", hold())
            del self.delivery["scene_proof"]
            self.assertIsNone(sd.for_card(cfg, 12))


class RecoveryTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.card = Path(tmp.name).resolve() / "12"
        self.card.mkdir()
        (self.card / "issue.md").write_text("Approved layout")
        self.proof = dict(pin="a" * 64, frames=1, evidence="gallery")

    def attempt(self, script, start="implement", failure=None, resume=False, summary=True):
        deps = script.deps()
        work = deps.work
        def technical(role, kind, rnd, inputs, out):
            result = work(role, kind, rnd, inputs, out)
            if result.verdict == "PASS":
                out.write_text(f"PASS\nManifest SHA-256: {self.proof['pin']}\n"
                               "Frame count: 1\nFindings: Lamp placement matches.")
            return result
        deps.work = technical
        def compare(folder):
            if failure:
                raise failure
            return self.proof
        def capture(folder):
            script.capture(folder)
            if not summary:
                return
            with (folder / "capture.md").open("a") as out:
                out.write("PASS gallery scene 1 frames, scene-motion.md sha256 digest\n")
        deps.capture, deps.scene_check = capture, compare
        return loop.run_loop(self.card, "compositor", 3, deps, start=start, resume=resume)

    def test_failed_capture_does_not_reimplement_and_can_recover(self):
        first = Script(implement=["DONE"], gate=[PASS], captures=["FAIL"])
        self.assertIn("capture failure", self.attempt(first))
        self.assertEqual(first.kinds(), ["implement"])
        retry = Script(gate=[PASS], review=["PASS"], verify=["PASS"])
        self.assertEqual(self.attempt(retry, "compositor-review-only"), "READY #7")
        self.assertEqual(retry.kinds(), ["review", "verify"])

    def test_repaired_summary_requires_fresh_comparison_and_both_roles(self):
        first = Script(implement=["DONE"], gate=[PASS])
        self.assertIn("EVIDENCE", self.attempt(first, failure=ValueError("summary"), summary=False))
        retry = Script(gate=[PASS], review=["PASS"], verify=["PASS"])
        with patch.object(sd, "restore_review", side_effect=AssertionError("no prior credit")):
            self.assertEqual(self.attempt(retry, "compositor-review-only"), "READY #7")
        self.assertEqual(retry.kinds(), ["review", "verify"])

    def test_missing_summary_cannot_bypass_the_pinned_reference(self):
        first = Script(implement=["DONE"], gate=[PASS])
        self.assertIn("EVIDENCE", self.attempt(first, failure=ValueError("summary"), summary=False))
        retry = Script(gate=[PASS])
        self.assertIn("DIFFERENCE", self.attempt(retry, "compositor-review-only", sd.Difference()))
        self.assertFalse(retry.published or retry.kinds())

    def test_changed_or_unexplained_missing_prior_motion_still_holds(self):
        for summary, failure in ((True, ValueError()), (False, sd.IntakeError())):
            first = Script(implement=["DONE"], gate=[PASS])
            self.attempt(first, failure=failure, summary=summary)
            old = self.card / f"round-{loop._highest_round(self.card)}/frames/capture.md"
            old.write_text(old.read_text().replace("digest", "changed"))
            retry = Script(gate=[PASS])
            self.assertIn("motion evidence changed", self.attempt(retry, "compositor-review-only"))
            self.assertFalse(retry.published or retry.kinds())

    def test_holds_never_publish_or_reimplement(self):
        for failure, route in [(sd.IntakeError(), "INTAKE"), (sd.Difference(), "DIFFERENCE"),
                               (ValueError(), "EVIDENCE"), (OSError(), "EVIDENCE")]:
            script = Script(implement=["DONE"], gate=[PASS])
            self.assertIn(route, self.attempt(script, failure=failure))
            self.assertEqual(script.kinds(), ["implement"])
            self.assertFalse(script.published)

    def test_resume_only_verifier_after_interruption(self):
        first = Script(implement=["DONE"], gate=[PASS], review=["PASS"])
        work = first.work
        def interrupt(role, kind, *args):
            if kind == "verify":
                raise InterruptedError("lost coordinator")
            return work(role, kind, *args)
        first.work = interrupt
        with self.assertRaises(InterruptedError):
            self.attempt(first)
        retry = Script(gate=[PASS], verify=["PASS"])
        self.assertEqual(self.attempt(retry, resume=True), "READY #7")
        self.assertEqual(retry.kinds(), ["verify"])
        self.assertFalse(any(p.endswith("/review.md") for p in retry.inputs("verify")))

    def stopped(self):
        first = Script(implement=["DONE"], gate=[PASS], review=["PASS"],
                       verify=["NEEDS-HUMAN: missing evidence"])
        self.assertIn("NEEDS-HUMAN", self.attempt(first))

    def test_explicit_recovery_requires_both_passes_and_no_shared_opinions(self):
        self.stopped()
        retry = Script(gate=[PASS], verify=["NEEDS-HUMAN: unresolved"])
        self.assertIn("unresolved", self.attempt(retry, "compositor-review-only"))
        self.assertEqual(retry.kinds(), ["verify"])
        self.assertFalse(retry.published)

    def test_drift_or_corrupt_receipt_requires_fresh_review(self):
        for field in ("evidence", "base", "report", "receipt", "issue", "invalid-pass"):
            self.stopped()
            folder = self.card / f"round-{loop._highest_round(self.card)}"
            gate = PASS
            if field == "evidence":
                self.proof["evidence"] = "new gallery"
            if field == "base":
                gate = GateResult("PASS", PASS.head, "b2", PASS.patch_id, [])
            if field == "report":
                (folder / "review.md").write_text("PASS\nsubstituted")
            if field == "invalid-pass":
                (folder / "review.md").write_text("PASS\nmissing proof")
                key = json.loads((folder / "scene-review.json").read_text())["key"]
                sd.record_review(folder, key)
            if field == "receipt":
                (folder / "scene-review.json").write_text("broken")
            if field == "issue":
                (self.card / "issue.md").write_text("changed brief")
            retry = Script(gate=[gate], review=["PASS"], verify=["PASS"])
            self.assertEqual(self.attempt(retry, "compositor-review-only"), "READY #7")
            self.assertEqual(retry.kinds(), ["review", "verify"], field)

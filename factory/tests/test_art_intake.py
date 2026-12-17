"""Art Studio admission tests. No network, project writes or provider calls."""
import hashlib
import unittest
from unittest.mock import patch

from test_board import CFG, BoardTest, issue_card
from factorykit import art_intake, board, loop, rules


class ArtIntakeTest(BoardTest):
    def test_unknown_changed_and_artist_cannot_start(self):
        for card in (issue_card(number=45), issue_card(body="Add illustrations"),
                     issue_card(labels=["implementer:artist"]), issue_card(truncated=True)):
            self.fake.issues = {card.number: card}
            self.assertTrue(board.queue(self.fake, CFG)[0].startswith("hold"))
            with self.assertRaises(rules.Refused):
                board.move(self.fake, CFG, card.number, "In progress", None)
            self.assertFalse(self.fake.status_writes)

    def test_retry_or_resume_cannot_bypass(self):
        c = self.fake.issues[12]
        board.pickup(self.fake, CFG, c)
        c.body = "Draw a new item"
        for status in ("In progress", "Needs human"):
            c.status = status
            if status == "Needs human":
                board.feedback(self.fake, 12, "try it")
                with self.assertRaises(rules.Refused):
                    board.move(self.fake, CFG, 12, "In progress", None)
            self.assertIn("scope or role changed", board.queue(self.fake, CFG)[0])
        c.status = "In progress"
        with patch.object(loop, "ensure_worktree") as start, self.assertRaises(loop.Refused):
            loop.implement(self.fake, CFG, 12, resume=True)
        start.assert_not_called()

    def test_external_studio_dependency_and_approved_inputs(self):
        c = self.fake.issues[12]
        c.blocked_by_open = [999]
        self.assertIn("blocked by #999", board.queue(self.fake, CFG)[0])
        c.blocked_by_open = []
        record = dict(role="coder", brief=art_intake.fingerprint(c.title, c.body), delivery="ui")
        cfg = dict(CFG, art_intake={"12": record}, art_deliveries={})
        self.assertIn("missing", art_intake.card_hold(cfg, c))
        file = self.tmp / "input.png"
        data = b"approved"
        cfg["art_deliveries"]["ui"] = dict(approval="Merged",
                                          files={file.name: hashlib.sha256(data).hexdigest()})
        with patch.object(art_intake.subprocess, "check_output", return_value=data) as git:
            self.assertIn("cannot verify", art_intake.card_hold(cfg, c, self.tmp))
            file.write_bytes(data)
            self.assertFalse(art_intake.card_hold(cfg, c, self.tmp))
            file.write_bytes(b"old")
            self.assertIn("stale", art_intake.card_hold(cfg, c, self.tmp))
            git.return_value = b"changed"
            self.assertIn("art changed", art_intake.card_hold(cfg, c))


if __name__ == "__main__":
    unittest.main()

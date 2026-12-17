import io
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest.mock import Mock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import config, producer

from factorykit.art_intake import fingerprint

CFG = config.load()
CFG["art_intake"] = {
    str(n): dict(role="coder", brief=fingerprint("Build", "Brief"), no_art="Synthetic test brief")
    for n in (1, 2, 3)
}
REPO = CFG["github"]["repo"]


def card(n, **changes):
    return dict(dict(number=n, item=f"item{n}", title="Build", body="Brief", state="OPEN",
                     labels=["implementer:coder"], blockers=[], truncated=False,
                     status="Backlog", edited=None), **changes)


class ProducerTest(unittest.TestCase):
    def setUp(self):
        self.gh = Mock(cfg=CFG, repo=REPO, project_owner="owner", project_number=1)
        self.gh.whoami.return_value = CFG["github"]["owner_login"]
        self.cards = {1: card(1), 2: card(2, blockers=[(REPO, 1)])}
        self.code, _ = producer.batch(self.gh, self.cards, [1, 2])

    def test_paginated_snapshot(self):
        def page(nodes, more):
            items = dict(nodes=nodes, pageInfo=dict(hasNextPage=more, endCursor="next"))
            return dict(data=dict(user=dict(projectV2=dict(items=items))))
        issue = dict(repository=dict(nameWithOwner=REPO), number=3, title="Example",
                     state="OPEN", body="Test", lastEditedAt=None, url="url",
                     labels=dict(totalCount=51, nodes=[]),
                     blockedBy=dict(totalCount=1, nodes=[dict(number=4, state="OPEN",
                                                              repository=dict(nameWithOwner=REPO))]))
        self.gh.graphql.side_effect = [
            page([dict(content=None), dict(content=dict(repository=dict(nameWithOwner="other")))], True),
            page([dict(id="item", status=dict(name="Backlog"), content=issue)], False)]
        cards = producer.snapshot(self.gh)
        self.assertEqual(self.gh.graphql.call_args.kwargs["after"], "next")
        self.assertEqual(cards[3]["blockers"], [(REPO, 4)])
        self.assertTrue(cards[3]["truncated"])

    def test_briefing_orders_and_distinguishes_pending_feedback(self):
        self.cards[3] = card(3, status="Needs human")
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp) / "3"
            folder.mkdir()
            (folder / "needs-human-1.md").write_text("PLAYTEST\nMore")
            for pending in (False, True):
                if pending:
                    (folder / "feedback-1.md").write_text("answer")
                with redirect_stdout(io.StringIO()) as out:
                    producer.briefing(CFG, self.cards, Path(tmp))
                lines = out.getvalue().splitlines()
                self.assertIn("feedback pending" if pending else "PLAYTEST", lines[1])
                self.assertIn("blocks 1", lines[2])
                self.assertIn("blocked by #1", lines[3])

    def test_dependency_order_and_ineligible_cards(self):
        for numbers in ([2], [2, 1], [1, 1], [7]):
            with self.assertRaises(ValueError):
                producer.batch(self.gh, self.cards, numbers)
        for changes in (dict(labels=[]), dict(labels=["implementer:artist", "implementer:coder"]),
                        dict(labels=["factory", "implementer:coder"]), dict(state="CLOSED"),
                        dict(body=" "), dict(truncated=True), dict(status="Ready"),
                        dict(blockers=[("other", 1)])):
            with self.assertRaises(ValueError):
                producer.batch(self.gh, {1: card(1, **changes)}, [1])
        self.cards[1]["status"] = "Ready"
        producer.batch(self.gh, self.cards, [2])

    def test_no_write_without_apply(self):
        with patch.object(producer, "snapshot", return_value=self.cards), \
                patch.object(producer, "Owner") as owner, redirect_stdout(io.StringIO()), \
                patch.object(sys, "argv", ["producer", "approve", self.code, "1", "2"]), \
                patch.object(producer, "GitHub", return_value=self.gh):
            self.assertEqual(producer.main(), 0)
            owner.assert_not_called()
            self.gh.set_status.assert_not_called()

    def test_wrong_owner_and_changed_batch(self):
        with patch.object(producer, "snapshot", return_value=self.cards):
            self.gh.whoami.return_value = "factory"
            with self.assertRaises(ValueError):
                producer.release(self.gh, [1, 2], self.code)
            self.gh.whoami.return_value = CFG["github"]["owner_login"]
            for changes in (dict(body="new"), dict(edited="later"), dict(item="new"),
                            dict(labels=["implementer:artist"]), dict(blockers=[])):
                self.cards[2] = card(2, **changes)
                with self.assertRaises(ValueError):
                    producer.release(self.gh, [1, 2], self.code)
            self.gh.set_status.assert_not_called()

    def test_release_in_order_or_stop_at_intervening_edit(self):
        for changed in (False, True):
            last = self.cards if not changed else {2: card(2, body="new")}
            with patch.object(producer, "snapshot", side_effect=[self.cards, self.cards, last]), \
                    redirect_stdout(io.StringIO()):
                if changed:
                    with self.assertRaises(ValueError):
                        producer.release(self.gh, [1, 2], self.code)
                else:
                    producer.release(self.gh, [1, 2], self.code)
            self.assertEqual([c.args for c in self.gh.set_status.call_args_list],
                             [("item1", "Ready"), ("item2", "Ready")][:1 if changed else 2])
            self.gh.reset_mock()

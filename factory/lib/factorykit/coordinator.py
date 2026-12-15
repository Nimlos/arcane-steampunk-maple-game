"""Reconcile board actions without keeping an interactive model in the loop."""
import fcntl
import signal
import subprocess
import sys
import tempfile
import time

from . import board, config, rules
from .github import GitHub, GitHubError


class Coordinator:
    def __init__(self, gh: GitHub):
        self.gh = gh
        self.active = {}

    def move(self, issue, target, reason=None):
        board.move(self.gh, self.gh.cfg, issue, target, reason)
        print(f"#{issue} → {target}", flush=True)
        folder = board.card_dir(issue)
        if target == "Needs human":
            note = board._newest(folder, "needs-human")
            if note:
                print(note.read_text(), flush=True)
        elif target == "Done" and (folder / "issue.md").is_file():
            for text in board.decisions((folder / "issue.md").read_text()):
                print(f"decision: {text}", flush=True)

    def launch(self, issue, command, *args):
        # A file keeps a verbose child from blocking on a full pipe.
        output = tempfile.TemporaryFile(mode="w+t", errors="replace")
        try:
            child = subprocess.Popen([str(config.FACTORY / "bin/run"), command,
                                      str(issue), *args], stdout=output, stderr=subprocess.STDOUT,
                                     stdin=subprocess.DEVNULL, start_new_session=True)
        except BaseException:
            output.close()
            raise
        self.active[issue] = child, output
        print(f"#{issue} {command} {' '.join(args)}".rstrip(), flush=True)

    def dispatch(self, line):
        issue, action = line.issue, line.action
        if issue in self.active:
            return
        if action in ("start", "feedback"):
            self.move(issue, "In progress")
            self.launch(issue, "implement")
        elif action == "resume":
            self.launch(issue, "implement", "--resume")
        elif action == "ready":
            self.move(issue, "Merging")
        elif action == "done":
            self.move(issue, "Done")
        elif action in ("needs-human", "refuse") and line.status != "Needs human":
            state = board._read_json(board.card_dir(issue) / "loop.json") or {}
            self.move(issue, "Needs human", line.note or state.get("result"))
        elif action == "babysit":
            # Recover a finished pass even after a restart or a temporarily full queue.
            folder = board.card_dir(issue)
            verdict = board._devops_verdict(folder, board._read_json(folder / "loop.json") or {})
            if verdict in rules.FEEDBACK_VERDICTS:
                self.move(issue, "In progress")
                self.launch(issue, "implement")
            elif verdict == "NEEDS-HUMAN":
                note = board._newest(folder, "devops")
                self.move(issue, "Needs human", note.read_text().splitlines()[0])
            else:
                self.launch(issue, "devops")

    def reap(self):
        changed = False
        for issue, (child, output) in list(self.active.items()):
            if child.poll() is None:
                continue
            del self.active[issue]
            with output:
                output.seek(0)
                lines = output.read().splitlines()
            result = lines[-1] if lines else ""
            print(f"#{issue} {result or 'run exited without a result'}", flush=True)
            # Let the board re-read durable verdicts. A merged PR may already be Done.
            if child.returncode or not result:
                if "already running" in result or "never picked up" in result:
                    continue
                try:
                    # Never publish arbitrary process errors or local paths on GitHub.
                    reason = "Factory run failed. Check the PM terminal."
                    if result.startswith("run: preflight:"):
                        reason = result.removeprefix("run: ")
                    self.move(issue, "Needs human", reason)
                except (rules.Refused, GitHubError) as e:
                    print(e, file=sys.stderr)
            elif result == "MERGED":
                try:
                    self.move(issue, "Done")
                except (rules.Refused, GitHubError) as e:
                    print(e, file=sys.stderr)
            if not result.startswith("WAITING"):
                changed = True
        return changed

    def serve(self):
        next_poll = 0
        try:
            while True:
                if self.reap() or time.monotonic() >= next_poll:
                    try:
                        for line in board.queue_lines(self.gh, self.gh.cfg):
                            try:
                                self.dispatch(line)
                            except rules.Refused as e:
                                print(e, file=sys.stderr)
                    except GitHubError as e:
                        print(e, file=sys.stderr)
                    next_poll = time.monotonic() + board.POLL_SECONDS
                time.sleep(1)
        finally:
            for child, _ in self.active.values():
                if child.poll() is None:
                    child.terminate()
            for child, output in self.active.values():
                child.wait()
                output.close()


def run(cfg):
    config.JOBS.mkdir(exist_ok=True)
    with (config.JOBS / "pm.lock").open("a") as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            sys.exit("pm: coordinator already running")
        signal.signal(signal.SIGTERM, lambda *_: sys.exit(143))
        print("Watching the board. Use factory/bin/pm --chat for questions or feedback.", flush=True)
        try:
            Coordinator(GitHub(cfg)).serve()
        except KeyboardInterrupt:
            pass

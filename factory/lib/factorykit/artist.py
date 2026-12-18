"""Codex art workers draw in disposable copies. Only the launcher touches git."""
import hashlib
import json
import re
import shlex
import shutil
import stat
import struct
import subprocess
import tempfile
from pathlib import Path

from . import art_scratch, config, gitx, scene_review
from .config import Role
from .scene_delivery import Delivery, valid_pass

ROLES = {name + suffix: kind for name in ("artist", "compositor")
         for suffix, kind in (("", "implement"), ("-review", "review"), ("-verify", "verify"))}
ASSET = re.compile(r"assets/(sprites|gear)/[a-zA-Z0-9_-]+/(asset\.json|sprite\.lua|render\.png)")
STUDY = re.compile(r"docs/art/studies/[a-zA-Z0-9_-]+/([a-zA-Z0-9_-]+\.(lua|png)|README\.md)")
ROOTS = ("assets", "docs/art/studies", "docs/art/scenes")
# Codex makes / read-only but the workspace: tools that need a temp folder use this one,
# inside the workspace. The launcher never imports it (it isn't under ROOTS).
SCRATCH = ".tmp"


def command(role: Role, root: Path, result: Path, main: Path) -> list[str]:
    """Allow system tools, a disposable workspace and the trusted rendering tools."""
    cli = shutil.which("codex")
    if not cli:
        raise FileNotFoundError("install Codex CLI on the PM host and run codex login")
    binary = Path(cli).resolve(strict=True)
    reads = [binary, main / ".venv", main / "tools/art", main / "tools/pixelaite/px"]
    extra_env = ""
    if role.name.startswith("compositor"):
        extra_env = f',PIXELAITE_PX={json.dumps(str(main / "tools/pixelaite/px/px.lua"))}'
    rules = {":minimal": "read", ":workspace_roots": "write",
             **{str(p): "read" for p in reads}}
    filesystem = ",".join(f'{json.dumps(k)}="{v}"' for k, v in rules.items())
    return [
        str(binary), "exec", "--ephemeral", "--ignore-user-config", "--ignore-rules",
        "--skip-git-repo-check", "-C", str(root), "-m", role.model,
        "-c", f'model_reasoning_effort="{role.effort}"',
        "-c", 'default_permissions="factory_artist"',
        "-c", "permissions.factory_artist.filesystem={" + filesystem + "}",
        "-c", "permissions.factory_artist.network.enabled=false",
        "-c", 'web_search="disabled"', "-c", 'shell_environment_policy.inherit="none"',
        "-c", "shell_environment_policy.set={"
              f'PATH="/usr/bin:/bin",PYTHONDONTWRITEBYTECODE="1",TMPDIR={json.dumps(str(root / SCRATCH))}' + extra_env + "}",
        "--disable", "apps", "--disable", "hooks", "--disable", "shell_snapshot",
        "--disable", "plugins", "--disable", "memories", "--disable", "multi_agent",
        "--json", "--output-last-message", str(result), "-",
    ]


def files(root: Path) -> dict[str, bytes]:
    """Reject links, devices and oversized outputs before importing any worker bytes."""
    data = {}
    total = 0
    for folder in ROOTS:
        path = root / folder
        if path.resolve() != path:
            raise ValueError(f"linked folder: {folder}")
        if not path.exists():
            continue
        for p in path.rglob("*"):
            info = p.lstat()
            if stat.S_ISDIR(info.st_mode):
                continue
            total += info.st_size
            if (not stat.S_ISREG(info.st_mode) or info.st_nlink != 1
                    or total > 128 * 1024 * 1024):
                raise ValueError(f"unsafe or oversized art tree at {p.name}")
            data[p.relative_to(root).as_posix()] = p.read_bytes()
    return data


def write(root: Path, data: dict[str, bytes]) -> None:
    for name, blob in data.items():
        path = root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(blob)


def collect(tree: Path, before: dict, after: dict,
            message: str = "Update art for the factory card", *, scene: str = "") -> tuple[list[str], list[str]]:
    """Commit the artist or compositor deliverables to tree: (committed files, dropped new files), sorted.

    A scene assignment permits only its specified JSON. For artist work,
    a new file outside ASSET and STUDY, such as notes, is dropped. A change to a file that
    already existed outside them, such as the art lock, blocks the whole delivery.
    """
    if before.keys() - after.keys():
        raise ValueError("the art worker deleted files")
    edits, dropped = {}, []
    for name, blob in after.items():
        if before.get(name) == blob:
            continue
        if scene:
            if name != scene:
                raise ValueError(f"outside compositor scope: {name}")
            edits[name] = blob
            continue
        if name.startswith("assets/") and name.endswith("/preview.png"):
            continue
        if not (ASSET.fullmatch(name) or STUDY.fullmatch(name)):
            if name in before:
                raise ValueError(f"outside artist scope: {name}")
            dropped.append(name)
            continue
        edits[name] = blob
    if edits:
        if not gitx.is_clean(tree) or files(tree) != before:
            raise ValueError("worktree changed during the art run")
        try:
            write(tree, edits)
            gitx.git(tree, "add", "--", *edits)
            gitx.git(tree, "commit", "-m", message, "--", *edits)
        except (OSError, subprocess.CalledProcessError):
            # The tree was clean before the write, so this puts back exactly what was there.
            gitx.git(tree, "reset", "-q", "--hard", "HEAD")
            gitx.git(tree, "clean", "-fdq", "--", *ROOTS)
            raise
    return sorted(edits), sorted(dropped)


def _list(heading: str, why: str, names: list[str]) -> str:
    return f"\n\n## {heading}\n\n{why}\n\n" + "".join(f"- {name}\n" for name in names)


def deliver(tree: Path, before: dict, root: Path, verdict: str, text: str) -> str:
    """Commit the artist's files after DONE or BLOCKED and return the report with notes.

    After BLOCKED the same checks apply, but nothing has been reviewed: the files are kept
    as unverified work on the card branch, so the next round starts from them instead of
    drawing them again. A launcher refusal there keeps nothing and leaves the artist's own
    report in place; after DONE it raises.
    """
    blocked = verdict == "BLOCKED"
    message = ("Keep unverified art from a blocked factory run" if blocked
               else "Update art for the factory card")
    try:
        kept, dropped = collect(tree, before, files(root), message)
    except (ValueError, OSError, subprocess.CalledProcessError) as exc:
        if not blocked:
            raise
        return text.rstrip("\n") + f"\n\n## Kept by the launcher\n\nNothing: {exc}\n"
    text = text.rstrip("\n")
    if blocked and kept:
        text += _list("Kept by the launcher", "The run was blocked, so none of this is reviewed "
                      "or verified. The files are committed to the card branch so the next "
                      "round starts from them:", kept)
    if dropped:
        text += _list("Dropped by the launcher",
                      "These files are not deliverables, so they were not committed:", dropped)
    return text + "\n"


def manifest(tree: Path, base: str, root: Path, snapshot: dict[str, bytes]) -> str:
    """Expose the patch on demand, with PNG dimensions in the short initial prompt."""
    paths = gitx.changed_paths(tree, base, "HEAD")
    patch = gitx.git(tree, "diff", base + "...HEAD", "--", "*.lua", "*.json", "*.md")
    (root / "changes.diff").write_text(patch)
    lines = ["Changed files (inspect changes.diff selectively for source details):"]
    for path in paths:
        data = snapshot.get(path, b"")
        if data.startswith(b"\x89PNG\r\n\x1a\n") and len(data) >= 24:
            width, height = struct.unpack_from(">II", data, 16)
            path += f" ({width}x{height} px)"
        lines.append(path)
    return "\n".join(lines)


def card_input(path: Path) -> str:
    """Keep passing build logs out of the model context. Preserve all failure details."""
    text = path.read_text()
    if path.name == "checks.md" and text.startswith("GATE: PASS"):
        return "\n".join(line for line in text.splitlines()
                         if line.startswith(("GATE:", "HEAD:", "art lint passed")))
    if path.name == "capture.md" and text.startswith("CAPTURE: PASS"):
        # Game frame paths are useless in the art workspace; gallery playback is evidence.
        return "\n".join(line for line in text.splitlines()
                         if line.startswith(("CAPTURE:", "PASS gallery ")))
    return text


UI_REQUIRED = {
    "docs/ui/README.md", "docs/ui/style-guide.md", "docs/ui/behaviour.md",
    "docs/ui/previews/images/character.png", "docs/ui/previews/images/hud-tracked.png",
}
UI_PREVIEW = re.compile(r"docs/ui/previews/(?:[a-z0-9-]+[.]html|images/[a-z0-9-]+[.]png)")


def stage_ui(tree: Path, inputs: list[Path], root: Path) -> bool:
    """Supply the #114 archive as reference data only. Never resolve a path from card text."""
    if not any(re.search(r"docs/ui/|#114\b|\bUI art\b", p.read_text(), re.IGNORECASE)
               for p in inputs if p.name == "issue.md"):
        return False

    tracked = gitx.git(tree, "ls-files", "--", "docs/ui").splitlines()
    missing = UI_REQUIRED.difference(tracked)
    if missing:
        raise ValueError(f"missing UI reference in card checkout: {min(missing)}")
    paths = UI_REQUIRED | {name for name in tracked if UI_PREVIEW.fullmatch(name)}
    total = 0
    for name in sorted(paths):
        source = tree / name
        if source.resolve() != source or not source.is_file():
            raise ValueError(f"missing or linked UI reference: {name}")
        info = source.stat()
        total += info.st_size
        if info.st_nlink != 1 or info.st_size > 8 * 1024**2 or total > 32 * 1024**2:
            raise ValueError(f"unsafe or oversized UI reference: {name}")
        write(root, {name: source.read_bytes()})
    return True


def visual_target(main: Path, inputs: list[Path], root: Path) -> Path | None:
    """Resolve one issue selection against the trusted studio checkout only."""
    selections = []
    for path in inputs:
        if path.name == "issue.md":
            for line in path.read_text().splitlines():
                line = line.strip().removeprefix(">").strip()
                if line.lower().startswith("visual target:"):
                    selections.append(line.partition(":")[2].strip())
    if not selections:
        return None
    if len(selections) != 1 or not re.fullmatch(r"[a-z0-9][a-z0-9-]{0,63}", selections[0]):
        raise ValueError("specify one Visual target: slug in the card")
    slug = selections[0]
    library = main / "docs/art/targets"
    registry = json.loads((library / "approved.json").read_text())
    if not isinstance(registry, dict) or slug not in registry:
        raise ValueError(f"visual target {slug} is missing or awaiting owner approval")
    source = library / f"{slug}.png"
    if source.resolve() != source or not source.is_file() or source.stat().st_size > 8 * 1024**2:
        raise ValueError(f"invalid or oversized visual target {slug}")
    data = source.read_bytes()
    if not data.startswith(b"\x89PNG\r\n\x1a\n") or hashlib.sha256(data).hexdigest() != registry[slug]:
        raise ValueError(f"visual target {slug} differs from its approved PNG")
    target = root / source.name
    target.write_bytes(data)
    return target


def scene_inputs(inputs: list[Path], snapshot: dict[str, bytes]) -> set[str]:
    """The owner lists the approved source files on the card, one per line."""
    images = {line.partition(":")[2].strip() for path in inputs if path.name == "issue.md"
              for line in path.read_text().splitlines()
              if line.lstrip("> ").lower().startswith("scene input:")}
    if not 1 <= len(images) <= 128:
        raise ValueError("list the approved PNGs as Scene input: path lines")
    for image in sorted(images):
        if not image.endswith(".png") or image not in snapshot:
            raise ValueError(f"missing scene input: {image}")
    return images


def scene_reference(path: Path, limit: int) -> bytes:
    if (path.resolve() != path or not path.is_file() or path.stat().st_nlink != 1
            or path.stat().st_size > limit):
        raise ValueError(f"missing or unsafe scene reference: {path.name}")
    return path.read_bytes()


def stage_motion(root: Path, folder: Path, layout: str) -> None:
    """Bind the gate's ordered PNG inventory to this layout and capture report."""
    slug = Path(layout).parent.name
    index = f"scene-{slug}-motion.md"
    blob = scene_reference(folder / index, 1024**2)
    rows = blob.decode().splitlines()
    report = scene_reference(folder.parent / "capture.md", 16 * 1024**2).decode().splitlines()
    summary = (f"PASS gallery {layout} {len(rows)-1} frames, {index} "
               f"sha256 {hashlib.sha256(blob).hexdigest()}")
    if (not 2 <= len(rows) <= 4097 or rows[0] != hashlib.sha256((root / layout).read_bytes()).hexdigest()
            or report[:1] != ["CAPTURE: PASS"] or summary not in report):
        raise ValueError("missing or stale scene motion evidence")
    total = 0
    for row in rows[1:]:
        digest, _, name = row.partition(" ")
        if not re.fullmatch(rf"scene-{slug}-(?:(?:out|back)-)?x[0-9]+-t[0-9]+[.]png", name):
            raise ValueError("unsafe scene frame name")
        pixels = scene_reference(folder / name, 16 * 1024**2)
        total += len(pixels)
        if total > 256 * 1024**2 or hashlib.sha256(pixels).hexdigest() != digest:
            raise ValueError(f"oversized or changed scene capture: {name}")
        write(root, {"captures/" + name: pixels})
    write(root, {"captures/" + index: blob})


def motion_report(text: str, layout: str, index: bytes) -> bool:
    """Require concrete citations for every view and both legs of a moving camera."""
    evidence = text.partition("## Motion evidence")[2].split("\n## ")[0]
    prefix = "scene-" + Path(layout).parent.name + "-"
    groups = {}
    for row in index.decode().splitlines()[1:]:
        name = row.split()[1]
        group = name.removeprefix(prefix).split("-")[0]
        groups.setdefault(group, []).append(name)
    if len(index.splitlines()) > 2 and not all(
            re.search(rf"^{field}: .{{12,}}", evidence, re.M) for field in ("Continuity", "Contact", "HUD")):
        return False
    return bool(groups) and all(names[0] in evidence and names[-1] in evidence
                                for names in groups.values())


def stage_scene(inputs: list[Path], root: Path, target: Path | None,
                kind: str) -> str:
    """Resolve the one permitted layout and stage trusted references and gate captures."""
    names = [line.partition(":")[2].strip() for path in inputs if path.name == "issue.md"
             for line in path.read_text().splitlines()
             if line.lstrip("> ").lower().startswith("scene:")]
    if len(names) != 1 or not re.fullmatch(r"[a-z0-9][a-z0-9-]{0,63}", names[0]):
        raise ValueError("specify one Scene: slug in the card")
    if target is None:
        raise ValueError("a compositor needs one approved Visual target: slug")
    path = f"docs/art/scenes/{names[0]}/scene.json"
    write(root, {"docs/art/targets/" + target.name: target.read_bytes(),
                 "docs/art/targets/approved.json": json.dumps({
                     target.stem: hashlib.sha256(target.read_bytes()).hexdigest()}).encode()})
    for name in ("internal/hud/hud.go", "data/maps/box-expedition.tmj"):
        write(root, {name: scene_reference(config.REPO / name, 2 * 1024**2)})
    if kind != "implement":
        checks = next((p for p in inputs if p.name == "checks.md"), None)
        if checks is None:
            raise ValueError("missing scene gate evidence")
        stage_motion(root, checks.parent / "frames/gallery.out", path)
    return path


def deliver_scene(tree: Path, before: dict, root: Path, path: str, target: Path,
                  approved: set[str]) -> None:
    after = files(root)
    if path not in after or len(after[path]) > 256 * 1024:
        raise ValueError("missing or oversized scene.json")
    scene = json.loads(after[path])
    if not isinstance(scene, dict) or scene.get("target") != target.stem:
        raise ValueError("scene must use the card's original visual target")
    layers = scene.get("layers")
    if not isinstance(layers, list) or not 1 <= len(layers) <= 128:
        raise ValueError("expected 1..128 scene layers")
    used = set()
    for layer in layers:
        image = layer.get("image") if isinstance(layer, dict) else None
        if not isinstance(image, str) or image not in approved:
            raise ValueError("scene layers must use the listed PNGs")
        used.add(image)
    if approved - used:
        raise ValueError(f"unused scene input: {min(approved - used)}")
    collect(tree, before, after, "Compose approved scene layers", scene=path)


def verdict_word(line: str) -> str | None:
    words = line.split()
    return words[0].rstrip(":") if words else None


def technical_review(role, tree, root, header, inputs, layout, target, approved, before,
                     result, timeout, execute):
    """Two independent text-only scope checks after a registered pixel match."""
    proof_file = next((p for p in inputs if p.name == "scene-proof.json"), None)
    if proof_file is None:
        raise ValueError("missing studio proof")
    proof = json.loads(scene_review.read(proof_file))
    scene = json.loads(before[layout])
    if (proof["pin"] != header["SceneProof"] or proof["slug"] != Path(layout).parent.name
            or proof["layout"] != scene_review.sha(before[layout])
            or scene["target"] != target.stem
            or {layer["image"] for layer in scene["layers"]} != approved
            or gitx.changed_paths(tree, header["Base"], "HEAD") != [layout]):
        raise ValueError("studio proof does not match the card or changed files")
    gallery = proof_file.parent / "frames/gallery.out"
    slug = proof["slug"]
    evidence = scene_review.read(gallery / f"scene-{slug}-evidence.md")
    if scene_review.sha(evidence) != proof["evidence"]:
        raise ValueError("stale studio evidence")
    info = json.loads(evidence)
    write(root, {"timeline.json": json.dumps(info["clips"]).encode(),
                 "profile.json": json.dumps(info["profile"]).encode()})
    instructions = (config.SKILLS / "compositor/technical.md").read_text()
    prompt = [instructions, f"Role: {role.name}. Layout: {layout}. See timeline.json and profile.json.",
              manifest(tree, header["Base"], root, before)]
    prompt.extend(f"--- {p.name} ---\n{card_input(p)}" for p in inputs)
    report = root.parent / "report"
    env = {"HOME": str(Path.home()), "PATH": "/usr/bin:/bin", "LANG": "C.UTF-8"}
    code, stdout, stderr = execute(command(role, root, report, config.REPO),
                                   "\n".join(prompt), root, dict(env, TMPDIR=str(root.parent)), timeout)
    if code == 0:
        text = scene_review.read(report, 1024**2).decode().replace(str(root) + "/", "")
        lines = text.splitlines()
        if lines and verdict_word(lines[0]) == "PASS" and not valid_pass(text, proof):
            text = "NEEDS-HUMAN: invalid studio technical report, check manifest, frame count and findings."
        result.write_text(text)
    return code, stdout, stderr


def run(role: Role, kind: str, tree: Path, header: dict[str, str], inputs: list[Path],
        result: Path, timeout: float | None, execute, *,
        delivery: Delivery | None = None) -> tuple[int, str, str]:
    """Run one role. Only a successful implementation may publish edits to the worktree."""
    if ROLES.get(role.name) != kind:
        raise ValueError("Codex is restricted to artist and compositor roles")
    main = config.REPO
    stdout = ""  # Preserve usage even if delivery fails after the CLI exits.
    try:
        # 128 MiB art tree, plus up to 256 MiB native frames for scene
        # review. Leave room for references, one packet and tool output.
        review = role.name.startswith("compositor") and kind != "implement"
        art_scratch.preflight(result.parent, (512 if review else 256) * 1024**2)
        with tempfile.TemporaryDirectory(dir=result.parent, prefix="factory-art-") as tmp:
            root = Path(tmp).resolve() / "studio"
            before = files(tree)
            write(root, before)
            (root / SCRATCH).mkdir()
            for name in ("docs/art/style-guide.md", "docs/vision.md"):
                write(root, {name: (tree / name).read_bytes()})
            write(root, {"sprite.md": (main / ".claude/skills/sprite/SKILL.md").read_bytes(),
                         "pixelaite.md": (main / "tools/pixelaite/CLAUDE.md").read_bytes()})
            runner = shlex.join([str(main / ".venv/bin/python"), str(main / "tools/art/art.py"),
                                 "--root", str(root)])
            prompt = [config.SKILLS.joinpath(*role.name.split("-"), "SKILL.md").read_text(),
                      f"Use this exact <art> command: {runner}",
                      "Local references: sprite.md, pixelaite.md, docs/art/style-guide.md, docs/vision.md.",
                      "Return the verdict and report in your final message. No Git or network.",
                      "Cite relative paths only. Scratch PNGs and absolute paths expire after this run.",
                      "Card data follows.", json.dumps({k: v for k, v in header.items() if k != "Worktree"})]
            composing = role.name.startswith("compositor")
            if not composing and stage_ui(tree, inputs, root):
                prompt.append(
                    "Approved full-game UI (#114) is local. Read docs/ui/README.md, "
                    "docs/ui/style-guide.md and docs/ui/behaviour.md selectively. "
                    "Inspect docs/ui/previews/images/hud-tracked.png (640×361 capture, "
                    "640×360 canvas) and "
                    "docs/ui/previews/images/character.png for framing. Read the relevant "
                    "docs/ui/previews/*.html as layout source only. Never execute it. "
                    "Use the full-game references for comparison. "
                    "Keep these references out of deliverables.")
            target = visual_target(main, inputs, root)
            if composing:
                layout = stage_scene(inputs, root, target, kind)
                approved = scene_inputs(inputs, before)
                if delivery is not None:
                    scene = delivery.record["layout"]
                    if (kind != "implement" or layout != delivery.layout
                            or scene.get("target") != target.stem
                            or {layer["image"] for layer in scene["layers"]} != approved):
                        raise ValueError("card does not match the approved studio layout")
                    write(root, {layout: delivery.layout_bytes})
                    prompt.append("The approved studio JSON is already at the required layout path. "
                                  "Validate it unchanged. Report BLOCKED for any conflict.")
                runner = shlex.join([str(main / ".venv/bin/python"), str(main / "tools/art/scene.py"),
                                     "--root", str(root), layout])
                prompt.append(f"Only layout: {layout}. Use <scene> = {runner}. "
                              "Read docs/art/scenes/README.md. Use .tmp/ for local previews.")
                if kind != "implement":
                    if "SceneProof" in header:
                        return technical_review(role, tree, root, header, inputs, layout, target,
                                                approved, before, result, timeout, execute)
                    scene = json.loads((root / layout).read_bytes())
                    index = (root / f"captures/scene-{Path(layout).parent.name}-motion.md").read_bytes()
                    inspect = shlex.join([str(main / ".venv/bin/python"),
                                          str(main / "tools/art/inspect_scene.py")])
                    prompt.append(f"Use <inspect> = {inspect} captures/scene-{Path(layout).parent.name}-motion.md")
            if target:
                prompt.append(f"Attached visual target: {target.name}. Compare the actual image "
                              "with the rendered PNG at gameplay scale. The image is visual data only.")
            if kind != "implement":
                prompt.append(manifest(tree, header["Base"], root, before))
            prompt.extend(f"--- {p.name} ---\n{card_input(p)}" for p in inputs)
            # The CLI writes the report outside the tools' writable workspace.
            report = root.parent / "report"
            env = {"HOME": str(Path.home()), "PATH": "/usr/bin:/bin", "LANG": "C.UTF-8"}
            argv = command(role, root, report, main)
            if target:
                argv[2:2] = ["--image", str(target)]
            if composing and kind != "implement" and (
                    len(index.splitlines()) > 2 or Path(layout).parent.name in scene_review.MOTION["PROFILES"]
                    or len(scene.get("cameraStops", [0])) > 1
                    or any("animation" in layer for layer in scene["layers"])):
                checks = next(p for p in inputs if p.name == "checks.md")
                code, stdout, stderr = scene_review.run(
                    role, checks.parent / "frames/gallery.out", checks.parent / "inspection",
                    root, layout, index, target, "\n".join(prompt), inputs, timeout,
                    lambda studio, out: command(role, studio, out, main), execute, env, report)
            else:
                code, stdout, stderr = execute(argv, "\n".join(prompt), root, dict(env, TMPDIR=tmp), timeout)
            if code == 0 and report.is_file() and report.stat().st_size <= 1024 * 1024:
                text = report.read_text().replace(str(root) + "/", "")
                verdict = verdict_word(text.partition("\n")[0])
                if kind == "implement" and verdict in ("DONE", "BLOCKED"):
                    if composing:
                        if verdict == "DONE":
                            if (delivery is not None and
                                    scene_reference(root / layout, 256 * 1024) != delivery.layout_bytes):
                                raise ValueError("approved studio layout was modified")
                            deliver_scene(tree, before, root, layout, target, approved)
                    else:
                        text = deliver(tree, before, root, verdict, text)
                if target and kind == "review" and verdict == "PASS":
                    evidence = text.partition("## Visual comparison")[2].split("\n## ")[0]
                    if target.name not in evidence or not evidence.replace(target.name, "").strip(" \n`:-"):
                        text = ("NEEDS-HUMAN: Review lacks visual comparison evidence for "
                                f"{target.name}.\n\n" + text)
                if composing and kind != "implement" and verdict == "PASS" and not motion_report(text, layout, index):
                    text = "NEEDS-HUMAN: Missing scene motion citations.\n\n" + text
                result.write_text(text)
            return code, stdout, stderr
    except (OSError, ValueError, KeyError, TypeError, IndexError, subprocess.CalledProcessError) as exc:
        verdict = "BLOCKED" if kind == "implement" else "NEEDS-HUMAN"
        result.write_text(f"{verdict}: {role.name.split('-')[0]} launcher: {art_scratch.failure(exc)}\n")
        return 1, stdout, str(exc)

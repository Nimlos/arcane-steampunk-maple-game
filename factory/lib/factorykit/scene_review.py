"""Bounded compositor inspections. Only the coordinator writes checkpoint data."""
import hashlib
import json
import re
import runpy
import subprocess
import tempfile
import time
from pathlib import Path

from . import art_scratch, codex_usage, config

# Import only the studio's standard-library schedule, never the job's Python or Lua.
TOOLS = Path(__file__).resolve().parents[3] / "tools/art"
MOTION = runpy.run_path(str(TOOLS / "scene_motion.py"))
SHEETS_PER_CALL = 6
MAX_CALLS = 192
MAX_OUTPUT = 250_000
MAX_INPUT = 6_000_000


def sha(blob):
    return hashlib.sha256(blob).hexdigest()


def read(path, limit=16*1024**2):
    if (path.resolve() != path or not path.is_file() or path.stat().st_nlink != 1
            or path.stat().st_size > limit):
        raise ValueError(f"unsafe or missing inspection input: {path.name}")
    return path.read_bytes()


def wrap_pairs(scene, clips, names):
    """First wrap per distinct clock at one stop. Include the frame before the edge."""
    from bisect import bisect_left

    times = [int(name.rsplit("-t", 1)[1][:-4]) for name in names]
    pairs = {}
    for layer in scene["layers"]:
        clip = clips.get(layer["id"])
        if not clip:
            continue
        anim = layer["animation"]
        edges = []
        if len(clip["ms"]) > 1:
            duration = sum(clip["ms"])
            left = duration - anim.get("offsetMs", 0) % duration
            speed = anim.get("speed", 100)
            edges.append((left*100+speed-1)//speed)
        if anim.get("travelMs"):
            edges.append(anim["travelMs"])
        for edge in edges:
            i = bisect_left(times, edge)
            if i == 0 or i == len(times):
                raise ValueError(f"uncovered loop for {layer['id']}")
            pairs.setdefault((names[i-1], names[i]), []).append(layer["id"])
    return pairs


GLASSWATER_REFERENCE = "docs/production/glasswater/review/approved-layout.json"
CONTACT_CHECK = (
    "Glasswater owner decision, 18 December 2026, #172 round 11 at 580641f: "
    "keep the violet current passing behind the opaque willow. Interpret the brief's "
    "joined glow as continuity up to the visible left edge of the root. The root "
    "itself need not glow. The registered anchor (576,114) at X640 is covered. "
    "Inspect adjacent pixels (561,114) and (562,114) and their surroundings at X640. "
    "Follow this boundary at 50% parallax during the pan, including turnaround and "
    "return. Distinguish dim phases, occlusion and clipping from a visible gap or "
    "drift. Report any separation. Coordinates alone cannot establish continuity. "
    "This decision covers only the appearance of the junction. #163 remains open."
)


# #172 round 11, 580641f. Sorted native filenames plus the two RGBA
# samples per frame bind each approved dim phase to its exact camera and time.
EDGE_REFERENCE = "408 aa76e59638cad0abb386dd96ad2c2cd4364811e27039d52c70dbbb2b2d8eb34f"


def glasswater_edge(root):
    main = config.REPO
    if main.parent.name == ".worktrees":
        main = main.parents[1]
    result = subprocess.run(
        [main / ".venv/bin/python", "-I", TOOLS / "glasswater_edge.py", root / "captures"],
        capture_output=True, text=True, timeout=60)
    if result.returncode or result.stdout.strip() != EDGE_REFERENCE:
        raise ValueError("Glasswater current/root samples differ or are incomplete: "
                         + result.stdout[:100] + result.stderr[:300])
    return ("Native pixel check matched the owner-retained junction at 580641f in all "
            "408 in-view frames including turnaround and return. Adjacent current and "
            "opaque root RGBA at y114, x882-ceil(camera/2)-1 and the next pixel, "
            "including dim phases, match by filename and time. Evidence " + EDGE_REFERENCE +
            ". Use this for continuity where sheets are inconclusive. Inspect independently "
            "for contrary evidence including gaps or drift nearby. Report any conflict. "
            "This check covers only this boundary and confers no scene approval.")


def junction_views(data):
    """Annotate checked cells, including context sheets, using native viewport coordinates."""
    column = runpy.run_path(str(TOOLS / "glasswater_edge.py"))["column"]
    # Entry/exit, turnaround and the three disputed positions from round 14.
    points = {"out": (448, 484, 485, 640), "back": (639, 571, 567, 485, 484)}
    views = {}
    for sheet in data["sheets"]:
        positions = []
        for name in sheet["cells"]:
            x = int(name.rsplit("-x", 1)[1].split("-")[0])
            edge = column(x)
            position = f"X{x} edge {edge} " + ("in view" if edge < 640 else "outside right")
            positions.append(position)
            if x in points.get(sheet["group"], ()):
                views[name] = position
        sheet["junction"] = " | root at row 114 in source order: " + ", ".join(positions)
    if len(views) != sum(map(len, points.values())):
        raise ValueError("missing Glasswater junction views")
    return views


def stage_glasswater(root, scene):
    """Compare against the trusted delivery independently of the compositor's tree."""
    reference = read(config.REPO / GLASSWATER_REFERENCE)
    expected = config.load()["art_deliveries"]["glasswater-inputs"]["files"][GLASSWATER_REFERENCE]
    if sha(reference) != expected or json.loads(reference) != scene:
        raise ValueError("Glasswater reference hash or parsed layout mismatch")
    path = root / GLASSWATER_REFERENCE
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(reference)
    return (f"Parsed scene equals {GLASSWATER_REFERENCE} (approved SHA-256 {expected}). "
            "Compare the staged files independently. " + CONTACT_CHECK)


def review_pairs(scene, data, slug):
    """Use a stop showing each Glasswater layer, including the far bank reeds."""
    stops = {}
    for sheet in data["sheets"]:
        if sheet["group"].startswith("x"):
            stops.setdefault(sheet["group"], []).extend(sheet["cells"])
    if slug != "glasswater-station":
        return wrap_pairs(scene, data["clips"], stops["x0"])
    pairs = {}
    for layer in scene["layers"]:
        clip = data["clips"][layer["id"]]
        if len(clip["ms"]) == 1:
            continue
        def visible(x):
            left = layer["x"] - (x * layer["parallax"] + 50) // 100
            return min(scene["width"], left + clip["width"]) - max(0, left)

        x = max(scene["cameraStops"], key=visible)
        if visible(x) <= 0:
            raise ValueError(f"no visible wrap for {layer['id']}")
        for pair, ids in wrap_pairs({"layers": [layer]}, data["clips"], stops[f"x{x}"]).items():
            pairs.setdefault(pair, []).extend(ids)
    return pairs


def plan(folder, slug, scene, layout, index):
    """Check all cell IDs against the trusted schedule before calling either model."""
    blob = read(folder / f"scene-{slug}-sheets.md")
    summary = f"PASS gallery {layout} sheets sha256 {sha(blob)}"
    if summary not in read(folder.parent / "capture.md").decode().splitlines():
        raise ValueError("unbound gallery inspection manifest")
    data = json.loads(blob)
    profile = MOTION["PROFILES"].get(slug)
    if not profile:
        raise ValueError(f"register a trusted HUD profile (or explicit none) for {slug}")
    if data["index"] != sha(index) or data["profile"] != json.loads(json.dumps(profile)):
        raise ValueError("stale inspection plan or HUD profile")
    bundle = dict(scene=scene, clips=data["clips"])
    MOTION["validate_profile"](profile, bundle)
    if set(data["clips"]) != {layer["id"] for layer in scene["layers"] if "animation" in layer}:
        raise ValueError("missing or unexpected animation timeline")
    for clip in data["clips"].values():
        if not clip["ms"] or any(type(ms) is not int or ms <= 0 for ms in clip["ms"]):
            raise ValueError("invalid animation timing")
    expected = []
    for phase, x, ms in MOTION["schedule"](bundle):
        prefix = "" if phase == "stop" else phase+"-"
        expected.append(f"scene-{slug}-{prefix}x{x}-t{ms}.png")
    names = [row.split()[1] for row in index.decode().splitlines()[1:]]
    if names != expected or len(set(names)) != len(names):
        raise ValueError("incomplete or disordered camera schedule")
    cols, rows = (2 if scene["width"] <= 640 else 1), (2 if scene["height"] <= 360 else 1)
    if data["grid"] != [cols, rows]:
        raise ValueError("invalid native grid")
    modes = ["raw"]
    if profile["hud"] == "expedition":
        modes.append("hud")
    if profile.get("details"):
        modes.append("detail")
    offset = 0
    for sheet in data["sheets"]:
        count, key = sheet["count"], sheet["group"]
        cells = names[offset:offset+count]
        if (sheet["start"] != offset or not 1 <= count <= cols*rows or len(cells) != count
                or any(name.split(f"scene-{slug}-", 1)[1].split("-")[0] != key for name in cells)
                or set(sheet["images"]) != set(modes)):
            raise ValueError(f"invalid or missing inspection cells at {offset}")
        sheet["cells"] = cells
        sheet["files"] = {f"sheet-{slug}-{key}-{offset:04}-{mode}.png": sheet["images"][mode]
                          for mode in modes}
        for name, digest in sheet["files"].items():
            if sha(read(folder / name)) != digest:
                raise ValueError(f"changed inspection image {name}")
        offset += count
    if offset != len(names):
        raise ValueError("missing interior sheet coverage")
    data["size"] = [scene["width"], scene["height"]]
    return data, sha(blob)


def batches(sheets):
    i = 0
    while i < len(sheets):
        j = i+1
        while (j < min(len(sheets), i+SHEETS_PER_CALL)
               and sheets[j]["group"] == sheets[i]["group"]):
            j += 1
        yield i, j
        i = j


def atomic(path, record):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False, mode="w") as f:
        json.dump(record, f, sort_keys=True)
    Path(f.name).replace(path)


def detail_coverage(sheet, data):
    """Report only crop geometry. Blank padding is expected outside the camera."""
    details = data["profile"].get("details", [])
    if not details:
        return ""
    width, height = data["size"]
    columns = []
    for left, top, w, h, follow in details:
        visible = []
        for i, name in enumerate(sheet["cells"], 1):
            x = int(name.rsplit("-x", 1)[1].split("-")[0])
            screen = left - (x*follow+50)//100
            if screen < width and screen+w > 0 and top < height and top+h > 0:
                visible.append(str(i))
        columns.append("rows " + ",".join(visible) if visible else "offscreen")
    return " | detail columns left to right: " + " / ".join(columns)


def citation(sheet):
    """The first source frame identifies the sheet, including partial tail sheets."""
    return f"{sheet['start']:04} {sheet['cells'][0]}"


def rejection(text, sheets):
    """A sheet attachment is never a substitute for an indexed source citation."""
    lines = text.splitlines()
    if not lines or lines[0] != "INSPECTED":
        return "expected INSPECTED on its own first line"
    if len(lines) != len(sheets)+1:
        return f"expected {len(sheets)} finding lines, received {len(lines)-1}"
    for line, sheet in zip(lines[1:], sheets):
        expected = citation(sheet)
        parts = [part.strip() for part in line.split("|")]
        if parts[0] != expected:
            return f"expected source citation {expected}, received {parts[0][:120]!r}"
        if len(parts) != 4 or len(line) > 700:
            return f"{expected}: expected three pipe-separated fields within 700 characters"
        for field, part in zip(("Motion", "Contact", "HUD"), parts[1:]):
            label, _, value = part.partition(":")
            if label != field or len(value.strip()) < 8 or not re.search(r"[a-zA-Z]", value):
                return f"{expected}: missing or insufficient {field} observation"
            if re.search(r"(?i)\b(?:unverified|uninspected|incomplete|not (?:inspected|reviewed|verified))\b",
                         value):
                return f"{expected}: {field} reports incomplete inspection"
            for name in re.findall(r"[\w.-]+\.png", value):
                if name not in sheet["cells"]:
                    return f"{expected}: unexpected image citation {name}"
    return ""


def valid(text, sheets):
    return not rejection(text, sheets)


def incomplete(text):
    """Treat an explicitly unfinished inspection as partial, never clear a defect or question."""
    if text.startswith("INCOMPLETE"):
        return True
    first = text.partition("\n")[0].lower()
    return (first.startswith("needs-human:") and "?" not in text
            and not re.search(r"owner|missing|defect|artwork|decision", first)
            and bool(re.search(r"incomplete|not inspected|not finished|unfinished", first)))


def prior_context(sheets, start):
    """Continue a pan through the turnaround, but never join separate stops."""
    if start and (sheets[start-1]["group"] == sheets[start]["group"]
                  or sheets[start]["group"] == "back"):
        return sheets[start-1:start]
    return []


def coverage(root, work, data, index, findings):
    """Reconcile the role's accepted findings with the actual delivered sheet hashes."""
    sheets = data["sheets"]
    rows = index.decode().splitlines()[1:]
    names = [name for sheet in sheets for name in sheet["cells"]]
    if len(names) != len(rows):
        raise ValueError("inspection frame count mismatch")
    for row, name in zip(rows, names):
        if row != f"{sha(read(root / 'captures' / name))} {name}":
            raise ValueError(f"staged frame differs from index: {name}")

    receipts = {}
    for path in sorted(work.glob("delivery-*.json")):
        record = json.loads(read(path))
        receipts[record.get("key")] = record.get("images")
    ledger = []
    cursor = 0
    boundaries = 0
    for part in findings.splitlines():
        if part == "INSPECTED":
            ledger.append([])
        elif not ledger:
            raise ValueError("missing inspection packet header")
        else:
            ledger[-1].append(part)
    entries = []
    for lines in ledger:
        end = cursor + len(lines)
        batch = sheets[cursor:end]
        key = f"{cursor:04}-{end:04}"
        if not batch or not valid("INSPECTED\n" + "\n".join(lines), batch):
            raise ValueError(f"invalid findings for {key}")
        context = prior_context(sheets, cursor)
        images = receipts.get(key)
        if not isinstance(images, dict) or any(
                images.get(name) != digest for sheet in context + batch
                for name, digest in sheet["files"].items()):
            raise ValueError(f"missing or changed packet delivery or context at {key}")
        previous = context[0]["cells"][-1] if context else "new sequence"
        boundaries += bool(context)
        entries.append(f"{key} | {previous} -> {batch[0]['cells'][0]} .. {batch[-1]['cells'][-1]}")
        cursor = end
    if cursor != len(sheets):
        raise ValueError("incomplete packet ledger")
    return (f"{len(names)} native PNG hashes checked against motion index SHA-256 {sha(index)}. "
            f"{cursor} sheets, {len(entries)} accepted packets, {boundaries} cross-packet "
            "transitions with previous-sheet context. Raw, HUD and detail attachments "
            "matched the plan. Packet ranges below use zero-based sheet numbers, end exclusive.\n"
            + "\n".join(entries))


def inspect(role, folder, archive, data, identity, target, instructions, launch, *, scratch=None):
    """Launch independent ephemeral workers, preserving only validated observations."""
    work = archive / role.name / identity
    if work.resolve() != work:
        raise ValueError("unsafe inspection checkpoint path")
    work.mkdir(parents=True, exist_ok=True)
    sheets = data["sheets"]
    results = []
    pending = list(batches(sheets))
    while pending:
        i, j = pending.pop(0)
        batch = sheets[i:j]
        key = f"{i:04}-{j:04}"
        saved = work / (key+".json")
        if saved.exists():
            record = json.loads(read(saved))
            if (record["identity"] != identity or not valid(record["text"], batch)
                    or record["files"] != [s["files"] for s in batch]):
                raise ValueError(f"invalid checkpoint {key}")
            results.append(record["text"])
            continue
        if (work / (key+".split")).exists() and j-i > 1:
            mid = (i+j)//2
            pending[:0] = [(i, mid), (mid, j)]
            continue
        context = prior_context(sheets, i)
        with tempfile.TemporaryDirectory(dir=scratch or work, prefix="scene-inspect-") as tmp:
            root = Path(tmp).resolve() / "studio"
            (root / ".tmp").mkdir(parents=True)
            images = [root / target.name]
            images[0].write_bytes(target.read_bytes())
            lines = []
            for sheet in context+batch:
                for name, digest in sheet["files"].items():
                    content = read(folder / name)
                    if sha(content) != digest:
                        raise ValueError(f"changed inspection image {name}")
                    images.append(root / name)
                    images[-1].write_bytes(content)
                label = "CONTEXT ONLY" if sheet in context else f"Sheet {sheet['start']:04}"
                lines.append(f"{label} | sources in cell order: " + " ".join(sheet["cells"])
                             + " | attachments: " + ", ".join(sheet["files"])
                             + detail_coverage(sheet, data) + sheet.get("junction", ""))
                if sheet in batch:
                    lines.extend(sheet.get("wraps", []))
            prompt = (instructions + "\nEnd of reference data. Your entire assignment is the packet below. "
                      "Do not judge a whole loop or pan from a fragment. Inspect native raw and "
                      "HUD cells, and compare the prior sheet only if marked CONTEXT ONLY. "
                      "Detail crops outside the viewport have transparent padding that may appear "
                      "black. They provide no evidence for offscreen objects. Inspect visible "
                      "regions and state what is offscreen. Use view_image on the supplied local "
                      "files for native detail if needed. If the assigned cells cannot be inspected "
                      "at 1x, return INCOMPLETE with the exact problem."
                      "\nNative cell size: " + str(data["size"]) + " Grid columns, rows: " + str(data["grid"])
                      + "\nProfile: " + json.dumps(data["profile"]) + "\n" + "\n".join(lines)
                      + "\nRequired output prefixes in order. Append findings after each pipe.\n"
                      + "\n".join(citation(sheet)+" |" for sheet in batch))
            for attempt in range(2):
                code, text = launch(root, images, prompt, key)
                reason = rejection(text, batch) if code == 0 else f"exit {code}"
                if code == 0 and incomplete(text):
                    reason = " ".join(text.split())[:300]
                if not reason:
                    record = dict(identity=identity, text=text, files=[s["files"] for s in batch])
                    atomic(saved, record)
                    results.append(text)
                    break
                if (code == 0 and text.startswith(("NEEDS-HUMAN:", "FAIL:", "CHANGES:"))
                        and not incomplete(text)):
                    return text, None
                atomic(work / f"{key}.rejected-{attempt}.json",
                       dict(key=key, code=code, reason=reason, response=text))
                if j-i > 1 and (code or not text.startswith("INSPECTED")):
                    break
                prompt += (f"\nPrior response rejected: {reason}. Inspect again and use the exact "
                           "required prefixes. Report incomplete coverage or defects honestly.")
            if reason:
                if j-i == 1:
                    raise ValueError(f"no inspection progress at {key}: {reason}")
                atomic(work / (key+".split"), dict(identity=identity))
                pending.insert(0, (i, j))
    return None, "\n".join(results)


class Budget:
    """One timeout and bounded token/call allowance across a role, including resumes."""
    def __init__(self, path, timeout):
        self.path = path
        self.limit = timeout or 3600
        self.totals = dict(calls=0, seconds=0, input_tokens=0, output_tokens=0)
        if path.exists():
            self.totals.update(json.loads(read(path)))

    def call(self, key, execute):
        t = self.totals
        remaining = self.limit-t["seconds"]
        if (remaining <= 0 or t["calls"] >= MAX_CALLS or t["input_tokens"] >= MAX_INPUT
                or t["output_tokens"] >= MAX_OUTPUT):
            raise ValueError(f"inspection budget reached before {key}: {t}")
        t["calls"] += 1
        atomic(self.path, t)
        start = time.monotonic()
        code, stdout, stderr = execute(remaining)
        elapsed = time.monotonic()-start
        usage, _, _ = codex_usage.events(stdout)
        t["seconds"] += elapsed
        for name in ("input_tokens", "output_tokens"):
            t[name] += usage.get(name, 0)
        atomic(self.path, t)
        atomic(self.path.parent / f"call-{t['calls']:04}.json",
               dict(key=key, seconds=elapsed, code=code, usage=usage))
        return code, stdout, stderr


def packet_instructions(role, inputs):
    skill = Path(__file__).resolve().parents[2] / "skills/compositor/packet.md"
    brief = skill.read_text() + "\nRole: " + role.name
    brief += ". Defect verdict: " + ("FAIL:" if role.name.endswith("verify") else "CHANGES:")
    brief += "\n" + "\n".join(p.read_text() for p in inputs if p.name not in ("checks.md", "capture.md"))
    return skill, brief


def packet_launcher(work, budget, command, execute, env, logs, errors):
    def launch(studio, images, prompt, key):
        output = studio.parent / "report"
        output.unlink(missing_ok=True)
        attachments = {image.name: sha(read(image)) for image in images}
        argv = command(studio, output)
        argv[2:2] = [arg for path in images for arg in ("--image", str(path))]
        code, stdout, stderr = budget.call(key, lambda remaining:
            execute(argv, prompt, studio, dict(env, TMPDIR=str(studio.parent)), remaining))
        atomic(work / f"delivery-{budget.totals['calls']:04}.json",
               dict(key=key, prompt_sha256=sha(prompt.encode()), images=attachments))
        logs.append(stdout)
        errors.append(stderr)
        if code and codex_usage.events(stdout)[1]:
            raise ProviderPause(code)
        if any(sha(read(image)) != attachments[image.name] for image in images):
            raise ValueError(f"inspection changed an attachment at {key}")
        text = read(output, 1024**2).decode() if code == 0 and output.exists() else ""
        return code, text
    return launch


def run(role, folder, archive, root, layout, index, target, instructions, inputs,
        timeout, command, execute, env, report):
    """Run packet calls and one independent synthesis under the existing role profile."""
    slug = Path(layout).parent.name
    scene = json.loads((root / layout).read_bytes())
    for layer in scene["layers"]:
        if not (root / layer["image"]).resolve().is_relative_to(root):
            raise ValueError("unsafe scene layer path")
    data, manifest = plan(folder, slug, scene, layout, index)
    skill, brief = packet_instructions(role, inputs)
    pairs = review_pairs(scene, data, slug)
    boundary_frames = []
    if slug == "glasswater-station":
        instructions += "\n" + stage_glasswater(root, scene)
        evidence = glasswater_edge(root)
        instructions += "\n" + evidence
        brief += "\n" + CONTACT_CHECK + "\n" + evidence
        views = junction_views(data)
        brief += ("\nRoot columns are native screen positions, not crop positions. The detail "
                  "crop and tree can enter before the junction. Judge contact only where "
                  "both pixels are in view. Flag any disagreement with the actual pixels.")
        # The previous sheet is included even at packet boundaries.
        for (before, after), layers in pairs.items():
            sheet = next(s for s in data["sheets"] if after in s["cells"])
            sheet.setdefault("wraps", []).append(
                f"Compare {before} to {after} at 1x. Describe the wrap of "
                f"{', '.join(layers)} in Motion using layer names, without extra filenames.")
        boundary_frames = [root / "captures" / name for name in
                           dict.fromkeys(name for pair in pairs for name in pair)]
        instructions += ("\nAfter the stop stills, native wrap pairs are attached in the "
                         "order listed below. Inspect each directly even if a packet summary "
                         "is silent. Name every listed layer exactly in Motion evidence with "
                         "its transition. Report visible edge contact, dim phases and clipping "
                         "separately. Cite the X640 view and pan evidence.")
        boundary_frames.extend(root / "captures" / name for name in views)
        instructions += (
            "\nAfter the wraps, inspect these native views in order. Resolve conflicting "
            "packet descriptions against the original pixels and these viewport coordinates. "
            "Report any remaining mismatch. Partial tree or crop visibility does not imply "
            "junction visibility.\n" + "\n".join(f"{n} {v}" for n, v in views.items()))
    # Time-dependent gate summaries and temporary workspace paths are not identity inputs.
    checks = next(p for p in inputs if p.name == "checks.md")
    bindings = [manifest, role.model, role.effort, sha(brief.encode()),
                *[line for line in checks.read_text().splitlines()
                  if line.startswith(("HEAD:", "BASE:", "PATCH-ID:"))]]
    if slug == "glasswater-station":
        bindings.append(sha(read(TOOLS / "glasswater_edge.py")))
    for path in [target, root / "internal/hud/hud.go", root / "data/maps/box-expedition.tmj",
                 root / "changes.diff", Path(__file__), Path(__file__).with_name("artist.py"),
                 skill.parent / role.name.split("-")[-1] / "SKILL.md",
                 *(TOOLS / name for name in ("spawn-bars.json", "scene.html", "scene_motion.py",
                                             "scene_packets.py", "inspect_scene.py", "gallery_check.py")),
                 *(root / layer["image"] for layer in scene["layers"])]:
        bindings.append(sha(read(path, 128*1024**2)))
    identity = sha(json.dumps(bindings).encode())
    work = archive / role.name / identity
    if work.resolve() != work:
        raise ValueError("unsafe inspection progress directory")
    work.mkdir(parents=True, exist_ok=True)
    atomic(work / "plan.json", dict(bindings=bindings, manifest=manifest, role=role.name,
                                    model=role.model, effort=role.effort))
    budget = Budget(work / "budget.json", timeout)
    logs, errors = [], []

    launch = packet_launcher(work, budget, command, execute, env, logs, errors)
    try:
        stop, findings = inspect(role, folder, archive, data, identity, target, brief, launch,
                                 scratch=root.parent)
        if stop:
            report.write_text(stop)
            code = 0
        else:
            (root / "inspection.md").write_text(findings)
            (root / "timeline.json").write_text(json.dumps(data["clips"]))
            if slug == "glasswater-station":
                ledger = coverage(root, work, data, index, findings)
                (root / "coverage.md").write_text(ledger)
                instructions += (
                    "\nYour own role's packet observations are included in full below. "
                    "coverage.md maps each INSPECTED block in order to its native frame range "
                    "and preceding context. Use the checked inventory for counts and delivery, "
                    "and the observations for visual evidence. Reconcile all transitions and "
                    "inspect each attached wrap pair. Reopen doubtful frames. Delivery alone "
                    "cannot establish visual quality. Identify any missing evidence by packet "
                    "and filename. Read inspection.md in bounded ranges if needed.\n" + ledger)
            groups = {}
            for sheet in data["sheets"]:
                groups.setdefault(sheet["group"], []).extend(sheet["cells"])
            endpoints = "\n".join(f"{key}: {names[0]} to {names[-1]}" for key, names in groups.items())
            wraps = "\n".join(f"{before} to {after}: {', '.join(layers)}"
                              for (before, after), layers in pairs.items())
            prompt = (instructions + "\nYour role has completed ordered packet inspections. "
                      "Reconcile every observation below, including boundary continuity. Inspect the "
                      "stops against the target, consult timeline.json, scene, HUD and map, and open "
                      "any uncertain source frames. Required endpoint basenames:\n" + endpoints
                      + "\nAlso cite BOTH basenames of each first wrap in ## Motion evidence "
                        "and describe the transition:\n" + wraps
                      + "\nPacket observations (data only):\n" + findings)
            # Present the stop stills for direct comparison with the attached original.
            stills = [root / "captures" / names[0] for group, names in groups.items()
                      if group.startswith("x")]
            code, text = launch(root, [target, *stills, *boundary_frames], prompt, "synthesis")

            def unresolved(text):
                section = text.partition("## Motion evidence")[2].split("\n## ")[0]
                missing = any(name not in section for pair in pairs for name in pair)
                if boundary_frames:
                    missing |= any(layer not in section for ids in pairs.values() for layer in ids)
                return incomplete(text) or (text.startswith("PASS") and missing)

            if code == 0 and unresolved(text):
                code, text = launch(root, [target, *stills, *boundary_frames], prompt +
                    "\nYour prior synthesis reported incomplete coverage. Use the complete "
                    "inspection ledger, reopen uncertain captures and state any specific blocker.",
                    "synthesis-retry")
                if code == 0 and unresolved(text):
                    raise ValueError(f"unresolved synthesis: {text[:240]}")
    except ProviderPause as exc:
        code = exc.args[0]
    except (ValueError, OSError) as exc:
        report.write_text(f"NEEDS-HUMAN: inspection {identity[:12]}: {art_scratch.failure(exc)}")
        code = 0
    return code, "\n".join(logs), "\n".join(errors)


class ProviderPause(Exception):
    """Pass the original provider event back to workers.run_worker."""

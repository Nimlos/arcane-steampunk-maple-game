"""Deterministic scene inspection schedule, in integer camera pixels and milliseconds."""


def schedule(bundle):
    """Cover every clip transition for at least one cycle and pan at 60 Hz."""
    scene = bundle["scene"]
    stops = scene.get("cameraStops", [0])
    clips = bundle["clips"]
    span = 0
    travel = False
    for layer in scene["layers"]:
        if layer["id"] in clips:
            anim = layer["animation"]
            speed = anim.get("speed", 100)
            period = sum(clips[layer["id"]]["ms"]) * 100
            travel |= bool(anim.get("travelMs"))
            span = max(span, (period + speed - 1) // speed, anim.get("travelMs", 0))
    times = {0, span}
    if clips:
        times.add(500)
    if span > 60000:
        raise ValueError("scene loop exceeds 60 s capture budget")
    if travel:
        times.update(i * 1000 // 60 for i in range((span * 60 + 999) // 1000))
    for layer in scene["layers"]:
        clip = clips.get(layer["id"])
        if not clip or len(clip["ms"]) == 1:
            continue
        anim = layer["animation"]
        speed = anim.get("speed", 100)
        duration = sum(clip["ms"])
        edge = -(anim.get("offsetMs", 0) % duration)
        while edge * 100 < span * speed:
            for delay in clip["ms"]:
                edge += delay
                time = (edge * 100 + speed - 1) // speed
                if 0 < time <= span:
                    times.add(time)
                if len(times) > 4096:
                    raise ValueError("too many scene transitions")
    end = stops[-1]
    steps = max(end, (span * 60 + 999) // 1000) if end else 0
    if len(times) * len(stops) + 2 * steps + bool(end) > 4096:
        raise ValueError("scene exceeds 4096 frame capture budget")
    for x in stops:
        for ms in sorted(times):
            yield "stop", x, ms
    if not end:
        return
    for i in range(2 * steps + 1):
        x = min(i, 2 * steps - i) * end // steps
        yield "out" if i <= steps else "back", x, i * 1000 // 60

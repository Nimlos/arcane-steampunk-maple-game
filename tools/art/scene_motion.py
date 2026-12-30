"""Deterministic scene inspection schedule, in integer camera pixels and milliseconds."""


def schedule(bundle):
    """Cover every clip transition for at least one cycle and pan at 60 Hz."""
    scene = bundle["scene"]
    stops = scene.get("cameraStops", [0])
    clips = bundle["clips"]
    span = 0
    travel = False
    for layer in scene["layers"]:
        if motion := layer.get("motion"):
            travel = True
            span = max(span, motion["periodMs"])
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


# Trusted ground-specific contracts. An unrelated scene never inherits expedition bars.
PROFILES = {
    "glasswater-station": {
        "hud": "expedition", "camera_y": 62, "stops": [0, 304, 640],
        "layers": {"Water": (0, 100, 50), "Violet current": (0, 100, 50),
                   "Spring willow": (800, 0, 50), "Map terrain": (0, -62, 100)},
        "periods": {"Water": 2000, "Violet current": 2000},
        "contacts": [("Spring willow", 96, 114), ("Violet current", 896, 14)],
        "details": [(864, 90, 64, 48, 50), (664, 100, 112, 104, 100)],
    },
    "meridian-gateway": {"hud": "none"},
}


def validate_profile(profile, bundle):
    scene = bundle["scene"]
    layers = {layer["id"]: layer for layer in scene["layers"]}
    if profile["hud"] not in ("none", "expedition"):
        raise ValueError("unknown HUD fixture")
    if profile.get("stops", scene.get("cameraStops")) != scene.get("cameraStops"):
        raise ValueError("camera stops do not match approved ground")
    for name, position in profile.get("layers", {}).items():
        layer = layers.get(name, {})
        if ((layer.get("x"), layer.get("y"), layer.get("parallax")) != position
                or layer.get("scale", 100) != 100 or layer.get("animation", {}).get("travelMs")):
            raise ValueError(f"{name}: placement differs from approved anchor contract")
    for key, period in profile.get("periods", {}).items():
        anim = layers[key].get("animation", {})
        duration = sum(bundle["clips"].get(key, {}).get("ms", []))
        if duration*100 != period*anim.get("speed", 100) or anim.get("offsetMs", 0):
            raise ValueError(f"{key}: wrong animation period or phase")
    for x in range(scene.get("cameraStops", [0])[-1]+1):
        anchors = {(layers[key]["x"] + dx - (x*layers[key]["parallax"]+50)//100,
                    layers[key]["y"] + dy) for key, dx, dy in profile.get("contacts", [])}
        if len(anchors) > 1:
            raise ValueError(f"contact separates at camera {x}")

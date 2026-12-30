// Timeline keys are [ms, dx, dy, opacity percent]. The last returns to the
// first at periodMs. Round each channel once, as in scenestudy.Place.
function layerMotion(layer, time) {
  const opacity = layer.opacity ?? 100;
  const motion = layer.motion;
  if (!motion) return [0, 0, opacity];
  const {periodMs, offsetMs = 0, keys} = motion;
  const t = (Math.floor(time) + offsetMs) % periodMs;
  let i = 1;
  while (i < keys.length && keys[i][0] <= t) i++;
  const a = keys[i - 1], b = keys[i] ?? keys[0];
  const span = (keys[i]?.[0] ?? periodMs) - a[0], elapsed = t - a[0];
  const value = j => Math.round((a[j] * (span - elapsed) + b[j] * elapsed) / span);
  return [value(1), value(2), Math.round(opacity * value(3) / 100)];
}

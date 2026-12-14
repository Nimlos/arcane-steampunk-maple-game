-- Clock-free animation helpers. Time is measured in turns (one turn per loop).
local M = {}

function M.phase(frame, count, offset)
  assert(math.type(count) == 'integer' and count > 0, 'expected a positive frame count')
  return ((frame - 1) / count + (offset or 0)) % 1
end

function M.ease(t)
  t = math.max(0, math.min(1, t))
  return t * t * (3 - 2 * t)
end

-- Smooth repeating 0..1 envelope. Mirror the second half around the peak.
function M.pulse(t)
  return M.ease(1 - math.abs(2 * (t % 1) - 1))
end

function M.bob(t, amplitude)
  return math.floor(amplitude * (2 * M.pulse(t + 0.25) - 1) + 0.5)
end

-- One particle lifetime. Mask the wrap with the returned opacity envelope.
function M.particle(t, x, y, dx, dy, sway)
  t = t % 1
  local drift = (sway or 0) * math.sin(2 * math.pi * t)
  return math.floor(x + dx * t + drift + 0.5), math.floor(y + dy * t + 0.5), M.pulse(t)
end

-- Preserve the first pose. Start every later frame from it to avoid accumulated drift.
function M.loop(sprite, tag, count, ms, draw)
  assert(math.type(count) == 'integer' and count > 0, 'expected a positive frame count')
  assert(math.type(ms) == 'integer' and ms > 0, 'expected a positive duration')
  assert(#sprite.frames == 1, 'expected a single starting pose')
  sprite:duration(1, ms)
  for i = 2, count do
    local frame = sprite:dup_frame(1)
    draw(frame, M.phase(i, count))
  end
  sprite:tag(tag, 1, count)
end

return M

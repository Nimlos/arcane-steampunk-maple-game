-- Cubic Bézier curves on the Pixelaite pixel grid. A point is {x, y}.
local M = {}

local function coordinate(a, b, c, d, t)
  local u = 1 - t
  return math.floor(u^3*a + 3*u*u*t*b + 3*u*t*t*c + t^3*d + 0.5)
end

-- Returns a point list for cel:path, cel:poly or arcane.lighting.glow.
-- The 48-step default reproduces the original koi's sampling and rounding.
function M.cubic(a, b, c, d, steps)
  steps = steps or 48
  assert(math.type(steps) == "integer" and steps > 0, "steps must be a positive integer")
  local points = {}
  for i = 0, steps do
    local t = i / steps
    points[i + 1] = {
      coordinate(a[1], b[1], c[1], d[1], t),
      coordinate(a[2], b[2], c[2], d[2], t),
    }
  end
  return points
end

-- Join segments in drawing order, retaining the shared endpoints for polygon fills.
function M.contour(segments, steps)
  local points = {}
  for _, segment in ipairs(segments) do
    local a, b, c, d = table.unpack(segment)
    for _, point in ipairs(M.cubic(a, b, c, d, steps)) do
      points[#points + 1] = point
    end
  end
  return points
end

return M

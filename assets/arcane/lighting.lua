-- Palette-based light for Pixelaite. Use a separate cel behind the solid artwork.
local M = {}

-- Stamp a dense sampled path (or a single point) with {radius, colour} bands.
-- Each cel stores one palette index per pixel. Draw the widest band first so
-- the next band preserves the brighter core where consecutive samples overlap.
function M.glow(cel, points, bands)
  local previous = math.huge
  for _, band in ipairs(bands) do
    local radius, colour = table.unpack(band)
    assert(radius > 0 and radius < previous, "glow radii must be positive and decrease")
    previous = radius
    for _, point in ipairs(points) do
      cel:circle(point[1], point[2], radius, colour, true)
    end
  end
end

return M

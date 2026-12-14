-- Small-scale material details from the Meridian carriage. Callers supply
-- palette names and place wear deliberately, so these helpers need no seed.
local M = {}

-- A brass ramp has six colours, ordered from deepest shadow to glint.
function M.rivet(cel, x, y, brass, bright)
  cel:fill(x, y, 2, 2, brass[1])
  cel:px(x, y, bright and brass[6] or brass[4])
end

-- Six-pixel raised trim, lit from above. Keep the glints inside short runs.
function M.molding(cel, x, y, width, brass)
  cel:fill(x, y, width, 6, brass[1])
  cel:fill(x, y, width, 1, brass[5])
  cel:fill(x, y + 1, width, 2, brass[3])
  cel:fill(x, y + 3, width, 1, brass[2])
  for offset = 3, width - 5, 17 do
    cel:fill(x + offset, y, 5, 1, brass[6])
    local remaining = width - offset - 6
    if remaining > 0 then
      cel:fill(x + offset + 6, y + 2, math.min(3, remaining), 1, brass[4])
    end
  end
end

-- Enamel catches a thin reflection and a shorter, softer echo two rows below.
function M.scuff(cel, x, y, width, light, mid)
  cel:fill(x, y, width, 1, light)
  if width > 2 then cel:fill(x + 2, y + 2, width - 2, 1, mid) end
end

-- A chip has a lit upper break and a cool lower flake.
function M.enamel_patch(cel, x, y, width, light, shadow)
  assert(width >= 3, "enamel patch needs at least three pixels")
  cel:fill(x, y, width, 1, light)
  cel:fill(x + 1, y + 1, width - 1, 1, light)
  cel:fill(x + 2, y + 2, math.max(1, width - 3), 1, shadow)
end

return M

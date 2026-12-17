-- Character 03. Winged buff and broken-shaft debuff for Active Effects.
local s = px.sprite{w=24, h=24, palette={
  {"k", "#190f24"},
  {"o", "#875024"},
  {"g", "#d79337"},
  {"y", "#ffcc65"},
  {"l", "#ffedaa"},
  {"w", "#fffbdf"},
  {"m", "#84e7d0"},
  {"t", "#39baac"},
  {"d", "#177057"},
  {"b", "#114347"},
  {"p", "#ffad9b"},
  {"r", "#ec3543"},
  {"s", "#920e35"},
}}

local function icon(frame, name, rows)
  local c = s:cel("icon", frame)
  assert(#rows == 24)
  for y, row in ipairs(rows) do
    assert(#row == 24)
    for x = 1, #row do
      local key = row:sub(x, x)
      if key ~= "." then c:px(x-1, y-1, key) end
    end
  end
  s:tag(name, frame, frame)
end

icon(1, "buff", {
  "........................",
  "...........kk...........",
  "..........kwwk..........",
  ".........kwmmtk.........",
  "........kwmmtddk........",
  ".......kwmmmtdddk.......",
  "......kwmmmmttdddk......",
  ".....kwmmmmttttdddk.....",
  "....kwmmmmtttttddddk....",
  "....kttttkwmtdkbbbbk....",
  ".....kkkkkwmtdkkkkk.....",
  "..kkk....kwmtdk....kkk..",
  "..kwlyykkkwmtdkkkyyygk..",
  "..klyyyygkwmtdkgyyygok..",
  "..kkggggokmttdkogggokk..",
  "...klyygokmttdkogyyok...",
  "....kkggokmttdkogokk....",
  ".....kygokmttdkogok.....",
  "......kkokmttdkokk......",
  "........kkmttdkk........",
  ".........kttdbk.........",
  "..........kbbk..........",
  "...........kk...........",
  "........................",
})

icon(2, "debuff", {
  "........................",
  ".........kkkkkkkk.......",
  ".........kwlyyygk.......",
  ".........klyyggok.......",
  ".........koogggok.......",
  "........kpprrrsk........",
  ".......kpprrrsk.........",
  "......kpprrskkkkk.......",
  ".....kpprrppppprsk......",
  ".....kprrrrrrrrsk.......",
  ".....krrssrrrssk........",
  ".....kkkksrrrsk.........",
  ".........kprrsk.........",
  "...kk....kprrsk....kk...",
  "...kpk...kprrsk...kpk...",
  "...kppkk.kprrsk.kkppk...",
  "....kpppkkprrskkprrk....",
  ".....kppppprrrrrrsk.....",
  "......kpppprrrrrsk......",
  ".......kpprrrrssk.......",
  "........kprrrssk........",
  ".........kprssk.........",
  "..........krrk..........",
  "........................",
})

return s

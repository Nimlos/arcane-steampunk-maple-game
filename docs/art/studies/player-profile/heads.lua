-- Shared adventurer profile, facing right. Anchor the 24 x 16 tile at
-- the eye (18,7) and draw the job's headgear over the crown afterwards.
local palette = require("palette")
for _, entry in ipairs({
  {"ink","#21182f"}, {"ivory","#fff5d5"}, {"sun","#ffdd8a"},
  {"umber","#834036"}, {"cheek","#bf623e"}, {"apricot","#f28c54"}, {"warm","#ffc17e"},
  {"chestnut","#90323c"}, {"amber","#da5840"}, {"copper","#ff9345"},
}) do palette[#palette+1] = entry end
local s = px.sprite{w=24,h=16,palette=palette}
local key = {
  i="ink", e="outline", m="ivory", g="sun",
  j="umber", d="cheek", f="apricot", l="warm",
  h="hair_d", r="chestnut", a="amber", c="copper",
}

-- The back edge of the cheek stays in shadow. Bright leaves space
-- above the eye. Stern lowers the brow and sharpens the cheek.
local faces = {
  Female = {
    Bright = {
      "..ijdddi...", ".ijdfflli..", "ijdflllli..",
      "ijfdllemi..", "ijfddfflli.", ".ijdflffi..",
      "..ijdffi...", "...ijii....", "...iji.....",
    },
    Stern = {
      "..ijdddi...", ".ijdfflli..", "ijdfihhli..",
      "ijfdflemi..", "ijdfljdlli.", ".ijdfldfi..",
      "..ijdddfi..", "...ijiii...", "...iji.....",
    },
  },
  Male = {
    Bright = {
      ".ijjdddi...", "ijddfflli..", "ijdhhflli..",
      "ihdfllemi..", "ihdfffflli.", "ihddffmmi..",
      ".ijdddffi..", "..ijdfffi..", "...ijiii...",
    },
    Stern = {
      ".ijjdddi...", "ijddfflli..", "ijdfhhhfi..",
      "ijddffemi..", "ihdfdfflli.", "ihrhhhdfi..",
      ".ihrrhrhi..", "..ihhrahi..", "...ijiii...",
    },
  },
}

local function half(lag)
  if lag == -2 then return -1 end
  if lag == 2 then return 1 end
  return 0
end

local function ponytail(c,lag)
  -- A fixed tie pulls two free points, with the longer lock
  -- travelling farther than the fold in the middle.
  local tip, arch = 7+lag, 4+half(lag)
  c:poly({{10,5},{7,arch},{6,arch},{2,tip},{5,tip},{8,arch+2},{10,7}}, "hair_d")
  c:path({{3,tip},{6,arch+1},{9,5}}, "chestnut")
  c:path({{4,tip-1},{6,arch},{8,arch}},"amber")
  c:line(6,arch,7,arch,"copper")
  c:path({{10,6},{9,arch+3},{8,tip+2},{6,tip+3}},"hair_d")
  c:path({{10,6},{9,arch+3},{8,tip+2},{7,tip+3}},"chestnut")
  c:line(8,tip+2,9,arch+3,"amber")
  c:outline("ink")
  c:grid(9,2,{
    ".....iiiii...", "...iiccaaai..", "..icaaarrrai.",
    ".igaaarrhhi..", ".ighrrh......", "..ihrhh......",
    "...ihh.......", "...ihi.......", "....i........",
  },key)
end

local function crop(c,lag)
  -- A short cowlick rolls at the back. The swept forelock holds
  -- its line above the temple, clear of the brow.
  local tip = 4+half(lag)
  c:line(14,5,11,tip+1,"chestnut")
  c:line(14,4,11,tip,"amber")
  c:line(14,4,12,4+math.max(-1,math.min(1,lag)),"copper")
  c:outline("ink")
  c:grid(10,1,{
    "......iii..", "....iiccai.", "...iccaaari",
    "...aaarrrhi", "..iarrhhi..", "..irhh.....",
    "..ihh......", "...i.......",
  },key)
end

local function curls(c,lag)
  -- The outer curl hangs below the smaller curl at the nape.
  c:grid(8,2,{
    ".....iii.iii..", "...iiccaiaaci.", "..icaaarrrrai.",
    "..iarhraahri..", ".iarrrhhi.....", ".ihrrah.......",
    "..irhh........", "..ihih........", "...iii........",
  },key)
  c:grid(8,4+half(lag),{".iii.","iccai","iarrr",".irhr","..ihh"},key)
  c:grid(9,8+lag,{".ihi.","irari","ihrhi",".iii."},key)
end

local hair = {Ponytail=ponytail, Crop=crop, Curls=curls}
local frame = 0
for _, body in ipairs({"Female","Male"}) do
  for _, style in ipairs({"Ponytail","Crop","Curls"}) do
    for _, face in ipairs({"Bright","Stern"}) do
      for _, flinch in ipairs({false,true}) do
        local first = frame+1
        for lag=-2,2 do
          frame = frame+1
          local c = s:cel("profile",frame)
          c:grid(12,4,faces[body][face],key)
          if flinch then
            c:grid(17,7,{"iei","..d"},key)
          end
          hair[style](s:cel("hair",frame),lag)
          s:duration(frame,50)
        end
        s:tag(body..style..face..(flinch and "Flinch" or ""),first,frame)
      end
    end
  end
end
return s

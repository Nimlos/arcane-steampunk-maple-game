-- Deadweight on a narrow bank, facing right, floor y52. The host takes
-- the first 1–41 columns for a short crack or the last 42–77 for a break.
-- The entire seam opens on the first of eight three-tick poses.
local palette = require("palette")
for _, entry in ipairs({
  {"peat", "#322339"}, {"slate", "#4b3951"}, {"shale", "#695367"}, {"dust", "#9d726e"},
  {"clay", "#b57b51"}, {"honey", "#e7ad61"}, {"sun", "#ffdd8a"}, {"milk", "#fff1ce"},
  {"tank", "#4b107e"}, {"pipe", "#682098"}, {"flow", "#b73aff"}, {"glass", "#f5baff"},
  {"moss", "#77862b"}, {"blade", "#bac83b"},
}) do palette[#palette + 1] = entry end
local s = px.sprite{w=84, h=64, palette=palette, duration=50}

-- A shallow heel print with two short fissures into the bank. Leave
-- column 42 clear of all the moving stone, including its ink.
local path = {{1,52},{7,52},{10,53},{15,53},{19,52},{28,52},{32,53},
              {37,52},{45,52},{50,53},{56,52},{63,53},{69,53},{77,52},{82,52}}
local function fault(c,f)
  if f >= 7 then return end
  local start = ({1,1,3,7,10,12})[f]
  local edge = ({"glass","flow","flow","pipe","pipe","tank"})[f]
  for i=start,#path-1 do
    local a,b = path[i],path[i+1]
    c:line(a[1],a[2]+1,b[1],b[2]+1,"tank")
    c:line(a[1],a[2],b[1],b[2],edge)
  end
  if f <= 3 then
    c:path({{9,53},{12,55},{15,55},{14,56}},"flow")
    c:path({{32,53},{35,54},{33,56}},"pipe")
    c:path({{48,53},{52,55},{51,57}},edge)
    c:path({{64,53},{62,56},{64,57},{61,59}},"flow")
  end
  c:outline("outline")
end

-- The two lips hinge apart, then the lighter outer one drops last.
local stone = {
  s="sun", g="honey", b="clay", d="dust", c="shale", p="slate",
  k="peat", m="moss", t="blade", v="pipe", l="flow",
}
local slabs = {
  {x=44, lift={12,15,13,8,2}, rock={
    ".............sggg.",
    "...........sgbbddc",
    "........ggbbddcccp",
    "......sttddcpccpp.",
    "....gttmddcpcccpp.",
    "..sgbmmccckpppcpk.",
    ".gbdddccpkppccpkv.",
    "bdcccppppccppkkv..",
    "cccppppkppkkkv....",
    ".pppkkkkkk........",
    "..kkk..kk.........",
  }},
  {x=66, lift={7,10,11,9,6,2}, rock={
    ".sgg...........",
    "gbbdtt.........",
    "cddmmmtgg......",
    "pccppmdgbbttgg.",
    ".kpcppccdmmmdcb",
    ".kppccpppccddcp",
    "..vkpppkkppccc.",
    "....kvkkkkppp..",
    "........kkkk...",
  }},
}
local function paving(c,f)
  for _, p in ipairs(slabs) do
    local h = p.lift[f]
    if h then
      c:grid(p.x,52-h,p.rock,stone)
      c:fill(p.x,52,#p.rock[1],12,nil)
    end
  end
  c:outline("outline")
end

-- Lower the fan so the split stays below the incoming claw's warning.
local function fan(c,f)
  if f == 1 then
    c:poly({{58,44},{47,32},{55,35},{63,44}},"pipe")
    c:poly({{58,43},{49,34},{54,36},{60,42}},"flow")
    c:line(51,35,57,41,"sun")
    c:poly({{59,45},{64,34},{74,25},{71,33},{67,42},{65,48}},"pipe")
    c:poly({{61,44},{65,35},{73,27},{68,36},{64,45}},"flow")
    c:poly({{62,43},{66,35},{71,30},{65,42}},"glass")
    c:line(63,43,69,33,"sun")
    c:line(63,42,67,36,"milk")
    c:poly({{65,46},{72,40},{80,37},{76,42},{67,46}},"pipe")
    c:poly({{67,45},{73,40},{79,38},{74,42}},"flow")
    c:line(69,44,77,39,"sun")
  elseif f == 2 then
    c:poly({{57,41},{50,35},{55,36}},"pipe")
    c:poly({{62,43},{66,35},{71,32},{66,42}},"pipe")
    c:line(64,41,69,34,"flow")
    c:line(64,40,67,37,"glass")
    c:line(68,45,78,40,"pipe")
  end
end
local function release(c,f)
  if f > 5 then return end
  fan(c,f)
  local y = ({39,40,43,47,51})[f]
  c:poly({{45,52},{56,50},{61,y+1},{64,y},{68,y+2},{73,51},
          {77,52},{64,54},{59,53},{54,54}},"tank")
  c:poly({{51,52},{60,49},{63,y+1},{65,y+2},{68,50},{73,52},{60,53}},"pipe")
  if f <= 3 then
    c:path({{52,52},{60,49},{62,46},{63,y+1},{65,y+3},{66,48},{70,51}},"flow")
    c:line(58,52,65,49,"flow")
    if f<3 then
      c:path({{53,51},{61,48},{63,42}},"glass")
      c:line(64,43,64,47,"sun")
      c:line(66,47,69,50,"glass")
    end
  end
  c:outline("outline")
end

-- Chips break free after contact, crest and fall inside the outer lip.
local function fragments(c,f)
  local h = ({36,32,33,40,50})[f-1]
  if h then c:grid(54-f,h-1,{".gb","dcp","pk."},stone) end
  h = ({34,28,26,29,37,48})[f-1]
  if h then c:grid(61+f,h-2,{".ggb","bddc","cccp","ppk."},stone) end
  h = ({39,35,36,43})[f-2]
  if h then c:grid(72+f,h-1,{".g","dc","p."},stone) end
  c:outline("outline")
end

local function sparks(c,f)
  if f == 1 then
    c:path({{3,52},{9,53},{16,53},{21,52}},"sun")
    c:line(9,53,14,53,"milk")
    c:line(19,52,26,52,"glass")
    c:line(29,53,34,53,"sun")
    c:line(38,52,44,52,"sun")
    c:poly({{43,52},{54,51},{61,49},{64,46},{70,51},{81,52},
            {65,54},{55,54},{49,55}},"flow")
    c:poly({{44,52},{60,51},{64,47},{68,51},{79,52},{64,53},{55,53}},"glass")
    c:path({{49,52},{59,51},{64,47},{68,51},{79,52}},"sun")
    c:path({{56,52},{63,50},{64,45}},"milk")
    c:line(65,49,68,52,"milk")
    c:line(64,52,61,55,"glass")
  elseif f == 2 then
    c:line(11,53,14,53,"glass")
    c:path({{55,52},{63,49},{71,52}},"flow")
    c:line(58,51,63,49,"glass")
  end
end
for f=1,8 do
  fault(s:cel("fault",f),f)
  release(s:cel("aether",f),f)
  paving(s:cel("paving",f),f)
  fragments(s:cel("chips",f),f)
  sparks(s:cel("sparks",f),f)
end
s:tag("Deadweight",1,8)
return s

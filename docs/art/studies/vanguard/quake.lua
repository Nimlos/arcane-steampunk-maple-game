-- Deadweight. Right-facing, (0,52) at the plunging sword wielder's heel.
-- Eight poses of three ticks. Impact splits all 112 px on the first pose.
-- The host clips this strip to the floor and mirrors it for a saved catch.
local palette = require("palette")
for _, entry in ipairs({
  {"peat", "#322339"}, {"slate", "#4b3951"}, {"shale", "#695367"}, {"dust", "#9d726e"},
  {"clay", "#b57b51"}, {"honey", "#e7ad61"}, {"sun", "#ffdd8a"}, {"milk", "#fff1ce"},
  {"tank", "#4b107e"}, {"pipe", "#682098"}, {"flow", "#b73aff"}, {"glass", "#f5baff"},
  {"moss", "#77862b"}, {"blade", "#bac83b"},
}) do palette[#palette + 1] = entry end
local s = px.sprite{w=112, h=64, palette=palette, duration=50}

-- Broken plates, with the largest edge lifting out past the sword tip.
-- Leave the low shelf under the nearest shell almost level.
local stone = {
  s="sun", g="honey", b="clay", d="dust", c="shale", p="slate",
  k="peat", m="moss", t="blade", v="pipe", l="flow",
}
local slabs = {
  {x=36, lift={4,6,4,1}, rock={
    "..........sggggb...",
    ".......ggbbdddddbb.",
    "....ssbbdddcccccccp",
    "..gdbddccccccpppppk",
    "bdccccpppppppppkkk.",
    "ccppppppppkkkkkk...",
    "pppppkkkkkkk.......",
  }},
  {x=56, lift={17,21,18,10,3}, rock={
    "...................ssgg...",
    ".................sgbbbdbb.",
    "................gdddddcccb",
    "...........ggg.bddcccpcccp",
    ".........stbbbgbcccppppcc.",
    ".......gttmdddcpccppppccp.",
    ".....gttmmddccpccpppppccp.",
    "....gbmmmddcppkpppddcccpp.",
    "..sgbdddcccpppkpcccccpcpk.",
    ".gbbdddcccppkkcccpppppkv..",
    "bbddccpppppkkccpppppkkvl..",
    "dddcccppppkppppppkkkv.....",
    "cccpppppppppppkkkkv.......",
    ".pppkkppppkkk.............",
    ".pkkk..kkkk...............",
  }},
  {x=86, lift={9,13,14,12,8,3}, rock={
    "..sggs................",
    ".gbbbbtt.......t......",
    "bdddmmmtggg..tt.......",
    "cdddmmmmmdbgtmmt......",
    "pcdcccmmdddddmmmgggg..",
    ".ccpppccddccpdddmmmbgb",
    ".kpppppcccpkkccdddmdcp",
    "..kkkpppkpppkpcccccpcp",
    "...lkvkkkpccpppppcccp.",
    "......vkkpkppppppppp..",
    ".........kkkkkkkkppp..",
    "...............kkk....",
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

-- The cylinders in the boots press a shallow socket into the trail. On a
-- two-sided landing this piece and its reflection meet under the soles.
local path = {{1,52},{6,52},{10,54},{15,54},{22,51},{32,52},{41,51},
  {48,53},{54,52},{59,54},{71,53},{79,54},{83,53},{89,54},{101,52},{110,52}}
local function fault(c,f)
  if f >= 7 then return end
  local start = ({1,1,2,6,9,12})[f]
  local edge = ({"glass","flow","flow","pipe","pipe","tank"})[f]
  for i=start,#path-1 do
    local a,b = path[i],path[i+1]
    c:line(a[1],a[2]+1,b[1],b[2]+1,f==1 and "flow" or "tank")
    c:line(a[1],a[2],b[1],b[2],edge)
  end
  if f <= 3 then
    c:poly({{7,53},{11,51},{17,51},{22,53},{14,56},{9,55}},"tank")
    c:path({{6,52},{9,54},{14,54},{21,52}},"flow")
    c:path({{9,54},{12,56},{16,56},{13,59}},"flow")
    c:path({{35,53},{42,55},{47,55},{49,57},{46,60}},"pipe")
    c:path({{48,54},{53,56},{52,57},{57,59}},edge)
    c:path({{79,54},{77,57},{79,58},{74,60}},"flow")
    c:line(10,55,14,55,edge)
    c:line(78,56,80,54,edge)
  end
  c:outline("outline")
end

-- A single fan opens behind the big break. The shorter gold cores
-- go dark as the liquid drains back into the crushed earth.
local function fan(c,f)
  local function cut(t,...)
    local v, points = {...}, {}
    for i=1,#v,2 do points[#points+1] = {v[i],v[i+1]} end
    c:poly(points,t)
  end
  if f == 1 then
    cut("pipe",77,44,65,33,60,24,71,30,82,42)
    cut("flow",75,40,64,30,61,25,71,31,79,41)
    cut("sun",75,39,63,27,73,34)
    cut("milk",74,38,67,31,73,35)
    cut("pipe",78,44,83,31,96,16,92,27,93,29,85,43)
    cut("flow",80,44,85,30,95,18,89,31,91,30,84,42)
    cut("glass",81,40,85,32,93,21,87,34,88,34,84,40)
    cut("sun",82,38,90,25,85,37)
    cut("milk",83,37,88,29,85,36)
    cut("pipe",85,47,93,38,108,32,101,39,89,46)
    cut("flow",87,45,95,38,106,33,99,39)
    cut("sun",89,44,96,38,103,35,97,40)
    c:line(90,43,99,37,"milk")
  elseif f == 2 then
    cut("pipe",74,40,64,31,62,27,70,31)
    c:line(65,30,72,37,"flow")
    cut("pipe",80,42,87,30,93,25,89,34,85,43)
    cut("flow",82,41,88,30,91,28,85,40)
    c:line(84,38,89,30,"glass")
    cut("pipe",88,44,98,37,107,34,97,41)
    c:line(94,41,103,36,"flow")
  end
end

-- One well of liquid lift surges up through the wide outer split.
local function release(c,f)
  if f > 5 then return end
  if f >= 4 then
    c:poly({{63,52},{71,51},{79,52},{86,f==4 and 45 or 50},
            {90,51},{94,52},{85,53}},"tank")
    c:line(81,52,87,f==4 and 47 or 51,"pipe")
    c:outline("outline")
    return
  end
  fan(c,f)
  local y = ({34,35,41})[f]
  c:poly({{55,52},{66,47},{74,46},{81,y+2},{85,y},{88,y+2},
          {94,48},{101,52},{84,54},{79,53},{70,54}},"tank")
  c:poly({{60,52},{72,49},{78,44},{82,y+1},{86,y+1},{87,45},{100,52},
          {83,53},{78,51},{65,53}},"pipe")
  c:poly({{62,52},{74,49},{79,46},{81,y+5},{83,y+2},{83,y+8},{81,47},
          {76,50},{69,52}},"flow")
  c:path({{84,y+3},{85,42},{87,48},{94,51},{84,50},{70,54}},"flow")
  c:line(73,51,82,48,"flow")
  if f<3 then
    c:path({{69,52},{79,48},{81,44},{81,y+5},{83,y+2}},"glass")
    c:line(83,y+1,86,y+1,"glass")
    c:line(84,46,87,49,"glass")
    c:line(68,49,73,47,"glass")
  end
  if f == 1 then
    c:path({{80,48},{82,42},{83,36},{87,30}},"milk")
    c:line(84,37,84,44,"sun")
    c:line(86,45,92,41,"glass")
  else
    local x,y = f==2 and 94 or 97, f==2 and 30 or 32
    c:grid(x,y,{"gf","fp",".p"},{p="tank",f="flow",g="glass"})
  end
  c:outline("outline")
end
local function fragments(c,f)
  -- The heavy lip lifts first. Loose chips spring off its broken corners
  -- in the next two cels. The last, highest fragment falls after the rock.
  local function chip(x,y,big)
    if not y then return end
    if big then
      c:grid(x-2,y-2,{".ggb","bddc","cccp","ppk.",".k.."},stone)
    else
      c:grid(x-1,y-1,{".gb","dcp","pk."},stone)
    end
  end
  chip(64-f*2,({35,29,30,38,50})[f-1])
  chip(82+f,({29,21,19,23,33,48})[f-1],true)
  chip(94+f*2,({37,32,34,43})[f-2])
  c:outline("outline")
end
local function sparks(c,f)
  if f==1 then
    c:poly({{37,53},{57,51},{63,52},{78,48},{83,47},{96,52},{108,52},
            {92,54},{80,55},{76,57},{78,54},{68,55},{59,54},{49,55}},"flow")
    c:poly({{40,53},{56,52},{62,53},{79,49},{84,47},{89,51},{105,52},
            {88,53},{82,52},{67,54},{59,53},{48,54}},"glass")
    c:poly({{57,53},{76,51},{83,47},{88,51},{95,52},{83,51},{78,53}},"sun")
    c:path({{3,52},{6,52},{10,54},{15,54},{21,52}},"sun")
    c:line(8,53,16,53,"milk")
    c:line(15,54,24,52,"glass")
    c:path({{12,55},{16,56},{13,58}},"glass")
    c:line(50,53,58,52,"sun")
    c:line(59,52,75,52,"glass")
    c:line(66,52,78,50,"milk")
    c:path({{76,53},{82,50},{84,46},{84,42}},"milk")
    c:line(83,46,87,50,"milk")
    c:path({{83,51},{78,55},{75,55},{74,56}},"milk")
    c:line(86,45,91,49,"sun")
    c:line(85,51,93,52,"glass")
    c:line(90,52,101,52,"sun")
    c:line(105,52,110,52,"sun")
  elseif f==2 then
    c:line(11,54,15,54,"glass")
    c:path({{57,53},{70,53},{81,49},{87,52},{94,53}},"flow")
    c:path({{66,53},{79,50},{82,47},{85,51}},"glass")
    c:line(77,51,83,49,"sun")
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

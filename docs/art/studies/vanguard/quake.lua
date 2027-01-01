-- Deadweight. Right-facing, (0,52) at the plunging sword wielder's heel.
-- Eight poses of three ticks. Impact splits all 112 px on the first pose.
-- The host clips this strip to the floor and mirrors it for a saved catch.
local palette = require("palette")
for _, entry in ipairs({
  {"plum", "#3e263f"}, {"clay", "#67425a"}, {"dust", "#a36260"},
  {"copper", "#f39248"}, {"gold", "#ffb215"}, {"sun", "#ffdd8a"}, {"milk", "#fff1ce"},
  {"deep", "#4b107e"}, {"aether", "#942bff"}, {"lilac", "#c476ff"}, {"glint", "#ffd2ff"},
  {"moss", "#77862b"}, {"blade", "#bac83b"},
}) do palette[#palette + 1] = entry end
local s = px.sprite{w=112, h=64, palette=palette, duration=50}

-- Six different breaks in the trail. Keep the pieces in their own sockets.
-- The near end lifts first, the far end lingers while the others settle.
local stone = {
  w="milk", s="sun", g="gold", b="copper", d="dust", c="clay", p="plum",
  v="aether", l="lilac", m="moss", t="blade",
}
local slabs = {
  {x=8, lift={10,13,9,2}, rock={
    ".......ss.",
    ".....sggbb",
    "..wssbbddp",
    "sgbddddcpp",
    ".bddcccpp.",
    ".dcccppp..",
    "..ccppv...",
    "..ppv.....",
  }},
  {x=20, lift={16,22,18,8}, rock={
    "...twss.........",
    ".wsttmtssg......",
    "sgmmmmmtttgs....",
    "bbdcmddmmmbbggg.",
    "dbddccddddbddccb",
    ".ddccdddddccccpp",
    ".dcccddcccpppcp.",
    ".ccpcccccpppppp.",
    "..ppcccpppcppp..",
    "..vppppcccpppp..",
    "....vvppcpppv...",
    "......lvppvv....",
    "........vl......",
  }},
  {x=39, lift={11,21,24,17,5}, rock={
    "..........wss.",
    "........ssgggb",
    "......sggbbddc",
    "...wssbbddcccp",
    ".ssbbdddcppccp",
    "gbdddddccpcccp",
    "bddddcccpcccp.",
    ".dccccpcccppp.",
    ".cccpppppppv..",
    ".cppppcppv....",
    "..ppccpv......",
    "...vppv.......",
    "....vl........",
  }},
  {x=56, lift={8,16,25,27,19,4}, rock={
    "............twss...",
    ".......wssssttttgg.",
    "...wsssbbbbmmmmmddb",
    "..sgbbddddddmdddccp",
    "sgbddddccddddcccppp",
    "bddddcccddcccccppp.",
    ".ddccccddccccpppcp.",
    ".cccccddcccppppccp.",
    "..cccpcccppppccpp..",
    "..cpppppppcccpppv..",
    "...pppccpcccpppv...",
    "....vvpppcpppvv....",
    "........vlvvv......",
  }},
  {x=78, lift={6,11,17,22,20,10}, rock={
    "...wss..........",
    ".wsggggs........",
    "sbbbddbggs......",
    "bdddddddbbssg...",
    "dddcccddcddbbbs.",
    ".dccpccdcccddccb",
    ".ccppcccppccccpp",
    ".pcppcppppcccpp.",
    "..pppcppccpppp..",
    "....vppccpppv...",
    "......vpppvv....",
    ".......vl.......",
  }},
  {x=97, lift={4,9,13,16,17,12,5}, rock={
    ".........ss.",
    "......sssbbb",
    "....sggbdddc",
    "..sgbddddccp",
    "wgbdddddccpp",
    "bddcccccpcp.",
    ".cccpppppp..",
    ".pppccppv...",
    "..ppppvv....",
    "...vv.......",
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

-- One interrupted, branching seam just below the grass. The light drains
-- out of each socket as its piece falls back into place.
local cracks = {
  {{1,52},{11,51},{15,53},{25,51},{29,52}},
  {{27,52},{35,54},{41,51},{46,52},{54,51}},
  {{51,52},{58,54},{64,52},{74,51},{79,53}},
  {{78,53},{86,51},{93,53},{101,51},{110,52}},
}
local roots = {
  {{15,53},{17,55},{16,57}},
  {{35,54},{33,56},{35,57},{31,60}},
  {{58,54},{63,56},{65,59}},
  {{93,53},{90,55},{91,56},{86,58}},
}
local function fault(c,f)
  local cold = f > 4
  for i, path in ipairs(cracks) do
    if f <= 2+i then
      c:path(path, cold and "deep" or "aether")
      for j=1,#path-1 do
        local a,b = path[j],path[j+1]
        local edge = f==1 and "milk" or f<4 and "glint" or "lilac"
        c:line(a[1],a[2]+1,b[1],b[2]+1,edge)
      end
      if f < 3 or f == 3 and i%2 == 0 then
        local r = roots[i]
        c:path(r,"aether")
        c:line(r[1][1],r[1][2],r[2][1],r[2][2],"glint")
      end
    end
  end
  c:outline("deep")
end

-- Aether vents between the blocks. The blade has already landed when
-- this clip starts, so all four jets are open together on the first cel.
local function release(c,f)
  local function fan(t,...)
    local v, points = {...}, {}
    for i=1,#v,2 do points[#points+1] = {v[i],v[i+1]} end
    c:poly(points,t)
  end
  if f == 1 then
    fan("aether",2,52,10,48,7,37,18,44,21,29,25,40,33,45,38,27,
        49,13,44,30,47,28,44,41,62,28,54,46,74,40,89,24,
        83,39,95,34,90,45,107,38,101,49,110,52,75,51,57,53,33,51,15,53)
    fan("glint",6,52,14,49,10,42,18,47,21,34,24,44,34,48,40,28,
        46,20,41,38,45,33,41,46,59,32,49,49,73,43,86,30,
        81,44,91,38,87,48,105,41,98,50,106,52,72,50,59,53,34,50,17,52)
    fan("gold",8,52,20,48,21,39,24,48,33,49,44,23,39,48,57,36,
        45,50,72,46,85,32,79,48,104,42,94,50,72,52,36,51)
    fan("milk",10,52,34,49,41,34,37,49,50,44,43,51,77,47,81,41,
        79,49,94,47,89,51,56,52,36,51,23,53)
  elseif f == 2 then
    fan("aether",10,51,17,48,20,28,26,45,33,47,37,30,43,23,40,36,44,33,40,47,
        60,32,53,47,70,43,87,29,82,42,94,35,89,49,107,38,102,49,108,52,70,51,58,53,31,50)
    fan("lilac",15,51,19,46,20,33,23,48,34,49,38,32,41,28,39,41,
        42,38,38,49,56,36,48,49,71,45,85,33,79,47,90,40,85,50,104,42,100,50,73,51,57,52,32,50)
    fan("glint",17,51,20,41,22,50,34,49,40,33,37,50,53,39,44,50,
        74,47,83,36,77,49,88,44,82,51,57,52,34,50)
    c:line(35,47,40,31,"gold")
    c:line(77,45,83,36,"gold")
    fan("aether",43,20,45,15,50,10,47,16)
    c:line(45,17,48,13,"glint")
    c:line(89,25,92,21,"lilac")
  elseif f == 3 then
    fan("aether",12,51,20,46,19,36,22,40,22,48,29,50,20,52)
    fan("aether",30,51,37,34,42,29,36,48,60,31,49,47,52,51,40,50,35,52)
    fan("lilac",32,51,40,33,35,49,57,36,46,48,48,50,36,50)
    fan("aether",54,53,68,46,72,42,71,46,85,32,80,48,94,40,91,50,72,50)
    fan("lilac",60,52,75,46,83,37,77,49,91,44,87,50,76,49)
    c:line(35,47,38,39,"glint")
    c:line(76,46,80,42,"glint")
    c:line(100,48,106,41,"aether")
  elseif f == 4 then
    fan("aether",37,52,43,47,53,41,47,51)
    fan("aether",56,52,67,48,76,41,72,49,90,43,86,51)
    c:line(45,48,50,44,"lilac")
    c:line(68,48,73,44,"lilac")
  elseif f == 5 then
    c:path({{59,53},{71,50},{76,47}},"aether")
    c:path({{83,51},{90,49},{93,45}},"aether")
  end
  c:outline("deep")
end

-- A few loose chips hang above the heavier ground. Each track starts at
-- impact. Keep chips warm above the fault and dark against the water.
local chips = {
  {x=14, dx=-2, y={39,32,30,33,41}},
  {x=24, dx=-1, y={29,19,15,17,25,39}},
  {x=31, dx=2,  y={34,26,23,25,32,44}},
  {x=52, dx=2,  y={30,21,17,18,24,35}, big=true},
  {x=67, dx=1,  y={37,29,23,19,20,26,37}},
  {x=73, dx=3,  y={34,21,14,13,18,29,46}, big=true},
  {x=94, dx=2,  y={37,30,27,28,33,42}},
}
local function fragments(c,f)
  for _, p in ipairs(chips) do
    local y = p.y[f]
    if y then
      local x = p.x + (f-1)*p.dx
      if p.big then
        c:grid(x-2,y-2,{".ssb","bddc","dcp.",".p.."},stone)
      else
        c:grid(x-1,y-1,{".s","bc","p."},stone)
      end
    end
  end
  c:outline("outline")
end

-- Short-lived gold streaks lift clear of the plume, then burn out.
local streaks = {
  {{11,31,16,39},{9,24,11,28},{8,21,9,22}},
  {{34,22,34,31},{33,15,34,19},{32,11,32,12}},
  {{54,20,47,28},{58,15,55,18},{61,13,60,14},{63,14,63,14}},
  {{71,28,60,39},{76,22,71,27},{79,19,77,21}},
  {{99,30,89,37},{102,26,98,29},{104,24,103,25}},
}
local function sparks(c,f)
  for _,track in ipairs(streaks) do
    local k = track[f]
    if k then
      local x,y,u,v = table.unpack(k)
      c:line(x,y,u,v,"gold")
      c:line(x,y,(x+u)/2,(y+v)/2,f==1 and "milk" or "sun")
    end
  end
  c:outline("plum")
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

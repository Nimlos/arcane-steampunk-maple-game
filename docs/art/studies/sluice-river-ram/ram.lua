-- Hollow Sluice river ram. Side elevation, bronze curl, pale chest and
-- blue-grey coat. Keep even the tips inside 40 x 32 above (32,56).
local s = px.sprite{w=64, h=64, palette=require("palette")}
local colours = {
  O="outline", D="pants_d", P="pants", S="pants_l", I="iron_l",
  h="leather_d", b="leather", c="leather_l", g="brass", G="brass_l",
  d="linen_d", w="linen", W="linen_l"
}
-- The crest, sweep of the back and fleece locks overlap the leg roots.
local mantle = {
  "......wwI",
  ".....wwwwWWw",
  "....wwdWWwwwd",
  "...ISSPPPSwwwWWw..SSSS",
  "...SPPSSPPDDwddSSSSIIISS",
  "..PPSSPPDDDSwSSSSSSPPSSSS",
  "..DDPPDDPDSdSPPSSPPgggPPSP",
  ".DDDDDDPDSdSPPPPPPgPPPPPPDP",
  ".dwwwdDDPDDPPPgPPgPDDPgPPSD",
  "WwwdwdDDDDddPPPPgPDDDPgPPSD",
  "wwdwwwwddhDDDPPDDDDDOPPgPPD",
  "wdwWWwwhdwwwdDDDDDDOOPPPgPD",
  "dhWWwwdWWwwdwdDDDDghODPPPPD",
  ".WWwwhwWwwddDDggggh..ODDDD",
  "WwwdhwWwdwwddDhhh......ODD",
  "wwdhWWwdhwdhDO",
  ".dwWwhwwddD",
  "..wwdhwdD",
  "...d..d"
}
local brow = {
  "......wSSSPPddwwd",
  ".....wSSSSSPPwwdd",
  "....wSSPPPPSOPPPd",
  "...wSSOOOOPPDOOwd",
  "...wPOGGOOPDDOWWd",
  "..wPPPOOOPPDDWwwd"
}
-- Change the angle of the muzzle without stretching the eye or horn.
local muzzle = {
  high={
    ".WSSPPPDDDOwWwwd",
    "WwwPPDDOOOdwWwwdd",
    "wOwDDOO...dWWwwdd",
    ".ddOO....dWWwwhd",
    ".........WWwwd",
    ".........wwdh",
    ".........d"
  },
  level={
    ".wSPPPPPPPDDOWWwd",
    ".WPPPPPPDDDOwWwwd",
    "WwwSPDDOOOdwWwwdd",
    "wOwDDOO...dWWwwdd",
    ".ddOO....dWWwwhd",
    ".........WWwwd",
    ".........wwdh",
    ".........d"
  },
  low={
    "..wSPPPPPPDDOWWwd",
    "..wSPPPPPDDOwWwwd",
    ".wSPPPPPPDDOWWwwd",
    ".WSPPPPDDOOWWwwdd",
    ".WwwSPDDO.WWwwdh",
    ".wOwDDOO..Wwwhd",
    "..ddOO...wwdh",
    ".........dh"
  }
}
local curl = {
  "......gGGGgg",
  "....gGGWWcGGgc",
  "...GGWcGGbggcgc",
  "..gWGgbgghccbgcb",
  ".gGccghccbhhhcgc",
  ".gggccbhhhOOhbggb",
  ".gcbhhOO....Obgcb",
  "..hOO....WWdObggb",
  "........WGggbcgcb",
  ".......Ggbhhbcggb",
  ".......gchOOcgGg",
  ".......cgbbcgGcb",
  ".......bgGcgGgc",
  "........bccgcb",
  ".........hhh"
}

-- Two diagonal pairs, one beat between rear and opposite forefoot.
-- Each sample gives toe offset, lift and joint offset. Ground speed is
-- 1.5 px per pose, so the support steps alternate two pixels and one.
local stride = {
  {-2,0,-1}, {0,0,0}, {1,0,1}, {3,0,2},
  {4,1,2}, {2,3,1}, {-1,3,-1}, {-3,1,-2}
}
local function draw(c, right, mode, beat)
  local function X(x) return right and 63-x or x end
  local function dot(x,y,k) c:px(X(x),y,colours[k]) end
  local function line(x,y,a,b,k) c:line(X(x),y,X(a),b,colours[k]) end
  local function grid(x,y,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do
        local k=row:sub(i,i)
        if k~="." then dot(x+i-1,y+j-1,k) end
      end
    end
  end

  -- Shoulder, poll, muzzle pitch and the trailing tuft.
  local dx,dy,hx,hy,tail=0,0,0,0,0
  local jaw=muzzle.level
  local closed=false
  if mode=="patrol" then
    dy=({0,1,1,0})[beat%4+1]
    hy=({0,0,1,1})[beat%4+1]
    tail=({0,1,2,2,1,0,-1,-1})[beat+1]
  elseif mode=="turn" then
    dy,hy,tail=1,5,-3
    jaw=muzzle.low
  elseif mode=="hurt" then
    closed=true
    dx,hx,hy,tail=1,2,1,-2
    jaw=muzzle.high
    if beat==2 then dx,hx,hy,tail=2,4,0,-3 end
  elseif mode=="fall" then
    closed=true
    dy,hx,hy,tail=4,1,7,2
    jaw=muzzle.low
  elseif mode=="down" then
    closed=true
    dy,hy,tail=6,10,2
    jaw=muzzle.low
  end
  local function leg(near,rear,root,joint,foot,phase)
    local fill=near and "P" or "D"
    local lift=0
    if mode=="patrol" then
      local key=stride[(beat+phase)%8+1]
      foot=foot+key[1]
      lift=key[2]
      joint=joint+key[3]
    elseif mode=="hurt" and not rear then
      lift=beat+(near and 1 or 0)
      foot=foot+beat
      joint=joint+beat+1
    elseif mode=="turn" then
      foot=foot+(near and 1 or -1)
    end
    local jy=49-math.floor(lift/2)
    local fy=54-lift
    local sun=right and 1 or -1
    for i=-1,1 do
      line(root+dx+i,43+dy,joint+i,jy,fill)
      line(joint+i,jy,foot+i,fy-1,fill)
    end
    if near then
      line(root+dx+sun,43+dy,joint+sun,jy,"S")
      line(joint+sun,jy,foot+sun,fy-1,"S")
    end
    line(foot-1,fy-1,foot+1,fy-1,"D")
    line(foot-2,fy,foot+1,fy,"D")
    dot(foot+(right and 0 or -1),fy-1,near and "d" or "P")
  end
  local tx=50-math.max(0,dx-1)
  line(45+dx,36+dy,tx-1,41+dy,"P")
  line(45+dx,37+dy,tx-2,42+dy,"D")
  line(tx-1,41+dy,tx,46+dy+tail,right and "S" or "P")
  line(tx-2,42+dy,tx-1,45+dy+tail,"D")
  line(tx-1,45+dy+tail,tx,46+dy+tail,"w")
  if mode=="down" or mode=="fall" then
    -- Fold the forelegs under the chest and stretch out the cloven feet.
    grid(17,49,{
      "........DDDDDDDD....PPPPPPPPP",
      ".......DDDDDDDDD...PPPPPPPPPPPP",
      "......DDDDDDDDDD..DDPPPPPSSSPPPP",
      ".....DDDDDSSSPPP..DPPSSSPPPPPPPP",
      ".PPDPPPSSSSPPPPD.DDSSPPPDDDDDDDD",
      "DDDDDPPPPPPPPDD..DDPPPPDDD"
    })
  else
    leg(false,false,25,24,22,4)
    leg(false,true,39,41,38,1)
    leg(true,false,30,30,30,0)
    leg(true,true,44,46,45,5)
  end
  grid(20+dx,30+dy,mantle)
  if right then
    line(39+dx,33+dy,41+dx,33+dy,"I")
    line(43+dx,34+dy,45+dx,36+dy,"I")
  end
  grid(13+hx,31+hy,brow)
  grid(13+hx,37+hy,jaw)
  if closed then line(19+hx,35+hy,20+hx,35+hy,"O") end
  grid(16+hx,25+hy,curl)
  if right then
    -- Shift the crown light toward screen left, keeping the ribs intact.
    grid(17+hx,26+hy,{
      "...ggGGGgGWWG",
      "..gggcggbGGcWG",
      ".gggcbgghgcbGGG",
      "ggccbhccbhhhcWG",
      "ggccbb.......gGg"
    })
  end
  c:outline("outline")
  -- Close single pixel gaps where legs cross or the tail meets the hock.
  c:map(function(x,y,k)
    if not k and y>=42 and c:get(x-1,y) and c:get(x+1,y)
        and c:get(x,y-1) and c:get(x,y+1) then return "outline" end
  end)
end

local frame=0
local function clip(name,right,poses,ticks)
  local first=frame+1
  local elapsed=0
  local function ms(t) return math.floor(t*1000/60+0.5) end
  for i,key in ipairs(poses) do
    frame=frame+1
    draw(s:cel("creature",frame),right,key[1],key[2])
    s:duration(frame,ms(elapsed+ticks[i])-ms(elapsed))
    elapsed=elapsed+ticks[i]
  end
  s:tag(name,first,frame)
end
for _,right in ipairs({false,true}) do
  local suffix=right and "_right" or "_left"
  local walk,ticks={},{}
  for beat=0,7 do
    walk[beat+1]={"patrol",beat}
    ticks[beat+1]=2
  end
  clip("idle"..suffix,right,{{"idle"}},{24})
  clip("patrol"..suffix,right,walk,ticks)
  clip("turn"..suffix,right,{{"turn"}},{45})
  clip("hurt"..suffix,right,{{"hurt",1},{"hurt",2},{"idle"}},{2,4,2})
  clip("defeat"..suffix,right,{{"hurt",1},{"fall"},{"down"}},{4,8,30})
end
return s

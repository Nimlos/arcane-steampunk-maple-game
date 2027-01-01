-- Breakwater. Right-facing 40 × 64 ward for the Vanguard. Place (20,56)
-- at floor level, 35 px ahead of the boots. The first fitting sits over
-- the casting blade at +26. Keep the ward in front through the handoff.
local palette = require("palette")
for _,swatch in ipairs({
  {"ink","#21182f"}, {"boot","#43263a"}, {"mist","#f6d2ff88"},
  {"gold","#ffb215"}, {"sun","#ffdd8a"}, {"milk","#fff1ce"},
  {"indigo","#242051"}, {"iris","#33318f"}, {"blue","#484bd4"},
  {"sky","#7798ff"}, {"frost","#c4e7ff"}, {"pipe","#682098"},
  {"flow","#c153ff"}, {"glass","#f5baff"}, {"lift","#942bff"},
  {"haze","#c153ff48"}, {"after","#afcaffb0"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=40,h=64,palette=palette}
s:tag("Deploy",1,4)
s:tag("One",5,8)
s:tag("Two",9,12)
s:tag("Block",13,16)

local key={
  i="ink", b="boot", g="brass_d", G="brass", a="gold", A="sun", w="milk",
  p="indigo", P="iris", u="blue", U="sky", F="frost",
  v="pipe", V="lift", x="flow", X="glass",
}

-- The two end fittings telescope apart. A little bridge arch holds
-- the violet lift glass at either end of the blue deck.
local crown={
  ".Aw............",
  ".AwaaAG........",
  ".AUFFUwAa......",
  ".GUuuuUUUAa....",
  ".gUuPppPuuUA...",
  ".gUuGAAagPuUa..",
  ".gUaXxVVVGPuU..",
  ".GaXxVVvvvGuUG.",
  "AAGxVvvvvvGuUA.",
  "GpgVVvpppvguuUG",
  "puGAaaGGGGguuUG",
}
local foot={
  "PpGaaGGGGggPuUG",
  "puGxVvvvvvgPuUG",
  "GgaXxVVvvvguUG.",
  "AGGaxxxVVGuUG..",
  "..PugGaGGuuUG..",
  "..puuPppuUUG...",
  "...PuuuUUUG....",
  "...GgUUFFG.....",
  "....agUUG......",
  ".....aGG.......",
  "......G........",
}

-- Raised hex head with a bright cut in its face. Remove the whole bolt
-- when spent, leaving the countersink in shadow.
local bolt={
  "..iiiii..",
  ".iAAaGGi.",
  "iAwwwwAGi",
  "iwwwaGAgi",
  "iwwaGAwgi",
  "iAaGAwagi",
  "iGaAAaagi",
  ".igaggbi.",
  "..ibbbi..",
}
local socket={
  "..ppppp..",
  ".pPuuPpp.",
  ".Ppppppp.",
  ".Ppiiipp.",
  ".Ppiiipp.",
  ".ppiiipP.",
  ".pppppPP.",
  "..pPuPP..",
}
local function plate(c,x,y,h,count,beat)
  local top,bottom=y-h,y+h
  c:grid(x-7,top,crown,key)
  c:grid(x-7,bottom-10,foot,key)
  for row=top+11,bottom-11 do
    c:grid(x-7,row,{"pUGPpuuuuuPPuUG"},key)
  end

  -- Two menisci rock out of phase along the lift pipes.
  local crest=({1,3,2,0})[beat]
  c:line(x-4+crest,top+8,x-2+crest,top+7,"glass")
  c:line(x-crest,bottom-8,x+2-crest,bottom-9,"flow")

  -- A bevel on the leading edge catches the light as the slab rises.
  local t=math.max(top+9,y-9+({2,0,2,4})[beat])
  c:line(x+6,t,x+6,t+5,"frost")
  c:line(x+7,t-1,x+7,t+1,"sun")
  c:line(x+6,t+7,x+6,t+8,"frost")
  c:line(x+5,t+3,x+5,t+7,"sky")
  if h>=17 then
    c:grid(x-7,y-3,{
      "FUGp.........UA",
      "aUUG.........UA",
      ".AuUG.......PUG",
      ".gaUUGGGGGGpPuG",
      ".pUGP.......PuG",
      "GPup.........UG",
      "UUGp.........UG",
    },key)
    for row=y-1,y+1 do c:px(x-7,row,nil) end
  end

  -- The second seat becomes visible as the two shoes slide apart.
  local latch=math.min(6,h-13)
  c:grid(x-4,y-latch-4,count>0 and bolt or socket,key)
  if latch==6 then c:grid(x-4,y+2,count==2 and bolt or socket,key) end
  for i=1,count do
    local cy=y+(i==1 and -latch or 6)
    c:grid(x-7,cy-3,{"AUAi","wGAi","AGai","ggGi","pGgi"},key)
    c:grid(x+4,cy+1,{"iGGa","iAgG","iGbg"},key)
  end
  c:outline("ink")
end

local function glint(c,x,y,size)
  c:line(x-size,y,x+size,y,"milk")
  c:line(x,y-size-1,x,y+size+1,"milk")
  if size>2 then c:rect(x-1,y-1,3,3,"milk") end
end

-- The leading edge lights before the two shoes meet their stops.
local function cast(f,x)
  local c=s:cel("shear",f)
  if f<3 then
    local rim=x+9
    local edge={{x-4,7},{x+1,8},{rim,16},{rim,40},{x+2,49},{x-2,51}}
    c:path(edge,"flow")
    c:path({{x+3,9},{rim+1,16},{rim+1,40},{x+3,49}},"glass")
    c:line(rim+1,15+f,rim+1,36+f*2,"milk")
    c:line(x-4,7,x-4,15-f*2,"glass")
    c:line(x-2,43+f*2,x-2,51,"glass")
    s:cel("pane",f):poly(edge,"haze")
  end
  glint(c,x+6,({25,17,11,10})[f],({1,2,3,1})[f])
  if f>1 then glint(c,x+2,({0,43,48,49})[f],({0,1,2,0})[f]) end
end

-- The last head pulls clear of the seat, rolls onto its side and falls.
local function spent(c,f)
  if f==1 then
    c:grid(16,18,bolt,key)
    return
  elseif f==2 then
    c:grid(22,20,{
      ".....AAG.",
      "....AwwaG",
      "...AwwaGG",
      "..GAwaGG.",
      ".wGGaGG..",
      "aGGGgb...",
      ".Gga.....",
    },key)
  elseif f==3 then
    c:grid(27,29,{
      ".....AwA.",
      ".....AwaG",
      ".GaGGAaGg",
      "aGagGaagg",
      ".gbgbaagg",
      ".....GGg.",
      ".....Ggb.",
    },key)
  else
    c:grid(29,43,{
      ".Gg......",
      "AagG.....",
      ".GgaG..A.",
      "..GgGAAaG",
      "...GAwaGG",
      "...Awagg.",
      "..AwaGg..",
      "..GaGg...",
      "...gg....",
    },key)
  end
  c:outline("ink")
end

local function block(f)
  local age=f-12
  local c=s:cel("plate",f)
  local light=s:cel("shear",f)
  if age<=2 then
    local x=age==1 and 17 or 15
    plate(c,x,29,22,0,age)
    if age==2 then
      -- The split runs through the lower seat. Keep the two shoes solid
      -- for one more beat while the blue centre flakes away.
      c:map(function(u,v,t)
        if not t then return end
        local d=math.abs(v-30+(u-x)//2)
        if d<5 then return false end
        if d<7 then return "glass" end
        if d<9 then return "lift" end
      end)
      light:line(4,21,13,16,"after")
      light:line(10,36,6,40,"glass")
      light:line(24,38,28,40,"mist")
    else
      light:path({{20,9},{25,16},{26,25},{26,39},{19,49}},"milk")
      light:poly({{25,13},{28,25},{36,21},{30,29},{37,33},
                  {29,32},{26,46},{24,33},{14,35},{22,29},{15,26},{24,27}},"sun")
      glint(light,26,29,5)
    end
  elseif age==3 then
    for _,p in ipairs({
      {6,5,14,9,10,14}, {17,11,22,16,19,23},
      {7,21,12,17,10,24}, {4,40,9,37,8,45},
      {12,48,19,43,14,53}, {19,38,24,41,20,45},
    }) do
      local a,b,u,v,m,n=table.unpack(p)
      c:poly({{a,b},{u,v},{m,n}},"haze")
      c:line(a,b,u,v,"glass")
      c:line(m,n,u,v,"after")
    end
  else
    light:line(4,7,9,9,"mist")
    light:line(18,9,21,12,"after")
    light:line(4,45,7,42,"after")
    light:line(13,54,16,51,"mist")
  end
  spent(s:cel("bolt",f),age)
end

s:layer("pane")
for f=1,16 do
  local beat=(f-1)%4+1
  if f<=12 then
    local x=({11,15,19,21})[f] or 20
    local y=({29,29,28,28})[f] or 29+({0,-1,0,1})[beat]
    local h=({13,17,23,24})[f] or 22
    plate(s:cel("plate",f),x,y,h,f<=8 and 1 or 2,beat)
    if f<=4 then cast(f,x) end
  else
    block(f)
  end
  s:duration(f,f<=4 and ({33,34,33,33})[beat] or f<=12 and 100 or 50)
end
return s

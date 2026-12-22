-- Hollow Sluice. Two curtains of water in morning light and beads of mana
-- climbing against the current. Side elevation, 960x360, origin (0,0), 50%.
local motion = require("arcane.motion")
local palette = {table.unpack((require("palette")))}
-- Translucent water picks up the colour of the blocks behind the iris.
for _,pair in ipairs({
  {"mist","#86DAFF21"}, {"vapour","#73CEFF4B"}, {"wash","#49BFE47B"},
  {"pool","#2278A2C0"}, {"deep","#19548FA0"}, {"fall","#349BCCD0"},
  {"curl","#68CFE8E0"}, {"aqua","#9AE8FA"}, {"sun","#F3FEFF"},
  {"aura","#9E57FF50"}, {"halo","#A874FF99"}, {"wine","#5927A6"},
  {"bead","#9A54F0"}, {"lilac","#D991FF"}, {"gleam","#FFDEFF"},
}) do palette[#palette+1]=pair end
local s = px.sprite{w=960,h=360,palette=palette}
local streams = {{365,390,98,199},{643,669,145,200}}

-- A thin rivulet on either side peels away from the curtain.
local function edge(i,w)
  return math.min(i,w-1-i)
end
local mist = s:cel("mist",1)
local veil = s:cel("water",1)
for _,span in ipairs(streams) do
  local a,b,y,bed=table.unpack(span)
  local mid=(a+b)//2
  local w=b-a+1
  mist:fill(a-4,y,w+8,bed-y,"mist")
  mist:ellipse(mid,bed-4,38,10,"mist",true)
  mist:ellipse(mid,bed-9,24,14,"vapour",true)
  mist:ellipse(mid,bed,33,3,"wash",true)
  local ribs={"fall","wash","mist","deep","curl","aqua","fall","pool","deep",
              "wash","fall","curl","fall","deep","mist","wash","pool","fall",
              "curl","aqua","fall","deep","wash","mist","pool","fall","wash"}
  for i=0,w-1 do
    local x=a+i
    local d=edge(i,w)
    local k=d==0 and 3 or d<3 and 1 or 0
    veil:fill(x,y+k,1,bed-y-k,ribs[i+1])
    -- White edges where the stream turns over the stone lip.
    local length=1+(i*7%5)
    veil:fill(x,y+k,1,length+2,"curl")
    veil:fill(x,y+k,1,length,"aqua")
    veil:fill(x,y+k,1,i%4==0 and 3 or 1,"sun")
  end
  for _,sign in ipairs({-1,1}) do
    local x=sign<0 and a or b
    veil:px(x+sign,y+4,"aqua")
    veil:fill(x+2*sign,y+5,1,bed-y-5,"wash")
    veil:fill(x+2*sign,y+5,1,4,"aqua")
  end
end

local function cascade(c,t,a,b,y,bed)
  local w=b-a+1
  local mid=(a+b)//2
  -- Vary the length and phase between adjacent threads. The foot of
  -- each streak accelerates as it falls further from the stone.
  for i=-2,w+1 do
    if i~=-1 and i~=w and i~=2 and i~=w-3 then
      local x=a+i
      local start=y+(edge(i,w)<0 and 8 or 3)
      local h=bed-start
      local n=2+(i*11%3)
      for j=0,n-1 do
        local f=(t+(j+(i*17%23)/23)/n)%1
        local head=start+math.floor(h*f*(.52+.48*f))
        local len=2+math.floor((3+(i+j*3)%9)*f)
        local top=math.max(start,head-len)
        local bright=i==4 or i==11 or i==18 or i==w-1
        c:fill(x,top,1,head-top+1,bright and "aqua" or "curl")
        if (i+j)%3==0 or bright then
          c:fill(x,math.max(top,head-2),1,math.min(3,head-top+1),bright and "sun" or "aqua")
        end
      end
    end
  end

  -- Broken concentric wakes and their reflections, well above the actors.
  c:ellipse(mid,bed,22,2,"curl",true)
  for i=1,20 do
    local wave=(t+i*7/20)%1
    local dx=math.floor(4*wave)
    local x=mid+(i*29%69)-34
    local width=3+math.floor(10*motion.pulse(wave))
    c:fill(x-width//2+(i%2==0 and dx or -dx),bed+i*3%7,width,1,
           i%3==0 and "aqua" or "wash")
  end
  for i=0,12 do
    local f=(t+i*5/13)%1
    local x=a-6+i*3
    local y0=bed-1-motion.bob(f,1)
    c:ellipse(x,y0,4,2+i%3,"aqua",true)
    c:ellipse(x-1,y0,3,1+i%2,"sun",true)
    c:fill(x,bed+3+i%3,1+math.floor(5*motion.pulse(f)),1,"rune_l")
  end
  -- Short ballistic sprays shed by the impact.
  for i=1,39 do
    local f=(t*2+(i*13%41)/41)%1
    local x=a+(i*11%w)
    local dx=(i%2==0 and 1 or -1)*(5+i*7%14)
    local h=3+i*5%11
    local function arc(p)
      return x+math.floor(dx*p),bed-1-math.floor(4*h*p*(1-p))
    end
    local x0,y0=arc(math.max(0,f-.09))
    local x1,y1=arc(f)
    c:line(x0,y0,x1,y1,"aqua")
    c:px(x1,y1,"sun")
  end
end

-- Narrow luminous tails point back down to the pool. Let each bead
-- grow from a pinprick and break into a glint before the loop wraps.
local function drop(glow,c,x,y,v)
  if v<.06 then return end
  glow:circle(x,y,v>.48 and 5 or 3,"aura",true)
  if v<.26 then
    c:px(x,y,"gleam")
    c:px(x,y+1,"lilac")
    return
  end
  local r=v>.62 and 2 or 1
  glow:circle(x,y,r+1,"halo",true)
  c:fill(x,y+1,1,2*r+1,"lilac")
  c:px(x,y+2*r+4,"gleam")
  c:circle(x,y,r,"gleam",true)
  c:circle(x,y,r-1,"wine",true)
  c:px(x,y,"bead")
  c:px(x,y+r,"lilac")
  c:px(x-r+1,y-r+1,"sun")
  if r==2 then
    c:px(x-1,y,"lilac")
    c:px(x+1,y+1,"lilac")
  end
end

local function draw(frame,t)
  local c=s:cel("spray",frame):clear()
  local glow=s:cel("glow",frame):clear()
  local beads=s:cel("mana",frame):clear()
  for i,span in ipairs(streams) do
    local a,b,y,bed=table.unpack(span)
    local phase=t+(i-1)*.31
    cascade(c,phase,a,b,y,bed)
    for _,p in ipairs({
      {a-19,bed-1,32,.08}, {a-8,bed-4,47,.61}, {a+13,bed-1,41,.37},
      {b+8,bed-9,39,.84}, {b+19,bed,28,.26},
    }) do
      drop(glow,beads,motion.particle(phase+p[4],p[1],p[2],0,-p[3],1))
    end
    if i==1 then
      drop(glow,beads,motion.particle(phase+.2,a+14,y+64,0,-58,1))
      drop(glow,beads,motion.particle(phase+.78,a-8,y+66,0,-44,-1))
    end
  end
end
draw(1,0)
motion.loop(s,"Falls",12,100,draw)
return s

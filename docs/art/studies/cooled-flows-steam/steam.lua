-- Cooled Flows, side-on vent steam. The setting sun lights the right lip.
local p={table.unpack((require("palette")))}
for _,r in ipairs({{"veil","#c8bad4"},{"rose","#f6d4c6"},
                   {"peach","#ffe4c1"},{"cream","#fff5d9"},{"flare","#fffde7"}}) do
  for i=1,16 do
    p[#p+1]={r[1]..i,r[2]..string.format("%02x",i*12)}
  end
end
local s=px.sprite{w=82,h=150,frames=12,palette=p}
local sin,cos,min,max=math.sin,math.cos,math.min,math.max
local tau=2*math.pi
local function bloom(u) return max(0,1-u*u)^2 end
local tones={"veil","rose","peach","cream","flare"}

-- Each turn sends a smaller curl back across the lee edge of the column.
-- Cut gaps into the upper turns as they shed their outermost wisps.
local rolls={
  {49,137,6,9},{56,122,10,8},{44,105,12,10},
  {58,87,12,11},{38,70,15,12},{26,58,14,10},
  {49,41,17,14},{35,21,17,11},{21,15,11,7}
}
for f=0,11 do
  local c=s:cel("steam",f+1)
  local t=tau*f/12
  for y=1,148 do
    local h=(149-y)/148
    local drift=t+y*tau/31
    local centre=51-20*h*h+(3+12*h)*sin(.145*y+1.6)+2*sin(drift)
    local width=5+16*h+2*sin(drift+.4)
    for x=1,80 do
      local u=x+1.9*sin(.34*y+.18*x+t)+.8*sin(x*.69-y*.52-t)
      local v=y+1.7*sin(x*.33-.15*y)+.7*cos(.78*x+.61*y+t)
      local d=(u-centre)/width
      local mist=.46*bloom(d)+.21*bloom((d+.4)/1.45)
      local light=.6*bloom((d-.22)*1.6)
      for i,r in ipairs(rolls) do
        if math.abs(y-r[2])<r[4]*1.8 then
          local a=t+i*2.7
          local dx=(u-r[1]-2*sin(a))/r[3]
          local dy=(v-r[2]-2*cos(a))/r[4]
          local body=bloom(dx*.8)*bloom(dy*.78)
          local lip=bloom((dx-.33)*1.15)*bloom((dy+.29)*1.2)
          local curl=bloom((dx+.04)*1.65)*bloom(dy*2.1)
          mist=mist+body*.51+lip*.48-curl*.32
          light=light+lip*.93-curl*.61
        end
      end
      local foam=sin(.53*u+.37*v+t)+.5*sin(1.3*u-.76*v-t)
      local fade=min(1,(149-y)/11,y/49,x/8,(81-x)/9)
      local level=math.floor(.5+fade*min(16,mist*(10+1.3*foam)))
      if level>0 then
        local tone=max(1,min(5,math.floor(1.7+light*2.9+d*.58+foam*.36)))
        c:px(x,y,tones[tone]..level)
      end
    end
  end
  s:duration(f+1,200)
end
s:tag("Loop",1,12)
return s

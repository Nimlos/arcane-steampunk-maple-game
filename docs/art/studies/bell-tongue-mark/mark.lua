-- The storm bell's clapper, anchored nine rows below the overlay origin.
local p={table.unpack((require("palette")))}
local gold={}
for i,col in ipairs({"291a23","452a28","65402f","845131","a36938","c58640","e6a650","f5c370","ffde94","fff1c8"}) do
  gold[i]="tongue"..i
  p[#p+1]={gold[i],"#"..col}
end
local s=px.sprite{w=358,h=125,frames=12,palette=p}
local abs,sqrt,sin,cos,floor=math.abs,math.sqrt,math.sin,math.cos,math.floor
local function brass(t) return gold[math.max(1,math.min(10,floor(t+.5)))] end
local function wear(x,y)
  return .37*sin(floor(x/3)*4.7+floor(y/3)*1.6)+.25*sin(x*.53+y*.76)+.19*cos(x*1.72-y*.46)
end

-- Chased wind scrolls, compressed at the turned edges of the weight.
local cuts={}
for k=-2,2 do
  local u=k*16
  local w=10.4-abs(k)*1.7
  for i=0,114 do
    local a=i*.08-.9
    local r=1-i/121
    cuts[#cuts+1]={u+w*r*cos(a),12-u*.19+9*r*sin(a)-u*u*.004}
  end
end
local function head(x,y,u,v)
  local r=sqrt((u/47)^2+(v/36)^2)
  if r>=1 then return end
  if r>.962 then return "outline" end
  local grain=wear(u,v)
  local l=6.9-4.9*r*r-.025*x-.03*y+grain
  local gleam=((x+7)/19)^2+((y+5+x*.34)/8)^2
  if gleam<1 then l=l+1.5 end
  if gleam<.28 then l=l+1.6 end
  if v>22 and r>.82 then l=l+3.3-abs(u)*.06 end
  if v> -9 then
    for _,pt in ipairs(cuts) do
      local a,b=u-pt[1],v-pt[2]
      if a*a+b*b<2 then return brass(l-2.7) end
    end
    for _,pt in ipairs(cuts) do
      local a,b=u-pt[1]-1,v-pt[2]-1
      if a*a+b*b<3 then return brass(l+1.6) end
    end
  end
  return brass(l)
end

local function stem(t,h,length)
  local d=length-t
  local w=13.8-.032*t
  local l=2+3.6*t/76-.22*abs(h+2)+wear(t,h)
  if abs(h+2)<2 then l=l+.9 end
  if d<58 then
    w=22-.12*(d-53)^2
    l=l+1
    if d>56 or d<49 then l=l-2 end
  elseif d<64 then
    w=14
    l=l+.85
    if d>62 then l=l-2 end
  end
  if d<30 or abs(h)>w then return end
  if abs(h)>w-1.2 then return "outline" end
  return brass(l)
end

for f=0,11 do
  local c=s:cel("clapper",f+1)
  -- A swing away into the bell shortens the shaft in projection.
  local a=.107*(1-cos(math.pi*f/6))
  local dx,dy=96*cos(a)-112*sin(a),63*cos(a)-10*sin(a)
  local length=sqrt(dx*dx+dy*dy)
  local b=math.rad(-24)+math.atan(dy,dx)-math.atan(63,96)
  for y=9,122 do
    for x=161,345 do
      -- Keep the top of the shaft tucked behind the bronze moulding.
      local lip=66-58*sqrt(1-((x-147)/205)^2)
      local rim=66+57*sqrt(1-((x-147)/218)^2)
      if y>=floor(lip+.5) and y<floor(rim+.5) then
        local i,j=x-192,y-9
        local X,Y=i-dx,j-dy
        local colour=head(X,Y,X*cos(b)+Y*sin(b),Y*cos(b)-X*sin(b))
          or stem((i*dx+j*dy)/length,(j*dx-i*dy)/length,length)
        if colour then c:px(x,y,colour) end
      end
    end
  end
  s:duration(f+1,200)
end
s:tag("Loop",1,12)
return s

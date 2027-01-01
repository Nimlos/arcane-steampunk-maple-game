-- Sunken Noon. A still river under a long, bright gap in the crowns.
-- One opaque wrap of the landscape. The foreground owns the crossing.
local W,H,bank=640,360,218
local palette={table.unpack((require("palette")))}
local underwater={}
local function ramp(name,land,water)
  local colors={}
  for i,tone in ipairs(land) do
    local key=name..i
    palette[#palette+1]={key,"#"..tone}
    colors[i]=key
    underwater[key]=key
    if water then
      palette[#palette+1]={key.."r","#"..water[i]}
      underwater[key]=key.."r"
    end
  end
  return colors
end
local air=ramp("day",
  {"217be6","2e90ef","409ef5","55aef7","6abdf9","7ccafa","8ed6fa","a0e1fc","b9ebfd","cdf1fa","e4fbfa"},
  {"083ebb","084ac8","0557cf","0864da","0e72e4","2389ee","439ff6","63b7ff","8ad1ff","aedfff","d7f0ff"})
-- Add two intermediate sky steps per hue to keep the empty blue luminous.
local function blend(a,b,f)
  local rgb="#"
  for i=2,6,2 do
    local x,y=tonumber(a:sub(i,i+1),16),tonumber(b:sub(i,i+1),16)
    rgb=rgb..string.format("%02x",math.floor(x+(y-x)*f+.5))
  end
  return rgb
end
local smooth={}
local swatches={}
for _,p in ipairs(palette) do swatches[p[1]]=p[2] end
for i=1,#air-1 do
  local a,b=air[i],air[i+1]
  smooth[#smooth+1]=a
  for j=1,2 do
    local name=a.."s"..j
    palette[#palette+1]={name,blend(swatches[a],swatches[b],j/3)}
    palette[#palette+1]={name.."r",blend(swatches[underwater[a]],swatches[underwater[b]],j/3)}
    underwater[name]=name.."r"
    smooth[#smooth+1]=name
  end
end
smooth[#smooth+1]=air[#air]
local white=ramp("tower",
  {"76aff0","89bff4","a0cef7","beddf9","d1e8fc","e2f0ff","f4f9ff","fffdf3","fffde1"},
  {"5685d8","679fe8","80b2f6","a5c9fb","bfdafa","dceafd","f4f4ff","fff9ec","fffce5"})
local haze=ramp("mist",{"84bfd9","9cd1e6","acdef0","bfe8f3","d4f4fb","e5faff"})
local ridge=ramp("ridge",{"599fc1","65adca","75bcd3","84cdd6","9fdbcd","c5edcd"})
local far=ramp("grove",{"377b9d","408aa6","509dad","69b5ac","8dcaa9","c2e69d"})
local mid=ramp("bower",{"275475","296b84","36868d","4a9d8a","8ec479","c6e96e","fff69a"},
  {"164670","1e5b7f","257388","408d8b","72af80","accf69","fff295"})
local near=ramp("mangrove",{"1c3956","1e505d","1f6968","298569","64af55","a3da4f","eff574"},
  {"102d51","153959","205468","226c69","509559","83ba50","dfeb6f"})
-- Shafts through the far canopy pick out the blue haze behind the big trees.
local golden={}
for _,r in ipairs({far,ridge,haze,mid}) do
  for i,name in ipairs(r) do
    local entry
    for _,p in ipairs(palette) do if p[1]==name then entry=p[2] end end
    for j=1,2 do
      golden[name]=golden[name] or {}
      local light=name.."light"..j
      palette[#palette+1]={light,blend(entry,"#fffecc",j*.14)}
      golden[name][j]=light
    end
  end
end
local s=px.sprite{w=W,h=H,palette=palette}
local floor,abs,sqrt,sin,cos=math.floor,math.abs,math.sqrt,math.sin,math.cos
local function round(x) return floor(x+.5) end
local function tone(r,t) return r[math.max(1,math.min(#r,round(t)))] end
local seed=8203
local function rand()
  seed=(seed*48271)%2147483647
  return seed/2147483647
end
local function range(n) return (rand()*2-1)*n end
local pic={}
local function dab(x,y,col)
  x,y=round(x)%W,round(y)
  if y>=0 and y<bank then pic[y][x]=col end
end
for y=0,bank-1 do
  pic[y]={}
  for x=0,W-1 do
    local a=math.pi*2*x/W
    dab(x,y,tone(smooth,1.3+28*(y/bank)^1.23+.6*sin(a*2+y*.015)+.25*sin(a*5+y*.018)))
  end
end

-- Swelling cumulus, formed in lobes, with smaller puffs along the lit edges.
local function billow(x,y,r,light,depth)
  local phase=range(5)
  for j=-round(r),round(r) do
    for i=-round(r),round(r) do
      local u,v=i/r,j/r
      local n=.07*sin(i*.43+j*.34+phase)+.06*cos(i*.62-j*.55)+.05*sin(i*1.6+j*.8)
      if u*u+v*v+n<=1 then
        local sun=light-2*u-2.6*v+sin(u*4-v*5+phase)*.55+n*6
        dab(x+i,y+j,tone(white,sun))
      end
    end
  end
  if depth>0 then
    for i=1,7 do
      local a=i*.89+range(.38)
      local u,v=cos(a),sin(a)
      billow(x+u*r*.78,y+v*r*.77,r*(.39+range(.12)),light-1.6*u-1.75*v+range(.72),depth-1)
    end
  end
end
for _,p in ipairs({
  {61,132,34,4},{126,130,38,5},{101,90,31,5},{84,65,21,6},{191,145,35,5},
  {210,111,21,6},{232,138,20,5},{270,122,16,5},{279,147,31,5},
  {465,157,36,5},{519,110,33,5},{498,78,24,5},{506,47,19,6},{489,31,11,7},
  {414,121,30,4},{344,168,41,5},{397,164,45,5},{315,121,32,5},{342,102,25,5},
  {395,91,36,4},{367,69,32,5},{345,45,22,6},{378,36,17,5},{349,22,12,6},
  {337,73,17,6},{302,88,10,6},{300,137,19,6},{391,123,24,4},{358,141,25,6},
  {332,120,14,6},{323,149,14,7},
}) do billow(p[1],p[2],p[3],p[4],2) end
for i=1,28 do billow(rand()*W,205+range(10),22+range(9),6,1) end

-- Keep the deep sky visible below the mist. Only the nearest crowns
-- have a sharp twin, as if the river looks down through a second window.
local sky={}
for y=0,bank-1 do
  sky[y]={}
  for x=0,W-1 do sky[y][x]=pic[y][x] end
end
local function oval(x,y,w,h,col)
  for dy=-floor(h),floor(h) do
    local span=w*sqrt(1-dy*dy/(h*h))
    for xx=round(x-span),round(x+span) do dab(xx,y+dy,col) end
  end
end
local function limb(x,y,u,v,r,t,bow,col)
  local steps=round(math.max(abs(u-x)+abs(bow)*3,abs(v-y)))+1
  for i=0,steps do
    local f=i/steps
    local xx,yy=x+(u-x)*f+bow*f*(1-f)*4,y+(v-y)*f
    local size=r+(t-r)*f
    if size<.8 then dab(xx,yy,col)
    else oval(xx,yy,size,size,col) end
  end
end
local function crown(x,y,w,r,light)
  local h=w*.36
  oval(x,y,w*.83,h*.77,r[2])
  for i=1,round(w*1.8) do
    local a=range(.94)
    local f=sqrt(1-a*a)
    local b=range(f)
    local u,v=x+a*w,y+b*h+abs(a)*h*.26
    local size=1+rand()*w*.18
    local l=light-a*.84-b*1.89+range(.82)
    oval(u,v,size,size*.69,tone(r,l))
    for k=1,5 do
      local xx,yy=u+range(size),v+range(size*.7)
      local c=tone(r,l+(v-yy)/size*2+range(1))
      dab(xx,yy,c)
      dab(xx+1,yy-1,c)
      if w>16 then dab(xx+1,yy,c) end
    end
  end
end
local function tree(x,y,w,r)
  local lean=range(w*.42)
  local z=w*.12
  limb(x,y,x+lean,224,z*.85,z*1.6,lean*.41,r[2])
  limb(x-z*.6,y,x+lean-z,224,z*.2,z*.52,lean*.43,r[3])
  if w>23 then
    -- Fluting runs into tall buttress roots. The fork follows the bend of the trunk.
    for i=-3,3 do
      local u=x+lean+i*w*.14
      local h=(220-y)*(.21+.08*(i+3))
      local a=h/(224-y)
      local top=x+lean*(1-a)*(1+1.64*a)
      limb(top,220-h,u,224,z*.26,z*.51,-i*w*.067,tone(r,2-i*.42))
      limb(top-1,220-h,u-z*.49,224,.2,.6,-i*w*.067,tone(r,3-i*.36))
    end
    for i=1,6 do
      local m=sin(i*11)
      for j=y+7,215 do
        local f=(j-y)/(224-y)
        local xx=x+lean*f*(1+1.64*(1-f))+m*z*(.6+f)+sin(.123*j+i)*1.1
        if sin(j*.21+i)>.1 then dab(xx,j,tone(r,2.2-1.1*m)) end
      end
    end
  end
  for i=-2,2 do
    local u,v=x+w*i*.36,y+w*(.12*abs(i)+range(.09))
    local d=w*(.4+rand()*.45)
    local baseY=math.min(218,v+d)
    local f=(baseY-y)/(224-y)
    local baseX=x+lean*f*(1+1.64*(1-f))
    limb(baseX,baseY,u,v,z*.62,.5,-i*w*.07,r[2])
    limb(baseX-z*.5,baseY,u,v,.4,.4,-i*w*.07,r[3])
    if w>15 then
      for j=1,4 do
        local a=u+range(w*.26)
        local endY=v+w*(.22+rand()^2*1.65)
        limb(a,v,a+range(2),endY,.4,.4,range(1.3),r[2])
        for k=v+1,endY,4 do
          if rand()<.58 then oval(a+range(1),k,1,1.3,tone(r,2+rand()*2)) end
        end
      end
    end
  end
  for i=-2,2 do
    crown(x+w*i*.37,y+w*(.09*abs(i)+range(.1)),w*(.43+range(.09)),r,3.7+range(.62))
  end
end
for i=0,58 do
  local x=i*11+range(6)
  tree(x,186-abs(x-345)*.32+range(17),10+rand()*12,haze)
end
for i=0,38 do
  local x=i*17+range(8)
  tree(x,206-abs(x-345)*.44+range(18),13+rand()*16,ridge)
end
for _,p in ipairs({{237,44,41},{420,90,28},{455,40,41},{284,98,37},{218,117,43},{394,164,24},{264,182,32}}) do
  tree(p[1],p[2],p[3],far)
end
-- A low apron of leaves mutes the bases of distant trunks.
for i=0,30 do
  local x=i*22
  local d=abs(x-338)
  crown(x,216-d*.19+range(5),17+rand()*12,d>93 and ridge or haze,3)
end
local river={}
for y=bank,H-1 do
  local row=round((H-1-y)*1.53)
  river[y]={}
  for x=0,W-1 do
    local depth=y-bank
    local visible=depth<5+2*sin(x*10*math.pi/W)+2*cos(x*18*math.pi/W) and pic[row][x] or sky[row][x]
    river[y][x]=underwater[visible]
  end
end
local old=pic
pic={}
for y=0,bank-1 do pic[y]={} end
for _,p in ipairs({{86,89,44},{171,135,49},{445,140,36},{489,180,30},{130,190,43},{552,73,44}}) do
  tree(p[1],p[2],p[3],mid)
end
for _,p in ipairs({{571,137,49},{36,49,61},{618,69,53},{46,156,56},{102,189,36},{580,193,54}}) do
  tree(p[1],p[2],p[3],near)
end
local function shafts(col,x,y)
  if golden[col] then
    local dx=(x-y*.49)%W
    local beam=math.min(abs(dx-146),abs(dx-454)*1.6)
    if beam<8 or abs(dx-167)<2 then return golden[col][2] end
    if beam<16 or abs(dx-179)<5 or abs(dx-483)<4 then return golden[col][1] end
  end
  return col
end
local c=s:layer("Sunken Noon")
for y=0,bank-1 do
  for x=0,W-1 do
    c:px(x,y,shafts(pic[y][x] or old[y][x],x,y))
  end
end
for y=bank,H-1 do
  local row=round((H-1-y)*1.53)
  for x=0,W-1 do
    local shift=0
    if y<bank+9 then shift=round(2*sin(y*4+x*6*math.pi/W)) end
    local xx=(x+shift)%W
    c:px(x,y,underwater[pic[row][xx]] or river[y][xx])
  end
end
return s

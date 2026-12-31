-- Lantern Fen at blue hour. One bent reed and its paper lantern behind the bank.
-- 184 x 256. The brass tie holds the lower fibres still while the head swings.
local palette = {table.unpack((require("palette")))}
local function ramp(name, colours)
  for i,v in ipairs(colours) do palette[#palette+1] = {name..i,"#"..v} end
end
ramp("leaf",{"142538","173538","25473a","375c3e","577744","809444","acb74e","dedb74","fff49e"})
ramp("tie",{"463140","704127","a06327","d18d34","f2ba4a","ffdc7f","fff3bd"})
ramp("husk",{"985749","b9764d","d98d51","eda259","ffbd66","ffd88a","ffe8ac","fff3d4"})
ramp("web",{"c9825695","edaa68b8","ffc772de","ffe5a6ed"})
ramp("paper",{"e99b6528","e78e503a","ffac614e","ffb96764","ffd09182","ffe0aaac","ffedb9cd"})
ramp("fire",{"bd3d18","df480d","fa5b07","ff7308","ff8e0b","ffa817","ffc531","ffdd60",
             "fff495","fffdcf","fffef5"})
local s=px.sprite{w=184,h=256,palette=palette}
local sin,cos,pi=math.sin,math.cos,math.pi
local function round(x) return math.floor(x+.5) end
local function clamp(v,n) return math.max(1,math.min(n,round(v))) end
local function curve(t,a,b,c,d)
  local u=1-t
  return a*u^3+3*b*t*u*u+3*c*t*t*u+d*t^3
end

-- Sweep a folded blade from root to tip. The keel catches light along
-- one edge and each bend carries streaks of reflected gold from the pod.
local function blade(c,q,r0,r1,light,leaf)
  local prev={}
  for i=0,460 do
    local t=i/460
    local function point(j,u) return curve(u,q[j],q[j+2],q[j+4],q[j+6]) end
    local x,y=point(1,t),point(2,t)
    local dx,dy=point(1,t+.001)-x,point(2,t+.001)-y
    local norm=math.sqrt(dx*dx+dy*dy)
    local radius=r0+(r1-r0)*t
    if leaf then radius=radius*(.54+sin(t*pi)^.8) end
    for j=-16,16 do
      local u=j/16
      local a,b=x+u*radius*dy/norm,y-u*radius*dx/norm
      local v=light+u*1.6+sin(t*5+.6)+.4*sin(14*t+u*2)
      if u<-.84 or u>.9 then v=1
      elseif j>=3 and j<=5 then v=v+1.6
      elseif j==0 or j==-9 then v=v-1
      elseif j==-13 then v=v+.7 end
      if not leaf and t>.66 then v=v+(t-.66)*7 end
      if prev[j] then c:line(prev[j][1],prev[j][2],a,b,"leaf"..clamp(v,9)) end
      prev[j]={a,b}
    end
  end
end

local function reed(c,dx)
  blade(c,{12,255,1,152,42,49,5,11+dx},8,0,4,true)
  blade(c,{34,255,48,136,9,65,57+dx,2},8,0,3,true)
  blade(c,{11,255,27,178,4,126,3,111},5,0,4,true)
  blade(c,{22,255,22,125,36,26,86+dx,9},8,0,3,true)
  blade(c,{23,255,28,185,10,99,9,65+dx},7,0,3,true)
  blade(c,{28,255,4,125,34+dx,9,90+dx,8},8,4,4)
  blade(c,{90+dx,8,121+dx,6,111+dx,30,112+dx,42},4,3,6)
  blade(c,{8,255,28,186,3,137,19+dx,65},9,0,5,true)
  blade(c,{39,255,15,189,19,143,54+dx,122},9,0,5,true)
  blade(c,{25,255,14,189,54,170,72+dx,163},9,0,3,true)
  -- A short brass collar, rolled lips, three domed rivets.
  for x=4,43 do
    local u=(x-4)/39
    local y=176+round(1.7*u+4*u*(u-1))
    local value=2.9+2.7*sin(u*pi)^2+sin(11*u)
    for i=0,18 do
      local v=value-.1*i
      if i==0 or i==3 or i==18 or i==15 then v=1
      elseif i==1 or i==16 then v=value+2
      elseif i==2 or i==17 then v=value-.8
      elseif x==4 or x==43 then v=1
      elseif i==4 then v=2 end
      c:px(x,y+i,"tie"..clamp(v,7))
    end
  end
  for _,q in ipairs({{9,185},{24,184},{38,186}}) do
    c:grid(q[1]-3,q[2]-3,{"..aaa..",".bdeba.","adgfeba","aeedcba","abddcba",".abbba.","..aaa.."},
      {a="tie1",b="tie2",c="tie3",d="tie4",e="tie5",f="tie6",g="tie7"})
  end
end

-- Each line runs from the folded crown down a lobe and in to the point.
-- The front lobes overlap. Extra width along the fold takes a white glint.
local ribs={
  {109,40,74,20,36,36,34,68, 31,117,95,116,99,153},
  {109,40,74,17,51,43,56,74, 62,117,90,121,99,153},
  {109,40,128,26,166,24,175,63, 188,117,108,119,99,153},
  {109,40,142,31,166,53,165,80, 161,120,103,127,99,153},
  {109,40,93,37,69,44,74,83, 78,120,89,121,99,153},
  {109,40,130,38,151,64,134,92, 116,119,101,125,99,153},
  {109,40,99,58,107,77,104,97, 102,116,94,134,99,153}
}
local paths={}
for i,q in ipairs(ribs) do
  local points={}
  for step=0,384 do
    local k=step<=192 and 0 or 6
    local t=step/192-k/6
    local function pt(j) return round(curve(t,q[j+k],q[j+k+2],q[j+k+4],q[j+k+6])) end
    points[#points+1]={pt(1),pt(2)}
  end
  paths[i]=points
end

-- Voronoi edges form a fine branching network. Compress the cells around
-- the side lobes so the tissue turns away from the viewer.
local function grain(x,y) return (sin(127*x+91*y+31)*14023)%1 end
local function vein(x,y)
  local a=(x-105)/68
  local u=(x-105)*(1+.32*a*a)/8.8+.21*sin(y*.16)
  local v=(y-89)/9.3+.16*cos(x*.17)+.38*a*a
  local d1,d2=10,10
  for i=math.floor(u)-1,math.floor(u)+1 do
    for j=math.floor(v)-1,math.floor(v)+1 do
      local d=(u-i-.12-.76*grain(i,j))^2+(v-j-.12-.76*grain(j+7,i))^2
      if d<d1 then d1,d2=d,d1 elseif d<d2 then d2=d end
    end
  end
  return math.sqrt(d2)-math.sqrt(d1)
end

-- Lay out the paper and the luminous seed once. All markings travel with
-- the husk, even the tiny windows in the far side of the lace.
local shape={}
for _,p in ipairs(paths[1]) do shape[#shape+1]=p end
for i=#paths[3],1,-1 do shape[#shape+1]=paths[3][i] end
local mask=s:cel("Lantern",1)
mask:poly(shape,"linen")
local tissue={}
for y=26,153 do
  for x=31,179 do
    if mask:get(x,y) then
      local u,v=(x-105)/25,(y-89)/22
      local r=math.sqrt(u*u+v*v)
      local d=vein(x,y)
      local z=math.sqrt(math.max(0,1-r*r))
      local b=.42*sin(.5*x+.31*y)+.23*sin(.86*y-.72*x)
      local value=4.2+1.7*z-1.6*u-3.5*v+b
      if r>.95 then value=6.5-v*2 end
      if (u+.33)^2+(v+.45)^2<.041 then value=value+1.3 end
      local paper=1.35+2.7*math.max(0,2-r)+.4*b
      if y<56 and (x<87 or x>136) then paper=paper+.85 end
      tissue[#tissue+1]={x,y,r,d,value,paper}
    end
  end
end
mask:clear()

local function lantern(c,dx,pulse)
  for _,p in ipairs(tissue) do
    local x,y,r,d,value,paper=table.unpack(p)
    local colour
    if r<=1 then
      colour="fire"..clamp(value+pulse+(d<.085 and 2.2 or 0),11)
    elseif d<.142 then
      colour="web"..clamp(2+sin(x*.15-y*.16)*.8+(r<1.6 and 1 or 0)-d*4,4)
    else
      colour="paper"..clamp(paper+pulse*math.max(0,2.1-r),7)
    end
    c:px(x+dx,y,colour)
  end
  -- Widest folds face the moonlight. Warm dark lines on their far edges
  -- turn the lobes away from each other.
  for i,path in ipairs(paths) do
    local side=({-1,-1,1,1,1,-1,1})[i]
    for step,p in ipairs(path) do
      local j=step/3
      local x,y=p[1]+dx,p[2]
      local w=(i==4 or i==5) and 5 or 2
      if i==7 then w=1 end
      local light=5.5+sin(j*.145+i)+.4*cos(j*.32)
      if j<24 or i==1 or i==3 then light=light+1 end
      if w>2 then
        local fold=round(w*sin(pi*j/129)^.7*(.7+.3*sin(j*.08)))
        c:line(x-w*side*.2,y,x-fold*side,y,"paper"..clamp(light,7))
      end
      if w>1 then c:px(x+side,y,"husk"..clamp(light-2.8,8)) end
      c:px(x,y,"husk"..clamp(light,8))
      if w>1 then c:px(x-side,y,"husk"..clamp(light-1.4,8)) end
    end
  end
  c:path({{100+dx,150},{99+dx,156},{97+dx,160},{92+dx,163}},"husk5")
  c:path({{99+dx,150},{98+dx,156},{96+dx,160},{92+dx,162}},"husk7")
  c:poly({{107+dx,34},{114+dx,34},{117+dx,40},{123+dx,42},{112+dx,42},{109+dx,39},{99+dx,44}},"leaf4")
  c:path({{108+dx,30},{108+dx,37},{103+dx,41}},"leaf7")
  c:path({{110+dx,34},{112+dx,39},{117+dx,41}},"leaf6")
end

for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("Lantern",f):clear()
  local t=(f-1)*pi/6
  reed(c,round(2*sin(t)))
  lantern(c,round(3*sin(t-.45)),.86*sin(t+1))
end
s:tag("Loop",1,12)
return s

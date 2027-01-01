-- Windward cape. A scarf pulled between the two rails of an old sail needle.
local p={table.unpack((require("palette")))}
local function ramp(name,colors)
  local r={}
  for i,v in ipairs(colors) do
    r[i]=name..i
    p[#p+1]={r[i],"#"..v}
  end
  return r
end
local steel=ramp("steel",{"201929","312a37","45404a","5c5760","787277","9b9490","c9b9a8","ffe0b0","fff7de"})
local red=ramp("silk",{"571e34","782338","9d2a39","b93838","d54139","ec503c","fb6747","ff8656","ffac71","ffdfa3"})
local s=px.sprite{w=610,h=250,frames=12,palette=p}
local abs,sqrt,sin,cos=math.abs,math.sqrt,math.sin,math.cos
local min,max=math.min,math.max
local function round(x) return math.floor(x+.5) end
local function tone(r,l) return r[min(#r,max(1,round(l)))] end

-- Cut away the eye and bevel both edges. Store the two sides separately
-- so the scarf can slip under the near rim without masking the opening.
local back,front={},{}
for y=1,249 do
  for x=32,177 do
    local u=.913*(x-131)+.408*(y-60)
    local v=.913*(y-60)-.408*(x-131)
    local w=24*sqrt(max(0,1-(v/61)^2))
    if v>47 then w=max(0,15.3*(1-(v-47)/166))^1.01 end
    local d=w-abs(u)
    local hole=sqrt((u/13)^2+((v+1)/47)^2)
    if d>=0 and hole>=1 then
      local inner=(hole-1)*(13+26*(v/48)^6)
      local t=u/w
      local l=3.6-1.6*t
      if v<45 then l=4.2-1.8*t-.018*v end
      if d<3 then l=u<0 and 4 or 2 end
      if inner<4 then l=u<0 and 2 or 4 end
      if abs(d-3.5)<.95 and u<0 or abs(inner-4)<.9 and u>0 then l=7 end
      if v>44 then
        local ridge=abs(t-.23)
        l=3.5+1.1*t
        if ridge<.27 then l=5 end
        if ridge<.10 then l=7 end
        if abs(t+.5)<.17 then l=2.2 end
        if abs(t+.8)<.09 then l=5 end
        if d<2 then l=u<0 and 3 or 2 end
      end
      if v< -44 and abs(u+7)<8 then l=l+2 end
      if v>42 and v<54 and inner<6 then l=l+3 end
      if v>48 and v<59 and abs(t-.21)<.34 then l=l+2 end
      local grain=sin(u*1.83+v*.17)+cos(v*.46+u*.88)+sin(v*.91-u*.4)
      l=l+grain*.38+.45*sin(v*.14+u*.17)
      local color=tone(steel,l)
      if grain>2.15 then color=l>4 and "brass_l" or "leather" end
      if d<1.2 or inner<1.2 then color="outline" end
      local part=u<0 and front or back
      part[#part+1]={x,y,color}
    end
  end
end
local function metal(c,part)
  for _,pt in ipairs(part) do c:px(pt[1],pt[2],pt[3]) end
end

-- Stations describe the two selvedges and the turn towards the sun.
local function curve(a,b,c,d,t)
  return b+.5*t*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*(b-c)+d-a)))
end
local function scarf(c,phase,path,face)
  for i=1,#path-1 do
    local a,b=path[max(i-1,1)],path[i]
    local e,g=path[i+1],path[min(#path,i+2)]
    for x=b[1],e[1]-1 do
      local t=(x-b[1])/(e[1]-b[1])
      local function at(j) return curve(a[j],b[j],e[j],g[j],t) end
      local amp=max(0,(x-155)/455)^1.6
      local wind=phase-x*.039
      local gust=amp*(8*sin(wind)+2*sin(phase*2-x*.083))
      local top=at(2)+gust
      local bottom=at(3)+gust+amp*3*cos(wind-.9)
      local sun=at(4)
      local lo,hi=round(top),max(round(top),round(bottom))
      for y=lo,hi do
        local h=(y-top)/max(1,bottom-top)
        local fold=sin(10*h+.023*x+sin(.046*x)*1.3)
        local l=sun-1.75*h+.52*fold+.36*cos(23*h+.07*x)
        if h<.13 then l=l+1 end
        if h>.84 then l=l-.65 end
        if h>.94 then l=l+.9 end
        if x<140 then l=l-max(0,1.9-abs(x-108)*.12) end
        local line=y==lo or y==hi
        if line then l=sun-3.9 end
        if hi-lo>10 and (y==lo+2 or y==hi-2) and x%8<4 then l=sun+2 end
        if face then
          -- A stitched golden repair turns with the leading fold.
          local u=x+16*h-295
          local v=h-.53-.017*u
          local edge=min(10-abs(u),(.205-abs(v))*62)
          if edge>0 then
            l=8.5+.55*fold+v*2
            if edge<1.5 then l=4 end
            if edge<2.5 and (x+y)%5<2 then l=10 end
            if u< -6 then l=l-.9 end
          elseif edge>-1 then l=l-2 end
        end
        c:px(x,y,tone(red,l))
      end
    end
  end
end
local stream={
  {382,37,48,4},{417,27,42,5},{449,17,29,4},{472,8,15,6},
  {486,7,10,8},{502,13,19,5},{529,10,15,7},{556,14,17,5},
  {574,13,19,7},{585,20,31,5},{586,28,33,4}
}
local tail={
  {369,23,43,5},{407,25,48,4},{439,35,59,3},{468,49,78,4},
  {494,55,80,7},{515,44,68,8},{541,33,47,7},{576,27,42,5},
  {589,24,30,6},{601,21,24,8},{608,16,16,6}
}
local underside={
  {128,61,73,3},{182,51,70,3},{219,50,90,3},{263,30,103,4},
  {312,16,76,5},{360,21,41,4}
}
local face={
  {1,40,58,4},{24,45,79,6},{67,49,82,4},{104,46,87,4},
  {141,36,73,6},{178,34,69,7},{204,40,77,7},{241,59,97,8},
  {268,63,103,7},{293,39,100,5},{321,20,87,5},{354,12,69,6},
  {384,15,51,6},{412,24,46,8},{445,34,50,8},{467,46,58,7},
  {480,61,62,5}
}
for f=0,11 do
  local c=s:cel("sail",f+1)
  local phase=math.pi*f/6
  metal(c,back)
  scarf(c,phase,stream)
  scarf(c,phase,tail)
  scarf(c,phase,underside)
  scarf(c,phase,face,true)
  metal(c,front)
  s:duration(f+1,200)
end
s:tag("Loop",1,12)
return s

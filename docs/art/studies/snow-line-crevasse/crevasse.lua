-- Snow Line, side elevation. A 640 x 118 snow bridge lit through from below.
local p={table.unpack((require("palette")))}
local function ramp(name,colours)
  local r={}
  for i,hex in ipairs(colours) do
    r[i]=name..i
    p[#p+1]={r[i],"#"..hex}
  end
  return function(v) return r[math.max(1,math.min(#r,math.floor(v+.5)))] end
end
local ice=ramp("glacier",{"10204a","122e60","193e7c","225091","28659f","2881b4",
  "229dc5","29bbd6","43dce6","83f3ed","c4fff2","fffed7"})
local snow=ramp("snow",{"4d65a2","7189c5","9bafe6","c4cdf3","e4e6ff","fff5f5","fffef1"})
local s=px.sprite{w=640,h=118,palette=p}
local c=s:cel("terrain",1)
local sin,abs,floor=math.sin,math.abs,math.floor
local function ridge(points)
  local a={}
  for i=2,#points do
    local x,y=table.unpack(points[i-1])
    local X,Y=table.unpack(points[i])
    for u=x,X do a[u]=floor(y+(Y-y)*(u-x)/(X-x)+.5) end
  end
  return a
end
local edge=ridge{{0,228},{144,150},{169,117},{180,87},{196,71},{220,68},
  {241,57},{268,53},{291,40},{305,43},{328,39},{344,44},{369,40},
  {388,48},{414,52},{421,61},{445,66},{451,82},{461,86},{470,117},{639,235}}
local fault=ridge{{0,82},{34,75},{62,90},{90,71},{136,58},{156,47},{188,44},
  {215,31},{390,30},{433,51},{488,66},{524,55},{543,78},{599,91},{620,89},{639,82}}
-- Slanted blue prisms. A second plane crosses the first along a broken fault.
for x=0,639 do
  for y=16,math.min(117,edge[x]) do
    local depth=edge[x]-y
    local seam=fault[x]-y
    local u=x+y*(seam<0 and .34 or .57)+floor(2*sin(y*.19+x*.11))
    local v=x+y*1.7
    local grain=sin(u*math.pi/16)+.56*sin(u*math.pi/5)+.28*sin(v*math.pi/8)
    local facet=sin(u*math.pi/40)+.7*sin(v*math.pi/32)
    local glow=math.max(0,1-abs(x-320)/219)
    local value=3.25+grain*.65+facet*.64+glow*5.15
       +math.max(0,1-depth/27)*2.1-math.max(0,33-y)*.34
    if seam<=0 then value=value-1.25 end
    if seam>=0 and seam<5+grain*3 then value=value+1.6 end
    if seam==0 or depth==0 then value=value+1.8 end
    if depth<2 and grain>.4 then value=value+1.8 end
    c:px(x,y,ice(value))
  end
end
local function shard(col,...)
  local t={...}
  local points={}
  for i=1,#t,2 do points[#points+1]={t[i],t[i+1]} end
  c:poly(points,ice(col))
end
shard(5,6,117,34,96,79,80,54,93,42,117)
shard(4,34,96,58,98,79,80,43,94)
shard(6,89,71,120,31,104,61,132,52)
shard(7,89,71,104,61,113,62)
shard(6,124,117,167,92,193,73,170,102)
shard(8,153,100,191,74,179,87)
shard(8,221,66,253,36,241,56)
shard(10,233,60,269,43,260,53)
shard(6,470,117,471,86,494,55,487,85)
shard(8,471,86,494,55,478,85)
shard(5,517,117,540,95,611,76,571,95)
shard(6,540,95,581,80,566,90)
shard(5,544,77,557,38,558,56,577,44)
-- Frozen drips in staggered families, from the hairline cracks and underside.
local function drip(x,y,w,h,light)
  for t=0,h do
    local r=floor(w*(1-t/h)^1.22)
    local a=x+floor((t/h)*1.6)
    for d=-r,r do
      local v=light+3*t/h+sin(x+t*.38+d*.6)*.8
      if d==-r then v=v+3.1 elseif d==r then v=v-1
      elseif d<0 then v=v-1.2 elseif d==1 then v=v+2.7 end
      c:px(a+d,y+t,ice(v))
    end
  end
end
for _,group in ipairs{{48,25,5,39,4},{110,64,3,18,5},{184,25,6,41,6},
  {250,52,3,19,8},{409,25,6,38,6},{450,72,3,21,7},{532,25,7,48,4},{600,25,4,22,4}} do
  local x,y,w,h,l=table.unpack(group)
  for _,q in ipairs{{-2,.48},{-1,.32},{1,.67},{2,.25},{3,.39}} do
    drip(x+q[1]*w,y,w//2,floor(h*q[2]),l)
  end
  drip(x,y,w,h,l+1)
end
-- Wind-packed drifts, level tread at row 14 and a scalloped blue shadow.
for x=0,639 do
  local a=x*math.pi/320
  local wave=sin(a*11)+.6*sin(a*37)+.33*sin(a*94)
  local top=8-floor(wave+1.7*sin(a*4))
  local foot=22+floor(wave+sin(a*18)+.6*sin(a*152))
  for y=math.min(10,top),foot+2 do
    local fleck=sin(a*27+y*.81)+.62*sin(a*64-y*.71)+.31*sin(a*183)
    local v=6.3+fleck*.55
    if y<14 then v=5.1+fleck*.48 end
    if y==top or y==14 then v=7 end
    if y>=17 then v=4.8+.65*fleck+.55*wave-(y-17)*.44 end
    c:px(x,y,y>foot and ice(4.5+fleck-(y-foot)) or snow(v))
  end
end
-- Meet the first column exactly at the repeat.
for y=0,117 do c:px(639,y,c:get(0,y)) end
return s

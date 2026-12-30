-- Flood Line, 156 x 46. A wind eddy strips fine grit from the sunlit trail.
local p={table.unpack((require("palette")))}
for _,v in ipairs({{"buff","#ffcc74"},{"sand","#ffe59c"},{"sun","#fff3ba"}}) do
  local name,rgb=table.unpack(v)
  for i=1,16 do
    p[#p+1]={name..i,rgb..string.format("%02x",i*15)}
  end
end
local s=px.sprite{w=156,h=46,palette=p,frames=1}
local function round(x) return math.floor(x+.5) end

-- Starting x, drift, lift, width, thickness, tilt and opacity.
-- The front folds back over a longer low streamer.
local curls={
  {13,10,5,21,3,-.05,4}, {21,11,10,18,4,-.17,5},
  {26,11,16,11,5,-.4,4}, {32,11,21,6,3,.1,3},
  {28,11,24,8,2,.19,3}, {10,11,22,4,1,-.25,2},
  {11,9,13,16,2,-.23,3}, {21,12,7,13,2,-.11,3},
  {8,8,4,13,2,-.08,3}
}
-- Grit follows separate arcs. Smaller motes carry farther.
local grains={
  {5,9,5,1},{9,9,8,2},{10,8,6,1},{12,10,13,1},{11,10,16,2},
  {22,9,14,1},{21,10,21,1},{18,11,22,2},{15,11,25,1},
  {13,10,28,1},{24,10,33,1},{22,11,29,1},{30,11,25,2},
  {34,11,23,1},{36,11,18,1},{33,12,12,1},{31,11,8,2},
  {25,12,6,1},{12,12,4,2},{6,11,6,1},{19,8,3,1}
}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("dust",f)
  local t=f-1
  local rise=math.sin(math.pi*t/11)
  local fade=rise^.8
  local spread=.42+.075*t
  for _,v in ipairs(curls) do
    local x,dx,h,w,r,k,a=table.unpack(v)
    local cx=round(x+dx*t)
    local cy=round(43-h*rise)
    local width=round(w*spread)
    for i=-width,width do
      local weight=1-(i/width)^2
      local thick=round(r*spread*weight)
      local y=cy+round(i*k)
      for j=-thick,thick do
        local tone=round(a*fade*weight*(1-.5*math.abs(j)/(thick+1)))
        if tone>0 and y+j<=44 then
          c:px(cx+i,y+j,(j<0 and "sand" or "buff")..tone)
        end
      end
    end
  end
  for i,g in ipairs(grains) do
    local x,dx,h,n=table.unpack(g)
    local light=round(fade*(10+5*math.sin(i+t)))
    if light>0 then
      local u=round(x+t*dx+2*math.sin(t*.6+i))
      local y=round(44-rise*(h+2*math.cos(t*.8+i)))
      c:px(u,y,"sun"..light)
      if n==2 then c:px(u+1,y,"buff"..light) end
    end
  end
end
s:tag("Loop",1,12)
return s

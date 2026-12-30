-- Silver Saddles. A 216 x 64 side view of the white grass behind the cliff lip.
local p={table.unpack((require("palette")))}
for i,v in ipairs({"#173831","#294826","#44601e","#668420","#94aa23",
  "#c8d533","#fff269","#787782","#b4a797","#dbccb0","#fff0d2","#fffef4"}) do
  p[#p+1]={"reed"..i,v}
end
local s=px.sprite{w=216,h=64,frames=1,palette=p}
local function round(x) return math.floor(x+.5) end
local function col(i) return "reed"..i end

-- Root, height to the tip, spread, rise of the silken head.
local bank={
  {7,23,21,10},{12,31,29,14},{16,29,34,11},{25,38,31,17},
  {32,48,36,19},{37,41,40,16},{42,52,44,19},{48,55,36,22},
  {56,50,45,17},{67,46,34,17},{72,44,43,15},{83,42,38,12},
  {93,36,32,14},{106,41,36,16},{112,46,44,17},{122,50,38,21},
  {129,47,45,17},{135,41,43,18},{144,36,40,13},{153,33,38,12},
  {163,25,30,11},{175,20,33,8}
}
local front={
  {5,18,24,9},{18,24,36,9},{27,32,29,16},{31,27,34,12},
  {40,35,41,14},{47,42,34,19},{53,36,44,14},{61,30,33,10},
  {69,36,38,16},{77,32,43,11},{86,25,36,10},{97,31,34,12},
  {105,27,42,10},{115,36,34,15},{121,32,41,12},{136,30,34,11},
  {145,24,37,8},{155,21,32,10},{171,15,28,8}
}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("plumes",f):clear()
  local function wind(x) return math.sin((f-1)*math.pi/6-x*.047) end
  local function leaves(step,height,light)
    for x=2,195,step do
      local size=math.min(1,x/26,(199-x)/33)
      local h=math.max(1,round((height+(x*13)%11)*size))
      local bend=round((5+x%12+wind(x)*2)*size)
      local prev=x
      for j=0,h do
        local t=j/h
        local u=x+round(bend*t*t)
        local k=math.min(7,math.max(1,light+round(3*t)+x%3-1))
        if t<.85 then c:line(u+1,63-j,u+3,63-j,col(math.max(1,k-2))) end
        c:line(prev,63-j,u,63-j,col(k))
        prev=u
      end
    end
  end
  local function reed(x,h,w,r)
    local sway=wind(x)*h/52
    local tx=x+w+round(4*sway)
    local ty=63-h+round(3*sway)
    local length=round(w*.59)
    local bx,by=tx-length,ty+r
    c:path({{x,63},{x+round((bx-x)*.35),round((63+by)/2)},{bx,by}},col(5))
    -- Long curved awns split off the upper edge. Keep shadows on the lower fringe.
    for j=0,length do
      local t=j/length
      local y=ty+round(r*(1-t)^1.8)
      local a=round(3.2*math.sin(math.pi*t^.75))
      local u=bx+j
      c:line(u,y-a,u,y+a,col(9))
      if a>0 then
        c:line(u,y-a,u,y+a-1,col(10))
        c:line(u,y-a,u,y,col(11))
        if t>.22 then c:px(u,y+1,col(11)) end
      end
      c:px(u,y-a,col(t<.18 and 10 or 12))
      if t>.55 then c:px(u,y,col(12)) end
      if j==5+x%4 or j==12+x%3 then
        c:line(u,y-a,u+4,y-a-3-x%2,col(12))
      end
    end
  end
  for x=4,193 do
    local depth=math.min(10+(x*7)%6,x-3,194-x)
    c:line(x,63-depth,x,63,col(1))
  end
  leaves(1,18,1)
  for _,v in ipairs(bank) do reed(table.unpack(v)) end
  leaves(4,17,2)
  for _,v in ipairs(front) do reed(table.unpack(v)) end
  leaves(3,5,2)
end
s:tag("Loop",1,12)
return s

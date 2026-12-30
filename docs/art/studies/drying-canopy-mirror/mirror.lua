-- Drying Canopy, the sea beyond the lookout.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"spark","#fff5b4"},{"white","#fffef4"},{"sun","#ffcb62"},{"amber","#d98e3e"},
  {"pool","#3f7ea9"},{"sea","#63a9d2"},{"sky","#99cdee"},{"mist","#c7e7f8"},
  {"cloud","#ebf6f7"},{"shade","#384767"}
}) do p[#p+1]=v end
local s=px.sprite{w=38,h=56,palette=p}
local c=s:cel("mirror",1)
-- Cast fork with two pivot pins.
for _,side in ipairs({1,-1}) do
  local function x(u) return side==1 and u or 37-u end
  local function fork(dx,dy,k)
    local pts={}
    for i,v in ipairs({{2,18},{2,25},{3,29},{6,34},{10,37},{15,39},{18,39}}) do
      pts[i]={x(v[1]+dx),v[2]+dy}
    end
    c:path(pts,k)
  end
  fork(0,0,"leather_d")
  fork(1,-1,"amber")
  fork(1,0,"brass_d")
  fork(2,-1,side==1 and "brass_l" or "spark")
  c:fill(2,18,34,3,"leather_d")
  c:ellipse(x(3),19,2,2,"brass_d",true)
  c:ellipse(x(3),18,2,1,"amber",true)
  c:line(x(3),17,x(4),18,"spark")
  c:px(x(3),20,"leather_d")
end
-- Rolled brass bezel, hot upper lip and shaded return.
local widths={4,7,9,10,11,12,12,13,13,14,14,14,15,15,15,15,15,15}
for y=2,36 do
  local r=widths[18-math.abs(y-19)]
  c:fill(19-r,y,2*r,1,"leather_d")
  c:fill(19-r,y,r,1,y<11 and "amber" or "brass_d")
  c:fill(19,y,r,1,y<23 and "sun" or "amber")
  if y<35 then
    c:fill(20-r,y,2*r-2,1,y<18 and "brass_l" or "sun")
    c:fill(17+r,y,2,1,y<18 and "spark" or "brass_l")
  end
end
c:ellipse(18,19,12,15,"leather_d",true)
c:ellipse(19,19,12,15,"leather_d",true)
c:line(15,2,22,2,"spark")
c:line(5,15,5,21,"amber")
c:path({{25,33},{28,30},{30,26}},"spark")

-- Turned pedestal and foot.
local function band(y,w)
  c:fill(19-w,y,2*w,1,"brass_d")
  c:fill(20-w,y,w,1,"amber")
  c:fill(19,y,w-1,1,"sun")
  c:fill(17+w,y,2,1,"spark")
  c:fill(19-w,y+1,w*2,1,"leather_d")
end
c:fill(16,37,6,16,"leather_d")
c:fill(17,38,5,14,"brass_d")
c:fill(19,38,3,14,"amber")
c:fill(20,38,1,14,"spark")
band(37,4)
band(41,5)
band(44,4)
band(50,4)
band(51,6)
band(53,8)
c:outline("outline")

-- Light passes over the glass and catches the right edge.
local aperture={3,5,6,7,8,9,9,10,10,10,11,11,11,11,11}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  c=s:cel("mirror",f)
  for y=5,33 do
    local w=aperture[15-math.abs(y-19)]
    for x=19-w,18+w do
      local k=y<8 and "pool" or y<12 and "sea" or y<16 and "sky" or
        y<21 and "mist" or y==21 and "cloud" or y<28 and "sea" or "pool"
      if (y==14 and x>21) or (y==15 and x>17) or (y==17 and x<15) then k="cloud" end
      if y>=22 then
        local d=math.abs(x-21+(y*3+f//3)%5-2)
        if d<3 and y%3~=0 then k="mist"
        elseif (x+y*5+f//4)%11<4 then k="sky" end
        if d<2 and y%2==1 then k="white" end
      end
      local beam=x+(y*2)//3-f*5+6
      if beam==0 or beam>=3 and beam<=5 then
        k=(k=="pool" or k=="sea") and "sky" or k=="sky" and "mist" or "white"
      end
      if x==19-w and y<24 then k="shade" end
      c:px(x,y,k)
    end
  end
  local r=({1,0,0,0,0,1,2,5,3,2,1,1})[f]
  if r>0 then
    c:line(30-r,10,30+r,10,"spark")
    c:line(30,10-r,30,10+r,"spark")
    c:ellipse(30,10,r//2,r//2,"white",true)
  end
end
s:tag("Loop",1,12)
return s

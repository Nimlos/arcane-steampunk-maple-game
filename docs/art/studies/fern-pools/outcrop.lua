-- Fern Pools, 66 x 29. Glasswater's slate wedges rise out of the pond
-- in a single broad crown. Only the wet stone reaches the contact row.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"crevice","#191a34"},{"wet","#282743"},{"pool","#363456"},
  {"slate","#494464"},{"rim","#625c78"},{"face","#86748a"},
  {"chip","#c39c90"},{"gleam","#f4d296"},{"blue","#485681"},
  {"root","#263127"},{"tuft","#454f21"},{"leaf","#707e1a"},
  {"bud","#a4b71a"},{"lime","#d5de22"},{"sun","#f9f050"},
  {"glint","#fffba0"}
}) do p[#p+1]=pair end
local s=px.sprite{w=66,h=29,frames=1,palette=p}
local c=s:cel("Slate",1)

-- Split the wedges along the same diagonal. Each has a broken west
-- face, a small top plane and a folded shadow at the foot.
local ramp={"crevice","wet","pool","slate","rim","face","chip","gleam"}
local function wedge(x,y,w,h,light)
  local left=x+w//4
  local crest=x+w//2
  local side=x+w-w//5
  local top=y-h
  local ledge=top+h//3
  local notch=crest-w//8
  local function tone(i) return ramp[math.min(8,math.max(1,light+i))] end
  c:poly({{x,y},{left,ledge},{crest,top},{side,top+2},{x+w,y}},"crevice")
  c:poly({{x+1,y-1},{left,ledge},{crest,top+1},{side-1,top+2},{x+w-1,y-1}},tone(-2))
  c:poly({{x+1,y-1},{left,ledge},{crest,top},{side-1,top+2},
          {notch,y-2},{x+2,y-1}},tone(0))
  c:poly({{left,ledge},{crest,top},{side,top+2},{crest,ledge+1}},tone(1))
  c:poly({{x+2,y-2},{left,ledge},{crest,ledge+1},{left,ledge+2}},tone(1))
  c:line(left,ledge,crest,top,tone(3))
  c:line(left,ledge,left-2,ledge+3,tone(2))
  c:line(notch,y-2,side-1,top+3,tone(-1))
  c:fill(crest+1,top+1,2,1,tone(2))
  if h>=12 then
    c:line(crest,ledge+1,crest-3,ledge+4,tone(-2))
    c:line(crest-3,ledge+4,crest-3,ledge+6,tone(-1))
    c:fill(crest-5,ledge+4,2,1,tone(1))
    c:fill(side-1,y-4,2,1,tone(-1))
    c:px(side-2,y-3,tone(0))
    c:line(x+3,y-3,left,y-4,tone(-1))
  end
end
wedge(15,28,44,25,3)
wedge(30,28,33,20,3)
wedge(3,28,36,23,5)
wedge(17,28,33,22,4)
wedge(45,28,20,12,3)
wedge(0,28,17,10,5)
wedge(11,28,13,7,4)
wedge(30,28,20,10,3)
for _,v in ipairs({{2,25,4},{8,27,3},{17,26,2},{24,27,5},
                   {33,25,3},{41,27,2},{51,26,5},{59,27,2}}) do
  c:fill(v[1],v[2],v[3],1,"blue")
end

-- Ragged moss cushions curl over the fissures in the lit top plane.
local greens={"root","tuft","leaf","bud","lime","sun","glint"}
local function moss(x,y,r,k)
  local function tone(i) return greens[math.min(7,math.max(1,k+i))] end
  c:ellipse(x,y+1,r,r-1,"root",true)
  c:ellipse(x,y,r,r-1,tone(-2),true)
  c:ellipse(x-1,y-1,r-1,r-2,tone(-1),true)
  c:line(x-r,y-1,x-1,y-r+1,tone(1))
  c:fill(x-1,y-r+1,r-1,1,tone(0))
  c:px(x-1,y-r,tone(2))
  c:px(x-1,y,tone(0))
  c:px(x+1,y+1,tone(-1))
  if r>=3 then
    c:line(x+1,y+2,x+1,y+r+1,"root")
    c:fill(x,y+1,1,r,tone(-2))
    c:px(x,y+2,tone(-1))
  end
end
for _,v in ipairs({
  {56,15,2,3},{53,12,3,3},{49,10,3,4},{45,8,4,4},
  {42,6,3,4},{38,6,4,4},{34,4,3,5},{30,5,4,6},
  {26,5,3,6},{22,6,3,6},{19,7,3,5},{15,9,3,6},
  {11,12,2,5},{9,14,2,5},{17,10,2,4},{21,9,2,5},
  {23,11,3,4},{27,9,2,5},{31,8,2,4},{36,9,3,3},
  {39,11,2,4},{47,12,2,3},{51,13,2,3},{8,19,2,4},
  {10,18,2,3},{39,19,2,3},{43,20,2,3}
}) do moss(table.unpack(v)) end
return s

-- Fern Pools, 64 x 55. Five trailing tufts on the sunward side of a limb.
-- The alternating leaflets and cushion roots grow from the grotto vines.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#182837","#243f32","#445921","#708121",
                     "#a4b71a","#d6dc23","#f8ef48","#fffba0"}) do
  p[#p+1]={"moss"..i,hex}
end
local s=px.sprite{w=64,h=55,frames=1,palette=p}
local c=s:cel("Tassels",1)
local function tone(k) return "moss"..math.max(1,math.min(8,k)) end
local function round(x) return math.floor(x+.5) end
local function vine(x,y,tip,light)
  local function stem(i)
    return x+round(math.sin((i+x)*.27)*.73)
  end
  for i=y,tip do
    local a=stem(i)
    c:line(a,i,stem(i+1),i+1,tone(light-2))
    if (i+x)%5<3 then c:px(a-1,i,tone(light)) end
  end
  local side=x%2==0 and 1 or -1
  for i=y,tip-3,3 do
    local a=stem(i)
    local k=light+((i+x)%4==1 and 1 or 0)
    local w=(tip-i>9 and (i+x)%5~=0) and 2 or 1
    c:line(a,i,a+side*w,i+2,tone(k-1))
    c:line(a+side*w,i+2,a+side*w,i+4,tone(k-2))
    c:line(a+side,i+1,a+side,i+3,tone(k))
    c:px(a+side,i+1,tone(k+(side<0 and 2 or 1)))
    side=-side
  end
  c:px(stem(tip),tip,tone(light+1))
end
for _,v in ipairs({
  {4,9,16,3},{10,8,22,3},{7,8,27,5},
  {16,7,30,3},{26,6,36,4},{19,6,41,4},{23,6,52,6},
  {32,6,16,3},{35,5,24,5},
  {40,4,27,3},{48,4,31,3},{44,5,39,5},
  {55,6,18,3},{58,7,25,5},{61,7,15,3}
}) do vine(table.unpack(v)) end

-- Broken ledges of moss with dark undersides over the vine attachments.
for _,v in ipairs({
  {3,10,2},{6,9,3},{9,9,3},{12,10,2},{15,8,3},{18,7,3},
  {21,6,3},{24,7,3},{26,6,3},{29,7,2},{32,7,2},{35,6,3},
  {38,5,2},{41,5,3},{44,4,3},{47,5,3},{50,6,2},{53,7,2},
  {56,6,3},{59,7,3},{61,8,2}
}) do
  local x,y,r=table.unpack(v)
  local k=4+(x*7+y)%3
  c:circle(x,y+1,r,tone(2),true)
  c:circle(x-1,y,r-1,tone(k-1),true)
  c:line(x-r,y-1,x-1,y-r,tone(k+1))
  c:line(x-1,y-r,x+1,y-r+1,tone(k))
  c:px(x-1,y-r,tone(k+2))
  c:px(x-1,y,tone(k))
  c:line(x+1,y,x,y+2,tone(k-2))
end
return s

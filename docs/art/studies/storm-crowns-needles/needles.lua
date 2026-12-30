-- Storm Crowns, side view. Winter pine laid east by the gale, 186 x 62.
local p={table.unpack((require("palette")))}
for _,q in ipairs({
  {"night","#131b27"},{"deep","#17282c"},{"fir","#223836"},
  {"pine","#305046"},{"wax","#476454"},{"bud","#75794e"},
  {"ice","#7487ba"},{"blue","#99afe0"},{"snow","#c3d1f4"},
  {"sun","#eaeeff"},{"rim","#fff7e6"}
}) do p[#p+1]=q end
local s=px.sprite{w=186,h=62,palette=p}
local c=s:cel("structures",1)
local function shape(col,...)
  local a,t={...},{}
  for i=1,#a,2 do t[#t+1]={a[i],a[i+1]} end
  c:poly(t,col)
end
shape("night",7,48,38,25,74,14,100,16,130,29,174,25,148,42,126,47,
  107,45,91,51,70,43,48,46,22,55)
shape("hair_d",21,53,60,35,86,32,118,43,147,44,156,40,148,46,117,46,
  85,36,61,38)
c:path({{29,49},{60,35},{75,34},{89,35},{108,41}},"hair_l")
c:path({{112,44},{125,48},{138,49},{145,47}},"hair")
-- Fans spread below their stems. Each narrow blade has a broken waxy edge.
local ramp={"night","deep","fir","pine","wax","bud"}
local function fan(x,y,dx,dy,w,v)
  local len=math.sqrt(dx*dx+dy*dy)
  local function at(t,d)
    return {math.floor(x+dx*t-d*dy/len+.5),math.floor(y+dy*t+d*dx/len+.5)}
  end
  c:poly({at(0,0),at(.37,-w),at(.85,-w*.65),at(1,0),at(.68,w),at(.24,w)},ramp[v])
  for i=-4,4 do
    local d=w*i/4
    local tip=1.09-.02*i*i+.035*((x+7*i)%5)
    local shade=v+(x+i*7)%3
    c:poly({at(.08,d*.28),at(.5,d-2),at(tip,d*1.35),at(.52,d+1)},ramp[shade])
    if i%2==0 then c:path({at(.42,d-1),at(tip-.09,d*1.3)},ramp[shade+1]) end
  end
end
for _,a in ipairs({
  {80,29,18,21,6,1},{98,26,29,19,7,1},{61,25,-20,22,6,1},
  {124,34,32,5,6,1},{33,34,-25,19,5,1},{147,30,28,-9,4,2},
  {123,26,34,7,6,2},{131,29,19,12,4,2},{88,16,31,20,7,2},
  {71,17,-8,22,7,2},{42,24,-20,21,6,2},{34,27,-26,16,5,2},
  {58,20,-21,18,6,3},{75,16,-14,19,5,3},{82,17,5,22,6,2},
  {87,18,21,15,5,3},{117,24,17,9,4,3}
}) do fan(table.unpack(a)) end
-- The lee drift curls back up at the tip.
shape("blue",89,18,110,15,125,18,138,22,150,22,169,16,178,16,184,19,
  171,19,160,24,144,28,133,26,137,30,122,26,109,27,105,24)
shape("snow",98,17,111,14,122,16,142,22,153,21,168,16,178,15,184,18,
  169,17,151,25,137,24,118,20,125,24,102,22)
c:path({{111,14},{123,16},{140,21},{152,21},{169,16},{178,15},{184,18}},"sun")
shape("sun",108,14,119,14,133,19,123,18,116,16)
-- Heavy snow over the fork, with a folded shadow at the lower edge.
shape("ice",5,43,21,30,41,20,67,10,89,11,101,16,122,30,113,29,115,33,
  98,25,92,26,85,23,76,23,66,29,67,25,52,30,45,29,33,34,27,39,26,36)
shape("blue",5,41,24,26,44,18,61,8,79,6,94,10,119,27,109,26,112,30,
  97,23,86,21,75,22,67,27,70,22,53,28,56,24,40,28,30,34,31,31)
shape("snow",11,36,22,26,39,19,46,18,61,8,74,5,88,7,106,16,120,27,
  106,23,98,19,103,23,86,18,78,18,66,22,72,17,58,18,45,25,49,21,32,26)
shape("sun",35,21,49,15,61,8,73,4,87,6,103,13,116,23,103,17,88,13,93,16,
  79,11,61,13,68,9,55,14)
shape("rim",62,8,73,4,86,5,97,10,81,7,76,8,76,6)
c:path({{17,30},{26,24},{38,20},{45,19}},"sun")
c:path({{53,23},{59,20},{65,20}},"snow")
c:path({{80,15},{87,15},{94,18}},"snow")
return s

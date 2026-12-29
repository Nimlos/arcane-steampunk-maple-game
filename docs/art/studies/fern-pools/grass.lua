-- Fern Pools, 640 x 17. Patches of young grass behind the walkable lip.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#083e38","#19632f","#55921d","#95bf1c",
                     "#cbdf20","#f1f431","#fff96c","#ffffb3"}) do
  p[#p+1]={"grass"..i,hex}
end
local s=px.sprite{w=640,h=17,frames=1,palette=p}
local c=s:cel("New grass",1)
local function round(x) return math.floor(x+.5) end
local function blade(x,h,bend,sun)
  -- A wide folded base narrows to a single sunlit pixel at the tip.
  local last=x
  for i=0,h do
    local t=i/h
    local u=x+round(bend*t*t)
    local y=16-i
    local k=math.min(8,math.max(1,round(1+sun+5*t)))
    if i<h-1 then c:px(u+1,y,"grass"..math.max(1,k-3)) end
    c:line(last,y,u,y,"grass"..k)
    last=u
  end
end

-- Root, length, lean, exposure. The shelter keeps the short turf in shade.
for _,v in ipairs({
  {4,6,1,0},{9,7,-1,1},{14,5,0,0},{22,6,1,1},{29,5,0,0},
  {42,6,1,1},{48,5,0,0},{58,5,-1,1},{74,4,0,0},{92,5,1,1},
  {108,6,0,0},{113,8,2,1},{118,7,1,2},{125,5,-1,1},
  {136,7,1,1},{141,6,1,1},{147,5,0,0},{156,8,-2,1},{160,9,0,1},
  {165,7,1,2},{171,6,2,1},{184,5,0,1},{191,6,-1,2},
  {204,7,1,0},{208,9,0,1},{212,7,-1,2},{221,6,2,1},{233,5,-1,0},
  {244,7,0,1},{249,9,1,2},{253,8,2,1},{259,6,1,1},{264,5,0,0},
  {278,8,2,1},{284,6,2,1},{293,5,0,1},{304,6,-1,1},{309,8,1,2},
  {314,7,2,1},{318,10,2,1},{324,7,0,0},{329,6,-1,1},{335,5,1,1},
  {347,7,1,2},{352,6,0,1},{363,5,1,1},{374,6,-1,2},{381,5,0,1},
  {399,5,1,1},{410,6,1,2},{415,5,1,1},{428,5,-1,1},
  {439,7,1,0},{444,8,2,2},{450,6,0,1},{460,7,-1,1},{465,9,1,2},
  {471,7,1,1},{476,6,2,0},{483,5,0,1},{493,7,1,1},{498,8,0,1},
  {503,6,-1,0},{513,5,1,1},{521,7,1,2},{526,6,2,1},{535,5,0,1},
  {553,5,-1,1},{562,6,1,1},{569,7,-1,0},{573,9,1,1},{578,7,2,2},
  {585,6,1,1},{598,5,0,0},{607,6,0,1},{612,8,2,1},{617,7,1,0},
  {628,7,-1,1},{634,9,1,2}
}) do
  local x,h,d,light=table.unpack(v)
  blade(x+1,h-1,2+d,light-1)
  blade(x-1,h-2,-2-x%2,light)
  blade(x,h,d,light)
  blade(x+2,round(h*.65),1+x%2,light)
  blade(x,round(h*.58),-1,light+1)
end
return s

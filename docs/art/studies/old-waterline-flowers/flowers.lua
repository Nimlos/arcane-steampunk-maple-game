-- Old Waterline, 66 x 68. Lupines and oat grass in evening light.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"d","#152e32"},{"g","#2e492f"},{"a","#586127"},{"m","#919328"},
  {"y","#d8bc46"},{"w","#ffe58a"},{"v","#4f427c"},{"b","#7766be"},
  {"l","#b894ed"},{"h","#f8ccea"},{"r","#cb6989"},{"t","#ffacaa"}
}) do p[#p+1]=v end
local s=px.sprite{w=66,h=68,duration=200,palette=p}
local function round(x) return math.floor(x+.5) end
for frame=1,12 do
  local c=s:cel("Flowers",frame)
  local phase=(frame-1)*math.pi/6
  local function stamp(x,y,dir,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do
        local k=row:sub(i,i)
        if k~="." then c:px(x+(i-1)*dir,y+j-1,k) end
      end
    end
  end
  -- Arching blades, folded lengthwise and tapering to a fine awn.
  local function grass(root,tip,top,seed)
    local sway=math.sin(phase-tip*.045)*(65-top)/19
    local prev=root
    for y=65,top,-1 do
      local u=(65-y)/(65-top)
      local x=round(root+(tip-root+sway)*u^2)
      c:line(prev,y,x,y,u<.33 and "g" or u<.66 and "a" or "m")
      if u<.8 then c:px(x-1,y,u<.46 and "d" or "a") end
      if u>.45 then c:px(x+1,y,u>.78 and "y" or "m") end
      prev=x
    end
    if seed then
      stamp(prev,top-5,tip>root and 1 or -1,{"..w",".yw",".y","my","m.w","yy","m"})
    end
  end
  for i=1,24 do
    local x=10+i*13%47
    grass(x,x+((i*7)%17-8),40+i*11%21,false)
  end
  grass(21,5,36,true)
  grass(31,35,26,true)
  grass(45,58,21,true)
  grass(47,62,43,false)

  local function leaf(x,y,dir)
    stamp(x,y,dir,{".......m","....amm","..gaaa","..ggg",".dg","d"})
    stamp(x,y+1,-dir,{"......aa","...gagg","..gggd",".gdd","dd"})
  end
  local function stalk(root,tip,top,n,delay,pink)
    local bend=math.sin(phase-delay)*(65-top)/22
    local function pos(y)
      local t=(65-y)/(65-top)
      return round(root+(tip-root)*t+bend*t*t)
    end
    for y=65,top+1,-1 do
      local x=pos(y)
      c:px(x-1,y,"d")
      c:px(x,y,y>42 and "g" or "a")
      if y<39 and y%8<4 then c:px(x+1,y,"m") end
    end
    leaf(pos(top+4*n+5),top+4*n,1)
    leaf(pos(51),46,-1)
    stamp(pos(top),top,1,{"w","th","r"})
    for j=1,n do
      local y=top+j*4
      local dir=j%2==0 and 1 or -1
      local x=pos(y)
      if pink then
        stamp(x,y-2,dir,{".th","rrt","vr"})
      elseif j<3 then
        stamp(x,y-2,dir,{".h","blh","vb"})
      else
        stamp(x,y-3,dir,{"..lh",".blhl","vblb",".vv"})
        stamp(x,y-1,-dir,{".l","bbl","vv"})
      end
    end
  end
  stalk(21,15,21,5,.3,false)
  stalk(38,40,17,4,1.3,true)
  stalk(34,26,6,7,.8,false)
  stalk(39,49,26,5,1.9,false)
  stalk(22,9,38,3,.1,true)
  for i=1,10 do leaf(12+i*13%42,50+i*3%10,i%2==0 and 1 or -1) end
  grass(17,12,52,false)
  grass(27,20,47,false)
  grass(32,38,46,true)
  grass(48,55,51,false)
end
s:tag("Loop",1,12)
return s

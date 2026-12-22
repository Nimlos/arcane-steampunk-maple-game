-- Hollow Sluice. The brass escapement sits inside the sun bezel on the
-- west face of the shutter. Register at (472,0) on the iris plane.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"gleam","#fff2b0"},{"gold","#f8be68"},{"amber","#d78f4c"},
  {"rust","#9e6541"},{"umber","#694843"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=112,h=64,frames=48,palette=palette}
local cx,cy=56,23
local pi=math.pi

-- The anchor rocks from one pallet to the other, releasing half a tooth
-- every six frames. Four spokes repeat after the half turn.
local release={0,0,0,.24,.77,1}
local swing={-1,-1,-1,0,1,1}
local function wheel(c,f,shine)
  local beat=f//6
  local pose=f%6+1
  local phase=((beat+release[pose])%4)*pi/8
  local anchor=swing[pose]*(beat%2==0 and 1 or -1)
  for y=-8,8 do
    for x=-8,8 do
      local radius=math.sqrt(x*x+y*y)
      if radius<=8 then
        local angle=math.atan(y,x)-phase
        local tooth=(angle*4/pi+.5)%1
        local spoke=math.abs(math.sin(angle*2))*radius<2.15
        local color="umber"
        if radius<3.25 or spoke or radius>=6 and (radius<6.55 or tooth<.46) then
          color=x+y<=2 and "gold" or "amber"
          if radius>=7 and x+y>4 then color="rust" end
          if math.abs(x+y*.4-shine)<1.9 then color="gleam" end
        end
        c:px(cx+x,cy+y,color)
      end
    end
  end
  for side=-1,1,2 do
    local x,y=cx+5*side,cy-6+side*anchor
    c:line(cx,cy-9,x,y,"umber")
    c:line(cx,cy-10,x,y-1,"gold")
    c:line(x,y,x,y+1,"amber")
  end
  c:circle(cx-1,cy-1,2,"gold",true)
  c:fill(cx-3,cy-3,3,3,"gleam")
  c:px(cx-3,cy-3,"gold")
end

s:tag("Crown",1,48)
for f=0,47 do
  local c=s:cel("brass",f+1)
  -- A narrow reflection tracks the existing 121 px brass inlay.
  local shine=(f-23)*4
  for x=-55,55 do
    local y=144-math.floor(math.sqrt(121^2-x*x)+.5)
    local d=math.abs(x+(y-cy)*.4-shine)
    if math.abs(x)>9 and d<6 then c:px(cx+x,y,"gleam") end
    if math.abs(x)>18 and math.abs(x)<37 and d<3 then c:px(cx+x,y+1,"gold") end
  end
  wheel(c,f,shine)
  s:duration(f+1,100)
end
return s

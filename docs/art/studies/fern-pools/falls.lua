-- Distant falls, after Hollow Sluice. The cliff lips are in camera coordinates.
local palette={table.unpack((require("palette")))}
for i,alpha in ipairs({"10","24","40","62","87","ab","ce","e8","ff"}) do
  palette[#palette+1]={"silk"..i,"#eaffff"..alpha}
  palette[#palette+1]={"haze"..i,"#a7e7ff"..alpha}
end
local s=px.sprite{w=142,h=110,palette=palette}

-- From left to right, the opacity of each thread. Zeroes leave slits of
-- shadow between the main curtain and the trickles clinging to the rock.
local falls={
  {464,85,115,{2,0,4,7,5,3,6,2,0,3,1,0,2}},
  {512,62,88, {3,0,5,6,4,2,7,4,2,6,3,0,2,1}},
  {490,107,146,{2,0,3,0,6,7,4,3,6,4,2,7,4,2,0,3,1}},
  {544,112,146,{3,0,4,6,3,2,7,4,1,0,3,0,2}},
}

local function cascade(c,t,span)
  local x,y,bed,ribs=table.unpack(span)
  x,y,bed=x-420,y-55,bed-55
  local a=x-#ribs//2
  -- Soft shelves of spray, with little wind-blown curls above the foot.
  for j=-4,4 do
    local rise=(t+j*.37)%1
    local u=x+3*j+math.floor(3*rise)
    local v=bed-1-j*j%3-math.floor(4*rise)
    c:ellipse(u,v,5,2+j*j%3,"haze1",true)
  end
  c:ellipse(x,bed-3,11,4,"silk2",true)
  c:ellipse(x,bed-2,7,2,"silk3",true)

  for i,tone in ipairs(ribs) do
    local u=a+i-1
    local edge=math.min(i-1,#ribs-i)
    local top=y+math.max(0,4-edge)+(tone==0 and 1 or 0)
    local h=bed-top-(7*i+x)%5
    if tone>0 then
      local phase=(t*2+(i*17%23)/23)%1
      local head=math.floor(h*phase*(.52+.48*phase))
      local len=1+math.floor(phase*(3+i%5))
      for j=0,h-1 do
        local v=tone
        if j==0 then v=9
        elseif j<2+i%4 then v=v+2
        elseif j<=head and j>=head-len then v=v+2 end
        -- Break up the ends of the streams in the rising mist.
        if j>h-10 then v=math.ceil(v*(h-j)/10) end
        c:px(u,top+j,(v<3 and "haze" or "silk")..math.min(v,9))
      end
    else
      c:px(u,top-1,"silk5")
      local f=(t*3+i*.31)%1
      local v=top+math.floor(h*f*f)
      c:fill(u,v,1,1+math.floor(3*f),"silk4")
    end
  end
end

for i=1,12 do
  if i>1 then s:dup_frame(1) end
  s:duration(i,200)
  local c=s:cel("falls",i):clear()
  for j,span in ipairs(falls) do cascade(c,(i-1)/12+j*.23,span) end
end
return s

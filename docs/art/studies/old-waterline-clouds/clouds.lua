-- Broken cloud in the last sunlight over the lake.
local palette={table.unpack((require("palette")))}
local shades={
  "6278c8","787fc9","8d86c8","a18ac6","b58ec2","c88fbc",
  "dd93b1","ee99a5","f8a397","ffb18e","ffc38f","ffd69b"
}
for i,v in ipairs(shades) do palette[#palette+1]={"cloud"..i,"#"..v} end
local s=px.sprite{w=960,h=104,palette=palette}
local c=s:layer("clouds")
local floor,sin=math.floor,math.sin
local function round(x) return floor(x+.5) end

-- Each stroke leans up at the leading edge. Stacked strokes share their
-- scalloped edges but break at different points in the light.
local function dab(x,y,w,h,tone)
  local phase=x*.37+y*.81
  for i=-w,w do
    local xx=x+i
    local v=i/w
    local bulge=math.sqrt(1-v*v)
    local curl=sin(i*.67+phase)+.37*sin(i*1.6-phase)
    local drift=-v*h*.46+sin(i*.28+phase)*h*.18
    local start=round(drift-bulge*(h+curl*h*.215))
    local finish=round(drift+bulge*(h*.62+curl*h*.17))
    if xx>=0 and xx<960 then
      for j=start,finish do
        local glint=sin(.31*i+j*.51+phase)+v*.84-j/h*.67
        local step=math.max(1,math.min(12,round(tone+glint*.71)))
        c:px(xx,y+j,"cloud"..step)
      end
    end
  end
end

-- Centre, half width, height, warmth. Loose strands above the posts.
local function paint(marks)
  for _,p in ipairs(marks) do dab(table.unpack(p)) end
end
paint{
  {8,36,13,3,2},{27,32,8,2,2},{61,26,34,5,2},{81,22,10,5,2},
  {99,23,13,3,3},{111,21,5,2,3},{120,31,9,2,2},{132,28,5,2,3},
  {149,42,4,1,3},{164,45,11,2,3},{185,43,17,5,3},{195,38,10,5,4},
  {183,40,9,3,3},{201,43,11,4,5},{210,38,9,2,4},{216,33,6,2,3},
  {227,36,3,1,4},{239,31,10,3,3},{254,29,4,1,3},
  {274,46,15,2,3},{297,54,22,4,4},{308,51,7,3,4},{326,50,5,1,5},
  {320,30,6,2,3},{333,31,7,2,3},{342,26,8,4,3},{355,25,11,6,4},
  {350,31,9,3,4},{362,27,9,3,5},{370,32,4,1,5},
  {377,38,12,4,6},{390,35,12,5,6},{397,30,8,5,7},{405,32,5,2,7},
  {383,40,9,3,8},{370,43,5,1,6},{404,47,8,2,6},{415,45,10,3,7},
  {433,37,4,1,4},{444,36,8,2,4},{459,33,4,1,4},
  {349,56,8,2,6},{359,58,8,3,8},{369,56,4,1,7},
  -- The high, backlit crest.
  {412,69,11,2,7},{426,65,7,2,7},{441,63,12,4,7},{447,58,8,5,8},
  {460,62,18,6,8},{473,54,10,6,9},{481,52,5,3,9},{468,56,8,2,10},
  {452,66,12,3,9},{470,63,10,4,10},{481,61,12,3,10},{493,59,5,2,11},
  {468,67,6,1,10},{478,65,6,1,11},{498,53,4,1,8},{510,57,9,3,9},
  {519,55,7,2,9},{530,48,7,2,7},{541,46,3,1,7},{550,45,2,1,6},
  {586,56,16,2,5},{611,52,13,4,6},{621,47,7,4,6},{636,52,15,4,6},
  {645,46,8,2,6},{665,54,3,1,5},{674,50,5,2,4},
  {693,28,9,2,3},{706,24,7,4,3},{725,25,14,2,3},{742,20,7,2,2},
  {736,29,6,2,4},{756,34,3,1,4},{765,31,5,1,3},
  {721,59,16,2,5},{741,56,12,5,5},{756,51,13,6,5},{764,47,6,3,5},
  {775,51,7,3,6},{766,55,9,2,6},{789,49,4,1,5},{803,47,7,2,4},
  {851,39,6,1,3},{875,36,14,3,3},{890,32,7,3,4},{893,39,8,2,4},
  {917,24,5,1,2},{942,22,11,3,2},{956,19,7,4,2}
}

-- Long shoals of cloud recede into flat slivers by the waterline.
local function bank(x,y,w,h,tone)
  dab(x,y,w,h,tone)
  local xx=x-w
  while xx<x+w do
    local r=5+((xx*17+y*23)%11)
    local rise=round(h*(.5+.55*sin(.15*xx+y)))
    dab(xx+r,y-rise,r,math.max(1,round(h*.72)),tone+.75)
    xx=xx+r+7
  end
end
bank(5,70,43,4,4)
bank(127,66,24,3,4)
bank(218,57,10,3,4)
bank(171,75,63,3,5)
bank(23,79,72,3,5)
bank(271,78,56,4,6)
bank(335,77,43,4,8)
bank(394,74,25,3,8)
bank(457,81,69,3,9)
bank(502,78,19,3,10)
bank(587,80,54,4,8)
bank(646,70,38,4,7)
bank(663,81,40,3,7)
bank(781,72,71,3,6)
bank(906,64,32,4,4)
bank(882,80,87,4,5)
paint{
  {87,83,27,1,6},{140,85,11,1,6},{213,83,21,2,7},{254,87,11,1,7},
  {299,83,27,1,8},{358,85,42,2,9},{386,86,17,1,10},{422,83,30,2,10},
  {469,82,17,1,11},{501,84,12,1,11},{543,83,27,1,10},{591,86,17,1,9},
  {673,86,24,1,8},{752,82,43,2,7},{793,81,15,1,7},{926,84,12,1,6}
}
return s

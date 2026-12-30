-- Cooled Flows, 245 x 246. Broken basalt organ pipes behind the shore.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"rift","#100f1c"},{"coal","#191925"},{"basalt","#202031"},
  {"slate","#303044"},{"salt","#404056"},{"ash","#564853"},
  {"umber","#774f49"},{"rust","#a55e3c"},{"copper","#d67c37"},
  {"amber","#ff9c40"},{"gold","#ffd065"},{"flare","#fff1ac"},
  {"lava","#cb3f1c"}
}) do p[#p+1]=pair end
local s=px.sprite{w=245,h=246,palette=p}
local c=s:cel("structures",1)
local tones={"rift","coal","basalt","pants_d","slate","salt","ash","umber",
             "rust","copper","amber","gold","flare"}
local floor,sin=math.floor,math.sin
local function tone(v) return tones[math.max(1,math.min(13,floor(v+.5)))] end

-- Each pillar has its own pitch, broken lip and length of sunset exposure.
local function shaft(x,y,w,bend,light)
  local phase=x*3+y
  local a=floor(w*(.23+.085*sin(phase)))
  local b=floor(w*(.65+.07*sin(y)))
  local pitch=1+phase%5
  for j=math.max(0,-y),245-y do
    local offset=floor(.55+sin(j*.086+phase)*.36+sin(j*.34+x)*.19+ j*bend/200)
    local wet=math.max(0,(j+y-212)/14)
    for i=0,w-1 do
      local lip=math.min(i/a,1)*pitch+math.min(0,b-i)*.32
      local top=floor(2+lip+sin(i*.67+x)*.45)
      local back=math.max(0,2-i*.6,(i-w+6)*.5)
      local edge=math.max(0,j-top)
      local chip=sin(i*.82+j*.47+x)*.49+sin(i*1.7-j*.21+y)*.33
                 +sin(i*.43+j*.12+y)*.66
      local cut=sin(j*.09+phase)*.49+chip*.46
      local v
      if j>=floor(back) then
        if j<top then
          v=4+light*.43+i*3/w+chip
          if i>b then v=v+1.6 end
        elseif i<a+cut then
          v=1.6+chip*.58
        elseif i<b+cut then
          v=2.7+chip*.64+(i-a)/(b-a)
          if i==a then v=v+1 end
        else
          v=5.5+math.max(0,light-edge*.070)+chip*1.28
          if i==b+1 or i==w-2 then v=v+1.25 end
          if i>b+1 and i<w-3 then v=v-.65 end
        end
        if i==0 and j>=top then v=1 end
        if j==top and i>a then v=5+light+i*3/w+chip end
        if i>=b and j<=top+2 then v=v+1 end
        c:px(x+i+offset,y+j,tone(v+wet))
      end
    end
  end
end

-- Pinnacles behind the large, freshly sheared faces.
for _,q in ipairs({
  {4,110,23,-2,2},{19,73,20,1,1},{33,27,19,-1,2},{48,38,25,0,1},
  {65,12,23,-1,2},{81,-10,32,1,6},{110,23,23,1,5},
  {131,74,16,-1,2},{144,56,25,-2,6},{166,116,17,0,2},
  {180,97,16,2,5},{193,132,15,2,4},{205,176,15,1,1},
  {219,165,15,1,3},{230,196,13,1,2},
  {15,94,27,1,1},{39,65,35,2,2},{73,42,18,-2,1},
  {90,81,32,1,2},{118,100,23,1,2},{135,86,30,1,6},
  {162,139,17,0,3},{174,152,29,-1,4},
  {1,158,24,-1,1},{23,133,30,-1,3},{48,148,34,1,3},
  {75,115,22,1,3},{97,139,37,2,5},{131,195,30,1,4},
  {158,166,19,0,1},{176,191,22,1,3},{195,184,30,0,5},
  {10,200,30,1,1},{39,179,25,-1,2},{61,192,32,-1,4},
  {89,214,24,0,3},{112,227,27,1,3},{153,219,26,0,3},
  {220,225,23,1,3}
}) do shaft(table.unpack(q)) end
-- Angular cross fractures overhang the sunlit edges.
for _,pts in ipairs({
  {{88,18},{96,20},{99,25},{104,26},{110,32},{113,30}},
  {{150,112},{154,110},{157,115},{161,116},{164,121}},
  {{108,185},{110,187},{118,185},{123,179},{128,182},{133,182}},
  {{197,212},{199,208},{205,209},{207,212},{214,214},{217,220}}
}) do
  local rim={}
  for k,t in ipairs(pts) do rim[k]={t[1],t[2]+1} end
  c:path(rim,"ash")
  c:path(pts,"coal")
end
c:path({{38,209},{38,215},{41,218},{41,222},{43,225},{41,231},{42,238}},"lava")
c:path({{41,222},{43,225},{42,228}},"copper")
c:path({{139,150},{140,157},{142,160},{142,168}},"rust")
return s

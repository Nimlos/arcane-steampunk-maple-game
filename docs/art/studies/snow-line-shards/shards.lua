-- Snow Line. Broken pressure ridge across the foot of the ice hook, side view.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"well","#346093"},{"shade","#4386ac"},{"blue","#65aed0"},
  {"glass","#89d5e3"},{"frost","#cbf0f3"},{"sun","#fff4da"},
  {"snow","#e4e6ff"},{"drift","#c4cdf3"},{"slope","#9bafe6"},
  {"seam","#7189c5"}
}) do p[#p+1]=pair end
local s=px.sprite{w=224,h=74,palette=p}
local c=s:layer("shards")
local function facet(k,...)
  local xy,points={...},{}
  for i=1,#xy,2 do points[#points+1]={xy[i],xy[i+1]} end
  c:poly(points,k)
end

-- Staggered back plates. Near the thin tips the transmitted light turns gold.
local function shard(left,base,x,y,right,lean)
  local mid=math.floor((left+right)*.5)+lean
  local h=base-y
  local knee=math.floor(h*.38)
  local a=x+math.floor((left-x)*.52)-2
  local b=x+math.floor((right-x)*.48)+2
  facet("blue",left,base,a,y+knee,x,y,b,y+knee,right,base)
  facet("shade",x,y,mid,base,right,base,b,y+knee)
  facet("well",mid,base,b,y+knee+3,right,base)
  facet("blue",x,y,b,y+knee,mid+2,base-4)
  facet("glass",left,base,a,y+knee,x,y,mid,base-4,mid-6,base-10)
  facet("frost",left,base,a,y+knee,x,y,mid-3,base-8,x-2,y+7,a+2,y+knee+5)
  facet("sun",a-1,y+knee,x,y,x-3,y+8)
  facet("linen_l",a,y+knee,a+2,y+knee,a-4,y+knee+7)
  facet("blue",a+3,y+knee+3,mid-4,base,left+3,base)
  facet("glass",mid-4,base,mid,base-12,mid+1,base)
  facet("frost",b-1,y+knee+3,b,y+knee,b,base-4)
end
shard(14,65,41,38,43,3)
shard(35,65,65,24,76,4)
shard(62,62,81,35,90,3)
shard(73,61,97,3,111,3)
shard(136,63,156,25,170,2)
shard(156,64,191,12,190,4)
shard(184,64,211,38,212,1)

-- The sheared central slab runs across the blade's root.
facet("shade",47,65,82,48,119,35,162,15,155,40,141,66)
facet("well",84,62,112,44,106,58,139,32,128,63)
facet("blue",54,63,86,46,124,32,162,15,143,35,137,48,139,34,112,55,119,42,87,56)
facet("glass",59,62,89,44,122,32,113,42,98,46,81,60,85,51)
facet("rune",120,55,138,39,133,59)
facet("glass",146,50,154,26,153,39)
facet("frost",52,62,91,42,116,34,161,15,134,30,119,34,108,43,111,38,87,48)
facet("snow",60,58,93,40,112,35,99,41,89,43)
facet("sun",113,35,149,18,162,15,147,21)
facet("drift",131,29,143,21,155,18)
facet("glass",131,37,149,25,141,33)
facet("frost",93,49,102,45,94,52)
shard(104,67,137,38,140,0)
shard(128,66,167,34,165,3)
shard(159,64,181,41,188,1)
shard(5,66,27,52,29,1)

-- Wind packs low flutes of snow between the shards.
facet("drift",1,65,35,60,56,62,91,56,108,59,135,53,152,56,172,49,
  194,57,205,55,222,62,193,65,135,69,77,72,32,69)
facet("slope",4,65,35,60,27,65,47,63,65,66)
facet("seam",60,67,82,59,76,65,91,61,108,65)
facet("slope",95,65,135,53,124,63,134,60,147,64)
facet("seam",134,57,139,55,151,63)
facet("slope",145,60,172,49,166,56,191,59,164,63)
facet("seam",171,52,190,57,175,57,184,61)
facet("snow",1,65,35,59,56,61,36,61,24,64)
facet("snow",39,65,91,55,111,59,91,58,78,62,80,59)
facet("snow",80,68,109,58,135,52,120,59,109,60)
facet("snow",127,59,135,52,151,56,136,55)
facet("snow",141,59,172,48,196,57,173,52,162,55,164,53)
facet("snow",174,62,205,54,222,62,203,57)
facet("snow",34,69,97,66,123,62,156,64,115,66,79,71)
return s

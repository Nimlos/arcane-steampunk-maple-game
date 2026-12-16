-- Original Glasswater morning sky, 640x360; fixed screen (0,0), parallax 0%.
local function mix(a,b,t)
 local q={}
 for i=1,3 do q[i]=math.floor(a[i]+(b[i]-a[i])*t+.5) end
 return string.format('#%02x%02x%02x',q[1],q[2],q[3])
end
-- Study-local sky colors; the shared palette remains unchanged.
local palette=require('palette')
local seen={}
local function add(k) if not seen[k] then palette[#palette+1]={k,k}; seen[k]=true end end
for y=0,359 do add(mix({105,167,240},{190,220,247},math.min(1,math.floor(y/3)*3/115))) end
local function sunair(x,y)
 local d=math.sqrt((x-179)^2+(y-31)^2)
 local t=math.max(0,1-d/32)^1.8
 local h=math.min(1,math.floor(y/3)*3/115)
 return mix({105+85*h,167+53*h,240+7*h},{255,225,164},math.floor(t*24)/24)
end
for y=0,63 do for x=147,211 do add(sunair(x,y)) end end
for _,k in ipairs({'#ffe9b0','#fff5cf','#fff9df','#b4bde9','#d6c9eb','#efd2e7','#ffdfce','#fff0d6','#c7dcf6','#d7e1f6'}) do add(k) end
local s = px.sprite{w=640,h=360,palette=require('palette')}
local c=s:cel('morning-air',1)
for y=0,359 do
 local t=math.min(1,math.floor(y/3)*3/115)
 c:fill(0,y,640,1,mix({105,167,240},{190,220,247},t))
end
-- Warm morning aureole, deliberately subordinate to its small cream disk.
for y=0,63 do for x=147,211 do c:px(x,y,sunair(x,y)) end end
c:circle(179,31,11,'#ffe9b0',true)
c:circle(179,30,9,'#fff5cf',true)
c:ellipse(177,27,6,5,'#fff9df',true)
local cloud=s:cel('peach-clouds',1)
local shade,middle,rose,peach,cream='#b4bde9','#d6c9eb','#efd2e7','#ffdfce','#fff0d6'
-- Hand-placed unequal masses leave open notches and quiet shadow areas.
-- No grid or repeated underside strokes.
local function masses(color, forms)
 for _,p in ipairs(forms) do cloud:ellipse(p[1],p[2],p[3],p[4],color,true) end
end
masses(middle, {
 {293,40,9,3},{308,36,14,6},{326,30,15,8},{339,22,17,9},
 {353,29,12,7},{365,37,13,4},{331,39,12,4},
 {424,41,10,3},{441,34,13,7},{452,26,13,8},{470,16,19,10},
 {482,29,22,9},{503,23,13,9},{521,35,18,6},{539,40,10,3},
 {454,41,12,4},{494,41,9,3},
 {568,42,10,3},{580,36,9,6},{595,31,11,8},{608,39,11,5},
 {629,43,12,3}})
-- Broad rose bridges remain mostly unmarked.
masses(rose, {
 {299,36,10,4},{318,29,12,6},{334,22,13,8},{348,23,10,7},
 {348,32,14,5},{369,35,7,3},{322,38,10,3},
 {431,37,9,4},{447,29,11,6},{459,20,11,7},{472,12,13,8},
 {484,21,14,7},{500,21,13,7},{515,30,12,5},{532,37,10,3},
 {467,33,16,5},{491,35,8,3},
 {574,38,7,4},{592,30,10,6},{607,36,8,4},{627,41,9,2}})
-- Uneven warm crests, from torn tufts to quiet sunlit shoulders.
masses(peach, {
 {298,33,5,3},{313,29,8,3},{325,22,6,5},{334,17,7,5},
 {345,18,8,4},{354,25,5,3},{341,30,8,3},{363,34,6,2},
 {291,40,5,1},{319,37,4,2},
 {430,35,5,2},{443,27,6,4},{454,21,7,4},{461,13,6,5},
 {473,8,8,5},{484,12,6,3},{480,23,10,4},{497,18,6,5},
 {508,22,6,3},{518,29,7,3},{532,35,5,2},{461,32,7,2},
 {572,37,4,2},{586,29,5,4},{596,26,6,4},{604,34,5,2},
 {623,40,5,1}})
masses(cream, {
 {324,20,3,2},{332,14,4,2},{343,16,3,1},{311,28,3,1},
 {458,12,3,2},{470,5,4,2},{481,10,2,1},{452,19,3,1},
 {495,15,3,2},{584,28,2,1},{594,23,3,1}})
-- Sparse asymmetric fragments soften edges without filling the open gaps.
masses(rose, {
 {286,43,5,1},{307,43,7,1},{345,41,5,1},{378,38,3,1},
 {415,44,4,1},{439,44,5,1},{479,42,6,1},{514,42,4,1},
 {549,42,3,1},{559,45,3,1},{588,43,4,1},{617,45,3,1}})
masses(peach, {{320,17,2,1},{329,12,2,1},{350,21,3,1},
 {452,13,2,2},{463,6,2,1},{489,15,2,1},{512,25,3,1}})
-- Wind-cut edges and a few larger shadow clefts, each with a distinct shape.
cloud:poly({{328,29},{333,27},{337,28},{336,31},{343,32},{347,35},{337,35},{332,33}},middle)
cloud:poly({{348,22},{352,22},{356,25},{359,26},{357,28},{352,26}},rose)
cloud:poly({{469,24},{475,25},{479,24},{482,27},{489,28},{492,31},{481,30},{476,28},{470,28}},middle)
cloud:poly({{497,31},{503,28},{508,29},{507,32},{514,34},{503,34}},middle)
cloud:poly({{455,37},{460,36},{464,38},{471,39},{467,40},{457,39}},shade)
cloud:poly({{309,39},{313,38},{316,40},{324,41},{318,42},{311,41}},shade)
cloud:poly({{331,16},{334,14},{338,15},{339,18},{345,19},{343,21},{337,20},{335,18}},peach)
cloud:poly({{468,8},{471,7},{474,9},{479,9},{481,12},{476,13},{473,11},{468,11}},peach)
cloud:poly({{487,18},{492,17},{495,19},{501,20},{499,22},{493,21},{489,22}},rose)
masses(rose, {{302,30,3,2},{316,23,3,2},{359,31,3,2},
 {439,24,3,2},{448,16,3,2},{487,6,3,2},{514,25,3,2},{537,33,3,2}})
masses(peach, {{321,19,2,1},{338,12,2,1},{354,22,2,1},
 {450,16,2,1},{464,8,2,1},{480,4,2,1},{503,15,2,1}})
local function wisp(x,y,w)
 cloud:fill(x,y+3,w,1,shade)
 cloud:fill(x+3,y+1,w-6,2,middle)
 cloud:fill(x+7,y,w-12,1,peach)
 cloud:fill(x+math.floor(w*.4),y-2,math.max(2,math.floor(w*.2)),2,rose)
end
for _,p in ipairs({{12,51,28},{56,45,32},{103,53,35},{204,45,25},
 {238,49,32},{272,55,26},{310,55,36},{355,51,35},{395,52,28},
 {431,56,31},{481,53,34},{528,55,30},{572,55,36},{611,54,30},
 {374,24,31},{407,20,30},{543,19,22},{604,22,29}}) do wisp(p[1],p[2],p[3]) end
for _,p in ipairs({{0,65,57},{78,62,47},{219,64,39},{278,68,61},
 {368,62,51},{455,65,61},{550,63,38},{603,68,37}}) do
 cloud:fill(p[1],p[2],p[3],1,'#c7dcf6')
 cloud:fill(p[1]+8,p[2]-1,math.max(1,p[3]-20),1,'#d7e1f6')
end
s:tag('MorningSky',1,1)
s:duration(1,1000)
return s

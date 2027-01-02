-- Reedbank Machinist. Joint keys and profile from first-crossing-motion/traveller.lua.
-- Retain the Traveller gait, timing, ground y55 and right-facing (32,56) anchor.
local palette=require('palette')
for _,v in ipairs({
 {'ink','#21182f'},{'boot','#43263a'},{'hide','#874039'},{'red','#c35b39'},
 {'copper','#f39248'},{'sun','#ffdd8a'},{'milk','#fff1ce'},{'shade','#a76c63'},
 {'sand','#e8af83'},{'sail','#fcd598'},{'indigo','#292052'},{'iris','#433197'},
 {'blue','#6654cc'},{'lilac','#ac88ff'},{'purple','#b73aff'},{'ice','#ffd2ff'},
 {'deep','#4b107e'},{'violet','#942bff'},{'guide','#fff8ff'},
 {'ruby','#ed3040'},{'wine','#560e2c'},{'gold','#ffaf16'},
 {'flame','#ff5326'},{'fold','#b21d31'},{'edge','#ffa04a'},
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
local motion=require('arcane.motion')
local pose=require('arcane.pose')

-- Phase 0..5: foot anchor x=40,37,34,31,28,25. Heel contact first,
-- then flat support, then toe support. Ground is y55 throughout stance.
-- Phase 6..11: lift, folded recovery, passing, extension, approach, heel lead.
-- x/y ankle; knee x/y; boot roll. The far leg is six frames out of phase.
local gait={
 {40,52,36,40,'heel'}, {37,52,37,41,'flat'},
 {34,52,36,41,'flat'}, {31,52,34,41,'flat'},
 {28,51,32,40,'toe1'}, {25,50,30,40,'toe2'},
 {22,49,29,40,'push'}, {24,48,32,40,'trail'},
 {29,48,36,40,'trail'}, {35,49,39,39,'skim'},
 {40,50,39,39,'reach'}, {42,51,38,40,'reach'},
}
local weight={0,1,0,0,-1,-1}

-- Run. Four contacts followed by two flight poses per step.
-- The support ankle recedes six pixels per frame before the rear toe releases.
local stride={
 {40,52,39,41,'flat'}, {34,52,39,42,'flat'},
 {28,51,35,41,'toe1'}, {22,49,30,40,'push'},
 -- Let the knee drive forward before the ankle passes under the hip.
 -- The trailing toe points down, then levels out for the landing.
 {18,46,25,37,'trail'}, {19,43,29,39,'hang'},
 {22,42,33,41,'hang'}, {26,44,37,42,'hang'},
 {31,46,41,39,'trail'}, {37,46,43,36,'skim'},
 {43,46,43,35,'air'}, {44,49,41,38,'reach'},
}
-- The free arm swings back to clear the glass on the guiding arm.
local pump={
 {25,24,21,30},{25,25,22,32},{26,26,25,33},
 {28,27,30,33},{29,27,34,32},{30,26,37,29},
 {31,26,38,28},{30,26,37,29},{29,27,34,32},
 {27,27,29,33},{26,26,25,32},{25,25,22,31},
}
local bounce={1,3,2,0,-2,-1}

-- Air poses are local to the player. The simulation owns the trajectory.
-- Near/far ankle, knee and toe roll use the same format as the run.
local front={
 {35,52,38,41,'flat'}, {35,52,42,43,'flat'}, {35,52,40,42,'flat'},
 {37,50,40,40,'skim'}, {38,45,42,36,'trail'},
 {39,42,43,33,'trail'}, {39,41,43,32,'trail'},
 {39,41,43,32,'trail'}, {38,42,43,33,'trail'},
 {38,43,43,34,'trail'}, {38,45,42,35,'trail'},
 {38,47,41,37,'skim'}, {37,49,39,39,'skim'},
 {35,51,37,40,'air'},
 {35,52,39,42,'flat'}, {35,52,42,43,'flat'},
 {35,52,40,42,'flat'}, {35,52,37,41,'flat'},
}
local back={
 {28,52,30,41,'flat'}, {28,52,34,43,'flat'}, {28,51,33,42,'toe1'},
 {26,49,31,40,'push'}, {24,47,29,39,'trail'},
 {21,44,28,37,'trail'}, {20,42,29,37,'hang'},
 {21,41,31,38,'hang'}, {22,41,32,39,'hang'},
 {23,41,33,39,'hang'}, {24,42,33,39,'hang'},
 {25,44,33,40,'trail'}, {26,46,32,40,'trail'},
 {27,48,31,40,'trail'},
 {28,50,32,41,'toe2'}, {28,52,34,44,'flat'},
 {28,52,32,43,'flat'}, {28,52,30,41,'flat'},
}
-- Elbow and fist offsets, relative to the moving chest.
local lead={
 {39,27,44,26},{39,26,43,27},{41,26,45,24},
 {42,25,47,22},{42,24,48,20},{43,22,49,18},
 {43,21,50,17},{43,21,50,18},{43,22,50,19},
 {43,22,50,21},{42,23,49,23},{42,24,49,25},
 {41,25,48,27},{41,25,47,28},
 {41,26,46,28},{40,26,45,27},{40,27,45,26},{39,27,44,25},
}
local rear={
 {26,26,23,32},{29,26,25,31},{29,26,24,30},
 {28,26,23,31},{28,25,22,30},{28,24,21,28},
 {28,23,21,27},{28,22,21,26},{28,22,21,26},
 {28,23,21,27},{28,24,21,28},{28,25,21,29},
 {28,25,21,29},{28,25,21,28},
 {28,25,21,27},{28,25,22,29},{28,26,23,31},{26,26,22,32},
}
-- Chest dip, lean, ponytail.
local lift={
 {2,1,-1},{6,3,-2},{3,3,0},
 {0,2,1},{-1,3,2},
 {-1,3,3},{0,3,3},
 {0,2,2},{0,2,1},
 {0,2,0},{0,1,-1},
 {0,1,-2},{0,1,-3},
 {0,1,-3},
 {2,2,-3},{6,3,-2},
 {4,2,1},{1,1,2},
}
-- Basic attack. Each row gives chest, leading and trailing arms, then legs.
-- Feet share the floor anchor throughout the short step and return.
local strike={
 {{1,0,0},{38,27,43,24,'fist'},{26,26,22,32},{35,52,37,41,'flat'},{28,52,31,41,'flat'}},
 {{3,-1,-1},{36,27,41,23,'fist'},{26,26,25,32},{36,51,39,42,'air'},{28,52,30,42,'flat'}},
 {{4,-2,-1},{35,26,39,22,'fist'},{27,27,29,32},{39,50,41,42,'reach'},{28,52,31,43,'flat'}},
 {{3,2,1},{40,25,45,22,'fist'},{28,26,26,32},{42,52,42,42,'heel'},{28,51,32,42,'toe1'}},
 {{2,6,1},{46,21,52,20,'fist'},{29,25,23,29},{42,52,43,42,'flat'},{28,49,32,40,'push'}},
 {{2,6,0},{46,21,52,20,'fist'},{29,25,22,29},{42,52,43,42,'flat'},{28,49,32,40,'push'}},
 {{3,5,-1},{45,22,50,21,'fist'},{29,26,22,30},{42,52,43,42,'flat'},{28,50,32,41,'toe2'}},
 {{3,4,-1},{43,23,48,21,'fist'},{28,26,22,31},{42,52,43,42,'flat'},{28,51,31,41,'toe1'}},
 {{2,2,0},{41,25,46,22,'fist'},{27,26,22,32},{40,50,41,41,'reach'},{28,52,30,41,'flat'}},
 {{1,1,1},{40,26,45,23,'fist'},{26,25,22,32},{37,51,39,41,'air'},{28,52,31,41,'flat'}},
 {{0,0,0},{39,27,44,24,'fist'},{25,25,21,32},{35,52,36,41,'flat'},{28,52,31,41,'flat'}},
}
-- Contact from the right. Pull the shoulders back before the hips give way.
-- Same pose format as strike, with horizontal displacement left to the host.
local hurt={
 {{1,-2,0},{38,26,42,22,'fist'},{27,25,31,31},{35,52,36,41,'flat'},{28,52,31,41,'flat'}},
 {{0,-5,2},{35,24,40,20,'fist'},{27,25,33,26},{37,51,38,41,'air'},{28,52,31,41,'flat'}},
 {{-1,-6,2},{34,23,39,19,'fist'},{26,24,32,25},{39,49,39,39,'reach'},{28,52,30,41,'flat'}},
 {{1,-5,1},{35,25,40,20,'fist'},{26,25,32,28},{40,50,40,40,'reach'},{27,52,30,42,'flat'}},
 {{4,-2,-1},{37,27,41,23,'fist'},{27,26,30,31},{40,52,41,43,'heel'},{26,52,31,43,'flat'}},
 {{5,1,-2},{39,28,43,25,'fist'},{27,27,29,32},{40,52,42,43,'flat'},{26,52,32,44,'flat'}},
 {{3,2,-1},{40,28,44,25,'fist'},{27,27,26,33},{40,52,41,42,'flat'},{26,52,31,42,'flat'}},
 {{2,1,0},{40,27,44,25,'fist'},{26,26,23,33},{38,50,40,41,'reach'},{27,52,30,41,'flat'}},
 {{1,0,1},{39,27,44,24,'fist'},{25,25,21,32},{35,52,37,41,'flat'},{28,52,31,41,'flat'}},
}

-- Load, cast, guide, clench and brace adapt the original Codex
-- machinist-motion/acting.lua accents to the live travelling hips.
-- Shoulder lean, hair lag, elbow and glove for both arms, exposure.
local cast={
 {-3,-1, {34,28,41,21,'cup'},   {22,24,20,30,'loose'},  17},
 { 1, 0, {42,24,49,21,'open'},  {25,25,20,29,'loose'},  17},
 { 6, 2, {50,21,58,17,'open'},  {27,24,19,26,'trail'},  50},
 { 4, 1, {48,23,56,21,'point'}, {26,26,19,29,'loose'},  50},
 { 3, 0, {47,24,55,23,'point'}, {26,27,21,32,'loose'},  50},
 { 1,-2, {41,30,47,26,'fist'},  {23,25,26,32,'fist'},   50},
 {-1,-1, {40,29,43,22,'fist'},  {28,28,35,27,'fist'},   67},
 {-2, 1, {38,28,42,21,'cup'},   {26,27,27,33,'loose'},  83},
 { 0, 0, {39,28,45,24,'cup'},   {25,25,22,32,'loose'}, 117},
 {-2, 1, {39,27,42,22,'fist'},  {28,28,35,26,'fist'},  167},
}
local idleFoot={35,52,35,41,'flat'}
local rearFoot={28,52,31,40,'flat'}
local function legs(f,b,near,far)
 local c=s:cel('boots',f)
 pose.leg(c,false,31,29+b,far,56)
 pose.leg(c,true,33,29+b,near,56)
end

-- Cropped Winch jacket, rolled linen and glass cuffs from the recovered
-- machinist-outfits/jacket.lua. Dark knuckles leave the fingertips visible.
local key={
 i='ink', d='skin_d', s='sand', S='skin_l', w='milk', l='linen_l',
 m='linen', n='linen_d', p='indigo', P='iris', L='blue',
 b='boot', B='hide', R='red', r='ruby', t='wine',
 g='brass_d', G='brass', a='gold', A='sun',
 f='flame', e='edge', h='fold',
 v='deep', V='violet', u='lilac', U='ice',
 C='copper', H='hair_d', j='hair', q='rune_d',
}
local hands={
 cup={'.i...ii','iSi.iSi','ibBssi.','ibbbi..','.iii...'},
 open={'....ii.','ii.iSi.','iSiSiii','.iBbSSi','.ibbi..','..ii...'},
 point={'...iiii','.iiSSSi','iBBbiii','ibddi..','.iii...'},
 fist={'.iiii.','iBBBsi','ibbsdi','ibbdi.','.iii..'},
 loose={'.iii.','.ibbi','iBbbi','isidi','ii.i.'},
 trail={'.iiii.','iSsBbi','.iibbi','..ii..'},
}
local function round(x) return math.floor(x+0.5) end
local function draw(f,b,lean,lag,arm,other,action,flinch)
 local u=32+lean
 local c
 local function layer(name) c=s:cel(name,f) end
 local function line(t,x,y,a,z) c:line(x,y+b,a,z+b,t) end
 local function dot(t,x,y) c:px(x,y+b,t) end
 local function grid(x,y,rows) c:grid(x,y+b,rows,key) end
 local function limb(x,y,points,leading)
  local ex,ey,hx,hy,hand=table.unpack(points)
  local function stroke(ax,ay,bx,by,hues)
   for i=1,#hues do
    local offset=i-(#hues+1)/2
    local dx,dy=offset,0
    if math.abs(bx-ax)>math.abs(by-ay) then dx,dy=0,offset end
    line(key[hues:sub(i,i)],ax+dx,ay+dy,bx+dx,by+dy)
   end
  end
  stroke(ex,ey,hx,hy,'iSsdi')
  stroke(x,y,ex,ey,'ieffrhi')
  -- The folded linen turns with the elbow. Keep some exposed skin
  -- between the cuff and the rolled sleeve on the longest gestures.
  local mx,my=round(x*.22+ex*.78),round(y*.22+ey*.78)
  if math.abs(ex-x)>math.abs(ey-y) then
   grid(mx-2,my-3,{'.iii.','iwwli','iwwli','iwlmi','illmi','imnni','.iii.'})
  else
   grid(mx-4,my-2,{'.iiiii..','iwwwllii','iwwllmmi','.immnni.','..iiii..'})
  end
  -- Space each gold ferrule on the long axis of its glass bracer.
  local wx,wy=round(ex*.55+hx*.45),round(ey*.55+hy*.45)
  if math.abs(ex-hx)>math.abs(ey-hy) then
   grid(wx-3,wy-3,{'.ii.ii.','iAiiAii','iAUUuai','iauVVGi','iGVvvgi','igiiigi','.i...i.'})
  else
   grid(wx-3,wy-3,{'.iiiii.','iAAaGGi','.iUuVi.','.iuVvi.','.iVVvi.','iAaaGgi','.iiiii.'})
  end
  local rows=hands[hand or (leading and 'cup' or 'loose')]
  grid(hx-math.floor(#rows[1]/2),hy-math.floor(#rows/2),rows)
 end

 layer('high waist')
 -- Taper the bib towards the moving shoulders, keeping the belt over the hip.
 for j=0,8 do grid(29+round(lean*(8-j)/8),23+j,{'iLPPPppi'}) end
 grid(28,27,{'..iiiiiii.','.ibbGAaAbi','iBBbGbbGbi','ibbbgGGgi.'})
 grid(25,29,{'.iiiiii','iAaaGGi','iRBBbbi','ibAabbi','iBBbbbi','.iiiii.'})

 layer('leading arm')
 limb(u+4,20,arm,true)
 grid(u+3,17,{'.iiii..','ifffri.','irrfrhi','ihrrrhi','.ithhi.'})

 layer('jacket')
 -- Raised collar with a cream facing, gold buttons and the indigo waist
 -- just visible below the flared hem.
 grid(u-5,14,{
  '.iiiii.....ii.',
  '.ifefiidd.iwi.',
  '..irrfidsiwli.',
  '.iiffrfslwlhi.',
  'ifffrrrfllmri.',
  'irrrrfArrlmfri',
  'ihrrrrahrlmrhi',
  'ithhrrrrrlmrhi',
  'ihrhrrArrmmhi.',
  '.itrhrghrnnhi.',
  '.ihrhhrrrhrti.',
  'ihrhrhArrhti..',
  'irrrrhrahti...',
  'iiiiiiiiii....',
 })

 if FITTING then
  layer('broad')
  grid(u-7,16,{
   '..iiiiii.......ii.',
   '.iefffrrsi....irri',
   'iefffrrrflwmllmrhi',
   'ifrrrfrrrllmlmrhhi',
   'ihrhrrrArrllmmrhi.',
   'ithhhrrrhrllmrhhi.',
   '.ithhrrrrrllmrhi..',
   '..ihrhrArrmmrhi...',
   '..ihrhrghrnnrhi...',
   '..ihrhrhrrhrhi....',
   '..ihhrhrArrhi.....',
   '..iiiiiiiiii......',
  })
 end
 layer('trailing arm')
 limb(u-3,20,other,false)
 grid(u-9,17,{
  '...iiiiii.',
  '..ieeefffr',
  '.ieffffrrr',
  '.ifffrrrrh',
  '.irrrrhhht',
  '.ihrrhhti.',
  '..ihhti...',
 })

 layer('head')
 if FITTING then
  FITTING(c,u+4,12+b,-lag,flinch)
  layer('visor')
  grid(u-2,7,{'.iiRCiiAii','iCCGAwwqqi','iGggiiqggi','iH...iiii.'})
 else
 -- The loop near the tie stays tight. Offset the two loose curls
 -- with the hair key so they lag behind the lean and lift on release.
 local lift=math.max(-3,math.min(3,lag))
 local root=u-13
 grid(root,8,{
  '........iiii..',
  '......iiCCCRi.',
  '.....iCCRRRRji',
  '....iCRRRjjjHi',
  '...iCRRjjHHHi.',
  '..iRRjjHHiii..',
  '..ijjHiii.....',
  '...iii........',
 })
 for j=0,5 do
  local yy=12-round(lift*j/5)
  grid(root+5-j,yy,{'i','C','R','j','H','i'})
 end
 local tip=12-lift
 grid(root-2,tip-1,{
  '......',
  '..ii..',
  '.iCCRR',
  'iRRRRj',
  'ijjjHH',
  '.iiHii',
  '...i..',
 })
 grid(root+4,12-round(lift/2),{'.RRjH.','.ijjHi','..ijHi','...ijH','....ii'})
 grid(u-3,9,{'.iii','iCAi','iRAi','ijGi','.ii.'})
 c:grid(u-1,8+b,{
  '..hrrh..','.hcrrrh.','hrrhhrrh','hrhdslh.',
  'hhssseh.','.hgdsss.','..hgdsh.','..hddh..'
 },{h='ink',r='hair',c='copper',d='skin_d',g='hair_d',s='skin',l='skin_l',e='outline'})
 if flinch then dot('ink',u+3,12) end
 -- Raised tinted lens leaves the eye and jaw clear.
 grid(u-1,8,{'.iRCiAAi','iCCGAwqi','iGgiiqgi','iH...ii.'})
 end
 local x,y=arm[3],arm[4]
 if action==10 then
  layer('guard')
  for _,side in ipairs({-1,1}) do
   line('brass',x+2,y,x+2,y+side*9)
   line('brass_l',x+2,y+side*9,x-1,y+side*14)
   line('rune',x+5,y,x+3,y+side*10)
   line('rune_l',x+3,y+side*10,x,y+side*14)
   line('sun',x-1,y+side*14,x-4,y+side*14)
  end
  c:outline('outline')
 end
 -- The single white glint registers the floating claw at the moving palm.
 layer('glove glint')
 dot('guide',x,y)
end

-- First Crossing strip indices are shared by the animation clock. Keep
-- Impact (80..84) vacant. The second pass is a clean moving lower half.
local airMs={33,50,34,50,50,50,67,66,67,67,66,67,67,66,50,50,67,83}
local attackMs={33,33,50,34,50,33,34,33,50,50,50,50}
local hurtMs={33,34,50,50,33,50,50,67,66,67}
local function body(f,boots)
 local phase=motion.phase(f,24)
 local b=motion.pulse(phase)>0.65 and 1 or 0
 local lean,lag,ms=0,motion.bob(phase-3/24,1),100
 local arm,other={38,28,44,24},{25,25,21,32}
 local near,far=idleFoot,rearFoot
 if f>=25 and f<=48 then
  local run=f>=37
  local strideKeys=run and stride or gait
  local a,z=(f-1)%12+1,(f+5)%12+1
  near,far=strideKeys[a],strideKeys[z]
  b=(run and bounce or weight)[(f-1)%6+1]
  lean,ms=run and 3 or 1,run and 50 or 70
  lag=motion.bob((a-3)/12,1)
  -- Hold the guiding hand ahead of the chest as the free arm swings back.
  arm={38+lean+lag,27,44+lean+lag,24+motion.bob((a-1)/12,1)}
  other=pump[z]
 elseif f>=49 and f<=66 then
  local a=f-48
  near,far=front[a],back[a]
  arm,other=lead[a],rear[a]
  b,lean,lag=table.unpack(lift[a])
  ms=airMs[a]
 elseif f==67 then ms=300
 elseif f>=68 then
  local a=f>=85 and f-84 or f-67
  local key=(f>=85 and hurt or strike)[a]
  ms=(f>=85 and hurtMs or attackMs)[a]
  if key then
   b,lean,lag=table.unpack(key[1])
   arm,other,near,far=table.unpack(key,2)
  end
 end
 local n=boots and f+104 or f
 legs(n,b,near,far)
 if not boots then
  draw(n,b,lean,lag,arm,other,nil,f>=85 and f<90)
 end
 s:duration(n,ms)
end
local function gaitStrip(boots)
 for f=1,94 do
  if f<80 or f>84 then body(f,boots)
  else s:cel("boots",boots and f+104 or f) end
 end
end
gaitStrip(false)
for i,k in ipairs(cast) do
 draw(94+i,0,k[1],k[2],k[3],k[4],i,i==6)
 s:duration(94+i,k[5])
end
gaitStrip(true)
s:tag('Idle',1,24)
s:tag('Walk',25,36)
s:tag('Run',37,48)
s:tag('Air',49,67)
s:tag('BasicAttack',68,79)
s:tag('Hurt',85,94)
s:tag('Snap',95,103)
s:tag('Guard',104,104)
return s

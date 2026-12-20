-- First Crossing: approved beginner traveller, right-facing, 64x64 transparent.
-- Anchor (32,56), floor y56; no foot may reach below y55.
-- Original joint drawings; head, torso, collar and palette from approved pose 4.
local palette=require('palette')
for _,v in ipairs({
 {'blood','#a40f30'},{'ruby','#ed3040'},{'wine','#560e2c'},
 {'ink','#21182f'},{'boot','#43263a'},{'hide','#874039'},{'red','#c35b39'},
 {'copper','#f39248'},{'sun','#ffdd8a'},{'milk','#fff1ce'},{'shade','#a76c63'},
 {'sand','#e8af83'},{'sail','#fcd598'},{'indigo','#292052'},{'iris','#433197'},
 {'blue','#6654cc'},{'lilac','#ac88ff'},{'purple','#b73aff'},{'ice','#ffd2ff'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
local motion=require('arcane.motion')
local pose=require('arcane.pose')
local function round(x) return math.floor(x+0.5) end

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
local handx={26,27,29,32,36,39,40,39,37,34,30,27}
local elbowx={29,29,30,31,33,35,36,35,34,33,31,30}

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
-- Elbow and fist. The hand stays high on the forward drive.
local pump={
 {25,24,29,31},{26,25,30,32},{29,27,35,31},
 {33,28,40,27},{37,27,43,22},{40,26,44,19},
 {41,25,44,18},{40,26,44,19},{37,27,43,23},
 {33,28,40,28},{29,27,35,31},{26,25,30,32},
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
 {32,26,34,32},{29,26,29,32},{34,27,40,29},
 {38,26,44,22},{40,24,44,17},{41,21,44,14},
 {41,19,44,12},{42,19,46,13},{42,20,47,15},
 {42,21,48,18},{42,22,49,21},{41,23,48,24},
 {40,24,46,27},{39,25,44,29},
 {38,25,43,30},{37,26,43,29},{36,26,41,31},{33,26,37,32},
}
local rear={
 {35,26,38,31},{33,26,32,32},{31,26,29,32},
 {30,26,27,32},{29,26,23,30},{28,24,21,26},
 {28,22,20,23},{28,21,20,22},{28,21,20,23},
 {29,24,24,30},{29,25,23,30},{28,25,22,29},
 {28,25,21,28},{28,25,21,27},
 {28,25,21,26},{28,25,22,27},{29,26,25,30},{32,26,34,31},
}
-- Chest dip, lean, ponytail, upper fold, middle fold, hem x/y.
local lift={
 {2,1,-1,22,28,17,34},{6,3,-2,25,29,15,34},{3,3,0,25,31,16,36},
 {0,2,1,22,28,17,35},{-1,3,2,23,30,19,38},
 {-1,3,3,23,31,20,39},{0,3,3,23,30,19,39},
 {0,2,2,22,28,16,37},{0,2,1,21,26,14,34},
 {0,2,0,20,23,12,30},{0,1,-1,19,21,11,26},
 {0,1,-2,18,19,10,22},{0,1,-3,17,17,10,19},
 {0,1,-3,17,16,11,16},
 {2,2,-3,18,16,12,15},{6,3,-2,23,20,12,18},
 {4,2,1,26,28,13,28},{1,1,2,24,30,17,36},
}
-- Basic attack. Each row gives chest/cloth, near and far arms, then legs.
-- Feet share the floor anchor throughout the short step and return.
local strike={
 {{1,0,0,22,28,17,34},{30,26,34,29},{37,26,41,26},{35,52,37,41,'flat'},{28,52,31,41,'flat'}},
 {{3,-1,-1,22,27,17,33},{26,25,32,25},{37,24,41,21},{36,51,39,42,'air'},{28,52,30,42,'flat'}},
 {{4,-2,-1,23,27,16,32},{23,24,30,23},{37,23,42,19},{39,50,41,42,'reach'},{28,52,31,43,'flat'}},
 {{3,2,1,24,29,16,34},{33,24,41,21},{37,25,40,22},{42,52,42,42,'heel'},{28,51,32,42,'toe1'}},
 {{2,6,1,22,28,13,35},{44,21,52,20},{32,26,27,28},{42,52,43,42,'flat'},{28,49,32,40,'push'}},
 {{2,6,0,21,25,10,32},{44,21,52,20},{32,26,26,28},{42,52,43,42,'flat'},{28,49,32,40,'push'}},
 {{3,5,-1,21,23,10,28},{43,22,50,21},{32,26,27,28},{42,52,43,42,'flat'},{28,50,32,41,'toe2'}},
 {{3,4,-1,23,24,11,26},{39,24,45,21},{33,26,30,29},{42,52,43,42,'flat'},{28,51,31,41,'toe1'}},
 {{2,2,0,23,27,13,28},{34,25,40,22},{35,26,36,29},{40,50,41,41,'reach'},{28,52,30,41,'flat'}},
 {{1,1,1,22,28,15,32},{31,26,37,26},{36,26,39,29},{37,51,39,41,'air'},{28,52,31,41,'flat'}},
 {{0,0,0,22,28,17,35},{31,26,35,30},{36,26,37,31},{35,52,36,41,'flat'},{28,52,31,41,'flat'}},
}
-- Contact from the right. Pull the shoulders back before the hips give way.
-- Same pose format as strike, with horizontal displacement left to the host.
local hurt={
 {{1,-2,0,22,28,18,35},{33,26,38,23},{38,25,42,23},{35,52,36,41,'flat'},{28,52,31,41,'flat'}},
 {{0,-5,2,21,28,19,36},{31,25,36,18},{35,23,41,20},{37,51,38,41,'air'},{28,52,31,41,'flat'}},
 {{-1,-6,2,20,26,17,36},{29,24,33,17},{35,23,42,19},{39,49,39,39,'reach'},{28,52,30,41,'flat'}},
 {{1,-5,1,20,24,14,34},{29,25,34,19},{36,24,43,22},{40,50,40,40,'reach'},{27,52,30,42,'flat'}},
 {{4,-2,-1,22,24,12,30},{30,26,37,23},{37,25,43,25},{40,52,41,43,'heel'},{26,52,31,43,'flat'}},
 {{5,1,-2,24,25,12,29},{32,26,38,24},{38,25,43,27},{40,52,42,43,'flat'},{26,52,32,44,'flat'}},
 {{3,2,-1,24,28,13,31},{33,26,39,25},{38,25,42,28},{40,52,41,42,'flat'},{26,52,31,42,'flat'}},
 {{2,1,0,23,29,15,34},{32,26,38,27},{37,26,41,29},{38,50,40,41,'reach'},{27,52,30,41,'flat'}},
 {{1,0,1,22,29,17,36},{31,26,35,30},{36,26,39,31},{35,52,37,41,'flat'},{28,52,31,41,'flat'}},
}
-- Heavy Strike. The charged fist dips below the belt, then rises past the face.
-- Near and far hands counterbalance. The cloth catches up after contact.
local heavy={
 {{1,0,0,22,28,17,34},{30,26,34,29},{37,26,41,26},{35,52,37,41,'flat'},{28,52,31,41,'flat'}},
 {{2,-1,-1,22,27,17,33},{26,25,32,28},{37,24,41,21},{36,51,39,42,'air'},{28,52,31,42,'flat'}},
 {{5,-3,-1,24,28,16,32},{22,25,28,28},{36,22,43,19},{39,50,42,42,'reach'},{28,52,32,44,'flat'}},
 {{8,-3,-2,26,29,14,32},{21,25,26,28},{36,21,44,17},{42,52,44,44,'heel'},{28,52,34,45,'flat'}},
 {{10,0,-2,28,31,13,34},{24,25,29,28},{37,21,45,17},{42,52,45,45,'flat'},{28,52,36,46,'flat'}},
 {{8,5,0,29,33,13,37},{34,27,41,28},{36,25,39,26},{42,52,46,44,'flat'},{28,51,36,44,'toe1'}},
 {{3,8,2,26,34,12,39},{44,26,50,20},{34,26,27,29},{42,52,45,42,'flat'},{28,49,35,41,'push'}},
 {{-1,8,3,22,31,13,41},{46,20,49,11},{32,26,25,30},{42,52,42,40,'flat'},{27,47,36,38,'trail'}},
 {{-4,6,3,18,27,15,39},{45,14,47,7},{30,26,23,29},{42,49,40,37,'push'},{25,44,36,36,'trail'}},
 {{-4,4,2,17,24,14,35},{43,14,44,7},{29,26,22,27},{42,49,40,37,'push'},{25,43,36,36,'trail'}},
 {{-2,2,0,18,21,10,30},{42,15,43,8},{30,26,23,26},{42,51,40,39,'toe1'},{26,46,35,38,'trail'}},
 {{2,3,-2,21,21,8,24},{42,20,45,13},{32,26,26,27},{42,52,42,41,'flat'},{28,49,34,40,'push'}},
 {{4,3,-1,24,24,10,24},{36,25,41,20},{35,26,34,28},{40,50,42,42,'reach'},{28,52,32,43,'flat'}},
 {{1,1,1,22,28,15,32},{31,26,37,26},{36,26,39,29},{37,51,39,41,'air'},{28,52,31,41,'flat'}},
 {{0,0,0,22,28,17,35},{31,26,35,30},{36,26,37,31},{35,52,36,41,'flat'},{28,52,31,41,'flat'}},
}
-- Sweep. Gather at the back shoulder, open the hand and carry the
-- low aether crescent across the foreground. The rear toe stays planted.
local sweep={
 {{1,0,0,22,28,17,34},{30,26,34,29},{37,26,41,26},{35,52,37,41,'flat'},{28,52,31,41,'flat'}},
 {{2,-1,-1,22,27,17,33},{26,25,30,20},{37,24,41,21},{36,51,39,42,'air'},{28,52,31,42,'flat'}},
 {{3,-2,-1,23,26,16,31},{23,23,23,16},{37,23,43,20},{39,50,42,42,'reach'},{28,52,32,44,'flat'}},
 {{4,-2,-1,24,26,16,30},{22,20,16,15},{37,22,44,19},{42,52,44,44,'heel'},{28,52,34,45,'flat'}},
 {{5,-1,0,25,27,15,32},{22,23,15,23},{37,23,44,21},{42,52,44,44,'flat'},{28,52,35,45,'flat'}},
 {{6,2,1,26,29,14,34},{26,26,23,33},{37,24,41,24},{42,52,45,44,'flat'},{28,51,35,44,'toe1'}},
 {{6,5,2,27,31,13,35},{35,28,41,33},{33,26,28,29},{42,52,45,44,'flat'},{28,49,35,42,'push'}},
 {{5,7,2,25,30,11,35},{44,26,51,29},{32,26,25,27},{42,52,44,43,'flat'},{28,49,35,42,'push'}},
 {{4,7,1,23,27,9,32},{46,22,54,22},{31,25,24,26},{42,52,44,43,'flat'},{28,49,35,41,'push'}},
 {{3,6,0,22,23,8,28},{44,19,51,15},{31,25,24,25},{42,52,44,42,'flat'},{28,49,34,41,'push'}},
 {{2,5,-1,21,21,9,24},{42,18,47,12},{31,25,25,25},{42,52,43,42,'flat'},{28,50,33,41,'toe2'}},
 {{2,3,-2,21,22,10,23},{41,20,45,15},{33,26,30,29},{42,52,42,41,'flat'},{28,51,32,41,'toe1'}},
 {{2,2,0,23,27,13,28},{34,25,40,22},{35,26,36,29},{40,50,41,41,'reach'},{28,52,32,43,'flat'}},
 {{1,1,1,22,28,15,32},{31,26,37,26},{36,26,39,29},{37,51,39,41,'air'},{28,52,31,41,'flat'}},
 {{0,0,0,22,28,17,35},{31,26,35,30},{36,26,37,31},{35,52,36,41,'flat'},{28,52,31,41,'flat'}},
}
-- Alternative sweep. Collect the light between both hands, then brace
-- the front palm against the release while the cape lifts behind it.
local pulse={
 sweep[1],
 {{2,-1,-1,22,27,17,33},{29,26,35,22},{39,25,40,20},{36,51,39,42,'air'},{28,52,31,42,'flat'}},
 {{3,-2,-1,23,26,16,31},{27,26,34,21},{38,25,41,20},{39,50,42,42,'reach'},{28,52,32,44,'flat'}},
 {{5,-2,-1,24,27,16,30},{26,26,33,20},{37,24,40,19},{42,52,44,44,'heel'},{28,52,34,45,'flat'}},
 {{6,-1,0,26,29,16,32},{26,26,33,20},{37,25,40,19},{42,52,44,44,'flat'},{28,52,35,45,'flat'}},
 {{6,1,1,27,31,15,35},{30,26,37,20},{36,26,41,21},{42,52,45,44,'flat'},{28,51,35,44,'toe1'}},
 {{5,5,2,26,32,13,37},{38,24,45,21},{33,26,29,28},{42,52,45,44,'flat'},{28,49,35,42,'push'}},
 {{4,7,2,24,30,10,36},{44,22,52,22},{32,25,25,26},{42,52,44,43,'flat'},{28,49,35,42,'push'}},
 {{4,6,1,22,26,8,31},{43,22,51,22},{31,24,24,24},{42,52,44,43,'flat'},{28,49,35,41,'push'}},
 {{5,5,0,22,22,7,26},{42,22,50,21},{31,24,23,23},{42,52,44,43,'flat'},{28,50,34,42,'toe2'}},
 {{4,4,-1,22,20,8,22},{41,23,49,22},{31,25,24,25},{42,52,43,43,'flat'},{28,51,33,42,'toe1'}},
 {{3,3,-2,21,21,10,23},{39,24,46,22},{33,26,29,28},{42,52,42,42,'flat'},{28,51,32,41,'toe1'}},
 sweep[13],sweep[14],sweep[15],
}
local relaxedLegs={
 {40,52,39,41,'flat'},{34,52,39,42,'flat'},
 {28,51,35,41,'toe1'},{22,49,30,40,'push'},
 {18,46,26,37,'trail'},{19,43,29,39,'hang'},
 {22,42,33,41,'hang'},{26,44,37,42,'hang'},
 {31,46,41,39,'trail'},{37,46,43,36,'skim'},
 {43,46,43,35,'air'},{44,49,41,38,'reach'},
}

local dip={0,1,1,0,-1,-1}
-- Backpedal for the in-flight change of direction. Support starts under
-- the trailing leg and travels towards the toe while facing stays locked.
local reverse={
 {42,49,43,38,'skim'}, {37,46,43,36,'skim'},
 {31,45,41,38,'trail'}, {26,44,37,41,'hang'},
 {20,46,27,38,'trail'}, {20,47,29,39,'trail'},
 {22,49,30,40,'push'}, {28,51,35,41,'toe1'},
 {34,52,39,42,'flat'}, {40,52,39,41,'flat'},
 {41,46,43,35,'air'}, {43,47,43,37,'reach'}
}
-- Patch points called by the original First Crossing drawer.
-- Never mutate the source tables shared by casts.
local revision, lower
local function palmEdge(c,k,hx,hy)
 local shapes={
   -- Fingers still curled on the way out. Snap the thumb clear on contact.
   [3]={'....ii','...ili','..isi.','.iai..','igi...','.i....'},
   [4]={'..ii.','..ili','..isi','iiasi','igasi','.iai.','..i..'},
   [5]={'.ii..','.ili.','.isi.','iiasi','igasi','.iai.','..i..'},
   [6]={'.ii..','.ili.','..isi','.iasi','igsi.','.ii..'},
   [7]={'...ii','..ili','.iasi','igsi.','.ii..'},
 }
 if not shapes[k] then return false end
 c:grid(hx-1,hy-#shapes[k]+3,shapes[k],{i='ink',s='sand',a='skin_l',l='milk',g='brass_l'})
 return true
end
local function joints(action,n,hit)
 local body,near,far,shin,heel=table.unpack(hit)
 local shift
 if revision=='palm' then
  -- Lead with elbow, let the wrist turn through the held reach.
  near=({[3]={24,25,31,22},[4]={36,23,40,22},[5]={44,21,52,20},
    [6]={44,21,52,19},[7]={43,22,50,19},[8]={39,23,46,19},
    [9]={34,26,41,21},[10]={31,27,38,25},[11]={31,26,36,29}})[n] or near
  shift=({0,-1,-1,1,2,2,2,1,1,0,0})[n]
  if n==5 then body={2,6,2,24,29,14,34}
  elseif n==6 then body={2,6,1,21,27,11,34}
  elseif n==7 then body={3,5,0,21,24,9,30}
  elseif n==8 then body={3,4,-1,22,24,10,26}
  elseif n==9 then body={2,2,-1,23,26,12,26} end
 elseif revision=='lift' then
  near=({[8]={47,20,51,12},[9]={48,15,51,7},[10]={47,14,49,7},
    [11]={45,16,48,9},[12]={42,20,47,14},[13]={38,24,44,17},
    [14]={34,26,41,20},[15]={31,27,37,27}})[n] or near
  body=({[8]={-1,8,3,23,33,12,40},[9]={-4,6,3,19,30,13,42},
     [10]={-4,4,3,17,26,13,40},[11]={-2,2,1,17,22,12,35},
     [12]={2,3,-1,20,20,9,28},[13]={4,3,-2,24,23,8,23},
     [14]={1,1,0,23,27,12,26},[15]={0,0,1,22,28,15,33}})[n] or body
  if n==13 then shift=1 end
 elseif revision=='hurt' then
  shift=({0,-1,-2,-2,-1,0,1,1,0})[n]
  body=({{1,-4,0,22,28,18,35},{-1,-7,1,20,28,19,36},
    {-1,-8,3,19,27,18,37},{1,-6,2,19,25,16,36},
    {4,-3,1,21,23,13,32},{6,0,-1,25,24,10,27},
    {3,2,-2,24,27,10,25},{1,1,0,22,28,13,30},{1,0,1,22,29,16,35}})[n]
  near=({{31,26,37,21},{28,25,33,18},{26,24,31,17},{26,25,32,18},
    {29,26,36,21},{32,26,39,22},{33,26,40,24},{32,26,38,26},{31,26,36,29}})[n]
  shin=({{35,51,37,41,'air'},{37,49,39,39,'reach'},
    {39,47,40,38,'reach'},{41,49,41,39,'reach'},{41,52,42,43,'heel'},
    {41,52,43,44,'flat'},{41,52,41,42,'flat'},{38,50,40,41,'reach'}})[n] or shin
 end
 if lower then
  -- b remains registered to the overlay. Connect the pelvis to the stride
  -- by allowing at most two pixels of compression relative to the gait.
  local b,l,h,u,m,x,y=table.unpack(body)
  local base=0
  if lower>=49 then
   local i=lower-48
   shin,heel=front[i],back[i]
   -- A rising knee has to clear the dipping belt during a charged swing.
   if i<=3 then
    shin=({{36,51,39,41,'air'},{37,50,40,40,'skim'},{37,49,40,39,'skim'}})[i]
    heel=({{28,49,31,40,'trail'},{27,48,31,39,'trail'},{26,48,31,39,'trail'}})[i]
   end
   if i>=10 and i<=15 then
    u,m,x,y=table.unpack(lift[i],4)
   end
   if i==15 then base=2 end
  else
   local j=(math.abs(lower)-25)%12
   local keys=lower<0 and reverse or lower>=37 and relaxedLegs or gait
   shin,heel=keys[j+1],keys[(j+6)%12+1]
   -- Heavy and Palm carry the hip forward on the first flight key.
   if lower==41 and (hit==heavy[n] or hit==pulse[n]) then
    shin={18,46,28,37,'trail'}
   end
   base=(math.abs(lower)>=37 and dip or weight)[j%6+1]
   if math.abs(lower)>=37 then
    local upper,mid,tip=pose.folds(dip,j+1)
    u=round((u+21+upper)/2)
    m=round((m+24+mid)/2)
    x,y=round((x+10)/2),round((y+29+tip)/2)
    if lower<0 then x,y=16,32+tip end
    -- Continue the high landing fold through the first recovered stride.
    if hit==pulse[n] and n>=9 then
     if j==0 then u,m,x,y=20,18,11,16
     elseif j==1 then u,m,x,y=22,22,10,19
     elseif j==2 then u,m,x,y=22,24,9,24 end
    end
   end
  end
  local rise=base+math.max(-1,math.min(2,round(b/3)))
  if lower==63 then rise=4 end
  -- Let the knees fold out of the way of the waist through deep compression.
  local function fold(key)
   local ax,ay,kx,ky,roll=table.unpack(key)
   if rise>0 and ky<37 then kx,ky=kx+1,math.min(ay-3,ky+rise) end
   return {ax,ay,kx,ky,roll}
  end
  shin,heel=fold(shin),fold(heel)
  -- Keep the shoulders, head and gauntlet on the attack clock.
  -- Rejoint torso to a belt on the gait clock.
  shift=math.max(-2,math.min(2,round(l/3)))
  return {b,l,h,u,m,x,y},near,far,shin,heel,shift,rise
 end
 return body,near,far,shin,heel,shift,body[1]
end
local function draw(frame,walk,k,run,air,hit,guard)
 local casting=hit and hit==pulse[k+1]
 local sweeping=casting or (hit and hit==sweep[k+1])
 local power=hit and hit==heavy[k+1]
 -- Transfer weight onto the front toe, then settle back over both boots.
 local shift=power and ({0,-1,-2,-2,-1,1,3,4,4,4,3,2,1})[k+1] or 0
 if sweeping then shift=({0,-1,-1,-2,-2,0,2,3,3,3,2,1})[k+1] or 0 end
 local flinch=hit and hit==hurt[k+1]
 local phase=motion.phase(k+1,walk and 12 or 24)
 local b=walk and weight[k%6+1] or (motion.pulse(phase)>0.65 and 1 or 0)
 if run then b=bounce[k%6+1] end
 local hairlag=walk and motion.bob(phase-2/12,1) or motion.bob(phase-3/24,1)
 local lean=run and 3 or 0
 if air then b,lean,hairlag=table.unpack(lift[air]) end
 if hit then b,lean,hairlag=table.unpack(hit[1]) end
 local row,hipY,handY=hit,b,0
 if hit then
  local body,near,far,shin,heel,offset,y=joints(revision,k+1,hit)
  shift=offset or shift
  hipY=y
  b=math.min(y+3,body[1])
  handY=body[1]-b
  row={body,near,far,shin,heel}
 end
 local dx=0
 local c
 local function layer(name)c=s:cel(name,frame)end
 local function p(col,...)
  local xy={...}; local pts={}
  for j=1,#xy,2 do pts[#pts+1]={xy[j]+dx,xy[j+1]} end
  c:poly(pts,col)
 end
 local function r(col,x,y,w,h)c:fill(x+dx,y,w,h,col)end
 local function d(col,x,y)c:px(x+dx,y,col)end
 local function line(col,x,y,u,v)c:line(x+dx,y,u+dx,v,col)end

 local function arm(near)
  local q=near and k or (k+6)%12
  local hx=walk and handx[q+1] or (near and 35 or 36)
  local ex=walk and elbowx[q+1] or (near and 32 or 35)
  local hy=31+b
  local ey=26+b
  local sx=near and 31 or 35
  if run then
   ex,ey,hx,hy=table.unpack(pump[q%12+1])
   if air then ex,ey,hx,hy=table.unpack((near and lead or rear)[air]) end
   if hit then ex,ey,hx,hy=table.unpack(row[near and 2 or 3]) end
   sx=sx+lean
   local sy=20+b
   ey,hy=ey+b+round(handY/2),hy+b+handY
   if air or hit then
    -- Keep horizontal arms connected through the sleeve and cuff.
    for offset=-1,1 do
     line('ink',sx,sy+offset,ex,ey+offset)
     line('ink',ex,ey+offset,hx,hy+offset)
    end
   end
   local cloth=near and 'linen_l' or 'linen_d'
   p('ink',sx-2,sy,sx+1,sy,ex+2,ey,ex,ey+2,ex-2,ey)
   line(cloth,sx,sy,ex,ey)
   p('ink',ex-1,ey-1,hx-1,hy-2,hx+2,hy,hx+1,hy+2,ex,ey+2)
   line('shade',ex,ey,hx,hy)
   if near and revision=="palm" and palmEdge(c,k,hx,hy) then return end
   if near and casting and k>=1 and k<=11 then
    -- Cup the charge, open the thumb, then soften the wrist on release.
    local shape
    if k<=4 then
     shape={'...ii','..ili','.iasi','igsi.','.ii..'}
    elseif k>=7 and k<=9 then
     shape={'.ii..','.ili.','issi.','.iasi','igsi.','.ii..'}
    else
     shape={'..ii.','..ili','.iasi','igsi.','.ii..'}
    end
    c:grid(hx-1,hy-#shape+2,shape,
     {i='ink',l='milk',s='sand',a='skin_l',g='brass_l'})
    return
   end
   r('ink',hx-1,hy-1,4,4)
   r('sand',hx,hy,2,2)
   d('brass_l',hx-1,hy)
   if near and sweeping and k>=1 and k<=11 then
    local vx,vy=hx-ex,hy-ey
    local ux,uy=round(vx/3),round(vy/3)
    line('skin_l',hx,hy,hx+ux,hy+uy)
    line('sun',hx+1,hy,hx+ux+1,hy+uy-1)
   elseif near and power and k>=2 and k<=11 then
    r('ink',hx-1,hy-2,5,5)
    r('sand',hx,hy-1,3,3)
    line('sun',hx,hy-1,hx+2,hy-1)
    d('shade',hx+2,hy+1)
    d('brass_l',hx-1,hy+1)
   elseif near and hit and hit==strike[k+1] and k>=3 and k<=6 then
    r('ink',hx,hy-3,3,6)
    r('sand',hx+1,hy-2,1,4)
    d('sun',hx+1,hy-2)
   end
   return
  end
  p('ink',sx-1,20+b,sx+2,20+b,ex+1,ey,ex,ey+2,ex-2,ey,sx-1,22+b)
  line(near and 'linen_l' or 'linen_d',sx,21+b,ex-1,ey)
  line('shade',sx+1,22+b,ex,ey)
  p('ink',ex-1,ey,ex+1,ey,hx+1,hy-1,hx+1,hy+2,hx-1,hy+2,hx-2,hy)
  line(near and 'sand' or 'skin_d',ex,ey+1,hx,hy)
  line(near and 'brass' or 'brass_d',hx-1,hy-1,hx,hy-2)
  d(near and 'skin_l' or 'skin_d',hx,hy+1)
  if near and not walk then
   -- Match the hand volume on the last recovery pose.
   r('ink',hx-1,hy-1,4,4)
   r('sand',hx,hy,2,2)
   d('brass_l',hx-1,hy)
  end
 end
 layer('far arm'); arm(false)
 layer('mantle')
 -- Idle folds hang closer to the body; walking opens the same plain wool mantle.
 if run then
  -- The trailing edge catches up three frames after the shoulder.
  local upper,mid,trail=pose.folds(bounce,k+1)
  local u=21+upper
  local m=24+mid
  local y=29+trail+motion.bob(phase,2)
  local x=10+motion.bob(phase-0.25,2)
  if hit then u,m,x,y=table.unpack(row[1],4) end
  if air then u,m,x,y=table.unpack(lift[air],4) end
  p('indigo',32+lean,17+b,28,u-2,19,m-3,x+4,y-5,x-2,y-2,
    x+5,y-2,x,y+2,19,m+5,28,u+6,32,23+b)
  p('iris',31+lean,17+b,28,u-1,19,m-2,x+4,y-4,x+1,y-3,
    x+8,y-3,x+3,y,19,m+3,28,u+4)
  line('sail',30+lean,17+b,28,u-2)
  line('sail',28,u-2,19,m-3)
  line('brass_l',19,m-3,x+4,y-5)
  line('blue',28,u,19,m)
  line('blue',19,m,x+2,y-3)
  line('blue',x+3,y,19,m+3)
  line('lilac',19,m+3,22,m+2)
 elseif walk then
  -- The shoulder pulls first. Each fold carries that pull farther down
  -- the cloth, with a slower unfurl and return over the full stride.
  local upper,mid,trail=pose.folds(weight,k+1)
  local drift=({0,1,2,2,2,1,0,-1,-2,-2,-2,-1})[k+1]
  local x=14+drift
  local y=34+trail+({-1,-1,0,1,2,2,1,1,0,-1,-2,-2})[k+1]
  local fold=27+mid+round(drift/2)
  p('indigo',32,17+b,26,20+upper,21,fold-3,x+1,y-7,x-3,y-3,
    x+3,y-4,x,y+1,21,fold+5,26,27+upper,30,24+b)
  p('iris',31,17+b,26,21+upper,21,fold-2,x+2,y-7,x-1,y-4,
    x+5,y-6,x+2,y-1,21,fold+3,26,25+upper)
  line('sail',30,17+b,25,21+upper)
  line('sail',25,21+upper,21,fold-3)
  line('brass_l',21,fold-3,x+1,y-7)
  line('blue',27,21+upper,22,fold-1)
  line('blue',22,fold-1,x,y-4)
  line('blue',x+2,y-1,21,fold+3)
  line('lilac',21,fold+3,23,fold+1)
 else
  local tip=19+motion.bob(phase-0.18,2)
  local hem=35+motion.bob(phase-2/24,1)
  p('indigo',32,17+b,25,21+b,tip+5,25+b,tip+1,26+b,tip-2,hem-3,
    tip+4,hem-5,tip,hem+1,tip+10,hem-2,27,26+b)
  p('iris',31,17+b,24,22+b,tip+3,27+b,tip,hem-2,tip+7,hem-5,
    tip+2,hem,tip+11,hem-4,27,24+b)
  line('blue',28,20+b,tip+5,26+b)
  line('sail',tip+5,25+b,30,17+b)
  line('brass_l',tip+1,26+b,tip+4,25+b)
  line('blue',tip+2,hem,tip+9,hem-3)
  line('lilac',tip+9,hem-3,tip+11,hem-4)
  line('indigo',tip+7,hem-6,tip+11,hem-7)
 end

 local function leg(near)
  local g
  if hit then g=row[near and 4 or 5]
  elseif air then g=(near and front or back)[air]
  elseif walk then g=(run and stride or gait)[(k+(near and 0 or 6))%12+1]
  elseif near then g={35,52,35,41,'flat'}
  else g={28,52,31,40,'flat'} end
  local hx=(near and 33 or 31)+shift
  local hy=29+hipY
  pose.leg(c,near,hx,hy,g,56)
 end
 layer('far leg'); leg(false)
 layer('near leg'); leg(true)
 layer('torso')
 -- Translate the belt with the hips while keeping the shoulders on their keys.
 dx=shift
 lean=lean-shift
 p('ink',32+lean,14+b,35+lean,14+b,35+lean,17+b,37+lean,19+b,36+round(lean/2),23+b,35,27+hipY,36,31+hipY,
   30,30+hipY,29,25+hipY,30,18+b)
 r('skin_d',33+lean,15+b,2,3)
 local recoil=(flinch or power or sweeping) and lean or 0
 p('sand',32+recoil,18+b,35+recoil,18+b,36+recoil,20+b,34,27+hipY,31,26+hipY)
 line('milk',35+lean,19+b,35+round(lean/2),22+b)
 p('indigo',30+lean,18+b,32+lean,18+b,33,26+hipY,30,31+hipY,28,33+hipY,30,25+hipY)
 line('leather',31+lean,18+b,35,25+hipY)
 r('ink',29,26+hipY,7,2);r('hide',30,26+hipY,5,1);d('sun',34,26+hipY)
 lean=lean+shift
 dx=flinch and k<5 and lean or (run and lean+1 or 0)
 layer('head')
 p('hair_d',32,11+b,28,9+b,23,12+b+hairlag,26,12+b+hairlag,
   22,15+b+hairlag,28,13+b,27,15+b)
 line('red',24,12+b+hairlag,28,10+b)
 line('copper',26,10+b,28,9+b)
 r('sun',30,11+b,1,2)
 -- Verbatim approved eight-pixel profile, including the shortened nose.
 c:grid(31+dx,8+b,{
  '..hrrh..', '.hcrrrh.', 'hrrhhrrh', 'hrhdslh.',
  'hhssseh.', '.hgdsss.', '..hgdsh.', '..hddh..'
 },{h='ink',r='hair',c='copper',d='skin_d',g='hair_d',s='skin',l='skin_l',e='outline'})
 -- Keep the eight-pixel profile. Pinch the eye, then lower the brow.
 if flinch and k<5 then
  -- Keep the approved jaw, mouth and neck. Only close the eyelid.
  d('ink',35,12+b)
 elseif flinch or guard then
  d('ink',34,11+b)
  d('ink',35,11+b)
  d('milk',35,12+b)
  d('ink',36,12+b)
  d('shade',35,14+b)
 end
 dx=shift
 layer('bag and vial')
 -- Keep the approved five-pixel satchel and three-pixel vial frame.
 local bagy=walk and motion.bob(phase-1/12,1) or 0
 line('leather_l',30,24+hipY,28,28+hipY+bagy)
 r('ink',27,27+hipY+bagy,5,5);r('leather',28,28+hipY+bagy,3,3)
 line('leather_l',27,28+hipY+bagy,30,28+hipY+bagy);d('sun',29,29+hipY+bagy)
 local vy=30+hipY+bagy
 r('ink',31,vy,3,4);d('brass_l',32,vy-1)
 r('purple',32,vy,1,3)
 d(motion.pulse(phase)>0.65 and 'ice' or 'lilac',32,vy+1)
 d('lilac',33,vy+2);d('sun',32,vy+3)
 dx=0
 -- Keep the near arm outside the belt gear through the return to idle.
 layer('near arm'); arm(true)
 dx=lean
 layer('collar')
 p('ink',28,16+b,33,17+b,36,16+b,36,19+b,32,19+b,27,21+b,29,18+b)
 p('shade',29,17+b,34,18+b,35,17+b,34,19+b,28,20+b)
 line('milk',29,17+b,33,18+b);line('linen_l',28,19+b,32,18+b)
 d('sail',35,17+b)
 r('brass',33,18+b,2,2);d('sun',33,18+b);d('lilac',34,18+b)
end

-- Build one row of the combat atlas. Column 0 is stationary, 1..42
-- follow Walk through Land in the movement atlas and 43..54 backstep.
local index=ROW or 1
local action,mode
if index<=11 then action,mode=strike,'palm'
elseif index<=26 then action,mode,index=heavy,'lift',index-11
elseif index<=41 then action,mode,index=pulse,'legs',index-26
else action,mode,index=hurt,'hurt',index-41 end
for col=0,54 do
 revision=(col==0 or mode=='hurt') and mode or 'legs'
 lower=nil
 if col>=43 then lower=-(col-43+37)
 elseif col>0 then lower=col+24 end
 draw(col+1,true,index-1,true,nil,action[index])
 s:duration(col+1,50)
end
return s

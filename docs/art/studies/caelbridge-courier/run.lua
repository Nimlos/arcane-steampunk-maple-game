-- Founders' Plaza courier. Last delivery before the bell. Floor (24,64).
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'}, {'blood','#a40f30'}, {'ruby','#ed3040'},
  {'wine','#560e2c'}, {'copper','#f39248'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=8, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  g='brass', G='brass_l', d='brass_d', S='sun', o='copper',
  m='milk', w='linen_l', a='shade', f='sail',
  c='skin_l', s='skin', r='skin_d', R='ruby', v='blood', V='wine',
  p='pants', P='pants_l', n='pants_d',
}

local tails = {
  '....iiiiii...............',
  '..iiRRRRvvii.............',
  '.iRRRvvvvvRRiii..........',
  'iRvvviiiiivvRRRiiii......',
  'iviii.....iivvvRRRRiiii..',
  'ii....iiiiiiiiiivvRRRRRii',
  '....iiRRRRRvvvvvvvvvvvvi.',
  '...ivvvvVVVVVVVVViiiiii..',
  '...iViiiiiiiiiiii........',
  '...ii....................',
}

local reach = {
  '.iii.....iii.',
  'igggi...icssi',
  'igggdi..isri.',
  '.iggdi.iGbi..',
  '..iggdiGdgi..',
  '..igggggdi...',
  '...igggddi...',
  '....igddi....',
  '.....iii.....',
}

local mail = {
  '.......iii.',
  '...iiiimmwi',
  'iiimmmmmwai',
  'iammmmmawwi',
  'iwaamRawwwi',
  'iwwwvvwwwii',
  '.iwwwwiii..',
  '.iwiii.....',
  '.ii........',
}

local thumb = {
  '..ii.',
  '.icci',
  'issi.',
  '.ri..',
}

local jacket = {
  '.......iiiiii.',
  '......iGGSffgi',
  '.....iGGGgmgdi',
  '....iGGGggwgdi',
  '....iGGggwgdi.',
  '....iGgggwgdi.',
  '...iGGggwgdi..',
  '...iGgggwgdi..',
  '...iggggwgdi..',
  '..ibhhhbSSbi..',
  '..ibbbbbbbi...',
  '.iGggggiddgi..',
  'igggdddiiddi..',
  'iiiiiii...ii..',
}

local head = {
  '..ii..iiii..',
  '...iiPPPPpi.',
  '.iiPPppppppi',
  '..ippppnrci.',
  '.ippnsrssei.',
  'iiinrGsrsssi',
  '..ininnirsi.',
  '...ii.irri..',
}

local knot = {
  '...iiiiii...',
  '..iRRRRRRii.',
  '.iRvvvRRRvvi',
  '.ivVVvvvvVi.',
  '..ii.iiiii..',
}

local bag = {
  '...................ii',
  '..................ilb',
  '.................ilbi',
  '................ilbi.',
  '...............ilbi..',
  '..............ilbi...',
  '...ii........ilbi....',
  '..iooliii...ilbi.....',
  '..illlllliiilbi......',
  '.illlllllllli........',
  '.ihhhllllllbi........',
  '.ilhhSghhhhi.........',
  '.ihhbggbbbbi.........',
  'ihhhhbhhhhi..........',
  'ibhhhhhhhbi..........',
  '.iiibbbbbbi..........',
  '....iiiiii...........',
}

local sleeve = {
  '........iiiii',
  '......iiSSGGi',
  '....iiSGGGGgi',
  '..iiGGGGgggi.',
  '.iGGGgggddi..',
  'iGGggdiiii...',
  'iGgdii.......',
  '.igggi.......',
  '..ibSGiiii...',
  '...ibbccssi..',
  '....iisrrri..',
  '......iiii...',
}

-- Delivery. Eight pixels of host travel per exposure. Each foot stays planted
-- for three frames, first flat and then on the toe. The raised hand carries
-- the envelope by one corner while the other arm drives the stride.
local pose = require('arcane.pose')
local gait = {
  {32,60,31,48,'flat'}, {24,60,30,50,'flat'},
  {16,57,24,49,'push'}, { 9,54,18,46,'hang'},
  {11,54,21,49,'hang'}, {16,49,27,50,'hang'},
  {27,54,33,45,'hang'}, {34,55,34,43,'reach'},
}
local rise = {0,2,0,-2}
-- Elbow and fist relative to the moving shoulder line.
local pump = {
  {17,33,23,37}, {19,35,26,38}, {23,37,30,37}, {27,37,34,35},
  {29,36,35,33}, {27,37,34,35}, {22,37,30,37}, {18,34,25,38},
}
-- Envelope, shoulder bag and trailing scarf offset at three folds.
local carry = {
  { 0,0, 0, 0, 0, 0, 0},
  { 0,0, 0, 1, 0,-1,-1},
  {-1,1, 2, 2, 2, 0,-2},
  {-2,2, 2, 0, 1, 2, 0},
  {-2,1, 0,-1,-1, 1, 2},
  {-2,2, 1, 1, 0,-1, 2},
  {-1,1, 2, 2, 2, 0, 0},
  { 0,0, 1, 0, 1, 2,-1},
}
local function round(n) return math.floor(n+.5) end
for f=1,8 do
  local dy=rise[(f-1)%4+1]
  local lx,ly,bx,by,root,mid,tip=table.unpack(carry[f])
  local function cel(name) return s:cel(name,f) end
  local function part(name,x,y,rows)
    cel(name):grid(x,y+dy,rows,key)
  end
  local legs=cel('stride')
  local function leg(near,step)
    pose.leg(legs,near,near and 24 or 22,38+dy,gait[step],64)
    if step==4 then
      legs:line(13,49,12,50,'ink')
    elseif step==6 then
      -- A near-horizontal shin needs the full calf thickness here.
      legs:grid(14,47,{
        '.........ii....',
        '.iiiiiiiillii..',
        'ibhbbgbbbllbbi.',
        '.ibbbbbbbiiiii.',
        '..iiiiiiii.....',
      },near and key or {i='ink',h='boot',b='boot',g='leather',l='leather_d'})
    end
  end
  leg(false,(f+3)%8+1)
  leg(true,f)
  if f==1 or f==5 then
    -- Close diagonal seams at the turned boot and leading thigh.
    legs:line(13,52,14,52,'ink')
    legs:line(11,53,12,53,'ink')
    legs:line(17,53,18,53,'ink')
    legs:px(19,52,'ink')
    legs:px(26,43,'ink')
  end

  -- Wind moves from knot to tips. Both streamers share the same root.
  local scarf=cel('scarf tails')
  local folds={tip,mid,root,dy}
  for i=0,24 do
    local j=math.min(i//8+1,3)
    local shift=round(folds[j]+(folds[j+1]-folds[j])*(i-(j-1)*8)/8)
    for y,row in ipairs(tails) do
      local colour=key[row:sub(i+1,i+1)]
      if colour then scarf:px(i+2,18+y+shift,colour) end
    end
  end
  part('far sleeve',27+lx,26+ly,reach)
  part('sealed letter',36+lx,19+ly,mail)
  part('thumb',35+lx,25+ly,thumb)
  part('short jacket',17,26,jacket)
  part('windblown hair and profile',23,17,head)
  part('scarf knot',21,24,knot)

  -- Keep the top of the strap fixed while the bag swings under the elbow.
  local satchel=cel('satchel')
  if f==1 then
    satchel:grid(7,27,bag,key)
  else
    for y,row in ipairs(bag) do
      for x=1,#row do
        local colour=key[row:sub(x,x)]
        if colour and x<=13 then satchel:px(6+x+bx,26+y+by,colour) end
      end
    end
    local length=8+by-dy
    for i=0,length do
      local x=27-round((8-bx)*i/length)
      local y=27+i+dy
      satchel:line(x-1,y,x+2,y,'ink')
      satchel:px(x,y,'leather_l')
      satchel:px(x+1,y,'boot')
    end
  end
  local arm=cel('near sleeve and fist')
  if f==1 then
    arm:grid(15,27,sleeve,key)
  else
    local ex,ey,fx,fy=table.unpack(pump[f])
    local function stroke(x0,y0,x1,y1,r,c)
      local n=math.max(math.abs(x1-x0),math.abs(y1-y0))
      for i=0,n do
        arm:circle(round(x0+(x1-x0)*i/n),round(y0+(y1-y0)*i/n)+dy,r,c,true)
      end
    end
    local wx,wy=round((ex+2*fx)/3),round((ey+2*fy)/3)
    stroke(25,29,ex,ey,2,'ink')
    stroke(ex,ey,wx,wy,2,'ink')
    stroke(25,29,ex,ey,1,'brass')
    stroke(ex,ey,wx,wy,1,'brass')
    arm:line(24,28+dy,ex-1,ey-1+dy,'brass_l')
    arm:line(24,28+dy,25,28+dy,'sun')
    arm:line(ex,ey-1+dy,wx,wy-1+dy,'brass_l')
    arm:line(wx-1,wy-1+dy,wx+1,wy+1+dy,'boot')
    arm:px(wx-1,wy-1+dy,'sun')
    arm:grid(fx-2,fy-2+dy,{'..iii.','.iccsi','iisssi','..irri','...ii.'},key)
  end
  s:duration(f,100)
end
s:tag('Delivery',1,8)
return s

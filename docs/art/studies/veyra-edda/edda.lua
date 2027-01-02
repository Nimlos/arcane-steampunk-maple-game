-- Edda Wren, Machinist of the Veyra lift market. Right-facing, 64 x 64.
-- White sleeves against the falls, saffron brass above gathered blues.
-- Her heels stay on row 63 while she brings the load down with one hand.
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#894037'},
  {'saddle','#b35b2d'}, {'rim','#eb9842'}, {'sun','#ffdd8a'},
  {'milk','#fff1ce'}, {'white','#fffaf2'}, {'fold','#bbb0bb'},
  {'seam','#796176'}, {'indigo','#242353'}, {'deep','#273b75'},
  {'blue','#2757a0'}, {'sky','#3785ce'}, {'lapis','#67b4e2'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=64, h=64, palette=palette}
local key = {
  i='ink', e='outline', B='hair_d', H='hair', C='hair_l',
  k='boot', h='hide', l='saddle', g='rim', G='sun',
  p='indigo', d='deep', b='blue', v='sky', V='lapis',
  c='skin_l', s='skin', r='skin_d',
  F='white', m='milk', w='linen_l', t='fold', a='seam',
}

-- The forward leg takes the weight. The other boot braces on the stone.
local stance = {
  '.......ibbbdddbddi....',
  '.......ivbbdddbddi....',
  '......ivvbbddpdbddi...',
  '......ivbbbdppdbbdi...',
  '.....ivvbbdpipdbbdi...',
  '.....ivbbbdi.ipdbddi..',
  '.....ivbbdi..ipdbddi..',
  '....iVvbddi..ipdbbdi..',
  '....ivvbdi...ipdbbdi..',
  '...ivvbbdi....idbbddi.',
  '...ivbbdi.....idbbbdi.',
  '...ibbddi.....idbdddi.',
  '..ibbbddi.....idbbddi.',
  '..ivvvbdi.....idbvbbdi',
  '.iVvvbbdi.....idbbbddi',
  '.ivvbdddi.....idbbdddi',
  '..ibbbdi.......iddddi.',
  '..iiiii........iiiii..',
  '..iglli........iglhi..',
  '..ihhki........ihhki..',
  '.ilhki.........ihhki..',
  '.ihhki.........ilhki..',
  '.ihhkii........ihhkii.',
  'ilhhhkki.......ihhhkki',
  'ihkgllhi.......ikhhlli',
  'iiiiiii........iiiiiii',
}

local apron = {
  '......iiiiiiiiii....',
  '......ihhhlGGGli....',
  '.....ikhhhkGigki....',
  '.....ilkkkklggki....',
  '....ilkhkihkikhhi...',
  '....iglhilllihllhi..',
  '...ilhhhillkihhlhi..',
  '...ikkkllhii.ihlli..',
  '..ilggGlhi...ihhli..',
  '..ihgllhhi...ihhlli.',
  '.ihhhlhhi.....ihlhi.',
  '.illhlhi......ihlli.',
  '.illllhi......igli..',
  '.ihggli.......iii...',
  '..iiiii.............',
}

local vest = {
  '....iiiii....',
  '...imwssri...',
  '..iFmFmcwmi..',
  '.iFlhmFmmli..',
  '.iFmlhmwmli..',
  'immmwlhwllhi.',
  'iwwtwlgllhhi.',
  '.iwtalllhhki.',
  '..itwihlhhki.',
  '...ihlllhhi..',
  '...ihllhhki..',
  '...ihhhkhki..',
  '...ikkkkkki..',
  '...ikhhhhki..',
}

local bun = {
  '..iii..',
  '.iCCBi.',
  'iCHHHGi',
  'iHHBggi',
  '.iBBBi.',
  '..iii..',
}
local profile = {
  '..iiiii..',
  '.iCCHHHi.',
  'iCHHHBBBi',
  'iHHHBccsi',
  'iHBHsceci',
  'iBBssccssi',
  '.iBBrrssi',
  '..iirscci',
  '...isrii.',
  '...issi..',
}

-- Counter-arm. Leave a small wedge of sky between elbow and ribs.
local akimbo = {
  '.......iii..',
  '......iFFmi.',
  '.....iFFmmwi',
  '....iFFmmwti',
  '...iFmmwtti.',
  '..immmwtii..',
  '.ittttai....',
  'iFmwwii.....',
  'immwi.......',
}
local flex = {
  'itrccii....',
  '.irscsiii..',
  '..iissccsi.',
  '....iirssi.',
  '......iii..',
}
local hip = {
  'itrcsii.ii.',
  '.irssccicsi',
  '..iirrccssi',
  '....iiirri.',
  '.......ii..',
}

-- Rolled linen. Each sleeve gives the elbow offset from the shoulder
-- followed by the top of the drawing relative to the shoulder.
local high = {5,-8, -10,{
  '...Fmw',
  '..mFmtw',
  '..wtattt',
  '..FFmwt',
  '.mFmmwt',
  '.mFmwt',
  '.mFmwt',
  'mFmwta',
  'mFmwt',
  'mmwtt',
  'mwta',
  'tta',
}}
local steep = {7,-7, -9,{
  '......Fm',
  '.....mFmw',
  '....tattmw',
  '....Fmttta',
  '...FFmwta',
  '..mFmwwt',
  '.mFmmwt',
  'mFmmwt',
  'mFmwt',
  'mwtt',
  'wtt',
  'ta',
}}
local guide = {8,-5, -6,{
  '........Fm',
  '......maFm',
  '....mmFawmt',
  '..mFFmmttaw',
  '.mFmmwwtta',
  'mFmmwtta',
  'mmwtta',
  'wtta',
  'ta',
}}
local level = {9,-3, -5,{
  '........FF',
  '......mtFmw',
  '...mFFmaFmw',
  '.mFFmmwtmwt',
  'mFmmwwwtatt',
  'mmwwwtta',
  'wwtta',
  'tta',
}}
local out = {9,0, -2,{
  'mFFmFmmtFFm',
  'FFmmmmmtFmw',
  'mmmwwwwamww',
  'wwwttttattw',
  'ttaaaa..tt',
}}
local low = {9,2, -2,{
  'mFF',
  'FFmmmmmtFF',
  'mmmmmmmtFmw',
  'wwwwwwwamww',
  'tttwtttattt',
  '...attattw',
  '.......tt',
}}

-- Forearm and the brass turn of the cuff. Offsets run from elbow to wrist.
local raised = {3,-8, 0,-9,{
  '..Ggl',
  '..Ggl',
  '..csr',
  '.ccsr',
  '.ccsr',
  '.csr',
  'ccsr',
  'ccsr',
  'csr',
}}
local tip = {5,-7, 0,-8,{
  '....Gg',
  '...cGgl',
  '...ccrh',
  '..ccsr',
  '.ccssr',
  '.ccsr',
  'ccsr',
  'ccr',
  '.r',
}}
local diagonal = {6,-6, 1,-7,{
  '....Gg',
  '...cGgl',
  '..ccsrh',
  '.ccssr',
  'ccssr',
  'ccsr',
  'csr',
  '.r',
}}
local reach = {7,-5, 1,-6,{
  '.....Gg',
  '....cGgl',
  '...ccsrh',
  '..ccssr',
  '.ccssr',
  'ccssr',
  'csrr',
  '.r',
}}
local sweep = {8,-3, 1,-4,{
  '......Gg',
  '....ccGgl',
  '..cccssrh',
  'cccssrr',
  'cssrr',
  '.rr',
}}
local across = {8,0, 1,-1,{
  'ccccccGg',
  'ssssssgg',
  'rrrrrrlh',
}}
local press = {8,2, 1,-1,{
  'ccc',
  'sssccc',
  'rrssccGg',
  '...rrsgl',
  '......lh',
}}

-- Palm drawings register on the outside of the cuff.
local open = {1,-5,{
  '...c',
  'c.cs',
  'ccsrs',
  'csr',
  'sr',
}}
local gather = {0,-5,{
  '..c',
  'c.cs',
  'ccs',
  '.cs',
  '.sr',
}}
local hold = {-1,-5,{
  '...c',
  '.c.cs',
  '.ccs',
  '.ccs',
  'csr',
}}
local point = {-2,-6,{
  '...c',
  '...c',
  '..css',
  'cccss',
  '.ccs',
  '.sr',
}}
local turn = {1,-4,{
  '..cc',
  '.csss',
  'ccs',
  'csr',
  'sr',
}}
local flat = {1,-1,{
  'ccccc',
  'cssssc',
  'rr',
}}
local curl = {1,-3,{
  '.ccc',
  'cccs',
  'cscss',
  'sr',
}}
local close = {0,0,{
  '.ccss',
  '.ssrs',
  '..r.s',
}}

-- Chin up to follow the load. As the deck levels, look along the arm.
local lookUp = {
  '..iiiii..',
  '.iCCHHHi.',
  'iCHHHHcsi',
  'iHHHBceci',
  'iHBHscsssi',
  'iBBssccri',
  '.iBBrscci',
  '..iirrii.',
  '...issi..',
  '...issri.',
}
local lookDown = {
  '..iiiii..',
  '.iCCHHHi.',
  'iCHHHHBBi',
  'iHHHBBcci',
  'iHBHscHsi',
  'iBBssceci',
  '.iBBrscssi',
  '..iirrcsi',
  '...isrii.',
  '...issri.',
}

-- The right arm straightens only after the wrist has climbed. The
-- thumb turns over before the fingers mark the latch on frame 44.
-- Sleeve, forearm, palm, shoulder x and y, head x and y, gaze.
local control = {
  {guide,reach,   open,    0, 0,  0, 0, profile},
  {level,diagonal,gather, -1, 0,  0, 0, profile},
  {out,  tip,     hold,   -1, 1, -1, 0, profile},
  {low,  raised,  hold,   -1, 1, -1, 1, profile},
  {low,  raised,  hold,   -1, 1, -1, 1, lookUp},
  {level,raised,  hold,    0, 0, -1, 0, lookUp},
  {guide,raised,  point,   0,-1, -1, 0, lookUp},
  {steep,raised,  point,   0,-1, -1,-1, lookUp},
  {high, raised,  point,   0,-1, -1,-1, lookUp},
  {steep,tip,     gather,  0,-1, -1,-1, lookUp},
  {level,reach,   curl,    1,-1,  0,-1, profile},
  {out,  sweep,   flat,    1, 0,  1, 0, profile},
  {low,  press,   close,   1, 0,  1, 0, lookDown},
  {low,  across,  close,   1, 1,  1, 1, lookDown},
  {low,  across,  close,   1, 1,  1, 1, lookDown},
  {low,  across,  close,   1, 1,  1, 1, lookDown},
  {low,  across,  close,   1, 0,  1, 1, lookDown},
  {out,  across,  close,   1, 0,  1, 0, profile},
  {level,across,  flat,    0, 0,  1, 0, profile},
  {level,sweep,   curl,    0, 0,  0, 0, profile},
  {guide,reach,   turn,    0, 0,  0, 0, profile},
  {guide,reach,   gather,  0, 0,  0, 0, profile},
  {guide,reach,   open,    0, 0,  0, 0, profile},
  {guide,reach,   open,    0, 0,  0, 0, profile},
}

-- At speaking distance the far elbow folds back. The right thumb
-- hooks over the belt beside its brass buckle.
local resting = {
  'mF',
  'mmmw',
  'mmwwt',
  '.mwwtt',
  '..mwwta',
  '...twtaa',
  '....attwm',
  '.....mwwt',
  '.....wwtt',
}
local thumb = {
  '.....wwtt',
  '..c.Gccsr',
  '.ccsGgsr',
  '.ssrghr',
  '..rrr',
}

local function figure(f, dx, dy, hx, hy, face, brace)
  local function part(name, x, y, rows)
    local cel = s:cel(name, f+1)
    cel:grid(x, y, rows, key)
    return cel
  end
  part('stance', 21, 38, stance)
  part('harness', 25+dx, 23+dy, vest)
  part('apron', 21, 34, apron)
  part('hair', 21+hx, 18+hy, bun)
  local head = part('face', 27+hx, 16+hy, face)
  if f==24 then head:line(33,20,34,20,'skin_d') end
  part('brace', 20+dx, 25+brace, akimbo)
  part('brace', 20+dx, 34+brace, brace==-1 and flex or hip)
end

local function draw(f, sleeve, forearm, palm, dx, dy, hx, hy, face)
  local arm = s:cel('control', f+1)
  local lift = (sleeve==high or sleeve==steep) and 1 or 0
  local x,y = 35+dx+lift,27+dy
  arm:grid(x,y+sleeve[3],sleeve[4],key)
  x,y = x+sleeve[1],y+sleeve[2]
  arm:grid(x+forearm[3],y+forearm[4],forearm[5],key)
  x,y = x+forearm[1],y+forearm[2]
  arm:grid(x+palm[1],y+palm[2],palm[3],key)
  if f==11 or f==43 or f==45 then
    arm:px(x-1,y-1,'milk')
  elseif f==44 then
    arm:px(x-1,y-1,'white')
    arm:px(x,y-1,'sun')
  end
  arm:outline('ink')
  figure(f, dx, dy, hx, hy, face, dy)
end

for f=0,31 do
  local breath = f>=5 and f<=14
  local glance = f>=10 and f<=18
  local fingers = f>=20 and f<=24
  local elbow = f>=19 and f<=26
  local wrist = f>=8 and f<=13
  draw(f, elbow and level or guide, (elbow or wrist) and diagonal or reach,
       fingers and gather or open, 0, breath and -1 or 0,
       0, (f>=8 and f<=16) and -1 or 0, glance and lookUp or profile)
end
for n,pose in ipairs(control) do draw(n+31,table.unpack(pose)) end

-- The shoulders follow her breath a frame apart. The head and buckle
-- hold still while she listens to the Traveller.
for f=56,63 do
  local rise = (f>=58 and f<=60) and -1 or 0
  local follow = (f>=59 and f<=61) and -1 or 0
  local arm = s:cel('control', f+1)
  arm:grid(35,25+rise,resting,key)
  arm:grid(35,33,thumb,key)
  arm:outline('ink')
  figure(f, 0, rise, 0, 0, profile, follow)
end
s:duration(100)
s:tag('Edda', 1, 64)
return s

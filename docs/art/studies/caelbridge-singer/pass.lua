-- Koi Ferry Terminal, right-facing touring soprano. Floor (24,64).
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'}, {'wine','#560e2c'}, {'rose','#c73672'},
  {'petal','#f484ae'}, {'velvet','#89214e'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=72, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hair', l='hair_l',
  v='velvet', p='petal', d='wine', r='rose',
  m='milk', w='linen_l', a='shade', f='sail', t='linen',
  G='sun', g='brass', J='rune', j='rune_d',
  c='skin_l', s='skin', u='skin_d',
}
local pose = require('arcane.pose')

local arm = {
  'iii',
  'itti',
  'iwtti',
  '.itti....iii',
  '.iwtai.iimwi',
  '..iwtaiwwti',
  '..iwggwtti',
  '...ittaii',
  '....iii',
}

local ticket = {
  '....iii',
  '..iimmfi',
  'iimmgrfi',
  'imfgrri',
  '.iffii',
  '.iii',
  '.iwi',
}

local dress = {
  '.........igggGGgi',
  '.........idvvvddi',
  '........irrrrvvvdi',
  '........iprvrprvdi',
  '.......iprrvrprvvi',
  '.......irrvvrrrvvdi',
  '......iprrvvrrrvvdi',
  '......irrvrprrrvvdi',
  '.....iprvvrprrrvvdi',
  '.....irrvvrprrrvvvdi',
  '.....irvvrprrrrvvvdi',
  '....irrvvrprrrvvvrdi',
  '....irvvdrrrrrvvvrdi',
  '...irrvdrprrrrvvvvdi',
  '...irvvdrprrrvvvvrvdi',
  '...irvvdrrrrrvvvvrvdi',
  '..irvvdrprrrrvvvvvgdi',
  '..ivvvdrprrrvvvvggvdi',
  '.irvvdrrrrrvvvggvdddi',
  '.irvvdrrrrrrggvdddii',
  'ivvvdrrrrGGgvddiii',
  'ivddrGGGGvdddii',
  'iGGggvvvvddii',
  'ivvvvvddiii',
  '.iiiiiii',
}

local bodice = {
  '....iuusi',
  '...iussui',
  '.iicccsusi',
  'iprrsssrrri',
  'irrprrrprvi',
  'irvrrrvrrvi',
  'irvrrrrvvdi',
  '.ivrrrvvdi',
  '.ivrrrvvdi',
  '.ivrrrvvi',
  '.ivrrrvvi',
}

local glove = {
  '...imwwi',
  '..imwwti',
  '..imwti',
  '.imwwti',
  '.imwti',
  'imwwti',
  'iwwtti',
  '.itwwtii',
  '..iawwGtii',
  '...iiggwwwi',
  '.....iitwti',
  '.......iii',
}

local ermine = {
  '....iiii',
  '..iimmmwii',
  '.immmmmwwwiii',
  'imwwwmmmmwwwwi',
  'iwwttwwwmmwGti',
  'iwtwittwwwGJgi',
  'itimmiiittgjii',
  '.ii.....iiii',
}

local face = {
  '...iiiii',
  '..ilhllhi',
  '.ilhhrccci',
  '.ihhbccsci',
  'ilhhsccesi',
  'ihbGussccsi',
  '.ihmbsscri',
  '.ibihiusci',
  '..ii..iiii',
}

local hat = {
  '......iiiii',
  '....iipprrri',
  '...ipprrrrvvi',
  '...irrrvvvddi',
  '..iggGGGGgggiii',
  '.ipprrrrrrrrrrvi',
  'irvvvddiiiiiiii',
  '.iiiiii',
}

local feather = {
  '....iiiii',
  '..iipmpppi',
  '.ipmpprrrpi',
  'ipppprvviipi',
  'iprrvii...iri',
  'irvii.....ivi',
  'ivi......iGgi',
  '.i.......iJji',
  '..........ii',
}

-- Each wrist pose fixes the corner of the pass. Her elbow leads and
-- the wrist opens, bringing the two fingertips level with her shoulder.
-- Pass x/y, then upper sleeve row. Every row begins at x26.
local reach = {
  [0]={33,24,27,arm},
  {33,25,27,{
    'iii',
    'itti',
    'iwtti',
    '.itti',
    '.iwtai...iii',
    '..iwtaiiimwi',
    '..iwggwwtti',
    '...ittatii',
    '....iiii',
  }},
  {34,23,27,{
    'iii',
    'ittii',
    'iwtti.....iii',
    '.iwtai..iimwi',
    '.iwwtiiimwti',
    '..iwtggwwti',
    '..iwttatii',
    '...iiiii',
  }},
  {35,22,27,{
    'iiii',
    'ittii......iii',
    'iwwtti...iimwi',
    '.iwttai.iimwti',
    '..iwwtiigwwti',
    '...iwttggwti',
    '....ittaaii',
    '.....iiii',
  }},
  {36,20,26,{
    'iiii........iii',
    'iwttii....iimwi',
    'iiwwtti..iiwwti',
    '..iwwttiigwwti',
    '...iwttggwtti',
    '....iwttatii',
    '.....iiiii',
  }},
  {37,19,25,{
    '.............iii',
    'iiii.......iimwi',
    'iwwtii...iiiwwti',
    'iiwwttiiigwwwti',
    '..iwwtggwwttii',
    '...iwttttaii',
    '....iiiiii',
  }},
  {38,19,25,{
    '..............iii',
    'iiii........iimwi',
    'iwwtiii...iiwwti',
    'iiwwttiiiigwwtti',
    '..iwwwtggwwttii',
    '...iwwttttaii',
    '....iiiiiii',
  }},
  {38,18,24,{
    '..............iii',
    '............iimwi',
    'iiii......iiwwti',
    'iwwtiiiiigwwwtti',
    'iiwwwttggwwttii',
    '..iwwtttttaii',
    '...iiiiiiii',
  }},
}
-- With the ticket raised she rolls it towards the porter's eye.
local broad = {
  '..iiiii',
  'iimmmmfi',
  'immggrfi',
  'imfgrrfi',
  '.ifffii',
  '.iiii',
  '.iwi',
}
local lift = {1,1,0,2,3,4,5,7,7,6,6}
local lower = {5,5,4,3,2,0,1,1,0}
local drift = {}
local function sway(start,keys)
  for i,h in ipairs(keys) do drift[start+i-1] = h end
end
sway(6,{-1,-1,0,1,1,1,2,2,1,0,-1,-1,0})
sway(23,{-1,-1,0,1,1,0})
sway(33,{-1,-1,0,1,1,0})
sway(46,{-1,-1,-1,0,0,1,1,1,0})

local function draw(f)
  local function cel(name) return s:cel(name,f+1) end
  local function part(name,x,y,rows)
    cel(name):grid(x,y,rows,key)
  end
  local legs = cel('stance')
  pose.leg(legs, false, 25,37, {27,60,27,49,'flat'},64)
  pose.leg(legs, true,  22,37, {20,60,22,48,'flat'},64)

  local stage = lift[f-6] or lower[f-28] or (f>=18 and f<=28 and 6 or 0)
  local r = reach[stage]
  part('far glove',26,r[3],r[4])
  part('boarding pass',r[1],r[2],stage>=5 and broad or ticket)
  part('rose velvet',11,34,dress)
  part('bodice',19,23,bodice)
  part('opera glove',16,28,glove)
  local breath = f>=11 and f<=18 or f>=50 and f<=56
  part('ermine and clasp',16,breath and 23 or 24,ermine)

  -- Glance down at the card before lifting the chin to ask for a nod.
  local dx = f>=15 and f<=26 and 1 or 0
  local dy = (f>=6 and f<=9 or f>=33 and f<=35) and 1
    or f>=12 and f<=22 and -1 or 0
  local portrait = {table.unpack(face)}
  if f==10 or f==29 or f==58 then
    portrait[5]='ilhhscsusi'
  elseif f>=6 and f<10 then
    portrait[5]='ilhhsccssi'
    portrait[6]='ihbGusscesi'
  elseif f>=16 and f<=25 then
    portrait[4]='.ihhbccuci'
    portrait[7]='.ihmbssrdi'
  end
  part('profile',19+dx,16+dy,portrait)
  part('bell hat',16+dx,12+dy,hat)

  -- The pin follows the hat. Successive columns lag towards the free tip.
  local pl = cel('plume')
  for x=0,12 do
    local h = drift[f+math.floor(x/4)] or 0
    local offset = x<=3 and h or x<=7 and h//2 or 0
    for y,row in ipairs(feather) do
      local color = key[row:sub(x+1,x+1)]
      if color then pl:px(9+x+dx,7+y+dy+offset,color) end
    end
  end
  s:duration(f+1,100)
end
for f=0,71 do draw(f) end
s:tag('Pass',1,72)
return s

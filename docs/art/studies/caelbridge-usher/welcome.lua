-- Koi Ferry Terminal usher, left profile, feet at (24,64).
-- The open glove sweeps towards the boarding arch.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'navy','#253251'}, {'serge','#35507a'}, {'welt','#6586ab'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=60, palette=palette}
local key = {
  i='ink', e='outline', h='pants_d', k='pants',
  a='hide', b='hair_l', f='skin_d', c='skin',
  n='navy', v='serge', w='welt', t='rune',
  m='milk', l='linen_l', u='linen', d='linen_d',
  G='sun', g='brass', B='brass_d',
}

-- Frame numbers in the keys start at zero. Each sleeve key sets the
-- elbow, the centre of its gold braid at the wrist and the glove pose.
local pose = require('arcane.pose')
local lower = {
  {15,31,10,30,'open'}, {16,32,11,32,'flat'}, {17,33,12,34,'flat'},
  {18,34,13,36,'low'},  {19,34,15,38,'low'},  {20,34,17,39,'down'},
  {20,34,18,40,'down'}, {20,34,19,40,'down'},
}
local lift = {
  {20,34,18,40,'down'}, {19,34,16,39,'down'}, {18,34,14,37,'low'},
  {17,33,12,34,'flat'}, {16,32,11,31,'open'}, {15,31,10,28,'open'},
  {14,30,9,26,'open'},  {14,29,9,25,'open'},  {14,29,9,25,'open'},
  {14,29,9,26,'open'},  {14,30,9,27,'open'},  {14,30,9,28,'open'},
}
local glove = {
  open={-7,-5,{
    '.iii....', 'immii.ii', '.immmimi', '..immmli', '...illlG', '....iiig',
  }},
  flat={-6,-3,{
    '....ii.', '..iimii', 'iimmmmi', 'immmlli', '.iiilii', '...ii..',
  }},
  low={-5,-2,{
    '...iii', '..imli', '.immli', 'immlii', 'imlii.', '.ii...',
  }},
  down={-3,-1,{
    '.iii.', '.imli', 'immli', 'imlli', 'illui', '.iii.',
  }},
}
-- Bow from the waist. Drop the brow a beat after the head starts moving.
local dip = {
  {1,0}, {2,1}, {3,2}, {4,2}, {4,3}, {4,3}, {4,3},
  {4,2}, {3,2}, {2,1}, {1,1}, {1,0},
}
local function round(x) return math.floor(x+.5) end
local function draw(t)
  local function cel(name) return s:cel(name,t+1) end
  local function part(name,x,y,rows)
    cel(name):grid(x,y,rows,key)
  end
  local lead,nod=table.unpack(dip[t-29] or {0,0})
  local blink=t==13 or t==34 or t==35 or t==51
  local breath=(t>=15 and t<=17 or t>=23 and t<=26 or t>=49 and t<=53) and 1 or 0
  local shoulder=round(lead*.65)
  local fall=round(nod*.5)-breath
  local sway=(t>=26 and t<=30 and 1 or t>=36 and t<=41 and -1 or 0)
  -- Weight over the back heel, front knee bent gently towards the arch.
  local legs = cel('stance')
  local left = {}
  function left:line(x, y, u, v, colour)
    legs:line(49-x, y, 49-u, v, colour)
  end
  function left:poly(points, colour)
    for _, point in ipairs(points) do point[1] = 49-point[1] end
    legs:poly(points, colour)
  end
  pose.leg(left, false, 23, 37, {21,60,22,49,'flat'}, 64)
  pose.leg(left, true, 27, 37, {28,60,29,49,'flat'}, 64,
           {pants_l='pants', hide='boot', boot='hide'})
  legs:line(21,46,21,49,'pants_l')
  legs:px(19,62,'ink')
  legs:px(26,62,'ink')
  legs:px(24,63,nil)
  local skirt = {
    '.....iiiiiiii....',
    '....illlluuudi...',
    '....illlluuudi...',
    '...illlluuuuudi..',
    '...imllluuluudi..',
    '..ilmllluuluuddi.',
    '..imllluulluuddi.',
    '.ilmluluulluuddi.',
    '.imllulmulluudddi',
    'ilmllulmullluuddi',
    'illluullluuluuddi',
    '.iiuuddduudduddi.',
    '...iiiiiiiiiiii..',
  }

  for i,row in ipairs(skirt) do
    local offset=round(sway*(i-1)/12)
    part('pleated linen',16+offset,35+i,{row})
  end

  local arm=lower[t-3] or (t>=12 and t<=20 and lower[8]) or lift[t-20]
  if not arm then
    part('invitation', 2, 24+fall, {
      '.iii.................',
      'immii.ii..........iii',
      '.immmimi.......iiiwwv',
      '..immmliiii..iivvvvnn',
      '...illlGgvviivvvvnnni',
      '....iiigGvvvvvvnnnii.',
      '.......igvvvnnnnii...',
      '........iinnnnii.....',
      '..........iiii.......',
    })
  else
    local ex,ey,wx,wy,hand=table.unpack(arm)
    local sleeve=cel('invitation')
    local function segment(x,y,u,v)
      local n=math.max(math.abs(x-u),math.abs(y-v))
      for i=0,n do
        local a,b=x+round((u-x)*i/n),y+round((v-y)*i/n)
        sleeve:circle(a,b,1,'navy',true)
        sleeve:px(a,b,'serge')
        sleeve:px(a-1,b-1,'serge')
      end
    end
    segment(21-shoulder,27+fall,ex,ey)
    segment(ex,ey,wx,wy)
    sleeve:line(20-shoulder,26+fall,18-shoulder,27+fall,'welt')
    sleeve:outline('ink')
    local g=glove[hand]
    sleeve:grid(wx+g[1],wy+g[2],g[3],key)
    if hand=='down' or hand=='low' then
      sleeve:line(wx-1,wy-1,wx+1,wy-1,'brass')
      sleeve:px(wx-1,wy-1,'sun')
    else
      sleeve:line(wx,wy-1,wx,wy+1,'brass')
      sleeve:px(wx,wy-1,'sun')
    end
  end

  -- The braid follows the shoulder while the belt and near glove stay put.
  local function tailored(name,x,y,rows)
    for i,row in ipairs(rows) do
      local v=y+i-1
      local d=round(shoulder*math.max(0,35-v)/11)
      local drop=round(fall*math.max(0,35-v)/11)
      part(name,x-d,v+drop,{row})
      if v==28 and fall<0 then part(name,x-d,29,{row}) end
    end
  end
  tailored('braided jacket', 18, 24, {
    '....iiiiii...',
    '...imllluvi..',
    '..iwmtlvvvni.',
    '.iwwtgvvvvni.',
    '.ivvvvnvnnni.',
    '.iGgggGvnnni.',
    '.ivvvvnvnni..',
    '..iGggGvnni..',
    '..ivvvnvnni..',
    '..innnnnnni..',
    '..iGGggggBi..',
    '..igBnnnnnni.',
    '.ivivvvvvnni.',
    '.iginnvvvnni.',
    '.i...iinnnnni',
    '.......iiiiii',
  })

  -- The near glove rests on her hip with a sliver of air inside the elbow.
  tailored('elbow', 26, 25, {
    '.iiii.....',
    'iGGggi....',
    'iwvvvni...',
    '.ivvvvni..',
    '..invvni..',
    '...invvni.',
    '....invni.',
    '.....ivni.',
    '....iGgni.',
    '..iimlGgi.',
    '.immluii..',
    '.illui....',
    '..iii.....',
  })
  -- Warm cheek, swept hair and a small drop earring in front of the bun.
  part('profile', 19-lead, 16+nod-breath, {
    '..iiii.......',
    '.ihkkhi..ii..',
    '.ihhhhhiikki.',
    '.icfbhhiihhhi',
    blink and '.icfbfhhghhhi' or '.iefbfhhghhhi',
    blink and 'ieffbbfhiihi.' or 'icffbbfhiihi.',
    '.ifabGhi..i..',
    '.ifbagi......',
    '..iiibi......',
  })
  -- The pin follows the nod a beat after the brim.
  local trail=(t>=31 and t<=33 or t>=39 and t<=40)
  part('pillbox and feather pin', 18-lead, 11+nod-breath, {
    trail and '...........ii' or '..........iii',
    trail and '.........igGi' or '.........iGGi',
    '.....iiiiggi.',
    '..iiiwwvigi..',
    '.iwwvvvGgi...',
    '.ivvvGGgi....',
    '.iGGgBii.....',
    '..iii........',
  })
  s:duration(t+1,100)
end
for t=0,59 do draw(t) end
s:tag('Welcome',1,60)
return s

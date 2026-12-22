-- Saloon observer, 48x64. The telescope cup begins at (32,27).
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'sail','#fcd598'},
  {'copper','#f39248'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=48, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l', d='leather',
  m='milk', w='linen_l', n='linen', a='linen_d', f='sail',
  G='sun', g='brass', o='copper', T='rune', t='rune_d',
  c='skin_l', s='skin', r='skin_d', S='iron_l', j='iron',
}

s:tag('Focus', 1, 48)
local pose = require('arcane.pose')

-- Distances from the eyecup. The shoulder starts the return while the
-- eye is still checking the horizon. The pack follows on its own strap.
local function withdraw(t)
  if t < 7 or t >= 32 then return 0 end
  if t < 12 then return ({1,2,3,4,4})[t-6] end
  if t < 26 then return 5 end
  return ({4,4,3,2,2,1})[t-25]
end

-- Brace against the barrel, roll the ring down, then relax the grip.
-- The telescope lives on the cabin layer behind the fingers.
local grip = {
  [0]={
    '...ii',
    '..icsi',
    '.icsri',
    'icssi',
    'isri',
    'iGgi',
  },
  {
    'iiiii',
    'icccsi',
    'icssri',
    'isrri',
    'iGgi',
    'igGi',
  },
  {
    '.iii',
    'iccci',
    'issri',
    'isrri',
    'iGgi',
    'igGi',
  },
  {
    'iiiii',
    'icccsi',
    'issrri',
    'isrri',
    'isri',
    'iGgi',
  },
}

for frame=1,48 do
  local t = frame-1
  local away = withdraw(t)
  local lift = away//2
  local shoulder = withdraw(t+1)//2
  local pack = withdraw(t-1)//2
  local blink = t == 11 or t == 12 or t == 28
  local turn = 0
  if t >= 15 and t < 20 then turn = 1
  elseif t >= 20 and t < 23 then turn = 2
  elseif t >= 23 and t < 29 then turn = 3 end
  local function part(name, x, y, rows)
    s:cel(name,frame):grid(x,y,rows,key)
  end

  local legs = s:cel('stance',frame)
  s:duration(frame,100)
  pose.leg(legs, false, 20,40, {26,60,28,49,'flat'},64)
  pose.leg(legs, true,  18,40, {15,58,21,50,'push'},64)
  -- Close the contours at the sloping seams and turn the lifted heel.
  legs:px(18,45,'ink')
  legs:px(24,46,'ink')
  legs:line(22,52,22,53,'ink')
  legs:px(30,52,'ink')
  legs:px(16,57,'boot')
  legs:px(17,57,'ink')
  legs:px(15,58,'hide')
  legs:px(16,58,'boot')
  legs:px(25,60,'boot')
  legs:px(26,60,'boot')

  local coat = {
    '..........iiiiii',
    '........iifwwnni',
    '......iilllhnani',
    '.....illlddhhai',
    '....illldddhhi',
    '...illlddddhhi',
    '..illlddddhhi',
    '..ildddddhhi',
    '.ilddddhhhi',
    '.idddhhhhbi',
    '.ihhhhbbggi',
    'ibbbbbgGGi',
    'illhhhbiii',
    'iddhhhhi',
    'ihhhbbi',
    'iiiiii',
  }
  -- Pivot the coat around the fixed belt, lengthening the lapel at full reach.
  for row, cloth in ipairs(coat) do
    local dx = row <= 5 and shoulder or row <= 9 and shoulder//2 or 0
    local dy = row <= 5 and shoulder//2 or 0
    part('field coat',13-dx,28+row-dy,{cloth})
  end
  if shoulder == 2 then part('field coat',12,33,{coat[6]}) end

  part('knapsack', 10-pack,26-pack//2, {
    '......iiii',
    '....iifogli',
    '...ifoollldi',
    '..iglllllldi',
    '.igllllllddi',
    '.illllldddbi',
    'illldddbbbi',
    'iddbbbgGhhi',
    'ibbllddghhi',
    '.ilddddhhi',
    '.idddhhhi',
    '..ibbbbi',
    '...iiii',
  })

  part('windblown whiskers', 25-away,23-lift, {
    '..iiii',
    '.iSSjji',
    'iSSjjjji',
    'iSjSSrci',
    blink and 'ijscsrrc' or 'ijscssec',
    'ijrsssci',
    'ijjSwmmi',
    '.ijjSjsi',
    '..iiiii',
  })
  local dip = (t >= 9 and t <= 12) or (t >= 31 and t <= 34)
  part('linen sun hat', 19-away,18-lift, {
    dip and '..' or 'ii',
    dip and 'iii.....iiiii' or 'iTii....iiiii',
    dip and 'itTTi.iiwwwnni' or '.iTTi.iiwwwnni',
    dip and '.iittimwwwnnni' or '..ittimwwwnnni',
    '...iigwnnaabbi',
    '....iGbbbnwwnni',
    '..iimwwwnniiii',
    '.iwnnniiii',
    '..iiii',
  })

  -- Opening the elbow keeps the cuff below the same ring through the lean.
  if shoulder == 2 then
    part('sleeve',20,30,{
      '..iiii',
      '.ifollii',
      'iollldddi......iGgi',
      'illldddddi.....ioGi',
      '.ildddddddi...illdi',
      '..iddddddddi.illdi',
      '...ihdddddddllddi',
      '....iihdddddlldi',
      '......ibhhhhhhi',
      '.......iiiiiii',
    })
  elseif shoulder == 1 then
    part('sleeve',21,31,{
      '..iiii',
      '.ifollii......iGgi',
      'iollldddi.....ioGi',
      'illldddddi...illdi',
      '.ildddddddi.illdi',
      '..idddddddiillddi',
      '...ihddddddllddi',
      '....ihddddddddi',
      '.....ibhhhhhhi',
      '......iiiiiii',
    })
  else
    part('sleeve', 22,31, {
      '..iiii',
      '.ifolli......iGgi',
      'iolllddi.....ioGi',
      'illlddddi...illdi',
      '.ilddddddi.illdi',
      '..iddddddiillddi',
      '...ihdddddllddi',
      '....ihdddddddi',
      '.....ibhhhhhi',
      '......iiiiii',
    })
  end

  local handY = (turn == 1 or turn == 2) and 26 or 27
  part('fingers',36,handY,grip[turn])
  if turn == 1 or turn == 2 then
    part('cuff',35,32,{'illdi','ilddi'})
  end
  -- Light moves across the watch crystal as it catches the saloon windows.
  if t >= 19 and t <= 22 then
    local watch = s:cel('fingers',frame)
    watch:px(37+(t-19)//2,30,'milk')
    if t == 20 then
      watch:px(37,31,'milk')
      watch:px(38,30,'sun')
    end
  end
end
return s

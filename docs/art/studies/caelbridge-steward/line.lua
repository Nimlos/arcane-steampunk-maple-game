-- Glasswater Landing pier steward, facing left. 48x64 study, floor (24,64).
-- The right hand welcomes arrivals while the left gathers the ferry line.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'indigo','#292052'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=60, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  m='milk', w='linen_l', a='shade', t='linen', d='linen_d',
  G='sun', g='brass', y='brass_l', u='rune', v='rune_d', n='indigo',
  c='skin_l', s='skin', r='skin_d', S='iron_l', j='iron',
  P='pants_l', p='pants', q='pants_d',
}

-- Mooring, six seconds. Zero-based cues. Each key is the far elbow,
-- wrist and open hand as the palm turns up, then sweeps from the wrist.
local hands = {
  reach = {-6,-3,{'iii..ii','icciiisi','.icssssi','..irrssr','....iiss','......ir'}},
  turn = {-5,-5,{'ii','iciii','iccsiii','.icssisi','..issssi','...irssr','....iirr'}},
  out = {-4,-6,{'.ii','icci','icsi','.icsiii','.isscsi','..isssi','...isri','...iri'}},
  high = {-2,-6,{'.ii','icci','icsi','icsiii','icscsi','isssi','.isri','.iri'}},
  back = {-2,-6,{'..ii','.icci','.icsi','.icsi','icssi','isssi','isri','iri'}},
}
local wave = {
  {16,34,14,33,'reach'}, {15,32,12,30,'reach'}, {14,30,11,26,'turn'},
  {14,28,11,24,'out'}, {14,27,12,22,'out'}, {14,27,13,22,'high'},
  {14,27,14,22,'back'}, {14,27,14,22,'back'}, {14,27,13,22,'high'},
  {14,28,11,23,'out'}, {14,28,10,24,'out'}, {14,28,10,24,'out'},
  {14,28,11,23,'out'}, {14,27,13,22,'high'}, {14,27,14,22,'back'},
  {14,27,14,22,'back'}, {14,27,13,22,'high'}, {14,28,12,23,'high'},
  {14,29,11,24,'out'}, {14,30,11,26,'turn'}, {15,31,11,28,'turn'},
  {15,32,12,30,'reach'}, {16,33,13,32,'reach'}, {16,34,14,33,'reach'},
}
-- First the weight drops into the front knee, then the line comes up
-- against the vest. The lower bight swings past the hand on the return.
local haul = {
  {0,1,0}, {0,1,1}, {-1,0,1}, {-2,-2,2}, {-3,-4,2},
  {-4,-5,1}, {-4,-5,0}, {-4,-5,-1}, {-4,-5,-2}, {-4,-5,-2},
  {-4,-4,-1}, {-3,-4,-1}, {-2,-3,-1}, {-1,-2,-2}, {0,-1,-2},
  {0,0,-1}, {0,0,0}, {0,0,1}, {0,0,1}, {0,0,0},
}
local pose = require('arcane.pose')
for t=0,59 do
  local function cel(name) return s:cel(name,t+1) end
  local function part(name, x, y, rows)
    cel(name):grid(x,y,rows,key)
  end
  local arm = wave[t-4]
  local dx,dy,swing = table.unpack(haul[t-33] or {0,0,0})
  local brace = (t>=34 and t<=38) and 1 or 0
  local nod = (t>=22 and t<=28)
  local tilt = (t>=23 and t<=26)
  local blink = t==3 or t==24 or t==25 or t==46
  local shoulder = (t>=9 and t<=19 or t>=38 and t<=44) and -1 or brace
  local drop = nod and (tilt and 2 or 1) or shoulder
  local lean = (nod or brace==1) and -1 or 0

  -- Brace the forward knee under the chin, rear heel planted behind the coil.
  local legs = cel('dock boots')
  local left = {}
  function left:line(x, y, u, v, colour)
    legs:line(48-x, y, 48-u, v, colour)
  end
  function left:poly(points, colour)
    for _, point in ipairs(points) do point[1] = 48-point[1] end
    legs:poly(points, colour)
  end
  pose.leg(left, false, 22, 37, {20,60,20,48,'flat'}, 64)
  pose.leg(left, true,  26, 37, {28,60,26+brace,49,'flat'}, 64,
           {pants_l='pants', hide='boot', boot='hide'})
  legs:line(19,41,19,48,'ink')
  legs:line(20,41,20,48,'pants_l')
  legs:line(25,44,25,48,'pants_l')

  if arm then
    local x,y,u,v,palm = table.unpack(arm)
    local c = cel('welcome')
    local side = y-v >= x-u
    for i=-1,1 do
      c:line(21,27+shoulder+i,x,y+i,i==-1 and 'linen_l' or 'linen')
      c:line(21,28+shoulder+i,x,y+1+i,i==1 and 'linen_d' or 'linen')
    end
    for i=-1,1 do
      local a,b = side and i or 0,side and 0 or i
      c:line(x+a,y+b,u+a,v+b,i==1 and 'skin_d' or 'skin')
    end
    c:line(x-1,y,x+1,y-1,'linen_l')
    c:px(x-1,y,'milk')
    c:px(x,y+1,'linen')
    c:outline('ink')
    local hand = hands[palm]
    part('welcome',u+hand[1],v+hand[2],hand[3])
  else
    part('welcome', 8, 26, {
      '...........iii',
      '...........iwwi',
      '..........iwwti',
      'iii..ii...iwtti',
      'icciiisi.iwttdi',
      '.icssssiimwtdi',
      '..irrssriwttdi',
      '....iissriddi',
      '......irrrdi',
      '......iiii',
    })
  end

  -- Sea-green waistcoat, folded collar and brass clasp.
  part('waistcoat',18,24+shoulder,{
    '...iiiiiii',
    '..iwrsrwtti',
    '.iumwstwwvvi',
    '.igvwtwvvvvvi',
    'iGguwwvvvnnni',
    'iuvvtvvvnnnni',
    'ivvvvvvnnnni',
    'ivvvvvvnnnni',
    '.ivvvvnnnni',
    '.ivvvvnnnni',
    '.ivvvvnnnni',
  })
  part('waistcoat',18,34,{
    '.ihGGghbbbi',
    '.ibgghbbbbi',
    '.iPppppqqqqi',
    '.iPppqpqqqqi',
    '.iPppqpqqqqi',
    '.iPpqqipppqi',
    '.iPqqi.ipppi',
  })

  -- Silver plait with a brass tie, clear of the line below.
  local braid = {
    '.iii',
    'iSSji',
    'ijwSji',
    '.ijjSSi',
    '..iSjjji',
    '...iSwji',
    '....ijjSi',
    '.....iSji',
    '.....iGgi',
    '......iSSi',
    '......ijji',
    '.......ii',
  }
  local flick = (t>=23 and t<=25 or t>=36 and t<=39) and 1
                or (t>=28 and t<=30 or t>=41 and t<=43) and -1 or 0
  for row,pixels in ipairs(braid) do
    local trail = row>7 and flick or row>4 and 0 or lean
    part('plait',25+trail,18+drop+row,{pixels})
  end
  part('swept fringe and hoop',19+lean,16+drop,{
    '.iiiii',
    'imwwSSi',
    'iwSSSSji',
    tilt and '.iccSjji' or '.icsSjji',
    blink and 'icarsSji' or 'icesrSji',
    'icssrsji',
    nod and '.irsaSGi' or '.israSGi',
    nod and '.icsrjgi' or '.icssrgi',
    '..iiirr',
  })

  part('nose',18+lean,21+drop,{'icc'})

  if dy < -1 then
    part('rolled sleeve',24,26+shoulder,{
      '..iiii',
      '.imwwwi',
      '.iwwwtti',
      '.iwwttdi',
      '.iwtttdi',
      '..iwtddi',
      '..itddi',
      '...iii',
    })
    part('rolled sleeve',24+dx,31+dy,{
      '....ii',
      '...imwwi',
      '..iwwwttdi',
      '..iicstddi',
      '.icssrri',
      '.icssri',
    })
  else
    part('rolled sleeve',24,26+dy,{
      '..iiii',
      '.imwwwi',
      '.iwwwtti',
      '.iwwttdi',
      '.iwtttdi',
      '..ittddi',
      '..imwwwi',
      '..iwwtti',
      '..iccsi',
      '..icssi',
      '.icssri',
    })
  end

  -- Two turns around the palm. Leave the eye of the coil open.
  local rope = {
    '....iiiiii',
    '..iiGGyyygi',
    '.iGyglllyggi',
    '.iygi....igli',
    'iGgli....igli',
    'iygli....igli',
    'iygli....igli',
    'iygli....igli',
    'iglli....igli',
    'iglli....igli',
    'iglli....igli',
    '.iglli..iggli',
    '.ilgggiigggi',
    '..ihggyygli',
    '...iilllii',
    '....iiii',
  }
  for row,pixels in ipairs(rope) do
    local sway = math.floor(swing*(row-1)/15+0.5)
    part('ferry line',25+dx+sway,34+dy+row,{pixels})
  end
  part('grip and tucked end',24+dx,36+dy,{
    '..iccssi',
    '..iccssri',
    '..issrri',
    '..irrii',
    '.iGyggi',
    '..iggli',
    '...iiygi',
    '.....igi',
    '.....ili',
    '.....ii',
  })
  s:duration(t+1,100)
end
s:tag('Mooring',1,60)
return s

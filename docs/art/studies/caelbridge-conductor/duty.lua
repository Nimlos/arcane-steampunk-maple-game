-- Central Station conductor. A left-facing 48x64 study for Caelbridge.
-- Floor (24,64). First Crossing idle eye line y20, shoulder y26, knee y49.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'}, {'indigo','#292052'},
  {'lilac','#ac88ff'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  v='coat_l', p='coat', d='coat_d', n='indigo',
  m='milk', w='linen_l', a='shade', f='sail',
  G='sun', g='brass', L='lilac',
  c='skin_l', s='skin', r='skin_d', S='iron_l', j='iron', k='iron_d',
}

-- Ledger, eight seconds at 10 fps. All cues below count from zero.
-- The far elbow leads the greeting. Keys give elbow x,y and wrist x,y.
-- His hand clears the top edge of the ledger before climbing to the brim.
local salute = {
  {18,32,17,31}, {16,32,14,29}, {15,31,12,26},
  {14,29,12,22}, {14,27,13,20}, {14,26,14,20},
  {14,25,14,19}, {14,24,14,18}, {14,24,14,18},
  {14,25,14,19}, {14,26,14,20}, {14,27,12,20},
  {15,29,11,23}, {16,31,13,27}, {18,32,16,30},
}
local turn = {
  {19,34,18,31}, {18,34,18,30}, {18,34,19,29},
  {18,34,19,28}, {18,34,19,28}, {17,33,18,27},
  {16,32,16,26}, {15,32,14,26}, {15,32,12,27},
  {15,32,12,28}, {16,33,13,28}, {17,34,15,29},
  {18,34,17,30}, {19,34,18,31},
}
-- The pages pivot at the spine (15,32), one pixel higher while reading.
local leaf = {
  {'...ii', '.iimw', 'imwa.'},
  {'..ii.', '.imwi', '.iwai', 'iwa..'},
  {'.ii.', 'imwi', 'iwai', 'iwai', 'ia..'},
  {'ii..','imwi','imwi','.iwi','.ia.'},
  {'ii...', 'imwi.', '.iwwi', '..iaw'},
  {'ii....', 'imwii.', '.iwwwa'},
}
local pose = require('arcane.pose')
local function draw(t)
  local function cel(name) return s:cel(name, t+1) end
  local function part(name, x, y, rows)
    cel(name):grid(x, y, rows, key)
  end

  local reading = t >= 8 and t <= 29
  local bow = t >= 62 and t <= 66
  local blink = t == 6 or t == 32 or t == 45 or t == 65
  local lift = (t >= 7 and t <= 30 or t >= 41 and t <= 46) and -1 or 0
  local breath = (t >= 39 and t <= 45 or t >= 57 and t <= 60) and -1 or 0
  local lean = (reading or bow) and -1 or 0
  local nod = (t >= 7 and t <= 31 or bow) and 1 or breath
  local tip = (t==64 or t==65) and 2 or (t==63 or t==66) and 1 or 0
  local legs = cel('stance')
  local left = {}
  function left:line(x, y, u, v, colour)
    legs:line(48-x, y, 48-u, v, colour)
  end
  function left:poly(points, colour)
    for _, point in ipairs(points) do point[1] = 48-point[1] end
    legs:poly(points, colour)
  end
  pose.leg(left, false, 23, 37, {20,60,22,48,'flat'}, 64)
  pose.leg(left, true,  25, 37, {27,60,27,49,'flat'}, 64,
           {pants_l='pants', hide='boot', boot='hide'})
  legs:line(21,43,20,48,'pants_l')
  legs:line(19,44,19,45,'ink')
  legs:px(21,61,'hide')

  -- Far arm behind the lapel and book. The gold piping follows the cuff.
  local greeting = salute[t-56]
  local arm = greeting or turn[t-9]
  local sleeve = cel('far sleeve')
  if arm then
    local x,y,u,v = table.unpack(arm)
    for i=-1,1 do
      sleeve:line(21,27+breath+i,x,y+i,i==1 and 'indigo' or 'coat_d')
      sleeve:line(x+i,y,u+i,v,i==-1 and 'coat' or 'coat_d')
    end
    sleeve:line(u-1,v,u+1,v,'brass')
    sleeve:px(u-1,v,'sun')
    sleeve:outline('ink')
  end

  -- A breath lifts the shoulder and collar. Belt and hem stay planted.
  part('uniform', 18, 24+breath, {
    '....iiiiii...',
    '...ifmwwapi..',
    '..ivwLgpvppi.',
    '.ipvmgpppddi.',
    '.ippwpppdddi.',
    'ivppvpppdddi.',
    'ipgpppppdddi.',
    'ipppppppdddi.',
    'ipppppppdddi.',
    'ipppppppdddi.',
  })
  part('uniform', 18, 33, {
    'ipgppppdddi..',
    'ippppppdddi..',
    'ippppppdddi..',
    '.ipppppdddi..',
    '.ippppddddi..',
    '.iiiiiiiiii..',
    '.ihGGhhhbbbi.',
    '.iiggiibbbbi.',
    '.ipippdddddi.',
    '.ipipppppddi.',
    '.iiinppppddi.',
    '...iinpppdddi',
    '.....iinnpddi',
    '.......iiiiii',
  })

  part('head', 19+lean, 16+nod, {
    '..iiii..',
    '.ijjjji.',
    'ijjkkjji',
    '.icsrSji',
    blink and '.icrssji' or reading and '.ierssji' or '.iesssji',
    'icssrski',
    'imwSSsi.',
    '.irjsji.',
    '..iii...',
  })
  local brim = 'peaked cap and wing pin'
  if tip>0 then
    part(brim,16+lean,13+nod-tip,{
      '....iiiiii..',
      '..iivvvpppi.',
      '..ippGGGppdi',
      '..iGggpdddi.',
      '.iigdddddi..',
      'iiiidddddi..',
      '....iiiiii..',
    })
  elseif reading then
    part(brim,16+lean,13+nod,{
      '......iiii..',
      '...iiivpppi.',
      '..ivvGGGppdi',
      '..ipggpdddi.',
      '..iGdddddi..',
      '.iigiiiiii..',
      'iiii........',
    })
  else
    part(brim, 16+lean, 13+nod, {
      '....iiiiii..',
      '..iivvvpppi.',
      '..ippGGGppdi',
      '..iGggpdddi.',
      '.iigdddddi..',
      'iiiiiiiiii..',
    })
  end

  -- The near glove stays cupped against the leather binding.
  part('sleeve', 17, 26+lift, {
    '........iiii.',
    '.......iGggi.',
    '.......ivppdi',
    '.......ivppdi',
    '.......ippddi',
    '.......ippddi',
    '.......ippddi',
    '......iippddi',
    '...iiGvpppddi',
    '...igpppppddi',
    '...igppppddi.',
    '...igdddddi..',
    '....iiiiii...',
  })
  local glove = cel('far glove')
  if arm then
    local u,v = arm[3],arm[4]
    if greeting then
      glove:grid(u-1,v-3,{'..ii.','iimwi','imwi.'},key)
    else
      glove:grid(u-2,v-2,{'.ii.', 'imwi', 'iawi'},key)
    end
  end
  part('ticket ledger', 9, 29+lift, {
    '.ii.........',
    'imwii....ii.',
    'ihfwwiiimmi.',
    '.ihlawimwli.',
    '.ibhlhaali..',
    '..ibhllhi...',
    '...ibhhbimww',
    '....ibbiwwaa',
    '.....iiiiii.',
  })
  local page = cel('turning leaf')
  local paper = leaf[t-13]
  if paper then
    local x = ({15,15,15,13,11,10})[t-13]
    page:grid(x,32-#paper,paper,key)
  end
  s:duration(t+1,100)
end

for t=0,79 do draw(t) end
s:tag('Ledger',1,80)
return s

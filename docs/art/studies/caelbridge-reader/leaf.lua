-- Saloon reader turns a page, then looks up at the student opposite.
-- Right profile, 48x64, fixed seat and planted heel. Beats below are zero based.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=80, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  v='coat_l', p='coat', d='coat_d',
  m='milk', w='linen_l', u='linen', a='shade', f='sail',
  G='sun', g='brass', c='skin_l', s='skin', r='skin_d',
  D='pants_d', P='pants', L='pants_l',
}
s:tag('Leaf', 1, 80)
local pose = require('arcane.pose')

-- A corner lifts, curls over the spine and flattens under its own weight.
-- Each grid ends on the open V of the page block, above the gilt binding.
local leaves = {
  [26]={35, '.iii.', 'imwi.', 'wui..'},
  [27]={34, '..iii', '.imwi', 'imwui', 'wuui.'},
  [28]={33, '..iii', '.imwi', '.imwi', 'imwui', 'wuuui'},
  [29]={32, '.iii.', 'imwi.', 'imwui', 'imwui', 'iwwui', 'iuuui'},
  [30]={31, 'iii..', 'imwi.', 'imwui', 'imwui', 'iwwui'},
  [31]={30, 'iii..', 'imwi.', 'imwwi', 'iwwwi'},
  [32]={29, 'iii...', 'immwi.', 'iwwwui'},
  [33]={28, '.iiii..', 'immwwui'},
  [34]={28, '.iimwi.'},
}

-- Wrist and fingertip offsets from the far grip, relative to the moving cover.
local reach = {
  [24]={0,-1}, [25]={0,-2}, [26]={-1,-3}, [27]={-2,-4},
  [28]={-3,-5}, [29]={-4,-6}, [30]={-5,-5}, [31]={-6,-4},
  [32]={-5,-3}, [33]={-3,-2}, [34]={-1,-1},
}

local function draw(frame)
  local t = frame-1
  local function part(name, x, y, rows)
    local cel = s:cel(name, frame)
    cel:grid(x, y, rows, key)
    return cel
  end

  -- A small pendulum about the raised knee. Keep the shin length as it swings.
  local swing = 0
  if t >= 5 and t <= 17 then
    swing = t >= 8 and t <= 13 and 2 or 1
  elseif t >= 21 and t <= 27 then
    swing = -1
  elseif t >= 34 and t <= 40 then
    swing = 1
  elseif t >= 48 and t <= 60 then
    swing = t >= 51 and t <= 56 and -2 or -1
  elseif t >= 65 and t <= 72 then
    swing = 1
  end
  local ankle = 38+swing
  local height = swing == 2 and 53 or swing == -2 and 55 or 54
  local legs = s:cel('crossed boots', frame)
  s:duration(frame,100)
  pose.leg(legs, false, 21,43, {28,60,30,46,'flat'}, 64)
  pose.leg(legs, true,  19,43, {ankle,height,32,41,'reach'}, 64)
  legs:px(ankle-2,height+3,nil)
  legs:px(28,58,'boot')
  legs:line(27,60,28,61,'boot')
  legs:px(29,52,'hide')
  legs:px(29,54,'hide')
  for y=47,51,2 do
    local x = 32 + math.floor((ankle-32)*(y-41)/(height-41)+0.5)
    legs:px(x,y,'leather_l')
  end

  -- The seated folds turn sharply at the raised knee under the book.
  part('lap', 15, 39, {
    '...............iiii..',
    '..........iiiiiLPPPi.',
    '....iiiiiiLLPPPPPPPi.',
    '..iiLLLPPPPPPPPDDPPi.',
    '.iPPPPPPPPDDiiiDDiPPi',
    '.iPPPPDDiiDDDDDiiiLPi',
    '..iiiiiiDDDDDDDDi....',
    '........iiiiiiDDi....',
    '.............iDDi....',
  })
  part('waistcoat', 15, 28, {
    '......iiii...',
    '....iimwrai..',
    '...iLPwmwwi..',
    '..iLPPPwmgi..',
    '..iPPPDuwui..',
    '.iPPPPDDuDi..',
    '.iPPPPDDgDi..',
    '.iPPPDDDDDi..',
    'iPPPPDDDgDi..',
    'iPPPDDDDDDi..',
    'iPDDDDDDgDi..',
    'iDDDDDDDDi...',
    'ihhhbbggi....',
    '.ibbbbbbi....',
    '.iDDDDDi.....',
    '..iiiii......',
  })

  -- The chin comes forward as the eye follows the student, the crown tips back.
  local glance = t >= 38 and t <= 52
  local liftChin = t >= 40 and t <= 50
  local profile = part('profile', liftChin and 16 or 17, liftChin and 19 or 20, {
    '....ii.....',
    '..iiPPiiii.',
    '.iPLPPDDDDi',
    'iLPPDDDPDi.',
    '.iPDDrscci.',
    glance and '.iDDcggGei.' or '.iDDcgGeci.',
    glance and 'iDDDrssccci' or 'iDDDrsscsci',
    '.iiDrsrssi.',
    '...iirrii..',
  })
  if liftChin then
    profile:grid(20,28,{'iirri.'},key)
  end
  if t == 11 or t == 37 or t == 53 or t == 71 then
    profile:px(24,25,'skin_d')
  elseif t == 40 or t == 41 then
    profile:px(23,24,'milk')
  end

  local lift = 0
  if t >= 25 and t <= 33 then lift = 2
  elseif t >= 23 and t <= 35 then lift = 1 end
  -- Elbow stays at the waist. The cuff leads the near forearm up to the book.
  local cuffs = {
    [0]={
      '.iwwuai......',
      '.iwuua...iii.',
      'imwwwi.iimwui',
      'iwwuuiimwwuai',
      'iwuwwwuwwuai.',
      '.iuuuwuuaii..',
      '..iaaaiii....',
      '...iii.......',
    },
    [1]={
      '.iwwuai..iii.',
      '.iwuua..imwui',
      'imwwwiiimwuai',
      'iwwuuiimwuai.',
      'iwuwwwuwuai..',
      '.iuuuwuaii...',
      '..iaaaii.....',
      '...iii.......',
    },
    [2]={
      '.iwwuai.imwui',
      '.iwuua.iimwai',
      'imwwwiimwuai.',
      'iwwuuiiwuai..',
      'iwuwwwuaii...',
      '.iuuuuai.....',
      '..iaaai......',
      '...iii.......',
    },
  }
  local arm = part('rolled sleeve',16,31,{
    '...iii.......',
    '..imwwi......',
    '..imwui......',
    lift == 2 and '.imwwui..iii.' or '.imwwui......',
  })
  arm:grid(16,35,cuffs[lift],key)
  local dx,dy = table.unpack(reach[t] or {0,0})
  local top = 31-lift
  local fingers = part('far fingers',37+dx,top+2+dy,{
    '.ii.',
    dx < 0 and 'icsi' or 'icri',
    'issi',
    'iri.',
    'ii..',
  })
  if dx < 0 then
    -- The wrist passes behind the sheet.
    fingers:grid(38+dx,top+5+dy,{'rsi','rri','ii.'},key)
  end
  part('gilt travelogue', 26, top, {
    '.ii.........ii',
    '.imwii....iimi',
    '.igwmmiiimwgi.',
    '..ipgwwawmvgi.',
    '..igppgfgppi..',
    '...ivpdgdpgi..',
    '...igppgpgi...',
    '....iggggi....',
    '.....iiii.....',
  })
  part('thumb on cover', 27, top+4, {
    '.ii..',
    'icsii',
    'isssr',
    '.irri',
    '.iii.',
  })

  local leaf = leaves[t]
  if leaf then
    local page = part('turning page',leaf[1],top+4-#leaf,{table.unpack(leaf,2)})
    if t <= 31 then
      -- The bent index catches the corner, then releases it just past vertical.
      page:grid(38+dx,top+3+dy,{'csi','sri','.i.'},key)
    end
  end
end

for frame=1,80 do draw(frame) end
return s

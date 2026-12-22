-- Saloon student follows the page and nods to the reader. 48x64, anchor (24,64).
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'},
  {'wine','#842c52'}, {'rose','#c95170'}, {'blush','#fc8991'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=80, palette=palette}
local key = {
  i='ink', e='outline', d='hair_d', h='hair', a='hair_l',
  c='skin_l', s='skin', t='skin_d', G='sun', g='brass',
  m='milk', w='linen_l', l='linen', k='linen_d',
  u='blush', r='rose', v='wine',
}
s:tag('Lesson', 1, 80)

-- Bend the knees under the pleats. The rear heel lifts under the seat.
local pose = require('arcane.pose')
local boots = s:layer('boots')
local left = {}
function left:line(x, y, u, v, colour)
  boots:line(48-x, y, 48-u, v, colour)
end
function left:poly(points, colour)
  for _, point in ipairs(points) do point[1] = 48-point[1] end
  boots:poly(points, colour)
end
pose.leg(left, false, 21, 42, {26,58,31,45,'push'}, 64)
pose.leg(left, true,  23, 42, {35,60,34,45,'flat'}, 64,
         {hide='boot', boot='hide'})

-- Brass braid turns with the hem. A long fold draws back to the hip.
local skirt = s:layer('skirt')
skirt:grid(9, 40, {
  '..........iiiiiiiiii',
  '.....iiiiimwwwlllllki',
  '....imwwwwwwwllllllkki',
  '...imwwwwllllllkkkkkki',
  '...iwwwwllllkkkkkkkki',
  '..iwwwwllkkklllliiii',
  '..iwwwllkllllkiii',
  '..iwwllklwwwlki',
  '..iwwllklwwwlki',
  '.iwwllkklwwllkki',
  '.iwwllkklwwllkki',
  '.iwwllkklwwllkki',
  'iwwllkkllwwlllkki',
  'iwwllkkllwwlllkki',
  'iGGglkkllwwlllggi',
  'iwwlggggggggggkki',
  '.iiiwwllllllliii',
  '....iiiiiiiii',
}, key)

-- Three pitches from the hip. The collar moves past the braced elbow.
local shawl = {
  [0]={
    '......iiii',
    '.....isttuii',
    '....imwwuurri',
    '....iwlGrrvrri',
    '...imlgrrvvrrri',
    '...iwlrruvvrrri',
    '...ilrruvvrrvrri',
    '...ikrrrvrrrvvri',
    '....ivvvrrrvvvri',
    '....illvrrrvvrvri',
    '.....ilvrrvvrvvvi',
    '.....ikvvvrrvvvri',
  },
  [1]={
    '.....iiii',
    '....isttuii',
    '...imwwuurri',
    '...iwlGrrvrri',
    '..imlgrrvvrrri',
    '..iwlrruvvrrrri',
    '..ilrruvvrrvrri',
    '..ikrrrvrrrvvrri',
    '...ivvvrrrvvvvri',
    '...illvrrrvvrvri',
    '....ilvrrvvrvvvri',
    '.....ikvvvrrvvvri',
  },
  [2]={
    '',
    '...iiiiiii',
    '..isttuurri',
    '.imwwuurvrri',
    '.iwlGrrvvrrri',
    '.imlgrrvvrrrri',
    '.iwlrruvvrrvrri',
    '.ilrruvrrrvvvrri',
    '..ikrrvrrrvvvvri',
    '...ivvvrrrvvvrvri',
    '....ilvrrvvrvvvri',
    '.....ikvvvrrvvvri',
  },
}
local sleeve = {
  [0]={
    '..........iuuri',
    '..........irrri',
    '.........iirrvvi',
    '.........ilrrvvi',
    '.......iimwlvvi',
    '.....iiwmwwlki',
    '..iiimwwlwlki',
  },
  [1]={
    '.........iuuri',
    '.........irrri',
    '........iirrvvi',
    '........ilrrvvi',
    '......iimwlvvi',
    '....iiwmwwlki',
    '..iimwwllwlki',
  },
  [2]={
    '........iuuri',
    '........irrri',
    '.......iirrvvi',
    '.......ilrrvvi',
    '.....iimwlvvi',
    '...iiwmwwlki',
    '..imwwllwlki',
  },
}

-- Zero-based beats shared with Leaf. The page peaks at 29.
local function lean(t)
  if t >= 26 and t <= 34 then return 2 end
  if t >= 23 and t <= 37 then return 1 end
  return 0
end

for f=1,80 do
  local t = f-1
  if f > 1 then
    s:cel('boots',f):copy_from(boots)
    s:cel('skirt',f):copy_from(skirt)
  end
  s:duration(f,100)

  -- A tension fold travels down the shawl, then releases at the seat.
  local pitch = lean(t)
  local fold = lean(t-2)
  local breath = (t >= 11 and t <= 18) or (t >= 57 and t <= 64)
  local wrap = s:cel('rose shawl',f)
  wrap:grid(14,27,shawl[pitch],key)
  if breath then
    wrap:grid(16,28,{
      '...istuuii',
      '..imwuurrri',
      '.imlGrrvvrri',
      '.iwlgruvvrrri',
    },key)
  end
  wrap:grid(16,39,{
    fold > 0 and '....iivrrvvrrvvi' or '....iivrrvvvrvvi',
    fold > 0 and '......ivvvvrrvvi' or '......ivvvvvrrvi',
    fold == 2 and '.......iivrrrvvi' or '.......iivrrvvvi',
    '.........ivvvvi',
    '..........iiii',
  },key)

  -- The eyes follow the lifted corner, meet the reader and dip in answer.
  local high = t >= 28 and t <= 30
  local glance = t >= 40 and t <= 52
  local dip = t >= 45 and t <= 48
  local low = t == 46 or t == 47
  local blink = t == 9 or low or t == 68
  local x = 14-pitch
  if t >= 25 and t <= 35 then x = x-1 end
  if (t >= 28 and t <= 32) or dip then x = x-1 end
  local y = 21
  if (pitch == 2 and not high) or low then y = 22
  elseif glance and not dip and t ~= 44 and t ~= 49 then y = 20 end

  local head = s:cel('head',f)
  head:grid(x,y,{
    '..iiii..',
    '.iaahhi.',
    'iahhhddi',
    low and 'ihcshhdi' or 'iccshhdi',
    blink and 'ictsshdi' or 'icesshdi',
    y == 20 and 'icssstsi' or 'iccsstsi',
    '..icsii.',
    '...iis..',
    '....it..',
  },key)
  if y == 20 then
    head:grid(x+4,y+9,{'its'},key)
  elseif x == 10 then
    head:grid(x+6,y+7,{'ti','ts'},key)
  elseif x < 14 and pitch < 2 then
    head:grid(x+6,y+7,{'st','tw'},key)
  end
  s:cel('pinned bun',f):grid(x+6,y-2-(low and 1 or 0),{
    '..iii',
    '.iahhi',
    'iGhddi',
    'Ggddi',
    'gdgii',
    'dgi',
    'di',
  },key)

  -- The sleeve bunches against the wrist. Fingers stay on the knee.
  local arm = s:cel('sleeve',f)
  arm:grid(12,32,sleeve[pitch],key)
  if breath then
    arm:grid(21,31,{
      '.iuuri',
      '.iurri',
      '.irrrvi',
    },key)
  end
  arm:grid(12,39,{
    '.iccswwllkki',
    'icstsiklkii',
    'istsstiii',
    '.iiiii',
  },key)
end
return s

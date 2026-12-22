-- Koi saloon customer, 48x64. A bow of thanks, thumb hooked in the strap.
-- Feet at (24,64). The cabin draws the porcelain behind the fingertips.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=72, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  H='hair', L='hair_l', D='hair_d', G='sun', g='brass',
  m='milk', w='linen_l', n='linen', a='shade', f='sail',
  c='skin_l', s='skin', r='skin_d', T='rune_l', t='rune', d='rune_d',
}
local reach = {
  '......iii.',
  '.....iwnni',
  '.....iwnni',
  '.....innai',
  '...iiwnnai',
  '..iGwnnnai',
  '.icgnwnnai',
  'icssiaaai.',
  'sssriiii..',
  '.iii......',
}
local jacket = {
  '...iiii.....',
  '..iwwnnii...',
  '.imwmwwnni..',
  '.iwwwwwnaai.',
  'iwwnwwwnnai.',
  'iwwnwwwnnai.',
  'iwwgwwwnnai.',
  '.iwnwwnnnai.',
  '.iwnwwnnnai.',
  '.iwnwwnnnai.',
  '..iwnwnnnnai',
  '..iGghhhbbbi',
  '..iggbbbbbi.',
  '..iwnwnnnnai',
  '..iwnwwnnnai',
  '.iwniwwnnnai',
  '.inniiwnnnai',
  '.iii..iinnaai',
  '........iiiii',
}
local strap = {
  'ihhi.....',
  'ilhhi....',
  '.ilhhi...',
  '..ilhhi..',
  '...ilhhi.',
  '....ilhhi',
  '.....ihhi',
  '......ihhi',
  '.......ihi',
  '.......ihi',
  '.......ihi',
}
local bag = {
  '.iiiiiii.',
  'iillllhhi',
  'ilhhhhbbi',
  'ihhhghbbi',
  'ibbGGgbbi',
  'ihbgghbbi',
  'ihhhhbbbi',
  '.ibbbbbi.',
  '..iiiii..',
}
local sleeve = {
  '....iii...',
  '...imwwi..',
  '...iwwwni.',
  '..iiwwwni.',
  '.icsiwwni.',
  'icssiwwnni',
  'issrgwwnni',
  '.iiignwnni',
  '....iannai',
  '.....iaai.',
  '......ii..',
}
local knot = {
  '.....iiii.',
  '...iiTttdi',
  '..iTttddi.',
  '.itttdi...',
  '..iitdi...',
  '....idi...',
  '.....i....',
}
local profile = {
  '...ii.ii.',
  '.iiLLiHi.',
  'iLLHHHHHi',
  '.iHHHDHDi',
  '.iccsDHDi',
  '.iessrsDi',
  'icsssrDi.',
  '.irsrri..',
  '..issii..',
  '...ii....',
}

-- Turn the cheek down towards the cup. The fringe falls last.
local nod = {
  '....ii.ii',
  '..iiLLiHi',
  '.iLLHHHHi',
  'iHHHHDHDi',
  '.iHssDHDi',
  '.iccsrsDi',
  '.iessrDi.',
  'icsssri..',
  '..irsri..',
  '...iii...',
}
local bow = {
  '.....iiii.',
  '...iiLHHi.',
  '..iLLHHHDi',
  '.iLHHHDDDi',
  'iHHHHsrDi.',
  '.iHccrsi..',
  '..iaasri..',
  '..icssri..',
  '...irsri..',
  '....iii...',
}

-- Draw the fingertips higher on the webbing as the shoulder comes back.
local gather = {
  '....iii...',
  '..iimwwi..',
  '.icsiwwni.',
  'icssiwwni.',
  'issrgwwni.',
  '.iiignwnni',
  '....iwwnni',
  '....iwnnni',
  '....iannai',
  '.....iaai.',
  '......ii..',
}

local pose = require('arcane.pose')
local function stance(frame, bend)
  local legs = s:cel('stance', frame)
  local left = {}
  function left:line(x, y, u, v, colour)
    legs:line(48-x, y, 48-u, v, colour)
  end
  function left:poly(points, colour)
    for _, point in ipairs(points) do point[1] = 48-point[1] end
    legs:poly(points, colour)
  end
  pose.leg(left, false, 24+bend, 37+bend, {27,60,28+bend,49,'flat'}, 64)
  pose.leg(left, true,  21+bend, 37+bend, {20,60,22+bend,49,'flat'}, 64)
  legs:line(20-bend,43+bend,19-bend,48,'pants')
  legs:line(25-bend,43+bend,25-bend,48,'pants_l')
end

-- Zero-based saloon clock. Weight moves onto the front knee after the
-- head leads. Hold the bow, then let the shoulders bring the head up.
local depth = {1,2,3,4,5,5,5,5,4,3,2,1,0}
local head = {
  [0]={0,0,profile}, {1,0,profile}, {3,1,nod},
  {5,2,nod}, {6,4,bow}, {7,5,bow},
}
for t=0,71 do
  local frame = t+1
  local d = depth[t-22] or 0
  local lean = math.max(0,d-1)
  local bend = d>=3 and 1 or 0
  local drop = lean//2
  local tug = t>=35 and t<=38
  local lift = (t==36 or t==37) and 1 or 0
  stance(frame,bend)
  s:duration(frame,100)

  -- The crook of the far elbow disappears inside the jacket silhouette.
  -- Keep the grip anchored on the cabin's porcelain at world (155,244).
  s:cel('reach',frame):grid(14,28,reach,key)
  local function jacketShift(y)
    return bend + math.floor((lean-bend)*math.max(0,35-y)/11 + 0.5)
  end
  local coat = s:cel('cutaway jacket',frame)
  for i,row in ipairs(jacket) do
    local y = 23+i
    coat:grid(18-jacketShift(y),y+bend,{row},key)
  end
  local leather = s:cel('satchel strap',frame)
  for i,row in ipairs(strap) do
    local y = 25+i
    leather:grid(21-jacketShift(y)-lift,y+bend-lift,{row},key)
  end
  s:cel('brass clasp',frame):grid(26-bend,36+bend-lift,bag,key)
  local arm = s:cel('sleeve',frame)
  for i,row in ipairs(tug and gather or sleeve) do
    local shift = math.max(bend,lean-(i-1)//3)
    arm:grid(21-shift,25+i+bend,{row},key)
  end
  local silk = s:cel('silk knot',frame)
  silk:grid(16-lean,23+drop,knot,key)
  local x,y,face = table.unpack(head[d])
  local hair = s:cel('windblown fringe',frame)
  hair:grid(15-x,16+y,face,key)
  if t==11 or t==53 then
    hair:px(17,21,'skin_d')
  elseif t==28 or t==29 or t==30 then
    hair:grid(8,25,{'iiHH','iHH','iH','i'},key)
  end
end
s:tag('Thanks',1,72)
return s

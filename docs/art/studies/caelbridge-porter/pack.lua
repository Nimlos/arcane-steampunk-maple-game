-- Terminal porter, 48x64. Bracing a passenger's camping kit on the quay.
-- Left profile. Anchor (24,64), eye two rows lower under the weight.
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'red','#c35b39'}, {'copper','#f39248'}, {'sun','#ffdd8a'},
  {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'pine','#244045'}, {'moss','#37705a'}, {'leaf','#609255'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=72, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  r='red', t='copper', G='sun', g='brass', o='brass_d',
  m='milk', w='linen_l', a='shade', n='linen_d',
  c='skin', s='skin_d', d='hair_l', D='hair',
  P='pine', M='moss', L='leaf',
}
local pack = {
  '....iiiiii.......',
  '..iiLLLlhMi......',
  '.iLLLLLlhMMi.....',
  'iLLLLMMlhMMi.....',
  'iLLMMMMlhiPMi....',
  'iMMMMPPGgiPMi....',
  '.iPPPMMogiPMMi...',
  '.iMMMMMPPMMMPi...',
  '..iMMMMMMMMMPPi..',
  '..iMMMMMMLLLMPi..',
  '...iMMMMLLLlhMPi.',
  '...iMMMMLMMlhMPi.',
  '....iMMMMPPgMPPi.',
  '....iMMPPMMPPPPi.',
  '.....iPPPMMPPPPPi',
  '.....iPPPPPPPbbbi',
  '......iPPbbbhhii.',
  '.......ibhhiii...',
  '.......iiii......',
}
local roll = {
  '.......iiii..',
  '.....iimwwni.',
  '...iimhbwwni.',
  '..imwwhbnnai.',
  '.imwwnnhaii..',
  'immmwnnai....',
  'iwannaii.....',
  'iwnwai.......',
  '.iaai........',
  '..ii.........',
}
local coat = {
  '...iiiii.......',
  '..imwwagi......',
  '..iwwgggoi.....',
  '.iggggoolhi....',
  '.iggooolllhi...',
  '.ioooolllhhi...',
  '.illlllhhhhbi..',
  '.illllhhhhhbbi.',
  '..illlhhhhbbbi.',
  '..illhhhhbbbbi.',
  '...ihhhbbbbbbi.',
  '...iibbbbiiiii.',
  '....iGGhhhhhbi.',
  '....iggibbbbbi.',
  '....iiillhhhhbi',
  '.....illhhhbbbi',
  '.....ihhbbiiii.',
  '.....iiiii.....',
}
local face = {
  '..iiii..',
  '.iDbbbi.',
  '.issdbbi',
  '.issddbi',
  '.iessdbi',
  'icsdbdbi',
  '.idDDbi.',
  '.iwDbi..',
  '..ibi...',
  '...i....',
}
local cap = {
  '......iii.',
  '....iittri',
  '..iittrrhi',
  '.ittrrrhi.',
  '.irrttrrhi',
  'itrrhiiii.',
  '.iii......',
}
local strap = {
  '.......iii.',
  '.....iilhhi',
  '...iiGlhii.',
  '..iGlhbii..',
  '..iglbi....',
  '.ilhbi.....',
  '.ihbi......',
  'ihbi.......',
  '.ihbi......',
  '..ihbi.....',
  '...ihbi....',
  '....ihbi...',
  '.....ihi...',
}
local arm = {
  '.....iii....',
  '....imwwi...',
  '....iwwwai..',
  '....iwwwni..',
  '.....iwwnai.',
  'ii...iwnnai.',
  'isi.iimwwni.',
  'idsiwwnnaai.',
  '.iawwwnnaai.',
  '..iwnnaaai..',
  '...iiiiii...',
}
local grip = {
  '..ii..',
  '.issii',
  'icsdsi',
  'issddi',
  '.iddDs',
  '..iiiD',
}

-- On the downward nod, the front of the cap tips over the brow.
local bowed = {
  '....iiii..',
  '...iDbbbi.',
  '..issddbi.',
  '..issddbi.',
  '..isssdbi.',
  '.icessdbi.',
  '.isdDDbi..',
  '..iwDbi...',
  '...ibi....',
}
local tipped = {
  '......iii.',
  '.....ittri',
  '...iitrrhi',
  '..ittrrrhi',
  '.irrttrrhi',
  '.itrrhiii.',
  'itrrhi....',
  '.iiii.....',
}
-- The fist pulls down on the webbing to seat the load higher.
local pull = {
  '.....iii....',
  '....imwwi...',
  '....iwwwai..',
  '....iwwwni..',
  '....iwwwni..',
  '.....iwwnai.',
  '.....iwnnai.',
  'ii...iwnnai.',
  'isi.iimwwni.',
  'idsiwwnnaai.',
  '.iawwwnnaai.',
  '..iwnnaaai..',
  '...iiiiii...',
}
local pose = require('arcane.pose')
local function stance(legs, hip, bend)
  local left = {}
  function left:line(x, y, u, v, colour)
    legs:line(48-x, y, 48-u, v, colour)
  end
  function left:poly(points, colour)
    for _, point in ipairs(points) do point[1] = 48-point[1] end
    legs:poly(points, colour)
  end
  -- Lead knee folds further and the hips sink. Both ankles stay fixed.
  pose.leg(left, false, 21, 38+hip, {18,59,23+bend,49,'toe2'}, 64)
  pose.leg(left, true,  24, 38+hip, {27,60,29+bend,49,'flat'}, 64,
           {pants_l='pants', hide='boot', boot='hide'})
  legs:line(22,41+hip,18-bend,48,'pants_l')
  if bend==0 then legs:px(23,46,'ink') end
end

-- Hitch from frame 36. Each row sets the hip, forward knee reach,
-- shoulder lean, bag height and bedroll height relative to rest.
local lift = {
  {0,0,0,0,0}, {0,0,0,1,1}, {1,1,-1,1,1}, {1,2,-1,2,2},
  {2,3,-2,3,2}, {3,4,-2,4,3}, {3,4,-2,4,4}, {3,4,-2,4,4},
  {2,3,-2,4,4}, {0,1,-1,2,3}, {-1,-1,0,-1,0}, {-2,-2,1,-4,-3},
  {-1,-1,1,-5,-5}, {0,0,1,-4,-5}, {1,1,0,-2,-3}, {1,1,0,0,-1},
  {1,1,-1,0,0}, {0,0,-1,-1,0}, {0,0,0,-2,-2}, {0,0,0,-2,-3},
  {0,0,0,-2,-2}, {0,0,0,-2,-2}, {0,0,0,-2,-2}, {0,0,0,-1,-2},
  {0,0,0,-1,-1}, {0,0,0,-1,-1}, {0,0,0,-1,-1}, {0,0,0,0,-1},
}
local function draw(f)
  local function cel(name) return s:cel(name,f+1) end
  local hip, bend, lean, load, lag = table.unpack(lift[f-35] or lift[1])
  local nod = ({-1,-1,0,1,2,3,3,2,1,0,-1,-1})[f-19] or 0
  local tuck = nod>=2 or (f>=40 and f<=44)
  local blink = f==5 or f==26 or f==44 or f==61
  local brace = f>=44 and f<=52
  local breathe = (f>=6 and f<=10 or f>=65 and f<=68) and -1 or 0
  local chest = hip+breathe
  local head = chest + nod
  if f>=13 and f<=18 then head = -1 end
  if f==45 or f==46 then head = head+1 end

  stance(cel('stance'),hip,bend)
  local packX = lean
  cel('canvas pack'):grid(21+packX,17+load,pack,key)
  cel('bedroll'):grid(21+packX,13+lag,roll,key)

  -- Shoulder shifts forward over the knees while the belt stays over the hips.
  local body = cel('waistcoat')
  for j,row in ipairs(coat) do
    local offset = math.floor(lean*(1-(j-1)/17)+.5)
    body:grid(15+offset,23+chest+j,{row},key)
  end

  local hx = 12+lean
  if f>=12 and f<=19 or nod>=1 then hx=hx-1 end
  local profile=cel('profile')
  if f>=13 and f<=18 then
    -- Expose the neck as he cranes forward to read the ticket.
    profile:grid(16,23,{'iii','isi','ih'},key)
  end
  if tuck then
    profile:grid(hx-1,17+head,bowed,key)
    if blink then profile:px(hx+2,22+head,'skin_d') end
  else
    profile:grid(hx,18+head,face,key)
    if blink then profile:px(hx+2,22+head,'skin_d') end
  end
  cel('watch cap'):grid(hx-1,15+head,tuck and tipped or cap,key)

  local strapCel=cel('shoulder strap')
  strapCel:grid(14+lean,24+chest,strap,key)
  if brace then
    strapCel:line(15+lean,31+chest,17+lean,36+chest,'hide')
  end
  cel('rolled sleeve'):grid(16+lean,27+chest,brace and pull or arm,key)
  cel('grip'):grid(13+lean,29+chest+(brace and 2 or 0),grip,key)
  s:duration(f+1,100)
end
for f=0,71 do draw(f) end
s:tag('Pack',1,72)
return s

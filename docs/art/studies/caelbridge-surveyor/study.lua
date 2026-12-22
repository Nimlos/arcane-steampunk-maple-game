-- Founders' Plaza lift surveyor, 48x64. Looking left over an unfolded
-- elevation to check the span of the arch. Floor anchor (24,64).
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=80, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', p='pants', d='pants_d',
  a='pants_l', c='skin', r='skin_d', u='hair_l', f='hair',
  t='rune_d', T='rune', k='iron_d', G='sun', g='brass',
  m='milk', w='linen_l', l='linen', v='shade',
}
local coat = {
  '.....iiiiii...',
  '....iwwTTti...',
  '...iTGwtTtti..',
  '..iTtlTtttki..',
  '..ittlttttki..',
  '.itttttttkki..',
  '.ittgttttkki..',
  '.ittttttkkki..',
  '.ittttttkkki..',
  '..itttttkki...',
  '..itttttkki...',
  '..itttttkki...',
  '..itttttkki...',
  '..itttttkki...',
  '..igGhhhbbi...',
  '..igghbbbbi...',
  '..itktttkki...',
  '..itktttkkki..',
  '.ittigttkkki..',
  '.ittittttkkki.',
  '.itikttttkkki.',
  'itikitttttkki.',
  'iti.itgtttkkki',
  'ii..iittttkkki',
  '......iiigggki',
  '.........iiiii',
}
local level = {
  '...iiiii..',
  '..iappdpdi',
  '..irrddpdi',
  '.iGGgrdddi',
  '.iGewgrudi',
  '.icGruufdi',
  '..iruufGi.',
  '..iruffi..',
  '...iii....',
}
local sleeve = {
  '.......iii..',
  '......iTTti.',
  '......itttki',
  '......itttki',
  '......itttki',
  '......ittkki',
  '......ittkki',
  '.....iittkki',
  '..iiGTTttkki',
  '.ittgttttkki',
  '.ittgtttkkki',
  '..ikkkkkkki.',
  '...iiiiiii..',
}
local plan = {
  '.iii.........',
  '.immii...iii.',
  '.imwmwiimwli.',
  '.iwwwwlwwllli',
  '..iwtwlwtwlli',
  '..itwtltwtwli',
  '..itwtltwtwli',
  '...iwttltttli',
  '...iwwlwwlli.',
  '....iiillii..',
  '.......ii....',
}
local grip = {
  'ii.......ii..',
  'iri.....icri.',
  'iufi....irui.',
  '.ifi...irufi.',
  '..i.....iii..',
}

-- On the downward glance, tilt the lens with the chin. The ear and
-- collar are the pivot. On the high sightline the brows lead the chin.
local down = {
  '....iiii..',
  '..iiappidi',
  '..irddpddi',
  '..irrddudi',
  '.iGGgrufdi',
  '.iGewgufdi',
  '.icGuuGfi.',
  '..iruffi..',
  '...iii....',
}
local high = {
  '..iiiii...',
  '.iappdpii.',
  '.irrddppdi',
  'iGGgrddpdi',
  'iGewgruddi',
  'icGruuufdi',
  '.iruufGfi.',
  '.iiruffi..',
  '...iufi...',
  '....ii....',
}

-- Zero-based keys give horizontal and vertical offsets of the near
-- wrist, then the lift of the far corner as the folded paper flexes.
local keys = {
  {0,0,0,0}, {6,0,0,0},
  {8,0,1,1}, {11,0,-1,1}, {14,1,-3,0}, {17,1,-2,0},
  {23,1,-2,0}, {26,1,-2,-1}, {29,1,-3,0}, {32,1,-3,0},
  {35,0,0,-1}, {39,1,5,0}, {41,2,6,1}, {44,2,5,1},
  {49,2,5,1}, {54,2,5,0}, {58,2,5,0},
  {61,1,4,0}, {65,0,-1,1}, {68,1,-2,0}, {71,1,-2,0},
  {74,0,0,-1}, {76,0,0,0}, {79,0,0,0},
}
local function round(n) return math.floor(n+.5) end
local function sample(t)
  for n=2,#keys do
    local a,b=keys[n-1],keys[n]
    if t<=b[1] then
      local f=(t-a[1])/(b[1]-a[1])
      local function at(i) return round(a[i]+f*(b[i]-a[i])) end
      return at(2),at(3),at(4)
    end
  end
end

local pose = require('arcane.pose')
local function stance(legs)
  local left = {}
  function left:line(x, y, u, v, colour)
    legs:line(48-x, y, 48-u, v, colour)
  end
  function left:poly(points, colour)
    for _, point in ipairs(points) do point[1] = 48-point[1] end
    legs:poly(points, colour)
  end
  pose.leg(left, false, 24, 37, {28,60,28,48,'flat'}, 64)
  pose.leg(left, true,  22, 37, {20,60,21,49,'flat'}, 64)
end

for t=0,79 do
  local function cel(name) return s:cel(name,t+1) end
  local dx,dy,tilt = sample(t)
  stance(cel('stance'))
  cel('storm coat'):grid(18,24,coat,key)

  local head=cel('profile')
  local reading=(t>=9 and t<=31) or (t>=64 and t<=72)
  local looking=t>=36 and t<=59
  local x,y=19,16
  if t>=12 and t<=28 or t>=66 and t<=70 then x=x-1 end
  if t>=34 and t<=61 then y=y-1 end
  if t>=40 and t<=55 then x=x+1 end
  head:grid(x,y,reading and down or looking and high or level,key)
  local eyeX=x+(looking and 2 or 3)
  local eyeY=y+(reading and 5 or 4)
  if t==7 or t==32 or t==53 or t==62 then
    head:line(eyeX,eyeY,eyeX+1,eyeY,'shade')
  elseif t>=39 and t<=42 then
    head:px(eyeX+t-40,eyeY-1,'milk')
    if t==40 or t==41 then
      head:px(eyeX+1,eyeY,'milk')
      head:px(eyeX+t-40,eyeY-2,'sun')
    end
  end

  -- A fixed shoulder. The forearm rotates around the elbow and the
  -- cuff travels with the near hand throughout the turn.
  local arm=cel('bent sleeve')
  local elbow=math.max(-1, math.min(1,dy))
  for j=1,8+elbow do
    arm:grid(19,25+j,{sleeve[math.min(8,j)]},key)
  end
  if dy>1 then
    -- Fill the inside corner as the elbow opens.
    for i=7,10 do
      arm:line(18+i,34,18+i,35+round((dy-elbow)*(10-i)/5),i==7 and 'ink' or 'rune_d')
    end
  end
  for i=2,12 do
    local bend=math.min(1,math.max(0,(10-i)/5))
    local u=18+i+round(dx*bend)
    local v=elbow+round((dy-elbow)*bend)
    for j=9,13 do
      local colour=key[sleeve[j]:sub(i,i)]
      if colour then arm:px(u,25+j+v,colour) end
    end
  end

  -- Fold follows the hands. The two sides of the drawn arch always
  -- meet at the seam.
  local function sheet(layer,originX,originY,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do
        local colour=key[row:sub(i,i)]
        if colour then
          local x=originX+i-1
          layer:px(x+dx,originY+j-1+dy+(x<16 and tilt or 0),colour)
        end
      end
    end
  end
  sheet(cel('folded elevation'),9,28,plan)
  sheet(cel('pinching the corners'),10,33,grip)
  s:duration(t+1,100)
end
s:tag('Survey',1,80)
return s

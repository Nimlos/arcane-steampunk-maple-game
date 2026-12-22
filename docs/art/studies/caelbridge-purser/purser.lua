-- Caelbridge ferry purser, 48x64. Watches the lift dial to his right.
-- Boots on the deck at (24,64), white gloves clasped behind the waist.
local palette = require('palette')
for _, tone in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'indigo','#292052'}, {'saloon','#263673'}, {'blue','#354fa3'},
  {'cornflower','#5874c7'},
}) do palette[#palette+1] = tone end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', h='hair_d', r='hair', a='hair_l',
  n='indigo', d='saloon', b='blue', l='cornflower',
  c='skin_l', s='skin', t='skin_d', G='sun', g='brass',
  m='milk', w='linen_l', u='shade',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x,y,rows,key)
end

-- Heels nearly together, pressed trousers over matching dark boots.
local pose = require('arcane.pose')
local legs = s:layer('stance')
pose.leg(legs, false, 25,37, {27,60,27,49,'flat'},64)
pose.leg(legs, true,  22,37, {20,60,21,49,'flat'},64)
legs:px(24,63,nil)  -- Leave daylight between the toe and the far heel.

-- High standing collar and a double row of brass on the saloon blues.
part('split frock coat',18,24,{
  '...iiiiiii..',
  '..iGgbdimwi.',
  '.ilbbbdidgdi',
  '.ibbbbdiddbi',
  '.ibbbbdGddgi',
  '.ibbbbdddddi',
  '.ibbbbdddddi',
  '.ibbbbdGddgi',
  '.ibbbbdddddi',
  '..ibbbddddi.',
  '..ibbbdGdgi.',
  '..ibbbddddi.',
  '..idddnnnni.',
  '..ibbbddndi.',
  '.ilbbbddndi.',
  '.ibbbbddindi',
  '.ibbbbddindi',
  '.ibbbdddindi',
  'ilbbbdddindi',
  'ibbbbdddiigi',
  'iGGgggggi.ii',
  'iiiiiiiii...',
})

-- Cropped auburn sideburn and straight brow beneath the raised visor.
part('profile',21,16,{
  '..iiii..',
  '.iarhhi.',
  'iahhhcsi',
  'irhhrhsi',
  'irchcsei',
  'ihrhstssi',
  '.ihtsssi',
  '..ittsii',
  '...iii..',
})
part('cockade cap',19,13,{
  '.......iii..',
  '....iiilbbi.',
  '..iillbbbGi.',
  '.ilbbbddGmgi',
  '.iddGGgggiii',
  '..iiiihhiiii',
})

-- Elbow carried out behind the back. A white thumb hooks over the cuff.
part('sleeve and gloves',14,26,{
  '......iGGggi',
  '.....ilbbddi',
  '....ilbbbdi.',
  '....ibbbddi.',
  '...ilbbddi..',
  '..ilbbddi...',
  '.ilbbbdi....',
  '.ibbbdi.....',
  'ibbbdi......',
  'ibbbdi......',
  '.iGggdi.....',
  '.ibbbGi.....',
  '..iwmmi.....',
  '..imuwmi....',
  '...iwwui....',
  '....iii.....',
})
return s

-- Saloon tea seller. The saucer is part of the cabin, at (38,40) here.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'}, {'copper','#f39248'},
  {'wine','#7c254b'}, {'rose','#c84672'}, {'blush','#fc95a9'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48,h=64,palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hair', l='hair_l', C='copper',
  m='milk', w='linen_l', n='linen', a='shade', f='sail',
  G='sun', g='brass', c='skin_l', s='skin', r='skin_d',
  R='rose', d='wine', p='blush',
}
local function part(name, x, y, rows)
  s:layer(name):grid(x, y, rows, key)
end

-- Forward knee slightly bent under the weight of the bow.
local pose = require('arcane.pose')
local legs = s:layer('stance')
pose.leg(legs, false, 24, 37, {26,60,27,49,'flat'}, 64)
pose.leg(legs, true,  21, 37, {18,60,20,48,'flat'}, 64)

-- Pleats fall away from the stiff apron toward the trolley.
part('skirt', 14, 35, {
  '.....iiiiiiiii...',
  '....iRRRdddddii..',
  '....ipRRddnnnni..',
  '...ipRRRddwwwni..',
  '...iRRRdddwwwwni.',
  '...iRRRdddmwwwni.',
  '..ipRRdRRdmwwwni.',
  '..iRRRdRRdmwwwni.',
  '..iRRddRRdmwwwni.',
  '.ipRRddRRdmwwwnni',
  '.iRRddRRddmwwwnni',
  '.iRRddRRddwwwwnni',
  '.iRRddRRddwwnwnai',
  'iRRRddRRddnaaandi',
  'iRRddRRRddddddddi',
  'iRRddRRRddddddddi',
  'iGgggRRddddddgggi',
  '.iiiiggggggggiii.',
  '.....iiiiiiii....',
})
part('bodice', 18, 24, {
  '......iiiii..',
  '.....imwfari.',
  '....imwwmwni.',
  '...ipRRdwmwni',
  '..ipRRRddwnni',
  '..iRRRdddGddi',
  '.ipRRRdddddi.',
  '.iRRRRdddddi.',
  '.iRRRdddddi..',
  '.iRRRdddddi..',
  '.imwwwwnnni..',
  '.iwnnnnaaai..',
})
part('apron bow', 14, 33, {
  '..iii...',
  '.imwwi..',
  '.iwnnwwi',
  '..iiwnni',
  '..iwniai',
  '.iwniiai',
  'iwni.ii.',
  '.ii.....',
})

-- Brass pin through the coiled hair. A curl hangs below the ear.
part('bun', 19, 14, {
  '...iii..',
  '..illhi.',
  '.iClhbi.',
  '.ilhbGi.',
  '.ihbgi..',
  '..igi...',
  '..i.....',
})
part('profile', 24, 16, {
  '..iiii..',
  '.illhhi.',
  'iClhhbhi',
  'ilhbcchi',
  'ihbsseci',
  'ibrcsssci',
  '.ibsrsri',
  '.iGsrsi.',
  '.ihirii.',
  '..i.....',
})
-- Puffed linen above a fitted sleeve. The palm meets the saucer at y40.
part('sleeve', 20, 26, {
  '..iiii..............',
  '.imwwwi.............',
  '.imwwwni............',
  '.iwwwnni............',
  '.iwnnnai............',
  '..inaai.............',
  '..ipRRdi............',
  '...iRRdi............',
  '...iRRddi...........',
  '...ipRRdi...........',
  '....iRRddi..........',
  '....ipRRRii.........',
  '.....iRRRRRii.......',
  '......iRRRRRmi......',
  '.......iidddmwniiiii',
  '.........iiinansssri',
  '............iiiiiii.',
})
return s

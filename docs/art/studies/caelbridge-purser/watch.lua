-- Caelbridge ferry purser, 48x64. Checks his watch before looking back to the lift dial.
-- Boots on the deck at (24,64), white gloves clasped behind the waist.
local palette = require('palette')
for _, tone in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'indigo','#292052'}, {'saloon','#263673'}, {'blue','#354fa3'},
  {'cornflower','#5874c7'},
}) do palette[#palette+1] = tone end
local s = px.sprite{w=48, h=64, frames=60, palette=palette}
local key = {
  i='ink', e='outline', h='hair_d', r='hair', a='hair_l',
  n='indigo', d='saloon', b='blue', l='cornflower',
  c='skin_l', s='skin', t='skin_d', G='sun', g='brass',
  m='milk', w='linen_l', u='shade', ['_']='_',
}
local pose = require('arcane.pose')

-- The near glove releases, swings under the elbow and reaches the waist.
-- Each sleeve starts on y26. The gold stripe turns with the wrist.
local sleeves = {
  {14, {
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
  }},
  {15, {
    '.....iGGggi',
    '....ilbbddi',
    '...ilbbbdi',
    '...ibbbddi',
    '..ilbbddi',
    '..ibbbddi',
    '.ilbbbdi',
    '.ibbbdi',
    'ibbbbdi',
    'ibbbddi',
    '.ibbbdi',
    '.ibGggi',
    '..igbbi',
    '..iwmmi',
    '..iwuwmi',
    '...iwwui',
    '....iii',
  }},
  {17, {
    '...iGGggi',
    '..ilbbddi',
    '..ilbbddi',
    '..ibbbddi',
    '.ilbbddi',
    '.ibbbddi',
    'ilbbbdi',
    'ibbbddi',
    'ibbbbdi',
    'ibbbddi',
    'ibbbbdi',
    '.ibbbGii',
    '..ibGbmmi',
    '...igbwwmi',
    '....iiuwi',
    '......ii',
  }},
  {18, {
    '..iGGggi',
    '..ilbbdi',
    '.ilbbddi',
    '.ilbbddi',
    '.ibbbddi',
    '.ibbbdi',
    '.ibbbdi',
    'ilbbbdi',
    'ilbbbdi',
    'ibbbbiiiii',
    '.ibbbGbmwmi',
    '.idbbgbmwwi',
    '..iibgduui',
    '....iiiii',
  }},
  {19, {
    '.iGGggi',
    '.ilbbdi',
    'ilbbddi',
    'ilbbddi',
    'ibbbbdi',
    'ibbbbdi',
    'ibbbbdi..ii',
    'ibbbdiiiimmi',
    'ibblbGbimwwi',
    'ibbbbgbbwwui',
    '.idbbdgdiii',
    '..iiiiii',
  }},
  {19, {
    '.iGGggi',
    '.ilbbdi',
    'ilbbddi',
    'ilbbddi',
    'ibbbbdi',
    'ibbbbdi',
    'ibbbbdi',
    'ibbbdiiiiiii',
    'ibblbbGbimwmi',
    'ibbbbbgbbwwui',
    '.idbbbdgdiii',
    '..iiiiiii',
  }},
  {20, {
    'iGGggi',
    'ilbbdi',
    'ilbbdi',
    'ilbbddi',
    'ibbbbdi',
    'ibbbbdi',
    'ibbbbdi..iii',
    '.ibbbdiiiGbbi',
    '.ibblbbbbgbdi',
    '.ibbbbbbbdgdi',
    '..idbbddddii',
    '...iiiiiii',
  }},
  {20, {
    'iGGggi',
    'ilbbdi',
    'ilbbdi',
    'ilbbddi',
    'ibbbbdi...iii',
    '.ibbbbdiiiGbbi',
    '.ibbbbdilbgddi',
    '..ibbbblbbdgi',
    '..ibbbbbbddi',
    '...idbbddii',
    '....iiiii',
  }},
  {20, {
    'iGGggi',
    'ilbbdi',
    'ilbbddi...iii',
    '.ibbbdi...iGbbi',
    '.ibbbbdi.iGlgbi',
    '..ibbbbiilbbgdi',
    '..ibbbblbbbddi',
    '...ibbbbbbddi',
    '...idbbbbdii',
    '....idddii',
    '.....iii',
  }},
}

-- Zero-based key times. Turn the dial into the light after the lift.
local beats = {
  {0,1},{9,2},{10,3},{11,4},{12,5},{15,6},{16,7},{17,8},{18,9},
  {21,9,-1},{31,9},{35,8},{36,7},{37,6},{38,5},{41,4},{42,3},
  {43,2},{44,1},
}

local function draw(f, step, lift)
  local function part(name, x, y, rows)
    local c = s:cel(name, f+1)
    c:grid(x,y,rows,key)
    return c
  end

  -- Keep the far hand at the small of his back.
  if step > 1 then
    part('far cuff',16,32,{
      '...ii',
      '...idi',
      '..iddi',
      '.ibddi',
      '.idgi',
      '.idbi',
      'iwuwi',
      'iwwui',
      '.iui',
      '..i',
    })
  end

  local legs = s:cel("stance",f+1)
  pose.leg(legs, false, 25,37, {27,60,27,49,'flat'},64)
  pose.leg(legs, true,  22,37, {20,60,21,49,'flat'},64)
  legs:px(24,63,nil)  -- Leave daylight between the toe and the far heel.

  -- High standing collar and a double row of brass on the saloon blues.
  local coat = part('split frock coat',18,24,{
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

  -- Tension on the pocket draws the split hem in for a beat.
  if (f >= 13 and f <= 16) or (f >= 38 and f <= 41) then
    coat:grid(18,42,{'_ilb','_ibb','_iGg','_iii'}, key)
  end

  local bowed = f >= 13 and f <= 42
  local lean = (f >= 11 and f <= 44) and 1 or 0
  local blink = f == 10 or f == 28 or f == 45
  if bowed then
    part('profile',22,16,{
      '..iiii',
      '.iarhhi',
      'iahhhhhi',
      'irhhrhhi',
      'irchccsi',
      'ihrhst'..(blink and 't' or 'e')..'i',
      '.ihtssssi',
      '..ittssi',
      '...iisi',
      '.....i',
    })
    part('cockade cap',20,14,{
      '....iiiiii',
      '..iillbbbi',
      '.ilbbbbbbGi',
      '.iddGGddGmgi',
      '..iihhgggiii',
      '......ihhiii',
    })
  else
    part('profile',21+lean,16,{
      '..iiii..',
      '.iarhhi.',
      'iahhhcsi',
      'irhhrhsi',
      blink and 'irchcsti' or 'irchcsei',
      'ihrhstssi',
      '.ihtsssi',
      '..ittsii',
      '...iii..',
    })
    part('cockade cap',19+lean,13,{
      '.......iii..',
      '....iiilbbi.',
      '..iillbbbGi.',
      '.ilbbbddGmgi',
      '.iddGGgggiii',
      '..iiiihhiiii',
    })
  end

  local sleeve = sleeves[step]
  part('near sleeve',sleeve[1],26,sleeve[2])
  if step == 6 then
    part('watch',28,31,{'.ii','iGgi','igmi'})
  elseif step >= 7 then
    -- Cupped palm below the case, thumb overlapping its near rim.
    local x = ({[7]=33,[8]=35,[9]=36})[step]
    local y = ({[7]=31,[8]=28,[9]=25})[step] + lift
    part('watch',x-3,y-4,{
      '..iii',
      '.iiGii',
      '.iGGGi',
      'iGmimgi',
      'iGmiigi',
      'igmmmgi',
      '.igggi',
      '..iii',
    })
    part('glove',x-3,y+1,{
      'ii....i',
      'imii.iwi',
      'imwmwwui',
      'bwwuuii',
      'iiiii',
    })
    if f >= 21 and f <= 23 then
      local shine = s:cel('glint',f+1)
      local r = f == 22 and 2 or 1
      shine:line(x-2-r,y-3,x-2+r,y-3,'sun')
      shine:line(x-2,y-3-r,x-2,y-3+r,'milk')
    end
  end
end

s:tag('Watch',1,60)
local i = 1
for f = 0,59 do
  if beats[i+1] and f == beats[i+1][1] then i = i+1 end
  draw(f, beats[i][2], beats[i][3] or 0)
  s:duration(f+1,100)
end
return s

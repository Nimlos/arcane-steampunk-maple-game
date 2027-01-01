-- Keelward bakehouse queue. A little red mitten gives the all clear.
-- Left-facing 48 x 64 study. Feet at (24,64), lit from upper left.
-- Visual target: keelward-v1
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'blush','#ee816a'}, {'wool','#e9c9b0'},
  {'pink','#ff9682'}, {'poppy','#f0394b'}, {'berry','#af2042'}, {'wine','#661c3c'},
  {'ice','#90f4df'}, {'mint','#35d7b8'}, {'lagoon','#078d96'}, {'deep','#1b4967'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  C='hair_l', H='hair', B='hair_d', c='skin_l', s='skin', S='skin_d', f='blush',
  p='pants', d='pants_d', j='pants_l',
  m='milk', w='wool', a='shade', G='sun', g='brass',
  L='pink', R='poppy', r='berry', v='wine',
  F='ice', T='mint', t='lagoon', n='deep',
}

-- The forward toe and back heel stay put, even at full stretch.
local boots = {
  '....ipppddidpi.',
  '....ippddiidpi.',
  '...ijppdi.ippi.',
  '...ippdi..ijpi.',
  '...ipddi..ipdi.',
  '...ipddi..ipdi.',
  '...ipddi..ipdi.',
  '...iwwai..imwai',
  '...ibbbi..ihhbi',
  '...ihbbi..ilbbi',
  '...ilhbi..ihgbi',
  '..ihhbbi..ihbbi',
  '.ihhbbi..ihhbbi',
  'ilhbbi..ilhhbi.',
  'iiiiii..iiiiii.',
}
local coat = {
  '....iiiiiiii.',
  '...iFTTTtttni',
  '...iFTTTtttni',
  '..iFTTTTttni.',
  '.iFTTTTtttni.',
  '.iTGTTTtttni.',
  '.iTgTTTtttni.',
  '.iTTTTttttni.',
  '.iTTTttttnni.',
  '.iTGTTtttnni.',
  '.iTgTtttttni.',
  'iFTTTttttttni',
  'iTTTTttttnnni',
  'immmmwwwwwaai',
  '.iiiiiiiiiii.',
}
local profile = {
  '...iiii..',
  '..iCCHHi.',
  '.iCCHHHBi',
  '.iccsCHHi',
  '.icecsHBi',
  'icccfsHBi',
  '.iccsHHBi',
  '..issSHi.',
  '...iii...',
}
local up = {
  '...iiii..',
  '..iCCHHi.',
  '.iccsHHBi',
  '.icecsHHi',
  'icccssHBi',
  '.icffsHBi',
  '.iccsHHBi',
  '..issSHi.',
  '...iii...',
}
local cap = {
  '...iiiii...',
  '..iFFTTTii.',
  '.iFTTTTTtti',
  '.iTTTTtttni',
  'immmmwwwwni',
  'iLRRrRrRrvi',
  '.iHCHHHrvi.',
}
local tilted = {
  '....iiii...',
  '..iiFFTTii.',
  '.iFTTTTTtti',
  'iFTTTTtttni',
  'immmmwwttni',
  'iLRRRrrwwvi',
  '.i...HHrrvi',
  '.......Hvi.',
}
local puff = {
  '.iii.',
  'iLRRi',
  'iRRri',
  '.irvi',
  '..ii.',
}
local scarf = {
  '...iii..iiii..',
  '..iLRRiiRRRri.',
  '..iRRRRRRrri..',
  '...irrrrvrii..',
  '....iiiii.....',
}
local tail = {
  'iiii',
  'iLRrii',
  '.iRRrrii',
  '..iRRRRri',
  '...iirrGgi',
  '.....iiRri',
  '.......ii',
}
local near = {
  '....iii..',
  '...iFTTi.',
  '...iTTti.',
  '...iTTtti',
  '....iTTti',
  '....iTtti',
  '....ittti',
  '...imwnti',
  '.iiiwwni.',
  'iLRRrai..',
  'iRRRvi...',
  '.irvi....',
  '..ii.....',
}

-- The mitten turns palm out as the elbow opens. Keep the thumb clear
-- of the nose, and skirt the right edge of the basket on the way up.
local tucked = {16,38,{
  '.....ii',
  '..iiiTti',
  '.iLRiTti',
  'iLRRrwmti',
  'iRRRrwwti',
  '.irrvanti',
  '..iiinni',
  '.....ii',
}}
local gather = {15,37,{
  '..iii',
  '.iLRRi.ii',
  '.iRRriiTti',
  'iRRRriTTti',
  '.irrwwTtti',
  '..imwattti',
  '...itttni',
  '....inni',
  '.....ii',
}}
local swing = {15,35,{
  '.iii',
  'iLRRi',
  'iRRrii',
  'iRRrRi.ii',
  '.irrriitni',
  '.imwwiTtti',
  '..iTttttni',
  '...ittnni',
  '....iiii',
}}
local bend = {15,32,{
  '.iii',
  'iLRRi',
  'iRRri',
  'iRRri',
  '.irRri',
  '.imwwi.ii',
  '.iFTtiitni',
  '..iTTtttti',
  '..itttttni',
  '...itttni',
  '....iiii',
}}
local lift = {15,29,{
  '.iii',
  'iLRRi',
  'iRRri',
  'iRRri',
  'irRri',
  '.irri',
  '.imwi',
  '.iFTti',
  '..iTTtiii',
  '..iTttttni',
  '...itttnni',
  '....iinni',
  '......ii',
}}
local reach = {14,27,{
  '.iii',
  'iLRRi',
  'iRRri',
  'iRRrii',
  '.iRrRi',
  '.irri',
  '.imwi',
  '.iFTti',
  '..iTTti',
  '..iTttii',
  '...itttni',
  '....ittnni',
  '.....inni',
  '......ii',
}}
local raised = {13,25,{
  '.iii',
  'iLRRi',
  '.iLRi',
  '.iRRi',
  '.iRRii',
  '..iRrRi',
  '..irri',
  '..imwi',
  '..iFti',
  '..iTtti',
  '...iTtti',
  '...iTTtti',
  '....ittnni',
  '.....innni',
  '......iii',
}}

-- Zero-based 100 ms beats, in step with the separate Pies loop.
local gesture = {
  tucked,gather,swing,bend,lift,reach,
  raised,raised,raised,raised,raised,
  reach,lift,bend,swing,gather,tucked,
}
local function between(f,a,b) return f>=a and f<=b end
local function rise(f)
  if between(f,38,40) or between(f,55,56) then return 1 end
  if between(f,5,11) or between(f,44,51) or between(f,58,60) then return -1 end
  return 0
end
local function draw(f)
  local function part(name, x, y, rows)
    s:cel(name, f+1):grid(x, y, rows, key)
  end
  local high = f<33 or f>=63
  local back = between(f,4,10) and 1 or 0
  local dy = rise(f)
  local follow = rise(f-1)
  local turn = between(f,42,54) and 1 or 0
  local x,y,arm = table.unpack(gesture[f-39] or tucked)
  if arm==tucked then x,y=x+back,y+dy end
  if between(f,52,55) then y=y+1 end
  part('boots',16,49,boots)
  part('mitten',x,y,arm)
  part('scarf end',27+back+turn,36+follow,tail)
  part('coat',18+back,36+dy,coat)
  local hx, hy = 20+back+turn,28+dy
  part('profile',hx,hy,high and up or profile)
  if f==11 or between(f,55,56) then
    local y = high and 3 or 4
    s:cel('profile',f+1):line(hx+3,hy+y,hx+4,hy+y,'hair')
  end
  if between(f,51,62) then
    part('profile',hx+2,hy+5,{'..ff','cHcs'})
  end
  part('cap',19+back+turn,24+dy,high and tilted or cap)
  part('bobble',26+back+turn,22+follow,puff)
  part('scarf',18+back,36+dy,scarf)
  part('sleeve',22+back+turn,37+follow,near)
end
for f=0,79 do draw(f) end
s:duration(100)
s:tag('Mitten',1,80)
return s

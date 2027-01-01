-- Keelward, Captain Iven of the Bridge Company. Left-facing, 48 x 64.
-- A winter white sleeve gives the order. The brass-trimmed blues stay still
-- against the bright inlet. Both heels remain planted above (24,64).
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'frost','#fff9ec'}, {'haze','#c4b8c2'},
  {'navy','#292657'}, {'blue','#3a4086'}, {'silk','#555eb1'},
  {'rim','#d58d43'},
}) do palette[#palette+1] = colour end

local s = px.sprite{w=48, h=64, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', l='leather_l',
  C='hair_l', H='hair', B='hair_d', k='iron',
  p='pants', d='pants_d', j='pants_l',
  n='navy', v='blue', V='silk',
  F='frost', m='milk', w='linen_l', t='haze', a='shade',
  G='sun', g='rim', c='skin_l', s='skin', r='skin_d',
}

-- The longer near tail parts over the knee. A small version of the
-- dry dock's fan sits just above the braid.
local boots = {
  '...ipppddiddddi...',
  '...ipppdi.idddi...',
  '...ipppdi.idddi...',
  '...ipjpi..idddi...',
  '...ippdi..idddi...',
  '...ippdi..idddi...',
  '...ijjpi..idddi...',
  '...ippdi..idddi...',
  '...ipddi..idddi...',
  '...ipddi..idddi...',
  '...ipddi..idddi...',
  '...ibddi..idddi...',
  '...iiii...iiiii...',
  '...ipdi....ijdi...',
  '...ipdi....ipdi...',
  '...iddi....iddi...',
  '...iddi....iddi...',
  '...ihgi....igli...',
  '..iiddi....iddi...',
  '.ipdddi....iddii..',
  'ijppddi....ipdddi.',
  'iiiiiii....iiiiii.',
}
local tails = {
  '...iVvvinvVvvvvvni....',
  '...iVGninvGvvvnvvni...',
  '...iVvninvVvvvnvvni...',
  '...iVvniinVvvvnvvni...',
  '..iVgvniinGvvvnvnni...',
  '..iVvni.inVvvvnvnvni..',
  '..ivvni.inVvvvnvnvni..',
  '..ivvni.inVvvvnvnvni..',
  '.iVvni..invVvvvnvnni..',
  '.iVvni..invVvvvnvnvni.',
  '.ivvni..invVvvvnvnvni.',
  '.ivvni..invVvgvnvnvni.',
  'iVvgni..invVvgvvvnnni.',
  'iVgni...invggGvGvnvnni',
  'igGni...invvgGgvvnnnni',
  '.iigi...ingGGgggggGGgi',
  '...ii...iivvvvnnnniii.',
  '.........iiiiiiiii....',
}
local belt = {
  'iiiiiiiiiiiiii',
  'ihlGGGllhhhhbi',
  'ihhGbgghhbhhbi',
  'ibbgggbbbbbhbi',
  'iiiiiiiiiiiiii',
}
local front = {
  '....iiiiiiiii...',
  '...iGgisrrwmi...',
  '..ivVgmmwwgvii..',
  '.iVvvvgwwgVvnnni',
  'ivVvvvvggvvvnnni',
  'ivvGvvvvGvvvnnni',
  'ivvvvvvvvvvvnnni',
  'ivvvvvvvvvvnnnni',
  'ivGvvvvvGvvnnnni',
  'ivvvvvvvvvvnnnni',
  '.ivvvvvvvvnnnni.',
  '.iGvvvvvGvnnnni.',
  '.ivvvvvvvvnnnni.',
  '.ivvvvvvvvnnnni.',
}
local head = {
  '...iiiii..',
  '.iiCCHHHi.',
  '.iCHHHHBBi',
  '.iCcHBkkBi',
  '.iecccsrBi',
  'iccsHrsBBi',
  'iCHkHBHBi.',
  'iBcHBBrii.',
  '.iHHBBrwi.',
  '.iBBi....',
  '..ii.....',
}
local shoulder = {
  '...iiii...',
  '.iiFmmwii.',
  '.iFFmmmwwi',
  'iFmmmwmmwi',
  'iFmmwmmwti',
  'iwmwmwwtti',
  '.iGggatati',
  '.iVvvngni.',
  '.ivvnnvni.',
  '.ivnvvvni.',
  '.innvvnni.',
  '..innnni..',
}
-- The far elbow opens first. Each drawing is registered on the gold
-- shoulder fastening at (18,27). The palm turns away from his chest as
-- the cuff clears the near arm.
local folded = {14,26,{
  '....iii',
  '..iiGgi...iii',
  '.iVvvniiiiccsi',
  'iVvvviimgngrri',
  'iviiimwwnnnii',
  'iiFmwwwtti',
  'iFmwwwtai',
  'imwwwtii',
  '.itttii',
  '..iii',
}}
local release = {14,26,{
  '....iii..iii',
  '..iiGgi.iccsi',
  '.iVvvniigrrsi',
  'iVvvnimngnii',
  'iviiimwnni',
  'iimFwwwti',
  'iFmwwwai',
  'imwwtti',
  '.itttii',
  '..iii',
}}
local free = {13,25,{
  '.......iii',
  '.....iiccsi',
  '...iiGgirsri',
  '..iVvngGnii',
  '.iVviwtnni',
  '.ivimwwni',
  'iimFmwwi',
  'iFmmwti',
  'imwwtti',
  '.ittai',
  '..iii',
}}
local turn = {12,23,{
  '..iii',
  '.icssi',
  '.icsri',
  '..isriiii',
  '..iGgiGgi',
  '..inivvni',
  '.iFmwavni',
  '.iFmwtnni',
  'iFmmwtni',
  'immwwai',
  'imwwti',
  '.itai',
  '..ii',
}}
local bend = {11,20,{
  '..iii',
  '..icci',
  '..icsi',
  '..issri',
  '..irri',
  '..iGgi',
  '.iVvniiii',
  '.inggiVGgi',
  'iFmmwivvni',
  'iFmmwtvvni',
  'iFmmwtnnni',
  'imwwtanni',
  '.iwwtini',
  '..itaii',
  '...ii',
}}
local lift = {10,17,{
  '..iii',
  '..icci',
  '..icsii',
  '..icssi',
  '..issri',
  '..irri',
  '..iGgi',
  '.iVvni',
  '.inngi',
  'iFmmwi.iii',
  'iFmmwiiVGgi',
  'iFmmwtvvvni',
  'immmwtvvnni',
  '.imwwtnnni',
  '.ittainni',
  '..iiinii',
  '.....ii',
}}
local rise = {9,16,{
  '..iii',
  '..icci',
  '..icsiii',
  '..icssi',
  '..isri',
  '..irri',
  '.iGGgi',
  '.ivvni',
  'iinggi',
  'iFmwti',
  'iFmmwi..iii',
  'iFmmwiiiVGgi',
  '.imwwtnvvvni',
  '.immwwvvvnni',
  '..iwwtvvnni',
  '..ittannni',
  '...iiiiii',
}}
local signal = {9,15,{
  '.iii',
  '.icci',
  '.icsiii',
  '.icsssi',
  '..isri',
  '..irri',
  '.iGGgi',
  '.ivvni',
  'innggi',
  'iFmwti',
  'iFmmwi',
  'iFmmwi...iii',
  '.imwwtiiiGgi',
  '.immwwnvvvni',
  '..iwwtvvvnni',
  '..ittanvnni',
  '...iiinnni',
  '......iii',
}}
-- The other sleeve takes the weight until the returning hand tucks in.
local near = {
  '..iii..........',
  '.icccii........',
  '.iissgGii......',
  '...irnngmFiii..',
  '....iingmmFmwi.',
  '......iwwmmwti.',
  '.......iiwttai.',
  '.........iiii..',
}
local loose = {
  '...iii.........',
  '..icccii.......',
  '..issrgGiii....',
  '...iirngmFFii..',
  '.....iignmmmwi.',
  '.......iwmmwti.',
  '........iwttai.',
  '.........iiii..',
}

-- Time is in zero-based 100 ms cells. Hold the clear palm over the
-- catch on frame 48. The return is shorter than the deliberate lift.
local order = {
  folded, release, free, turn, bend, lift, rise, rise,
  signal, signal, signal, signal, signal, rise, lift, bend, turn, free,
  release, folded,
}

local function draw(f)
  local function part(name, x, y, rows)
    s:cel(name, f+1):grid(x, y, rows, key)
  end
  local inhale = f>=7 and f<=17
  local look = (f>=10 and f<=20) or (f>=43 and f<=54)
  local shoulders = (inhale or (f>=45 and f<=54)) and -1 or 0
  local arms = ((f>=9 and f<=19) or (f>=47 and f<=55)) and -1 or 0
  local aside = f>=42 and f<=57
  local x,y,arm = table.unpack(order[f-39] or folded)
  part('boots', 16, 42, boots)
  part('coat tails', 14, 40, tails)
  part('chest', 16, 23+shoulders, front)
  part('belt', 17, 36, belt)
  part('head', 18, look and 15 or 16, head)
  if f==28 then
    s:cel('head', f+1):line(20,20,21,20,'skin_d')
  end
  part('white mantle', 25, 23+shoulders, shoulder)
  part('signal', x, y+arms, arm)
  part('near sleeve', 16, 29+arms, aside and loose or near)
end
for f=0,59 do draw(f) end
s:duration(100)
s:tag('Captain', 1, 60)
return s

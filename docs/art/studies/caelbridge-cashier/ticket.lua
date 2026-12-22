-- Koi Ferry cashier. Right-facing 48x64 study, cropped at the window sill.
-- Eye (25,44), sill y63. The ticket clears the right jamb at world x35.
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'sun','#ffdd8a'}, {'milk','#fff1ce'}, {'shade','#a76c63'},
  {'sail','#fcd598'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=60, palette=palette}
local key = {
  i='ink', e='outline', b='boot', h='hide', a='shade',
  m='milk', w='linen_l', l='linen', d='linen_d',
  c='skin_l', s='skin', r='skin_d', S='iron_l', j='iron',
  G='sun', g='brass', f='sail', t='rune', u='rune_d',
  V='pants_l', v='pants', p='pants_d',
}

-- The lower edge and belt stay planted. Only the collar leads the lean.
local waistcoat = {
  '....iiiiii...',
  '...imwwrlli..',
  '..iVVmwttuti.',
  '.iVVvVwtguui.',
  '.iVvvVvwlppi.',
  '.ivvvvVvlppi.',
  '.ivvvvvVvppi.',
  '.ivvvvvvgppi.',
  '.ivvvvvvvppi.',
  '.ivvvvvvvppi.',
  '.ivvvvvvgppi.',
  '.ivvvvvvpppi.',
  '.ivvvvpppppi.',
  '.ipppppppppi.',
  '.ihhhhggbbbi.',
  '.iiiiiiiiiii.',
}

-- Each forearm ends under the thumb. Ticket positions are relative to
-- the rolled sleeve, which rests against the sill at the elbow.
local forearms = {
  [0] = {11, 2, {
    'iwwllli....ii',
    'iwwllli..iicc',
    'imwwwliiiccss',
    'iwwlllwcsssrr',
    '.illdwwssrrii',
    '.irslllrrii..',
    '..irraaii....',
    '...iiii......',
  }},
  [1] = {11, 0, {
    'iwwllli..iicc',
    'iwwllli.iccss',
    'imwwwliicssri',
    'iwwlllwssrri.',
    '.illdwwsrri..',
    '.irslllrri...',
    '..irraaii....',
    '...iiii......',
  }},
  [2] = {10, -2, {
    'iwwllli.icssr',
    'iwwllliicssri',
    'imwwwlicssri.',
    'iwwlllwssri..',
    '.illdwwsri...',
    '.irsllrri....',
    '..irraai.....',
    '...iiii......',
  }},
  [3] = {10, -3, {
    'iwwllli.icsi.',
    'iwwllliicrri.',
    'imwwwlicsri..',
    'iwwlllwsri...',
    '.illdwwrri...',
    '.irsllrri....',
    '..irraai.....',
    '...iiii......',
  }},
  [-1] = {11, 4, {
    'iwwllli......',
    'iwwllli....ii',
    'imwwwliiiiicc',
    'iwwlllwccccss',
    '.illdwwssssrr',
    '.irslllrrrrii',
    '..irraaiiii..',
    '...iiii......',
  }},
  [-2] = {11, 5, {
    'iwwllli......',
    'iwwllli......',
    'imwwwli....ii',
    'iwwlllwiiiicc',
    '.illdwwccccss',
    '.irslllssssrr',
    '..irraarrrrii',
    '...iiiiiiii..',
  }},
}

-- Zero-based exposures. Draw the stub in to check the punch, then
-- lower the forearm and slide the elbow along the sill to offer it.
local gesture = {
  [7]=1,[8]=2,[9]=2,
  [19]=2,[20]=2,[21]=1,[22]=1,
  [25]=-1,[26]=-1,
  [41]=-1,[42]=-1,
}
for f=10,18 do gesture[f]=3 end
for f=27,40 do gesture[f]=-2 end

for f=0,59 do
  local pose = gesture[f] or 0
  local check = f>=7 and f<=19
  local blink = f==5 or f==20 or f==46
  local lean = f>=26 and f<=41
  local reach = f>=28 and f<=39
  local shift = lean and 1 or 0
  local chest = s:cel('waistcoat', f+1)
  for y,row in ipairs(waistcoat) do
    local x = 16 + (y<=10 and shift or 0)
    chest:grid(x, 47+y, {row}, key)
  end

  -- A quick downward glance, then eyes back on the customer.
  local head = s:cel('profile', f+1)
  head:grid(20 + shift + (reach and 1 or 0) - (check and 1 or 0), 40, {
    '..iiii...',
    '.iSccci..',
    'iSSccssi.',
    check and 'iSjcsssi.' or 'iSjcshhi.',
    blink and 'ijcssasi.' or check and 'ijcsshhi.' or 'ijcssesi.',
    check and 'ijrsrseci' or 'ijrsrssci',
    '.ijshbbbi',
    '..irrsri.',
    '...iiii..',
  }, key)

  local arm = s:cel('sleeve and forearm', f+1)
  local base = 16 + shift
  arm:grid(base,50,{
    '...iii.......',
    '..imwwi......',
    '.imwwwli.....',
    '.iwwwlli.....',
    'iwwwlli......',
  },key)
  local wrist = forearms[pose]
  arm:grid(base,55,wrist[3],key)
  local ticket = s:cel('punched ferry ticket', f+1)
  ticket:grid(base+wrist[1],50+wrist[2],{
    '...iiiiii',
    f==21 and '..immwmwi' or '..immwGwi',
    '..iwbwGwi',
    '.iicwfggi',
    'cccssiiii',
    'sssri....',
    'rrii.....',
    pose>=2 and 'sri......' or 'ii.......',
  },key)
  s:duration(f+1,100)
end
s:tag('Ticket',1,60)
return s

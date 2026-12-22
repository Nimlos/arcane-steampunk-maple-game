-- Founders' Plaza florist. Right-facing 48x64 study, waist behind the counter.
-- Anchor (24,64) at (13,249). The plaza begins at column 11 of this cel.
local palette = {table.unpack((require('palette')))}
for _, colour in ipairs({
  {'ink','#21182f'}, {'sun','#ffdd8a'}, {'milk','#fff1ce'},
  {'shade','#a76c63'}, {'hide','#874039'}, {'lilac','#ac88ff'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=48, palette=palette}
local key = {
  i='ink', e='outline', m='milk', w='linen_l', S='iron_l', j='iron',
  a='shade', h='hide', s='skin', r='skin_d', c='skin_l',
  G='sun', g='brass_l', b='brass', L='lilac',
  v='coat_l', p='coat', d='coat_d', t='rune_d', l='rune',
}

local dress = {
  '.....iiiiii.',
  '...iiggrrbi.',
  '..iGGggggggi',
  '.iGgggbbbggi',
  '.iggbbpppbgbi',
  'igbbpppppbbbi',
  'ibbpppppppddi',
  '.ippppppppddi',
  '.ipppppppddi',
  '.ipppppppddi',
  '..ipppppdddi',
  '..ibbbbbbbbi',
  '..ihhhhhhhhi',
  '.ippppppdddi',
  '.ippppppdddi',
  'ipppppppddddi',
  'ippppppdddddi',
}
local bun = {
  '..iii...',
  '.imwwii.',
  'imwwSSSi',
  'iwSSSwwi',
  '.iSjjSSi',
  'iLvppji.',
  'ivGvpji.',
  '.ippji..',
  '..iii...',
}
local profile = {
  '...iiii..',
  '.iiwwwwi.',
  'iwwSSwwSi',
  'iwSwSSji.',
  'iSSjrsci.',
  'ijSrresi.',
  'ijjrssrsi',
  '.iGrraai.',
  '..ihrsri.',
  '....iii..',
}
local sleeve = {
  '..iii.......',
  '.ivvpi......',
  'ivvppdi.....',
  'ivpppdi..ii.',
  'ippppdiiiGbi',
  'ippppdiGgbbi',
  '.ippppvgbi..',
  '.ippppppbi..',
  '.ipppppdi...',
  '..iddddi....',
  '...iiii.....',
}
local spray = {
  '.....iii.',
  '....imwwi',
  '...iiwGSi',
  '..iLLvSi.',
  '..iGvpti.',
  '.iivpptii',
  '.iltitlli',
  '.itlttii.',
  '.iitti...',
  '..iti....',
  '..iti....',
  '.iti.....',
  '.iti.....',
  'iti......',
  'iti......',
  '.i.......',
}
local grip = {
  '.iGcsi',
  'iGgrrsi',
  'pgbari.',
  'pbtiii.',
}

-- The fingers lead the curve up and out, then draw the flowers in.
-- Hold at the nose. The face leaves before the flower lowers.
-- Frame, grip x/y, shoulder shift, face x/y, blossom deflection.
local keys = {
  { 0,23,55, 0,0,0, 0},
  { 7,23,56, 0,0,0, 0},
  { 9,24,56, 0,0,0, 0},
  {10,25,55, 0,0,0,-1},
  {11,26,54, 1,0,0,-1},
  {12,26,53, 1,1,0, 0},
  {13,26,52, 1,1,0, 1},
  {14,26,51, 1,1,0, 1},
  {15,26,50, 1,1,0, 0},
  {17,26,51, 1,2,0, 0},
  {19,26,51, 1,2,1,-1},
  {23,26,50, 1,2,0,-1},
  {26,26,51, 1,2,0,-1},
  {28,26,51, 1,1,0, 0},
  {30,26,51, 1,0,0, 1},
  {31,26,52, 1,0,0, 1},
  {32,26,53, 1,0,0, 0},
  {33,25,54, 1,0,0, 0},
  {34,24,55, 0,0,0, 1},
  {35,23,56, 0,0,0, 1},
  {37,23,56, 0,0,0, 0},
  {39,23,55, 0,0,0, 0},
}

local function draw(f, pose)
  local _, x, y, lean, dx, dy, tip = table.unpack(pose)
  local function cel(name) return s:cel(name, f+1) end
  -- Belt and waist stay put while the shoulder rolls forward.
  local body = cel('shawl and dress')
  for row, line in ipairs(dress) do
    body:grid(13+(row<=8 and lean or 0), 46+row, {line}, key)
  end
  cel('bun'):grid(13+dx,37+dy,bun,key)
  local face = cel('profile')
  face:grid(17+dx,39+dy,profile,key)
  if f==4 or (f>=18 and f<=26) or f==41 then
    face:px(23+dx,44+dy,'shade')
    face:px(22+dx,44+dy,'shade')
  end

  -- Fold the forearm about the elbow. The brass cuff is part of the grip.
  local arm = cel('violet sleeve')
  if x==23 and y==55 then
    arm:grid(16,51,sleeve,key)
  else
    local rise = math.max(0,55-y)
    local ax,ay = 20+lean,58-math.floor(rise/2)
    if y==56 then ay=59 end
    for row=1,ay-50 do
      arm:grid(16+lean,50+row,{sleeve[row]:sub(1,7)},key)
    end
    arm:grid(ax-3,ay,{'ippppdi','ippppdi','.idddi.','..iii..'},key)
    -- Fan a five-pixel sleeve towards the wrist.
    for u=ax,x do
      local v=ay+math.floor((y+2-ay)*(u-ax)/(x-ax)+.5)
      if u==ax then
        arm:grid(u,v-2,{'p','p','p','p','d'},key)
      else
        arm:grid(u,v-2,{'i','v','p','d','i'},key)
      end
    end
  end
  local stem = cel('spray')
  for row,line in ipairs(spray) do
    stem:grid(x+(row<=8 and tip or 0),y-11+row,{line},key)
  end
  cel('grip and cuff'):grid(x,y,grip,key)
end

local index=1
for f=0,47 do
  if keys[index+1] and f>=keys[index+1][1] then index=index+1 end
  draw(f,keys[index])
  s:duration(f+1,100)
end
s:tag('Bouquet',1,48)
return s

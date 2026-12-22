-- Founders' Plaza commission clerk. 48x64 left profile, world anchor (448,245).
-- Signing a commission, two short strokes, crossing it, then looking up.
local palette = require('palette')
for _, colour in ipairs({
  {'ink','#21182f'}, {'hide','#874039'}, {'red','#c35b39'},
  {'copper','#f39248'}, {'sun','#ffdd8a'}, {'milk','#fff1ce'},
  {'shade','#a76c63'},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48, h=64, frames=60, palette=palette}
local key = {
  i='ink', e='outline', d='hair_d', h='hide', r='red', o='copper',
  G='sun', g='brass', c='skin_l', s='skin', a='skin_d',
  m='milk', w='linen_l', l='linen', b='shade',
  T='rune_l', t='rune', v='rune_d', p='pants_d',
}

-- Wrist keys are horizontal reach, height above paper and quill angle.
-- The nib stays on row 63 when the lift is zero.
local strokes = {
  -- Frame 7. Lift clear of the page and find the start of the line.
  {0,1,2}, {-1,2,2}, {-3,2,3}, {-4,1,3}, {-4,0,3},
  -- Frame 12. An ornate capital, then a smaller, faster hand.
  {-3,0,2}, {-2,0,2}, {-3,0,1}, {-4,0,1}, {-3,0,2},
  {-2,0,2}, {-2,0,2}, {-1,0,2}, {0,0,2}, {0,0,1}, {1,0,1},
  -- Frame 23. Back to cross the t.
  {1,1,2}, {0,2,2}, {-2,1,3}, {-2,0,3}, {-1,0,2}, {0,0,2},
  {1,0,2}, {1,1,2}, {1,1,3},
  -- Frame 32. Sweep the tail back towards the left, then dot.
  {2,0,2}, {1,0,1}, {-1,0,1}, {-3,0,2}, {-4,0,3},
  {-4,1,3}, {-3,2,3}, {-2,1,2}, {-2,0,2}, {-2,1,2},
  -- Frame 42. Hold the pen in the air as the eyes lift.
  {-1,2,3}, {0,3,3}, {0,3,3}, {0,3,3}, {0,3,3}, {0,3,3},
  {0,2,3}, {0,2,3}, {0,2,2}, {0,1,2}, {0,1,2},
}
-- Teal vane, brass shaft, fine point. Each silhouette pivots at the thumb.
local pens = {
  {
    'ii', 'iTi', 'itTii', '.iTtti', '..itTvi', '...itvvi', '....iGgi',
    '.....igi', '......igi', '......iGgi', '.......igi', '.......igi',
    '........igi', '.........igi', '.........igi', '..........igi',
    '..........iGi', '...........i',
  },
  {
    'ii', 'iTi', 'iTtii', 'itTtti', '.iTtvi', '.itTvi', '..ivTvi',
    '...iGgi', '....igi', '....iGgi', '.....igi', '.....igi',
    '......igi', '......igi', '......igi', '.......igi',
    '.......iGi', '........i',
  },
  {
    '.ii', '.iTi', 'iTtti', 'itTti', 'itTvi', '.itvi', '.iTvi',
    '..iGi', '..igi', '..iGi', '..igi', '..igi',
    '...igi', '...igi', '...igi', '...igi', '...iGi', '....i',
  },
}
local function draw(f)
  local function cel(name) return s:cel(name,f+1) end
  local function part(name, x, y, rows)
    cel(name):grid(x,y,rows,key)
  end
  local action = strokes[f-6] or {0,0,2}
  local dx,up,angle = table.unpack(action)
  local down = f>=7 and f<=42
  local lean = f>=9 and f<=39 and -1 or 0
  local blink = f==6 or f==25 or f==43 or f==55

  -- A fixed upper arm. The linen between the elbow and cuff opens
  -- out as the wrist reaches over to the first letter.
  part('far sleeve',15,50,{
    '.....iii.',
    '....iwwli',
    '....iwlli',
    '....illbi',
    '...iwllbi',
    '...illlbi',
    up>0 and '...iwllbi' or '...wwllbi',
    up>0 and '...illbbi' or '...wllbbi',
    up>0 and '...ilbbi.' or '...llbbi.',
    '...iiii..',
  })
  for x=18+dx,(up>0 and 19 or 18) do
    local rise = math.floor(up*(20-x)/(2-dx)+0.5)
    local seam = x==19
    part('far sleeve',x,55-rise,{seam and 'w' or 'i', 'w',
      (x==18+dx or seam) and 'w' or 'l',seam and 'b' or 'l','i'})
  end
  part('far sleeve',15+dx,55-up,{'.ii',up>1 and 'ivG' or 'ivg','ivg','ivv','.ii'})
  -- High linen collar, ribbon and brass buttons on the fitted waistcoat.
  part('waistcoat', 19, 47, {
    '....iaaii...',
    '...imwwwwi..',
    '..itwmwwvvi.',
    '.itvGmwvvvpi',
    '.ivdhwvvvvpi',
    'itvmwvvvvvpi',
    'itvwvvvvvvpi',
    'ivtvvvvvvppi',
    'ivGvvvvvppi.',
    '.ivvvvvvppi.',
    '.ivvvvvvppi.',
    '.igvvvvvppi.',
    '.ivvvvvvppi.',
    '.ivvvvvvvppi',
    '.ivvvvvvvppi',
    '.igvvvvvvppi',
    '.ivvvvvvvppi',
  })
  part('twist and comb', 24+lean, 36+(f>=8 and f<=43 and 1 or 0), {
    '..iii..',
    '.iorri.',
    'iorrhhi',
    'irrhhdi',
    '.ihddi.',
    '..iGgi.',
    '...ii..',
  })
  part('profile', 20+lean, 40+(down and 1 or 0), {
    '..iiii..',
    f==44 and '.iorrrhm' or '.iorrrhG',
    'irrhrhhi',
    down and '.iorrhhi' or '.icsrhhi',
    blink and '.iassshi' or down and '.icssshi' or '.iessshi',
    down and (blink and '.iassGdi' or '.iessGdi') or 'icssaGdi',
    down and 'icsaagi.' or '.icsagi.',
    down and '.iaaai..' or '..iaai..',
  })

  -- The near elbow comes forward and the free palm rests flat on the desk.
  part('near sleeve', 24, 50, {
    '...iii..',
    '..imwwi.',
    '..imwwli',
    '..iwwwli',
    '..iwwlli',
    '...iwlli',
    '...illbi',
    '..iwwlli',
    '.iGwwlli',
    'ivgwwlli',
    'ivvllbi.',
    '.ivbbi..',
    '..iii...',
  })
  part('resting fingers', 20, 60, {
    '...ii.',
    '..icss',
    '.icsaa',
    '.iiiii',
  })

  local left = ({6,4,1})[angle]
  part('quill',12+dx-left,46-up,pens[angle])
  part('writing fingers',12+dx,55-up,{
    'iiiii',
    'icGsi',
    angle==1 and 'icsgi' or 'icsci',
    angle==3 and 'isgsi' or 'isagi',
    '.iigi',
  })
  s:duration(f+1,100)
end
for f=0,59 do draw(f) end
s:tag('Signature',1,60)
return s

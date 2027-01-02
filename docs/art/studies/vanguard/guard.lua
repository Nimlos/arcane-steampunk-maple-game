-- Bridge Company Vanguard. A right-facing loan outfit, 144 × 96 per pose.
-- Place (56,84) on the ground. All x coordinates below are relative to the heel line.
-- Lift moves between the slab and the two ballast cylinders. Only the four
-- swatches at the end of the ramp change when the game banks a heavy catch.
local palette = require('palette')
for _,swatch in ipairs({
  {'ink','#21182f'}, {'boot','#43263a'}, {'hide','#874039'},
  {'russet','#c95d33'}, {'copper','#ff9040'}, {'gold','#ffb336'},
  {'sun','#ffdd8a'}, {'milk','#fff5d5'}, {'cheek','#bf623e'}, {'apricot','#f28c54'},
  {'umber','#834036'}, {'warm','#ffc17e'}, {'leatherRed','#6b2933'}, {'bronze','#a74923'},
  {'shell','#ffe1b3'}, {'chalk','#ba8090'}, {'lace','#ffb951'}, {'alloy','#5866a3'},
  {'curl','#321d34'}, {'wave','#603247'}, {'rim','#a1544b'},
  {'indigo','#261851'}, {'iris','#29288e'}, {'blue','#2d52d6'}, {'sky','#6397ff'},
  {'frost','#c4e7ff'}, {'pipe','#682098'}, {'flow','#c153ff'}, {'glass','#f5baff'},
  {'tank','#4b107e'}, {'level','#7953b0'}, -- charged: #b73aff, #fff1ff
  {'lift','#942bff'}, {'crest','#ffd2ff'}, -- drained: #4b107e, #7953b0
}) do palette[#palette+1]=swatch end

local s=px.sprite{w=144,h=96,palette=palette}
local key={
  i='ink', e='outline', c='curl', h='wave', H='rim',
  j='umber', d='cheek', f='apricot', s='warm', o='leatherRed', q='bronze',
  R='shell', N='chalk', L='lace',
  b='boot', B='hide', r='russet', C='copper', g='brass_d', G='brass',
  a='gold', A='sun', w='milk', n='linen_d', m='linen', l='linen_l',
  p='indigo', P='iris', u='blue', U='sky',
  v='pipe', V='flow', x='glass', t='tank', T='level',
}
local function round(x) return math.floor(x+.5) end
local c
local function layer(name,frame) c=s:cel(name,frame) end
local function grid(x,y,rows) c:grid(56+x,y,rows,key) end
local function dot(t,x,y) c:px(56+x,y,t) end
local function line(t,x,y,u,v) c:line(56+x,y,56+u,v,t) end
local function poly(t,...)
  local xy,p={...},{}
  for j=1,#xy,2 do p[#p+1]={round(56+xy[j]),round(xy[j+1])} end
  c:poly(p,t)
end

-- Two folds moving along the mantle. The nearer ridge lifts first in
-- each step. The free corner rolls over as the planted boot takes weight.
local wardOffset=42 -- WardIdle, WardRun and WardAir mirror Idle, Run and Air.
local runFold={{-1,1},{-2,0},{1,-2},{2,0}}
local folds={
  [13]={0,1}, [14]={-2,0}, [15]={1,-2},
  [18]={-1,0}, [19]={0,-1}, [20]={2,0},
  [22]={1,0}, [23]={-1,1}, [24]={2,-2}, [25]={1,2},
  [27]={-1,1}, [28]={-2,0}, [29]={2,-2}, [30]={0,2},
  [39]={-1,2}, [40]={-2,1}, [41]={0,2}, [42]={-1,1},
  [32]={2,-2}, [33]={-1,1},
  [35]={-1,1}, [36]={2,-2}, [37]={1,1}, [38]={-1,2},
}
local function tails(x,y,hip,h,tip)
  local a,b,turn=table.unpack(tip)
  local f=c.frame>wardOffset and c.frame-wardOffset or c.frame
  local lag=f>=5 and f<=12 and runFold[(f-5)%4+1] or folds[f] or {0,0}
  local function at(start,last,t) return round(start+(last-start)*t) end
  local u,v=at(x-5,a,.36),at(y,b,.36)-2+lag[1]
  local m,n=at(x-5,a,.68),at(y,b,.68)-2+lag[2]
  local edge=b+turn
  local curl=b-3+lag[2]
  local hem=n+10
  -- A hanging lining beneath the ridge. It draws up behind the
  -- trousers as the two corners lift into the slipstream.
  local lining=math.min(hem+2,h+10)
  poly('indigo',x-4,y,m-2,n-1,a+2,edge+3,m+3,lining,hip-4,lining-2,hip+3,h)
  poly('iris',x-4,y,m-2,n-1,a+2,edge+3,m+2,hem,hip-5,h+2,hip+2,h-2)
  -- Dark return under the free corner. The two gold-trimmed edges curl
  -- in opposite directions and tuck into the same cobalt lining.
  poly('indigo',x-4,y,u,v,m,n,a+2,curl,a-2,edge,a+4,edge-1,
    a,edge+5,a+3,edge+6,m+2,hem,u+2,v+10,hip+3,h+2)
  poly('iris',x-4,y,u,v,m,n,a+2,curl,a-2,edge,a+4,edge-1,
    m+2,n+5,u+2,v+8,hip,h)
  poly('blue',x-4,y,u,v,m,n,a+2,curl,a-2,edge,a+2,edge-1,
    m+3,n+3,u+1,v+4,hip,h-2)
  poly('sky',x-5,y,u,v,m,n,a+2,curl,m+1,n+1,u,v+2)
  line('frost',x-5,y,u,v)
  line('sky',m,n,a+2,curl)
  poly('blue',u-1,v+6,m+2,n+5,a,edge+5,a+3,edge+6,m+2,hem-1)
  line('sky',a+1,edge+4,m+2,n+5)
  line('copper',a-2,edge,a+3,edge-1)
  line('sun',a-2,edge,a,edge)
  line('copper',a,edge+5,a+3,edge+6)
  line('copper',a+3,edge+6,m+2,hem)
  line('sun',a,edge+5,a+2,edge+5)
  line('bronze',m+2,hem,u+2,v+10)
  c:outline('ink')
end

-- One folded linen facing and a broad blue chest above the waist.
-- The gold buckle and satchel flap are the only breaks in the belt.
local jacket={
  '..iii...........',
  '..iUPi....iii...',
  '..iuuPijjiwRi...',
  '.iUuPPwRRwwRi...',
  'iUuuulwwwRNuPi..',
  'iuuuuulRNuuuPi..',
  'iuuuuuunuupPPi..',
  'iuuuuuuuupPPPi..',
  '.iuuuuuupPPppi..',
  '.iPuuuupPPPpi...',
  '..iPPPPPPPPpi...',
  '..ibbbAAAAibi...',
  '..irooAbbAobi...',
  '..ibbbGLLGbbi...',
  '.iuuuuuuuPLPi...',
  '.iuuuuuupuCuPi..',
  'iuuuuuPPLpuuPi..',
  'iuuPPPLACpiiii..',
  'iuuPPLpi........',
  'iPLLCi..........',
  'iiii............',
}
local function coat(x,y,hip,h)
  for j,row in ipairs(jacket) do
    local offset=round((hip-x)*math.min(1,math.max(0,(j-5)/8)))
    grid(x-7+offset,y+j-4,{row})
  end
  grid(hip-8,h-4,{
    '.iiiii.', 'irrrrBi','iBBBobi','iooobbi','.iiiii.',
  })
end
local function face(x,y,flinch)
  -- A high brow, a single eye on the warm side of the cheek and a
  -- deliberate separation between the chin and the pale coat facing.
  grid(x-8,y-10,{
    '....iii..iii...', '..iiHHhiiHhhi..', '.ihhhhccdddfsi.',
    'ihhhcchddfjcji.', 'ihcchcdffsfesi.','icchcjjdffddfsi',
    '.ichciLddfwwi..', '.iiciAjjddfi...', '...iiLijjii....',
    '......ijdi.....',
  })
  if flinch then line('hair',x+2,y-6,x+4,y-6) end
end
local hands={
  guard={'.iiiii.','iLACCri','iCCrBri','irBoCBi','ibobBdi','.ibBbi.','..iii..'},
  jab={'..iiii.','.iCCrdi','iBCfrfi','iobBddi','iboBdi.','.ibbi..','..ii...'},
  raised={'..iii.','.iCCri','iBCfri','iobBdi','iboBdi','.ibbi.','..ii..'},
  drive={'.iiii..','iCrBBii','iroorfi','ibobddi','ibbBdi.','.iiii..'},

  guide={'.....ii.','ii..ifi.','ifiifiii','.iBdddfi','.ibbBii.','..iii...'},
  stop={'..ii..','..ifi.','.iifi.','idBdi.','ibBdi.','.ibbi.','..ii..'},
  sweep={'..iiii..','.iBfffi.','ibBddiii','ibbbBdii','.iiiii..'},
  fist={'.iiii.','iBrrdi','ibBdfi','ibbBdi','.iiii.'},
  down={'.iiii.','ibBBbi','ibbddi','iidifi','.ii.ii'},
}
local function arm(x,y,points,front)
  local ex,ey,hx,hy,grip=table.unpack(points)
  local function stroke(ax,ay,bx,by,hues)
    local horizontal=math.abs(bx-ax)>math.abs(by-ay)
    for i=1,#hues do
      local q=i-(#hues+1)/2
      local dx,dy=horizontal and 0 or q,horizontal and q or 0
      line(key[hues:sub(i,i)],ax+dx,ay+dy,bx+dx,by+dy)
    end
  end
  stroke(x,y,ex,ey,front and 'iuuPPpi' or 'iuPPppi')
  stroke(ex,ey,hx,hy,front and 'irdBi' or 'irdbi')
  local mx,my=round(ex*.85+x*.15),round(ey*.85+y*.15)
  if math.abs(ex-hx)>math.abs(ey-hy) then
    grid(mx-2,my-3,{'.ii.','iwli','ilmi','ilmi','inGi','.ii.'})
  else
    grid(mx-3,my-2,{'.iiiii.','iwwllmi','ilmnnni','.iGGgi.'})
  end
  local hand=hands[grip or 'fist']
  grid(hx-math.floor(#hand[1]/2),hy-math.floor(#hand/2),hand)
  if front then
    grid(x-4,y-4,{
      '..iiiiii.', '.iAwwwwRi','iAwwwRRNi','iRwwRRNNi','iLRRNNLCi',
      '.iLLLCPpi','..iuuuPpi','...iPpi..',
    })
  else
    grid(x-3,y-4,{'.iiiiii.','iwwwwRRi','iRRRRNNi','iNLCCCi.','.iiii...'})
  end
end

-- Boot shapes include their own contact pixels. The piston above them
-- follows the knee-to-ankle axis, including the nearly horizontal upswing.
local shoes={
  flat={'.iiiiiii....','iAGaaGgii...','iGgbrGAAaGi.','ibGaaGrrGGgi','ibbbbibbbbbi','.iiii..iiii.'},
  reach={'.iiiiiiiiii.','iAGaaGAAaAGi','iGgbrGGGGggi','ibGaGbbbiii.','ibbbiiii....','.iii........'},
  push={'.iiiiii....','iAGaaGgi...','iGgbrGBii..','ibbGrGAAi..','.ibBGGaAai.','..ibbrGGGgi','...ibbGGggi','....ibbbbi.','.....iiii..'},
  trail={'.iiiiii....','iAGaaGgi...','iGgbrGBii..','ibbGrGAai..','.ibBGGAAai.','..ibbrGGGgi','...ibraGGgi','....ibbgGgi','.....ibbbi.','......iii..'},
  hang={'.iiiii...','iAGaaGi..','iGgbrGi..','ibbGrGai.','.ibBGGAi.','.ibbraAai','.ibrGaGgi','..ibGgggi','..ibbbbi.','...iiii..'},
}
-- Local rows from the shin cap down. Leave the first catch of light
-- on the glass even when the liquid returns to the weapon.
local shadow={A='L',w='A',L='C',C='r',r='q',q='o'}
local cylinder={
  '.iiiiiii.', 'iAwALLCqi','iCLCrqqoi','irwTTtvqi','irTtttvqi',
  'ioTtttvqi', 'iqTtttvqi','iqTtttvqi','iCLqqqqqi','iALLCCrqi',
  '.iiiiiii.',
}
local function atShin(k,u,v)
  local ax,ay,kx,ky=table.unpack(k)
  local dx,dy=ax-kx,ay-ky
  local len=math.sqrt(dx*dx+dy*dy)
  return round(ax+dy*u/len-dx*v/len),round(ay-dx*u/len-dy*v/len)
end
local function leg(x,y,k,near)
  local ax,ay,kx,ky,roll=table.unpack(k)
  poly('ink',x-3,y,x+2,y-1,kx+3,ky-3,kx+3,ky+1,kx,ky+3,kx-3,ky,x-3,y+4)
  poly(near and 'linen_l' or 'linen',x-2,y,x+1,y,kx+2,ky-3,kx+2,ky,kx-2,ky-1)
  line(near and 'milk' or 'linen_l',x-2,y+2,kx-2,ky-2)
  line('linen_d',kx+2,ky-4,kx-1,ky-1)
  line('boot',kx-2,ky-1,kx+2,ky-2)
  local dx,dy=ax-kx,ay-ky
  local len=math.sqrt(dx*dx+dy*dy)
  for a=ax-12,ax+12 do
    for b=ay-12,ay+6 do
      local u=round(((a-ax)*dy-(b-ay)*dx)/len)
      local v=round(((ax-a)*dx+(ay-b)*dy)/len)
      if v>=0 and v<=10 and math.abs(u)<=4 then
        local tone=cylinder[11-v]:sub(u+5,u+5)
        if tone~='.' then
          if not near then tone=shadow[tone] or tone end
          dot(key[tone],a,b)
        end
      end
    end
  end
  grid(ax-4,ay-1,shoes[roll])
end

-- Work in blade coordinates so that the cutting edge, arches and glass
-- spine turn as a single piece. The origin is the centre of the crossguard.
local function bladeAxes(k)
  local x,y,angle=table.unpack(k)
  local dx,dy=math.cos(math.rad(angle)),math.sin(math.rad(angle))
  local function at(u,v) return round(x+dx*u-dy*v),round(y+dy*u+dx*v) end
  return at,dx,dy
end
local function sword(k)
  local at,dx,dy=bladeAxes(k)
  local function rail(t,u,v,q,w)
    local ax,ay=at(u,v)
    line(t,ax,ay,at(q,w))
  end
  -- Deepen the spine away from the contact edge. The first six
  -- steps stay narrow at the glove and the last eight meet the old tip.
  local bright=dx>=dy
  local x,y=k[1],k[2]
  rail('alloy',1,-5,45,-5)
  for a=x-9,x+47 do
    for b=y-47,y+47 do
      local along,across=(a-x)*dx+(b-y)*dy,(b-y)*dx-(a-x)*dy
      local u,v=round(along),round(across)
      local spine=-8+math.max(0,math.min(3,(along-24)*.22))
      if u<7 then spine=math.max(spine,-7) end
      if u>=1 and u<=45 and across>=spine-.5 and v<=5 and u+v<=40 then
        local tone='indigo'
        if across<spine+.5 then
          tone=bright and 'frost' or 'alloy'
        elseif v< -4 then
          local bevel=along+across*2
          tone=bright and 'alloy' or 'iris'
          if bevel< -1 or bevel>5 and bevel<15 then tone=bright and 'sky' or 'blue' end
        elseif v>=3 then
          tone=bright and 'alloy' or 'sky'
          if u>21 then tone=bright and 'iris' or 'blue' end
        elseif v>=-3 and v<=1 and u<=31 then
          tone=v==-3 and 'pipe' or 'lift'
        end
        if u>29 and u+v>=31 then tone='iris' end
        if u+v>=36 then tone='alloy' end
        if u+v>=39 then tone='frost' end
        dot(tone,a,b)
      end
    end
  end
  rail(bright and 'milk' or 'sun',8,-8,15,-8)
  rail(bright and 'gold' or 'sun',1,5,35,5)
  rail('sun',35,5,45,-5)
  rail('milk',40,0,45,-5)
  rail('boot',-13,-1,1,-1)
  rail('copper',-13,0,0,0)
  rail('hide',-13,1,1,1)
  for u=-11,-6,3 do rail('ink',u,-1,u-1,1) end
  rail('brass',-14,-2,-14,2)
  rail('sun',-15,-2,-15,2)
  rail('brass_d',-13,-2,-13,2)
  -- The liquid crests under the copper bridge ribs. Outline the
  -- wave separately so its highlight stays joined at every angle.
  for u=2,22,10 do
    rail('crest',u,0,u+4,-2)
    rail('crest',u+4,-2,u+8,0)
    rail('bronze',u,-4,u+1,2)
    rail('copper',u,-3,u+4,-4)
    rail('sun',u,-2,u,1)
  end
  -- Short crescent quillons frame the glass coupling.
  for u=-2,0 do rail('brass_d',u,-7,u,7) end
  rail('copper',-1,-7,-1,7)
  rail('sun',0,-7,0,7)
  rail('sun',-2,-7,1,-7)
  rail('milk',-2,-7,-1,-7)
  rail('brass',-2,7,1,7)
  local a,b=at(-3,0)
  grid(a-2,b-2,{'.wAA.','ACqCL','CxVvC','qVvvr','.rCq.'})
  c:outline('ink')
end

-- The feed is pinned to the rotary valve and the rear piston. Draw the
-- full curve behind the wearer so that it can pass behind the shoulder.
local function hose(k,far,near,sway)
  local at=bladeAxes(k)
  local x,y=at(-3,1)
  local a,b=atShin(far,0,8)
  local bend=math.min(-24+sway,x-12)
  -- When the linked boot swings forward, lift the trailing bight with
  -- the knee. Keep the rear loop clear of both feet in flight.
  local raised=math.max(0,math.min(1,(a+5)/13))
  local q,r,u,v=bend-4,y+12,bend-13+6*raised,b+19-24*raised
  -- Swing clear of the leading hand, tuck behind the flat when braced.
  -- The loop follows the point down, still swinging as the steel lands.
  if c.frame==24 or c.frame==27 or c.frame==29 then
    q,r,u,v=x+24,y+15,a+31,b+10
  elseif c.frame>wardOffset then
    -- Hold the high loop inside the plate, even as the knee comes through.
    q,r,u,v=x+16,y+31,c.frame<=wardOffset+4 and 25 or 24,64
  elseif k[1]>10 and (y<48 or k[3]<0) and k[3]<80 then
    q,r,u,v=x+18,y+21,a+33,b-8
  elseif k[1]>10 and y<48 then
    q,r,u,v=x+2,y+22,a+18,b-7
  elseif k[1]>10 then
    q,r,u,v=x-5,math.min(y+13,52),a-6,b-21
  end
  -- A short, shadowed branch crosses behind the trousers to the other
  -- piston. It folds out of sight when the two boots pass one another.
  local endx,endy=atShin(near,0,8)
  local elbowX,elbowY=round((a+endx)/2),math.min(b,endy)-9
  line('pipe',a,b,elbowX,elbowY)
  line('pipe',elbowX,elbowY,endx,endy)
  line('flow',elbowX+1,elbowY,endx,endy-1)
  local curve={}
  for i=0,48 do
    local t=i/48
    local s=1-t
    local function mix(p,d,e,z) return round(s^3*p+3*s*s*t*d+3*s*t*t*e+t^3*z) end
    curve[#curve+1]={56+mix(x,q,u,a),mix(y,r,v,b)}
  end
  c:path(curve,'flow')
  c:outline('pipe')
  for i=4,#curve-2 do
    if i%18>5 then
      local x,y=table.unpack(curve[i])
      local u,v=table.unpack(curve[i-1])
      if math.abs(x-u)>math.abs(y-v) then y=y-1 else x=x-1 end
      if c:get(x,y)=='pipe' then c:px(x,y,'glass') end
    end
  end
  -- A ring seat clamped around the moving tube at the blade end.
  if k[1]<=10 then
    local ix,iy=table.unpack(curve[5])
    grid(ix-2-56,iy-2,{'.....','.wA..','.LCq.','..rC.','.....'})
  end
  c:outline('ink')
end

-- Pose anatomy: chest x/y, hip x/y, hem x/y and curl, leading arm
-- and free arm (elbow, palm, shape), near and far ankle/knee and roll,
-- crossguard x/y and clockwise angle, hose sway and review exposure (ms).
local function draw(f,chest,tip,lead,rear,near,far,blade,sway,ms,flinch)
  local x,y,hip,h=table.unpack(chest)
  layer('feed',f)
  hose(blade,far,near,sway)
  layer('coat tails',f)
  tails(x,y,hip,h,tip)
  layer('ballast',f)
  leg(hip-2,h,far,false)
  leg(hip+2,h,near,true)
  layer('coat',f)
  arm(x+4,y+3,lead,false)
  coat(x,y,hip,h)
  if FITTING then
    layer('broad',f)
    grid(x-8,y-2,{
      '..iiiiii.....iiii.', '.iUuuuPijji.iiRRi.',
      'iUuuuuPwwwwwwRNPi.', 'iuuuuulwwwwRRNPpi.',
      'iuuuuuulRRRNuuPpi.', 'ipuuuUUunuuuuPPpi.',
      '.iPuuuuuuuuuPPPpi.', '..iPuuuuuuuPPppi..',
      '..ipPuuuuuPPPpi...', '...ipPPPPPPPpi....',
    })
    layer('pauldron',f)
  end
  arm(x-4,y+3,rear,true)
  if FITTING then
    local n = f>wardOffset and f-wardOffset or f
    local fold = n>=5 and n<=12 and runFold[(n-5)%4+1] or folds[n]
    layer('head',f)
    FITTING(c,56+x+4,y-6,fold and fold[1] or 0,flinch)
  else
    face(x+1,y,flinch)
  end
  layer('slab',f)
  sword(blade)
  s:duration(f,ms)
end

-- Keep the same body, stride and trailing cloth under the ward.
local motion={}
local function carry(f,...)
  motion[f]={...}
  draw(f,...)
end

local stand={6,79,6,68,'flat'}
local back={-7,79,-4,68,'flat'}
-- Weight low over the feet, near glove high, far glove calling the slab.
local ready={6,79,10,70,'flat'}
local post={-7,79,-2,70,'flat'}
local function idle(f,y,hand,blade,hem)
  carry(f,{1,y,0,61},{-18,hem,1},{13,y+6,17,hand,'jab'},{0,y+9,9,y,'guard'},
    ready,post,{30,blade,-43},0,220)
end
idle(1,48,44,45,64)
idle(2,47,43,44,64)
idle(3,47,42,43,63)
idle(4,48,43,44,63)
s:tag('Idle',1,4)

-- Eight pixels of host travel per cel. Two plants, a toe release and a
-- flight on each step. The free arm counters the nearer leg.
local stride={
  {8,79,8,68,'flat'}, {0,79,7,70,'flat'},
  {-8,76,-1,68,'push'}, {-14,72,-6,65,'trail'},
  {-11,69,0,67,'hang'}, {-3,71,7,66,'hang'},
  {7,73,11,63,'trail'}, {12,77,10,66,'reach'},
}
local pump={
  {1,55,10,47}, {0,57,9,50}, {1,55,10,47}, {3,52,11,44},
  {4,53,12,45}, {4,56,12,48}, {2,55,11,47}, {1,53,10,46},
}
for i=1,8 do
  local beat=(i-1)%4+1
  local y=({46,48,46,44})[beat]
  local top=({44,45,44,43})[beat]
  local hem=({57,56,57,58})[beat]
  local hand=({21,22,22,21,20,20,20,21})[i]
  local rear=pump[i]
  carry(4+i,{4,y,0,y+13},{-24,hem,({1,0,-1,0})[beat]},
    {hand-4,y+6,hand,y-3,'jab'},{rear[1],rear[2],rear[3],rear[4],'guard'},
    stride[i],stride[(i+3)%8+1],{hand+14,top,-38},-4,53)
end
s:tag('Run',5,12)

-- The game supplies the jump height and the shove on contact.
carry(13,{4,45,0,58},{-20,66,2},{16,51,20,41,'jab'},{2,54,11,46,'guard'},
  {6,74,10,65,'trail'},{-10,74,-2,67,'trail'},{34,43,-39},-2,110)
carry(14,{2,44,0,57},{-23,60,1},{14,50,18,40,'jab'},{1,53,10,44,'guard'},
  {7,71,11,62,'trail'},{-10,69,0,66,'hang'},{32,41,-42},-3,90)
carry(15,{1,46,0,59},{-23,52,-1},{13,51,18,41,'jab'},{0,54,9,46,'guard'},
  {8,78,8,67,'reach'},{-8,74,-2,67,'trail'},{32,41,-44},-5,135)
s:tag('Air',13,15)
draw(16,{-6,45,-1,58},{-19,68,1},{4,49,10,40,'stop'},{-8,53,0,47,'guard'},
  {8,76,6,66,'reach'},back,{26,43,-36},0,90,true)
draw(17,{-1,50,0,63},{-18,64,2},{10,56,15,47,'stop'},{-3,59,6,51,'guard'},
  {9,79,11,70,'flat'},{-7,79,-3,71,'flat'},{28,50,-39},1,120,true)
s:tag('Hurt',16,17)

-- The crossguard rises first. The upright sword catches the charge
-- on its flat. One short recoil drives the boots deeper into the stance.
local planted={8,79,11,70,'flat'}
local anchor={-8,79,-4,70,'flat'}
draw(18,{2,46,0,59},{-19,64,1},{11,50,13,44,'stop'},{-8,55,-5,59},
  {8,79,9,68,'flat'},anchor,{19,27,57},0,50)
draw(19,{4,49,0,62},{-21,63,2},{13,56,16,49,'stop'},{3,57,9,53},
  planted,anchor,{26,37,90},2,150)
draw(20,{0,52,-2,65},{-19,60,0},{9,59,13,51,'stop'},{0,60,8,55},
  {8,79,11,72,'flat'},{-8,79,-3,73,'flat'},{23,37,90},1,100)
s:tag('Guard',18,20)

-- Light cut. Lift the leading boot in the draw. The knuckles launch
-- first, the point drops through the target as the wrist turns over.
local lunge={12,79,15,68,'flat'}
local pivot={-7,79,-3,70,'flat'}
draw(21,{-1,47,0,60},{-17,65,2},{10,53,14,43,'jab'},{-2,56,7,47,'guard'},
  stand,back,{28,44,-49},-2,33)
draw(22,{-3,49,-2,62},{-19,66,2},{7,55,12,44,'jab'},{-4,58,5,49,'guard'},
  {9,76,10,67,'reach'},pivot,{26,46,-56},-4,67)
draw(23,{5,48,2,61},{-22,62,1},{18,49,26,41,'drive'},{4,57,13,48,'guard'},
  lunge,pivot,{22,58,-21},-3,33)
draw(24,{6,50,2,62},{-24,58,0},{18,55,24,53,'drive'},{5,59,14,50,'guard'},
  lunge,pivot,{18,67,5},-3,100)
draw(25,{3,48,1,61},{-22,62,-1},{14,55,19,45,'jab'},{2,57,11,48,'guard'},
  {9,79,10,69,'flat'},pivot,{32,47,-39},0,100)
s:tag('Cut',21,25)

-- Heavy Keel Cut. Both heels stay down through the first blow, lift
-- of the edge and the short second blow.
local brace={11,79,13,70,'flat'}
local braceBack={-9,79,-5,70,'flat'}
draw(26,{-3,47,-2,60},{-18,69,1},{7,53,12,42,'jab'},{-4,56,5,47,'guard'},
  brace,braceBack,{26,46,-60},-4,100)
draw(27,{6,50,2,63},{-23,60,1},{18,54,24,52,'drive'},{5,59,14,50,'guard'},
  brace,braceBack,{20,65,12},-2,67)
draw(28,{2,47,0,60},{-22,65,-1},{12,53,17,42,'jab'},{1,56,10,47,'guard'},
  brace,braceBack,{30,45,-38},-4,83)
draw(29,{8,53,3,65},{-24,56,-1},{20,56,26,54,'drive'},{7,62,16,53,'guard'},
  brace,braceBack,{18,67,13},-4,100)
draw(30,{4,50,1,63},{-20,62,-1},{15,57,20,46,'jab'},{3,59,12,50,'guard'},
  {9,79,11,70,'flat'},anchor,{33,48,-38},0,117)
s:tag('Heavy',26,30)

-- Coil against the two cylinders, lead with the point, brake on the heel.
draw(31,{-3,50,-2,63},{-18,68,1},{8,53,11,47,'stop'},{-10,57,-10,63},
  planted,anchor,{9,27,15},2,67)
draw(32,{9,50,3,63},{-26,55,0},{19,53,23,52,'sweep'},{-5,55,-11,57},
  {13,79,16,69,'flat'},{-12,76,-4,68,'push'},{20,65,0},-5,117)
draw(33,{-2,49,-1,62},{-18,66,2},{10,55,15,51,'stop'},{-6,57,0,57},
  {13,79,12,69,'flat'},anchor,{21,34,25},0,100)
s:tag('Dash',31,33)

-- Deadweight. Let the broad edge touch row 83, leave the palm off the
-- crossguard and hold the steel on the floor while the rider compresses.
local knee={12,79,15,71,'flat'}
local heel={-8,79,-4,73,'flat'}
draw(34,{1,44,0,57},{-18,66,1},{12,42,16,35,'guide'},{-10,52,-12,58},
  stand,back,{3,20,0},1,100)
draw(35,{5,49,1,62},{-22,61,-1},{14,55,19,58,'guide'},{-8,54,-14,52},
  brace,braceBack,{30,45,1},-3,50)
draw(36,{8,55,2,66},{-22,56,-1},{17,60,22,62,'down'},{-5,57,-11,53},
  knee,heel,{19,75,3},-4,50)
draw(37,{7,56,2,67},{-20,65,1},{17,61,22,62,'down'},{-5,60,-11,58},
  knee,heel,{19,75,3},-4,117)
draw(38,{4,50,1,63},{-20,67,2},{14,55,18,49,'guide'},{-8,57,-11,61},
  brace,anchor,{21,35,10},0,133)
s:tag('Slam',34,38)

-- Keep the shipped tag ranges stable. The game interleaves these
-- short transitions with the contacts in Cut and Heavy.
draw(39,{4,48,1,61},{-21,63,2},{17,48,25,40,'drive'},{3,57,12,48,'guard'},
  brace,braceBack,{22,57,-23},-3,33)
draw(40,{7,50,2,63},{-24,60,0},{20,51,28,43,'drive'},{6,59,15,50,'guard'},
  brace,braceBack,{24,59,-16},-4,33)
s:tag('Drive',39,40)

draw(41,{5,49,2,62},{-23,60,0},{16,54,22,46,'drive'},{4,58,13,49,'guard'},
  lunge,pivot,{25,59,-13},-2,50)
draw(42,{5,50,2,63},{-23,61,1},{16,55,22,47,'drive'},{4,59,13,50,'guard'},
  brace,braceBack,{25,60,-10},-2,33)
s:tag('Recall',41,42)

-- Raise both lead knuckles and the blade clear of the ward's shoulder.
-- The plate moves on its own beat, so even the low breath clears it.
for f,pose in ipairs(motion) do
  local chest,tip,lead,rear,near,far,blade,sway,ms=table.unpack(pose)
  local y=chest[2]
  local hand=f<=4 and lead[4]-3 or math.min(y-7,rear[4]-8)
  local top=f<=4 and blade[2]-20 or 23+round((y-44)/2)
  local x=f<=4 and 14 or 15
  draw(f+wardOffset,chest,tip,{x-3,y+4,x,hand,f<=4 and 'jab' or 'raised'},rear,
    near,far,{19,top,-20},sway,ms)
end
s:tag('WardIdle',43,46)
s:tag('WardRun',47,54)
s:tag('WardAir',55,57)
return s

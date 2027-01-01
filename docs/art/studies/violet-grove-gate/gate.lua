-- Violet grove, screen one. Paired trees in side elevation, 640 x 240.
-- Leave sky between the tips and the long sightline down to the clearing.
-- The two grass caps and the rising beads are separate scene layers.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,rgb in ipairs(colours) do palette[#palette+1]={name..i,"#"..rgb} end
  return function(value) return name..math.max(1,math.min(#colours,math.floor(value+.5))) end
end
local wood=ramp("wood",{"221835","30204a","402956","51326b","654384","815799",
  "9965ae","b883cf","d19aea","e7c2fe","f6e1ff"})
local leaf=ramp("violet",{"2b1d49","412263","552982","7135a2","8b48c2","a663da",
  "bd7eeb","d99bff","efbdff","ffe1fa"})
local herb=ramp("moss",{"28233a","343746","415242","59703a","889338","bbbc48","f5e878"})
local sprite=px.sprite{w=640,h=240,palette=palette}
local c=sprite:layer("grove")
local max,min,sqrt,sin,floor=math.max,math.min,math.sqrt,math.sin,math.floor
local seed=462
local function roll(n)
  seed=seed*48271%2147483647
  return seed%n
end
local function speck(x,y)
  local v=(x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  v=((v~(v>>16))*0x5bd1e995)&0xffffffff
  return ((v~(v>>14))%173)/173
end

-- Sweep the centre and width of each growth along a Catmull-Rom curve.
-- Work in length and signed distance for the grain, as in fern-route/trunk.
local function bough(base,points,sap)
  local field,length={},0
  for i=1,#points-1 do
    local a,b,d,e=points[max(1,i-1)],points[i],points[i+1],points[min(#points,i+2)]
    local steps=math.ceil(1.6*sqrt((d[1]-b[1])^2+(d[2]-b[2])^2))
    local function curve(j,t)
      local u,v,w,z=a[j],b[j],d[j],e[j]
      return v+t*.5*((w-u)+t*(2*u-5*v+4*w-z+t*(3*v-3*w+z-u)))
    end
    for j=0,steps-1 do
      local t=j/steps
      local x,y,r=curve(1,t),curve(2,t),max(.65,curve(3,t))
      local vx,vy=curve(1,t+1/steps)-x,curve(2,t+1/steps)-y
      for yy=max(0,math.ceil(y-r-1)),min(239,floor(y+r+1)) do
        for xx=max(0,math.ceil(x-r-1)),min(639,floor(x+r+1)) do
          local dx,dy=(xx-x)/r,(yy-y)/r
          local dist=dx*dx+dy*dy
          local id=yy*640+xx
          local old=field[id]
          if dist<(1+.7/r)^2 and (not old or old[1]>dist) then
            field[id]={dist,dx,dy,length,r,vx*dy>vy*dx and 1 or -1}
          end
        end
      end
      length=length+sqrt(vx*vx+vy*vy)
    end
  end
  for id,p in pairs(field) do
    local x,y=id%640,id//640
    local rr,dx,dy,u,r,side=table.unpack(p)
    local n=speck(x,y)-.5
    local flake=speck(x//3,y//3)-.5
    local v=sqrt(rr)
    local edge=(1-v)*r+flake*.8+n*.5
    if edge>-.13 then
      local grain=v*side*(.83*r+2.6)+1.08*sin(u*.128+v*3)+1.3*sin(u*.047)+.21*sin(u*.48)
      local ridge=sin(grain)+.56*sin(2.26*grain-.15*u)
      local cut=sin(1.7*grain+.05*u)+.62*flake+.43*n
      local light=-dx*.54-dy*.82
      local value=base+light*2.15+1.05*ridge+flake*.8+n*.71+.38*sin(.19*u+.32*grain)
      if cut<-.92 then value=value-1.6 elseif cut>1.16 then value=value+1.3 end
      if edge<.85 and not sap then value=value-2.2 end
      -- A silver growth band inside the twisting cambium carries the mana.
      if sap then
        value=value+(1-v)*2.1
        if edge<.75 then value=value-1.6 end
      end
      local col=wood(value)
      if not sap and base>=4 and light>.57 and edge<1.6 and n+flake>-.12 then
        col=light>.75 and "skin_l" or wood(8)
      end
      c:px(x,y,col)
    end
  end
end

-- Far canopy.
-- Broad lilac leaves form hanging sprays, with paired lobes at each stem.
-- Each clump has a common shadow and lighter fans turned to the sun.
local blades={
  {"..hhb..",".hbbbb.","hbbvbbb","sbbsvbb",".ssbsbb","...ssvb","......s"},
  {".hbb.","hbbbb","bbvbb","sbvbb","sbbsb",".sbbs","..sbs","...s."},
  {".hhbb..","hbbbbbb","sbsvbbb",".ssssbb",".....ss"},
  {"hhb.","bbvb","sbvb",".sbb","...s"},
  {".hb.","hbbb","svbb",".sbs","..s."},
  {".hb","hbb","sbb",".s."},
  {"hb","bb",".s"}
}
local function blade(x,y,dir,shape,tone)
  local shades={h=leaf(tone+1),v=leaf(tone-.8),b=leaf(tone),s=leaf(tone-1.6)}
  for j,row in ipairs(blades[shape]) do
    for i=1,#row do
      local colour=shades[row:sub(i,i)]
      if colour then c:px(x+(i-1)*dir,y+j-1,colour) end
    end
  end
end
local function spray(x,y,t,k)
  local dir=roll(2)*2-1
  blade(x,y-2,dir,min(7,k+roll(3)),t-.6)
  blade(x,y+1,-dir,min(7,k+roll(3)),t-.5)
  blade(x,y+1,dir,min(7,k+roll(2)),t-1)
  blade(x-1,y-2,-1,min(7,k+1+roll(3)),t+.5)
  blade(x,y-3,1,min(7,k+2+roll(2)),t)
end
local function crown(x,y,w,h,t,k)
  k=k or 1
  c:ellipse(x,y,w*.8,h*.74,leaf(t-2),true)
  for j=0,math.ceil(w*h/11) do
    local angle=roll(100)*.06283
    local r=sqrt(roll(100)/100)
    local dx,dy=r*math.cos(angle),r*sin(angle)
    spray(x+floor(w*dx),y+floor(h*dy),t-1.8-.45*dx-.74*dy+roll(3)*.51,k)
  end
  for j=0,math.ceil(w*h/42) do
    local dx,dy=(roll(100)-50)/68,(roll(100)-68)/92
    spray(x+floor(w*dx),y+floor(h*dy),t-.5-.8*dy+roll(2)*.75,k)
  end
end
local function canopy(groups)
  for _,p in ipairs(groups) do crown(table.unpack(p)) end
end
canopy{
  {28,42,24,39,4},{57,19,40,25,4},{93,7,41,20,5},{146,3,47,24,4},
  {186,9,38,26,6},{230,-3,58,18,4},{254,11,33,12,4,4},{278,4,31,9,5,4},
  {360,2,27,12,5,4},{392,8,35,13,4,4},{424,4,34,12,5},{465,8,34,23,5},
  {512,6,36,22,4},{555,4,37,28,5},{604,2,27,24,4},{614,29,21,30,4},
  {17,92,12,19,5,4},{43,59,18,16,5,4},{600,57,20,15,6,3},{619,97,16,19,5,3},
}

-- High forks and the two lateral branches cut by the edges of the view.
bough(2.9,{{76,121,15},{60,97,11},{38,84,8},{17,87,6},{3,76,1}})
bough(2.5,{{44,86,4},{36,72,3},{25,68,2},{16,54,1}})
bough(2.7,{{89,103,23},{93,66,21},{81,48,13},{54,39,9},{44,21,6},{23,11,4},{6,8,1}})
bough(2.25,{{45,24,5},{39,12,4},{42,-9,3}})
bough(2.6,{{95,91,21},{107,49,20},{126,25,11},{131,5,10},{144,-13,8}})
bough(2.7,{{109,43,9},{95,27,6},{71,16,4},{65,-10,2}})
bough(3.2,{{113,64,15},{150,43,9},{184,24,6},{209,24,4},{237,13,3},{257,14,2},{278,4,1}})
bough(2.7,{{175,32,5},{186,13,4},{198,6,2},{202,-7,1}})
bough(2.3,{{214,21,2.4},{240,24,2},{251,28,1}})
bough(2.8,{{561,142,17},{581,111,12},{608,93,9},{623,76,7},{637,66,1}})
bough(2.6,{{606,95,5},{631,97,3},{636,93,1}})
bough(2.8,{{620,81,4},{622,65,3},{634,54,1}})
bough(2.4,{{548,75,20},{578,47,14},{603,34,10},{621,16,7},{636,8,1}})
bough(2.9,{{570,100,16},{546,57,20},{522,25,15},{519,4,12},{501,-8,8}})
bough(2.5,{{549,54,8},{556,26,6},{578,6,5},{576,-10,3}})
bough(2.6,{{504,54,13},{472,37,8},{453,21,6},{418,15,4},{393,19,3},{365,11,1}})
bough(2.3,{{427,16,3},{410,8,2},{405,-5,1}})
-- Hanging clusters.
canopy{
  {19,68,12,14,5,3},{13,97,9,15,5,4},{52,3,25,17,6},{20,2,14,14,5},
  {87,19,15,10,5},{104,20,10,9,7,3},{110,26,6,6,8,4},{112,1,18,11,5},
  {158,1,25,16,6},{162,19,11,10,8,3},{175,13,8,12,7,4},
  {200,-1,22,14,6,3},{228,-4,19,10,5,4},{266,17,20,6,5,4},
  {294,4,14,9,6,4},{309,1,6,5,7,5},{335,-1,7,6,7,5},
  {359,11,12,9,5,4},{388,-1,20,7,5,3},{427,0,20,9,5,3},
  {449,20,17,7,6,3},{458,13,13,10,7},{474,1,17,9,6},
  {496,3,23,11,5},{534,1,30,13,5},{551,23,13,10,7,3},
  {541,30,9,6,8,4},{565,12,9,12,7},{596,1,17,13,5},
  {619,-3,15,18,6},{627,51,8,12,6,3},{616,54,10,9,7,4},
  {625,103,8,7,6,3}
}
-- Tight sprays cling to the inside of the arch, tapering to the centre.
canopy{
  {157,74,11,12,5,5},{180,67,13,11,5,4},{208,63,14,8,4,5},
  {227,71,9,9,5,5},{233,50,21,7,6,4},{263,53,8,8,5,4},{283,42,12,7,5,5},
  {354,38,9,6,5,5},{377,47,14,12,5,5},{401,44,12,6,6,4},{422,63,13,8,5,5},
  {460,63,10,9,5,5},{486,74,12,13,5,4},
}
c:path({{157,80},{157,83},{156,86}},leaf(3))
c:path({{184,74},{185,78},{185,81}},leaf(3))
for _,p in ipairs{{11,117},{56,53},{88,35},{141,39},{156,88},{186,82},
  {226,84},{267,64},{292,45},{352,47},{378,60},{417,76},{494,90},{624,116}} do
  spray(p[1],p[2],4,6)
end


-- Rear flares, deep crevices and curved seats beneath the grass caps.
bough(2.85,{{7,246,7},{53,231,28},{91,217,27},{129,232,18},{171,239,10},{211,244,5}})
bough(3,{{442,243,5},{485,232,19},{531,218,25},{575,225,29},{633,241,6}})

bough(3.2,{{83,153,36},{46,190,20},{21,198,13},{5,220,1}})
bough(3.4,{{103,122,31},{108,161,29},{118,200,21},{140,215,13},{176,220,7},{200,241,2}})
bough(3.8,{{105,180,25},{114,209,18},{144,228,12},{161,232,8},{170,242,5}})
bough(4.3,{{89,218,10},{102,198,18},{126,185,13},{155,184,8},{179,188,5},{208,183,1}})
bough(3.4,{{549,169,36},{592,191,21},{622,207,9},{638,216,1}})
bough(3,{{545,142,29},{528,172,26},{523,199,18},{501,215,11},{469,225,9},{451,243,4}})
bough(4,{{550,213,13},{533,193,15},{508,183,11},{484,184,9},{461,188,3},{443,184,1}})

-- The two sunlit limbs almost meet. Keep the highest inside edge needle thin.
bough(4.6,{{2,241,4},{22,220,15},{57,190,32},{74,155,37},{93,119,38},{113,86,30},
  {141,64,20},{181,53,13},{204,57,10},{227,63,8},{246,59,8},{264,47,6},
  {290,41,4.5},{309,29,3.4},{317,19,2},{319,9,.7}})
bough(4.55,{{637,241,3},{615,223,13},{579,200,28},{559,167,34},{550,128,35},
  {546,96,31},{523,70,25},{495,55,18},{461,51,13},{436,59,11},{413,62,9},
  {390,51,7},{376,44,6},{353,39,4.5},{334,29,3.4},{325,18,2},{322,9,.7}})

-- Forked roots and a second twist of bark on each trunk.
bough(4.4,{{117,62,3},{93,97,12},{86,129,15},{67,153,23},{74,187,25},
  {93,211,17},{120,227,10},{137,243,4}})
bough(4.8,{{98,118,2},{110,131,12},{102,151,15},{87,168,15},{92,191,12},
  {80,212,10},{56,226,8},{45,243,4}})
bough(4.6,{{519,81,2},{536,110,15},{531,148,19},{543,177,24},{535,202,18},
  {514,224,13},{491,230,8},{480,244,6}})
bough(4.7,{{562,128,3},{565,165,11},{556,186,15},{559,209,13},{581,226,8},
  {597,232,6},{605,243,3}})

-- Silver seams. Retain the same centre points for the bead motion tracks.
bough(6.4,{{31,236,1},{57,217,7},{70,194,10},{67,174,10},{77,154,9},
  {94,136,9},{97,114,10},{108,94,8},{125,73,7},{145,60,4},{164,54,1}},true)
bough(6.4,{{592,237,1},{567,215,6},{560,196,10},{549,180,11},{552,158,9},
  {545,141,10},{551,122,9},{546,103,9},{536,85,8},{522,69,6},{498,56,4},{477,52,1}},true)
-- Lichen.
-- Curls of growth along the shoulders and roots. Keep clear of the seams.
local function moss(x,y,w,h,t)
  for j=0,w*2 do
    local offset=roll(2*w+1)-w
    local head=y+floor(h*(offset/w)^2)+roll(4)
    local height=2+roll(h+1)
    local a=x+offset
    c:line(a,head,a-1,head+height,herb(t-3))
    if height>4 then c:line(a,head+1,a,head+height-2,herb(t-2)) end
  end
  for j=1,w*2 do
    local offset=roll(2*w+1)-w
    local a=x+offset
    local b=y+floor(h*(offset/w)^2)+roll(4)
    local level=t-roll(3)
    c:ellipse(a,b,1.5,1.2,herb(level),true)
    c:line(a-1,b-1,a,b-1,herb(level+1))
    if roll(3)==0 then c:px(a-1,b-2,herb(level+2)) end
  end
end
for _,p in ipairs{
  {77,70,6,6,4},{85,66,7,3,5},{96,63,12,5,5},{101,61,5,2,6},
  {51,109,6,8,4},{59,103,6,6,5},{48,117,6,4,4},
  {31,177,6,5,4},{23,185,10,6,5},{12,195,5,3,5},
  {108,170,7,6,5},{118,167,4,6,6},{126,169,6,4,5},
  {46,213,5,3,5},{39,218,8,6,5},{25,226,8,4,6},{14,231,9,4,5},
  {76,220,5,5,5},{68,223,9,5,6},{59,228,9,8,6},{47,234,7,4,6},
  {101,217,5,3,6},{115,213,8,5,5},{127,220,9,7,5},{142,225,8,5,6},
  {146,233,10,5,5},{167,228,7,4,5},{180,230,9,4,5},{192,233,8,4,6},
  {465,225,11,6,5},{481,218,7,4,6},{501,220,8,5,5},
  {523,216,7,4,6},{537,220,10,7,5},{549,227,9,6,6},{566,230,7,5,5},
  {580,213,7,5,5},{594,220,7,4,5},{606,221,6,5,5},{621,233,10,4,6},
  {597,191,9,5,5},{608,194,5,4,4},{588,189,6,6,4},
  {519,163,6,6,5},{512,167,5,3,6},{584,137,6,6,4},{589,143,6,6,5},
  {577,103,4,6,4},{506,47,6,3,4},{511,51,5,5,4}
} do moss(table.unpack(p)) end

-- Broken sunlight follows the cambium on the inward facing rim.
local function glint(t,points)
  c:path(points,t)
end
glint("skin_l",{{519,103},{520,113},{518,119},{518,125},{516,132},{516,138}})
glint(wood(9),{{522,112},{522,120},{519,131},{519,142},{517,148}})
glint("skin_l",{{519,148},{518,152},{515,157},{514,164}})
glint(wood(9),{{523,144},{522,152},{519,158},{518,162}})
glint("skin_l",{{506,86},{511,93},{514,100}})
glint("skin_l",{{143,80},{150,76},{155,74}})
glint(wood(9),{{151,72},{159,69},{166,67}})
glint(wood(8),{{196,51},{206,54},{214,58},{223,59}})
glint(wood(9),{{206,55},{210,56},{216,59}})
glint(wood(8),{{254,51},{263,44},{271,42},{275,42}})
glint(wood(9),{{275,43},{284,42},{291,39},{294,37}})
glint(wood(8),{{350,38},{356,39},{364,39},{367,40}})
glint(wood(9),{{379,44},{387,48},{394,54},{398,55}})
glint(wood(8),{{404,58},{412,59},{417,59},{428,57},{437,53}})
glint(wood(9),{{429,56},{441,50},{448,49}})
glint(wood(9),{{482,47},{492,51},{502,57}})
glint(wood(10),{{518,69},{529,81},{532,87}})
glint(wood(10),{{527,201},{523,206},{516,211},{508,218},{501,221}})
glint("skin_l",{{505,219},{511,216},{515,212}})
glint(wood(7),{{84,205},{90,211},{102,217},{107,222}})
glint(wood(8),{{92,214},{100,217},{105,221}})
glint(wood(10),{{65,199},{61,206},{53,213},{50,218}})
glint(wood(10),{{68,160},{73,154},{83,147},{88,142}})
glint(wood(10),{{92,125},{91,118},{93,109},{98,99}})
glint(wood(10),{{552,120},{548,136},{549,141},{553,149}})
glint(wood(10),{{553,165},{551,173},{552,182},{558,189}})
glint(wood(10),{{565,200},{566,207},{571,215},{576,219}})


return sprite

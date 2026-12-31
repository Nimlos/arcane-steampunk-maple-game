-- N08/B/H2. The wet arch above the dry clearing, in middle-screen coordinates.
-- Place the 640 x 260 canvas at (64, 0). The water and pods move independently.
local palette = {table.unpack((require("palette")))}
local function ramp(name, colours)
  for i, rgb in ipairs(colours) do palette[#palette+1] = {name..i, "#"..rgb} end
end
-- Extend the Fern Pools violet bark into the copper light on the left.
ramp("wood", {"191831","28213d","352c49","4b394e","624654","82504b",
              "a76346","ce8043","eea74e","ffcf69","fff5b4"})
ramp("moss", {"253233","394224","576520","939523","c2c728","f1ec46","fff99a"})
local w,h,origin = 640,260,64
local s = px.sprite{w=w,h=h,palette=palette}
local c = s:cel("root",1)
local floor,ceil,sin,sqrt,min,max = math.floor,math.ceil,math.sin,math.sqrt,math.min,math.max
local function hash(x,y)
  local v=(x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  v=((v~(v>>16))*0x5bd1e995)&0xffffffff
  return ((v~(v>>14))%173)/173
end
local function sweep(a,b,c,d,t)
  return b+t*.5*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*(b-c)+d-a)))
end

-- Sweep the centreline as in fern-pools/arch. Each knot sets x, y,
-- radius, exposure to sun and depth of moss. Keep the nearest section
-- at a tight turn so the grain turns with the root.
local function strand(points)
  local field,along = {},0
  for i=1,#points-1 do
    local a,b,d,e=points[max(i-1,1)],points[i],points[i+1],points[min(#points,i+2)]
    local length=sqrt((b[1]-d[1])^2+(b[2]-d[2])^2)
    local steps=ceil(length*1.6)
    for j=0,steps-1 do
      local function p(axis,t)
        return sweep(a[axis] or 0,b[axis] or 0,d[axis] or 0,e[axis] or 0,t)
      end
      local t=j/steps
      local x,y,r=p(1,t),p(2,t),max(.55,p(3,t))
      local sun,moss=p(4,t),p(5,t)
      local vx,vy=p(1,t+.002)-x,p(2,t+.002)-y
      for yy=max(1,ceil(y-r-.5)),min(h-2,floor(y+r+.5)) do
        for xx=max(origin+1,ceil(x-r-.5)),min(origin+w-2,floor(x+r+.5)) do
          local dx,dy=xx-x,yy-y
          local dist=(dx*dx+dy*dy)/(r*r)
          local key=yy*w+xx-origin
          local old=field[key]
          if dist<1+1/r and (not old or old[1]>dist) then
            field[key]={dist,dx/r,dy/r,along,r,(vx*dy-vy*dx>=0 and 1 or -1),sun,moss}
          end
        end
      end
      along=along+length/steps
    end
  end
  for key,f in pairs(field) do
    local x,y=key%w,key//w
    local rr,dx,dy,u,r,side,sun,moss=table.unpack(f)
    local v=sqrt(rr)
    local seed,chip=hash(x,y),hash(x//3,y//3)
    local edge=r*(1-v)+.54*(chip-.4)+.32*(seed-.5)
    if edge>-.2 then
      local light=-dx*.64-dy*.77
      local grain=v*side*(.57*r+2.6)+.82*sin(u*.12+v*3)+1.2*sin(u*.058)+.23*sin(u*.37)
      local ridge=sin(grain*1.19)+.51*sin(grain*2.7+.3*sin(u*.2))
      local flake=sin(2.15*grain+u*.077)+.61*chip+seed*.5
      local tone=4.5+light*2+sun*(1.12+.72*light)+.88*ridge+.68*(seed-.5)+.6*(chip-.5)
      if flake<-.28 then tone=tone-1.6 end
      if flake>1.18 and ridge>.72 then tone=tone+1.55 end
      if edge<.64 then tone=1.5+max(0,sun)*.6
      elseif edge<1.6 and light>.43 then tone=5+light+sun*1.28+seed*1.2 end
      local name="wood"..max(1,min(11,floor(tone+.5)))
      if moss>.3 and dy<-.25 and edge<moss+1.7*sin(u*.22)+sin(u*.69)+2.5*chip then
        local m=3.1-.44*edge+2*chip+3.1*(seed-.34)+light+1.1*sin(u*.3)
        name="moss"..min(7,max(1,floor(m)))
      end
      c:px(x,y,name)
    end
  end
end

-- The far heel curves back into the bank. Leave a window in the outer knee.
strand{{438,98,19,-1},{508,104,26,-1},{552,148,37,-1},{586,179,28,-1},
       {634,189,22,-1},{664,212,15,-1},{677,241,10,-1},{697,257,2,-1}}
strand{{518,102,7,-1},{562,111,8,-1},{606,125,6,-1},{617,159,7,-1},
       {635,187,11,-1},{668,200,7,-1},{693,241,1}}
strand{{555,224,31,-1},{598,198,13,-1,5},{633,208,10,0,3},
       {653,235,8},{674,248,5},{685,258,1}}
strand{{580,152,29,-1},{586,189,25,-1},{572,218,23,-1},{553,243,15,-1},
       {520,259,7,-1}}
strand{{573,179,11,-1},{564,205,13,-1},{574,227,10,-1},{577,245,6,-1},
       {590,258,2,-1}}

-- Short, dead root hairs against the blue opening.
for _,p in ipairs({
  {{112,131},{124,130},{134,135},{140,145}},{{161,140},{173,142},{183,138},{191,130}},
  {{193,128},{207,129},{215,126},{226,116}},{{238,117},{250,121},{261,118},{273,110}},
  {{299,108},{319,120},{330,122},{351,122}},{{356,122},{375,143},{395,151},{405,152}},
  {{423,153},{446,154},{458,166},{479,173}},{{467,161},{479,168},{490,182},{499,200}}
}) do
  strand{{p[1][1],p[1][2],1.4},{p[2][1],p[2][2],.85},
         {p[3][1],p[3][2],.65},{p[4][1],p[4][2],1.3}}
end

-- Broad soffit in cool shadow, from the split needle to the heel.
strand{{137,154,.5},{148,129,12},{173,114,23,-.5},{214,98,27,-.55},
       {250,87,29,-.5},{286,76,33,-.55},{318,81,35,-.65},{360,88,37,-.7},
       {404,108,41,-.95},{445,116,43,-.95},{492,131,45,-.8},{532,172,46,-1},
       {517,211,38,-1},{501,249,30,-1},{482,261,8,-1}}
strand{{138,154,.5},{154,139,5},{176,131,6},{205,114,8,-.4},
       {237,111,7,-.6},{274,101,6,-.5},{292,92,1,-1}}
strand{{206,103,1,-1},{250,99,6,-.3},{289,89,11,-.6},{329,104,10,-.3},
       {351,109,9,-.4},{377,124,7,-.25},{407,134,1,-1}}
strand{{351,111,1,-1},{375,126,6,-.8},{409,144,9,-.6},{446,148,7,-.6},
       {481,163,10,-.7},{496,190,5,-.4},{486,214,1,-1}}
strand{{393,102,2},{426,124,10,-.4},{468,136,9,-.5},{499,152,15,-.4},
       {507,193,15,-.35},{490,220,10},{464,233,6},{443,251,3},{423,257,.65}}
strand{{392,258,1},{415,249,5,.65},{440,238,8,.35,3},{465,233,13,.4,4},
       {495,221,13,.5,3},{520,196,10,-.25},{516,166,7,-.6},{502,146,1}}
-- Crown and high ridges, braided either side of the water strike.
strand{{137,108,4},{179,89,14,1},{212,71,16,1.3},{270,61,17,.4,2},
       {321,51,14,.2,4},{357,64,16,-.7,2},{410,68,23,-1,4},
       {455,82,28,-.85,5},{498,105,24,-.75,2},{538,122,16,-1}}
strand{{159,97,1},{208,66,8,2.4},{245,61,12,1.4},{279,62,7,.6,3},
       {326,81,6,-.3},{352,96,10,-.3},{395,106,11,-.2},{426,119,5,-.35},
       {455,124,1}}
strand{{199,107,2},{218,92,7,-.8},{247,91,9,-.4},{282,80,7,-.45},
       {312,84,4,-.9},{343,95,1}}
strand{{83,153,.5},{95,132,5,1.8},{119,115,13,1.3},{148,107,19,.65},
       {189,97,18,.5},{232,79,14,.85},{273,74,13,.25},
       {305,77,9,-.1},{333,89,4,-.8},{357,90,.5}}
strand{{85,147,.55},{101,123,4,2.5},{143,98,8,2.8},{181,92,9,2.35},
       {216,77,8,2.2},{246,72,6,1.3,1},{272,66,4,.65},{294,72,.5}}
strand{{351,74,1},{386,89,9,.25},{425,101,17,-.2},{457,124,15,-.45},
       {491,128,14,-.4},{529,150,15,.3},{546,177,10,.5},
       {531,201,6,.35},{502,220,.6}}
strand{{161,96,1},{191,78,7,2.1},{218,63,9,2.7},{258,49,10,2.9},
       {284,54,13,1.8},{323,69,15,1.1},{357,74,13,.3},{390,75,12,.55},
       {421,99,10,.1},{441,111,6,-.25},{462,117,.75}}

-- The main ridge winds over the shoulder, then folds towards the viewer.
strand{{318,59,1},{353,58,6,.2,2},{381,51,9,1,3},{407,51,10,.2,2},
       {421,67,10,0},{433,92,10,.4},{455,107,14,.4},{491,106,14,.15,3},
       {526,111,13,-.1,3},{560,128,16,-.2,5},{576,154,17,-.45,7},
       {560,177,17,.6,4},{530,199,15,2.3},{516,223,13,1.7},
       {494,241,11,1.5,2},{481,257,3,.6}}
strand{{442,258,.8},{462,251,5,1.1},{480,232,9,1.65},{507,218,9,1.6},
       {529,196,6,1.4},{547,187,4,1},{564,171,1}}
strand{{474,258,1},{495,248,4,1.4},{511,230,6,1.2},{527,213,5,.7},
       {542,204,1}}

-- A few wet seams glow on the projecting lips. Interrupt the returned
-- light before the fold so it doesn't draw a contour around the whole rib.
local cubic=require("arcane.curves").cubic
for _,path in ipairs({
  {{87,142},{102,110},{126,110},{145,97}},
  {{122,104},{143,92},{167,103},{198,86}},
  {{171,93},{196,90},{211,75},{229,75}},
  {{203,71},{220,58},{238,47},{272,46}},
  {{219,66},{242,54},{257,50},{277,55}},
  {{270,46},{283,46},{293,61},{309,63}},
  {{360,55},{371,51},{384,44},{397,46}},
  {{458,252},{474,246},{478,230},{496,226}},
  {{491,244},{510,235},{509,209},{544,188}},
  {{513,222},{516,206},{533,201},{550,187}},
}) do
  for _,p in ipairs(cubic(table.unpack(path))) do
    local x,y=p[1]-origin,p[2]
    local seed=hash(x,y)
    if seed>.16 then c:px(x,y,seed>.73 and "wood11" or "wood9") end
  end
end

-- Clumps of damp moss in the troughs. Each tuft grows down the face
-- from a light cap with a ragged skirt in shadow.
for _,patch in ipairs({
  {222,74,9,-.3}, {251,64,14,-.25}, {311,40,13,-.1},
  {364,56,10,-.3}, {391,47,10,-.04}, {432,52,10,.3},
  {458,58,14,.35}, {469,67,7,.6}, {476,97,10,-.12},
  {517,99,13,.15}, {549,112,11,.46}, {563,124,5,.9},
  {545,179,8,-.52}, {598,195,9,.04}, {616,199,8,.35},
  {443,231,8,-.35}, {468,222,10,-.3}, {500,241,6,-.75}
}) do
  local x,y,r,tilt=table.unpack(patch)
  for i=-r,r do
    local xx=x-origin+i
    local seed=hash(xx,y)
    local top=floor(y+tilt*i+1.6*(i/r)^2-3*hash(xx//3,y)-2*seed)
    local bottom=top+floor((2+seed*3+hash(y,xx)*4)*(1-(i/r)^2))
    for yy=top,bottom do
      local tone=5.1+hash(xx,yy)*2-1.6*seed-(yy-top)*.71
      c:px(xx,yy,"moss"..max(1,floor(tone)))
    end
    if seed>.72 then c:px(xx,top,"moss7") end
  end
end

-- Fine roots fork just below the lower rim in the dry air.
for _,tip in ipairs({
  {114,130,5,-1},{121,129,6,1},{170,139,7,-1},{204,127,7,1},
  {216,125,4,-1},{252,119,8,-1},{257,119,5,1},{284,109,5,1},
  {338,122,6,1},{347,123,7,-1},{378,145,7,1},{407,154,6,1},
  {418,153,9,-1},{439,159,6,1},{471,171,8,1}
}) do
  local x,y,len,dir=table.unpack(tip)
  x=x-origin
  c:line(x-dir,y-1,x+dir,y+3,"wood3")
  c:line(x,y-1,x+dir,y+1,"wood6")
  c:line(x+dir,y+3,x,y+len,"wood3")
end
c:outline("outline")
return s

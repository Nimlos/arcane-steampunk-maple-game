-- Sunfold, the lichen window. Side elevation, 580 x 170, fixed at the top.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"groove","#382930"}, {"earth","#503739"}, {"bark","#6a4940"},
  {"hazel","#896141"}, {"twig","#b5814e"}, {"sap","#e3b960"},
  {"fir","#253c35"}, {"spruce","#354c2c"}, {"fern","#51652a"},
  {"moss","#72852b"}, {"pea","#96a629"}, {"lime","#baca31"},
  {"pear","#d5dd40"}, {"lemon","#f0e855"}, {"straw","#fff08a"},
  {"sun","#fffcc9"}, {"pool","#478288"}, {"mist","#97d5c9"},
  {"sky","#d9fbef"}, {"glint","#fffef1"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=580,h=170,palette=palette}
local sin,cos,abs=math.sin,math.cos,math.abs
local function round(x) return math.floor(x+.5) end
local function tone(ramp,t)
  return ramp[math.min(#ramp,math.max(1,round(t)))]
end
local wood={"groove","earth","bark","hazel","twig","sap"}
local greens={"fir","spruce","fern","moss","pea","lime","pear","lemon","straw","sun"}
local c=s:layer("ribbons in shade")
local function dew(x,y)
  c:grid(x-2,y,{
    "..a..",
    ".abx.",
    ".awbx",
    "awcbx",
    "accax",
    ".xab.",
  },{a="pool",x="fir",b="mist",c="sky",w="glint"})
end

-- The sun catches the left ridge of each pleat and the turned lower hem.
-- Each fold widens towards its lip or draws down into a narrow tail.
local function fold(x,y,h,w,drift,tip,light,wet,curl)
  local phase=x*.37
  local waves=math.max(1,round(w/14))
  local function centre(t)
    return x+drift*t+2*sin(phase+t*6)+1.4*sin(phase*.4+t*11)
  end
  local last=0
  for i=0,h do
    local t=i/h
    local mid=centre(t)
    if curl then mid=mid+curl*t^18 end
    local radius=w*.5*(1+(tip-1)*t*t+.08*sin(phase+9*t))
    radius=math.max(1.3,radius)
    local left,right=round(mid-radius),round(mid+radius)
    for u=left,right do
      local a=(u-left)/(right-left)
      local f=(a*waves+.08*sin(8*t+a*5+phase)+.06*cos(i*.23+a*3))*6.283
      local pleat=sin(f)+.38*sin(f*2+.4)
      local edge=tip>.45 and 3.8*(1-cos(f+.9))+3*sin(phase+a*5) or 0
      local lip=h-i-edge
      if lip>=0 then
        local dapple=.42*sin(.52*u+.17*i)+.28*cos(.92*u-.43*i)+.46*cos(.32*u-.1*i)
        local k=light+2.6*t+1.32*pleat+dapple-.6*a
        if u==left then k=light+1+3*t
        elseif u==right then k=light-1+2*t end
        if lip<1.4 then k=light+5
        elseif lip<4 then k=k+1.1 end
        c:px(u,y+i,tone(greens,k))
        last=u
      end
    end
  end
  if curl then
    -- The thin edge rolls up as it dries in the sun.
    local u=last-1
    local v=y+h
    local side=curl>0 and 1 or -1
    for j=0,9 do
      local x1=u+j*side
      local y1=v-round((j-3)^2*.14)
      c:line(x1,y1-1,x1,v+2-round((j-3)^2*.14),"lemon")
      c:px(x1,y1+2,"sun")
      c:px(x1,y1-1,"pea")
    end
    u=u+side*9
    c:line(u,v-5,u,v-7,"sun")
    c:px(u-side,v-7,"sun")
  elseif wet then dew(last-1,y+h) end
end
local function drape(rows)
  for _,row in ipairs(rows) do fold(table.unpack(row)) end
end
drape({
  {56,-7,65,21,-4,.09,1,true},{72,-8,59,25,4,.5,1},
  {84,-2,92,24,7,.09,1},{106,-7,124,39,-6,.43,1.3},
  {141,-8,155,38,9,.11,3.8,false,8},{172,-5,127,45,-8,.1,1.5,true},
  {185,-4,103,23,11,.05,1,true},{211,-4,83,41,-5,.43,1.6},
  {242,-6,72,37,5,.6,1.3},{270,-8,68,16,5,.12,1.8,true},
  {288,-8,48,13,-1,.16,2,true},{312,-8,27,9,-2,.25,1.4},
  {337,-6,51,13,3,.18,1,true},{369,-7,71,22,-4,.11,1.6,true},
  {398,-5,92,31,8,.35,1.4},{426,-5,104,37,-3,.8,1},
  {452,-6,133,36,3,.18,1.3,true},{481,-8,114,25,-5,.15,1,true},
  {502,-9,74,26,6,.22,1.5},{526,-7,69,18,4,.13,1.8,true},
  {553,-5,50,12,-2,.22,1}
})
c=s:layer("folds facing the ridge")
drape({
  {75,-5,89,24,-6,.07,2.7,true},{112,1,145,32,-14,.13,4,false,-7},
  {132,0,162,28,-6,.11,4.7,false,-6},{160,-7,115,31,-13,.69,3.8},
  {187,-6,114,18,-6,.08,3,true},{211,-8,95,24,-2,.08,3.5,true},
  {236,-6,66,33,4,.97,2.8},{256,-4,47,19,6,1.2,3.3},
  {300,-8,48,10,-1,.15,2.9,true},{350,-4,78,18,2,.16,3,true},
  {378,-9,86,20,5,.06,2.7,true},{399,-7,111,19,-3,.15,3.1,true},
  {428,-8,150,29,9,.15,3.4,true},{466,-6,91,36,-5,.66,3},
  {497,-6,85,13,3,.08,2.3,true},{517,-7,60,17,-6,.4,2.7}
})
c=s:layer("bough")
local function limb(points)
  for i=2,#points do
    local x,y,r=table.unpack(points[i-1])
    local X,Y,R=table.unpack(points[i])
    for u=x,X do
      local a=(u-x)/(X-x)
      local mid=y+a*(Y-y)+sin(u*.18)*1.5+sin(u*.4)*.7
      local radius=r+a*(R-r)
      local top,bottom=round(mid-radius),round(mid+radius)
      for v=top,bottom do
        local q=(v-top)/(bottom-top)
        local grain=q*radius*.71+sin(.09*u+4*q)+.63*sin(.25*u+q*7)
        local k=4.5-3*q+sin(grain*2.7)+.62*sin(grain*5+u*.16)+.45*cos(.18*u+q*7)
        if v==top then k=5 elseif v==bottom then k=1 end
        c:px(u,v,tone(wood,k))
      end
      if sin(u*.076)+.45*sin(u*.32)>.25 then
        local moss=round(3+2*sin(u*.21)+sin(u*1.6))
        for j=-moss,2 do
          c:px(u,top+j,tone(greens,4-j*.85+sin(u*.6+j*.4)))
        end
      end
    end
  end
end
limb({{4,-16,13},{19,19,14},{43,39,12},{69,36,10},{92,17,11},
  {131,11,9},{161,2,7},{178,7,9},{201,21,7},{230,14,7},
  {257,-3,6},{291,-8,6},{314,6,5},{342,3,7},{363,14,8},
  {397,4,8},{424,8,7},{451,21,8},{486,13,8},{512,23,7},
  {533,25,7},{555,13,9},{575,-14,10}})
limb({{13,-10,5},{35,22,6},{65,32,5},{97,8,4},{102,-7,3}})
limb({{461,12,4},{486,30,4},{510,40,3},{544,29,3},{558,6,5}})
c=s:layer("sunlit flounces")
drape({
  {109,-6,104,30,-10,1.15,4.1},{130,-9,90,25,2,1.26,4.5},
  {158,-6,84,20,-7,1.35,3.6},{179,-8,68,15,3,.13,3,true},
  {224,-6,55,17,-7,1.51,3.2},{369,-9,60,22,-4,1.29,3.6},
  {395,-6,65,27,12,1.2,3.2},{427,-7,92,20,10,1.44,3.8},
  {456,-4,69,15,8,1.15,2.7}
})
-- Pale crusts in the cracks where forks carry the heaviest folds.
for _,p in ipairs({{29,17},{35,21},{64,29},{74,23},{196,15},{321,3},{480,14},{528,19},{552,7}}) do
  local x,y=table.unpack(p)
  for j=-4,4 do
    local u=x+j
    local v=y-round(.47*j+sin(x+j*1.7)*1.5)
    c:circle(u,v,1,"spruce",true)
    c:px(u,v-1,"mist")
    c:px(u,v,"moss")
    if j%3==0 then c:px(u,v-2,"straw") end
  end
end
return s

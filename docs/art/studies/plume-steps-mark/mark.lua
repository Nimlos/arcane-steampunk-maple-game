-- Plume Steps, High vent. Black glassy basalt, honey crust and a brass
-- rain bonnet, 380 x 192 in elevation. Steam and tide move independently.
local pal = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"coal","#1b1c2a"}, {"slab","#272938"}, {"blue","#30364a"},
  {"grey","#43465a"}, {"ash","#575868"}, {"dust","#74717a"},
  {"pumice","#a19088"}, {"lime","#dcc39f"}, {"salt","#fff1d2"},
  {"rust","#70321e"}, {"ochre","#af4d11"}, {"gum","#e5760c"},
  {"drop","#ffa622"}, {"topaz","#ffcf50"}, {"sun","#fff3a0"},
  {"brown","#51312b"}, {"bronze","#865030"}, {"tarnish","#526361"},
  {"patina","#879b87"}, {"leaf","#b77939"}, {"gilt","#e6a650"},
  {"gleam","#ffdb83"}
}) do pal[#pal+1] = colour end
local s = px.sprite{w=380,h=192,palette=pal}
local c = s:layer("shore flues")
local floor, sin, abs = math.floor, math.sin, math.abs
local function shade(r,t)
  return r[math.max(1,math.min(#r,floor(t+.5)))]
end
local stone = {"coal","slab","blue","grey","ash","dust","pumice","lime","salt"}
local amber = {"brown","rust","ochre","gum","drop","topaz","sun"}
local brass = {"outline","brown","bronze","leaf","gilt","gleam","salt"}

-- Each shaft has three prismatic faces. Broken cooling seams carry salt
-- down the sunward edge. The light falls off below each neighbouring pipe.
local function shaft(x,y,w,bias,vent)
  local left = floor(w*.26)
  local right = floor(w*.72)
  for u=0,w-1 do
    local h=y+math.max(0,3-math.min(u,w-1-u)) + (u>right and 1 or 0)
    if sin(x+u*.82)>.67 then h=h+1 end
    for v=h,191 do
      local a = u + floor(.85*sin(v*.063+x)+.34*sin(v*.37+u)+.5)
      local fissure = sin(floor((v+u*.8)/6)*7.3+x+floor(u/3)*4.5)
      local tone = (a<left and 5.2 or a<right and 3.8 or 2.5) + bias
      tone=tone-.006*(v-h)+fissure*.55+.33*sin(u*1.41+x)+.33*sin(v*.16+u*.48)
      if a==left or a==right then tone=tone-1.6
      elseif a==left+1 or a==1 then tone=tone+1.1 end
      if a<left+3 and sin(.18*v+.36*u+x)+.33*fissure>1.03 then tone=tone+1.5 end
      if u==w-1 or v==h then tone=1
      elseif u==0 then tone=2
      elseif v==h+1 then tone=8.6-u*3/w
      elseif v<h+3+sin(u+x)*2 then tone=tone+1.9 end
      if vent and abs(u-w/2)<7 and v<=h+1 then tone=1
      elseif vent and v==h+2 and u<right then tone=8 end
      c:px(x+u,v,shade(stone,tone))
    end
  end
end
for _,p in ipairs({
  {4,163,19,0},{18,144,24,-.3},{66,93,26,-.4},{90,83,19,-.4},
  {123,85,27,-.6},{148,60,28,-.35},{266,96,23,-.5},{305,53,24,-.2},
  {327,17,26,-.4},{363,11,15,-.5},
  {37,120,30,0,true},{71,105,24,0},{97,65,32,.1,true},{135,95,23,0},
  {278,78,32,.1,true},{335,32,34,.1,true},{316,89,26,.1},
  {163,39,19,.3},{179,39,26,0},{201,39,28,-.4},{225,39,21,-.85},{244,39,21,-1},
  {22,173,23,.4},{59,152,20,.25},{76,139,27,.4},{105,123,19,.1},
  {119,106,23,.2},{141,149,29,.1},{161,128,16,.3},
  {255,135,22,.15},{272,156,25,.1},{300,116,22,.35},{346,96,27,.1}
}) do shaft(table.unpack(p)) end

-- Amber grows in overlapping scallops, one long tongue and thin beads.
for _,p in ipairs({{171,7,18},{183,5,11},{193,9,21},{206,13,35},
                    {216,8,18},{225,6,26},{237,10,14},{250,9,19},{260,4,11},
                    {203,7,48},{203,3,70},{225,1,39}}) do
  local x,w,h=table.unpack(p)
  for j=-w,w do
    local d=abs(j/w)
    local height=floor(h*(1-.80*d)^1.55+3*sin(j*4+x))
    for k=0,height do
      local t=4.15-.94*j/w+sin(j*3+x+floor(k/3))*.75+sin(k*.86+j)*.47
      if k<6 then t=t-1.25 end
      if k>height-2 then t=t+1.4 end
      if w<=2 then t=t+1.1 end
      c:px(x+j,40+k,shade(amber,t))
    end
  end
end
for _,p in ipairs({{202,114},{203,121},{225,85},{171,62},{190,61},{252,63}}) do
  c:fill(p[1],p[2],1,3,"gum")
  c:px(p[1],p[2],"topaz")
end

-- Swaged metal ribs fan out from the throat. A few dark panels retain
-- their green patina just above the lower band.
local function metal(u,r)
  local x=u/r
  return 4.1-1.4*x+1.25*math.exp(-((x+.58)^2)*65)+.39*sin(u*.37)
end
for y=8,34 do
  local k=(y-8)/26
  local r=floor(21+28*math.sin(k*1.54)^.76)
  for u=-r,r do
    local rib=(math.asin(u/r)*3.58)%1
    local t=metal(u,r)+.5*sin(y*.26+u*.28)
    local green=sin(floor(u*.28)+floor(y*.19)*1.6)>.64 and y>20
    if rib<.09 then t=t-2.25
    elseif rib<.25 then t=t+1.65
    elseif rib<.35 then t=t+.5
    elseif green then t=t-.45 end
    local col=shade(brass,t)
    if green and rib>.35 then col=t>4.5 and "patina" or "tarnish" end
    if abs(u)==r or y==8 then col="outline" end
    c:px(214+u,y,col)
  end
end
local function band(y,w,h)
  for u=-w,w do
    for v=0,h do
      local t=metal(u,w)+.36*sin(v*1.6+u*.56)
      if abs(u)==w or v==h or v==0 then t=1
      elseif v==1 then t=t+1.6
      elseif v==h-1 then t=t-1 end
      c:px(214+u,y+v,shade(brass,t))
    end
  end
end
band(32,52,11)
for _,u in ipairs({-47,-36,-23,-8,8,23,36,47}) do
  local x=214+u
  c:circle(x,38,2,"brown",true)
  c:fill(x-1,36,3,3,u<0 and "gilt" or "leaf")
  c:fill(x-1,36,2,1,"salt")
  c:px(x+1,38,"bronze")
end
band(2,22,9)
c:fill(198,4,33,3,"outline")
c:fill(200,4,29,1,"brown")
c:fill(195,8,14,1,"salt")
return s

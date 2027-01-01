-- Fire mouth. The broken basalt lip, valve and steam share a single origin.
local p={table.unpack((require("palette")))}
for name,hex in pairs({slate="263044",face="394055",edge="63667a",salt="9bc5d6",
    wine="49202a",rust="83312f",ash="553440",rose="a74439",red="e75031",
    heat="ff9061",flash="fff2ac",bronze="633929",ochre="ad6c36",gold="e8ab57",
    goldlit="ffe3a0",glint="fffada"}) do
  p[#p+1]={name,"#"..hex}
end
-- Increasing updraft temperature by row, light on each billow across the columns.
local vapor={
  {"856d84","a291a4","c3b4be","dfd2d3","f7e9e2","fff7e8"},
  {"945565","b67b81","d29c99","e8bdb2","ffdfcc","ffede0"},
  {"a83543","cb5654","e97d72","f89986","ffb69e","ffd3b4"},
  {"ce2128","ee3a30","ff5d43","ff7552","ff9673","ffb893"},
  {"f6351f","ff5127","ff7841","ff9858","ffb978","ffdb97"},
  {"ff6224","ff862c","ffac50","ffd680","ffeba0","fffad9"}
}
for j,row in ipairs(vapor) do
  for i,hex in ipairs(row) do
    row[i]={}
    for a=1,8 do
      local name="steam"..j..i..a
      row[i][a]=name
      p[#p+1]={name,"#"..hex..string.format("%02x",a*31)}
    end
  end
end
local s=px.sprite{w=320,h=246,frames=12,palette=p}
local sin,cos,floor,min,max,abs=math.sin,math.cos,math.floor,math.min,math.max,math.abs
local tau=2*math.pi
local function round(x) return floor(x+.5) end
local function bound(x,n) return min(n,max(1,round(x))) end

-- Two banks roll over one another as the blast bends west. Shallow wisps
-- peel back into the wind. Phase delay follows the bend from the hot mouth.
local rolls={
  {203,211,38,24},{199,194,30,29},{183,166,35,34},{164,143,32,28},
  {164,117,43,33},{131,114,42,33},{101,90,51,42},{76,64,47,38},
  {45,48,42,27},{22,32,22,18},{50,25,24,17},{96,41,38,25},
  {135,68,40,36},{174,78,38,35},{193,98,22,22},
  {206,139,15,20},{198,157,24,23},{218,181,13,16},
  {168,181,18,14},{148,157,24,19},{121,138,26,18},{97,124,27,19},
  {72,105,24,17},{33,80,31,12},{40,99,31,7,.25},{75,113,30,7,.27},
  {149,37,29,6,.24},{187,52,22,6,.28},{212,92,12,23,.31},
  {224,122,8,17,.22},{227,159,9,13,.32},{148,180,16,6,.35},
}
local function steam(c,t)
  -- Cache overlapping lobes inside their own bounding boxes.
  local mass,light={},{}
  for k,r in ipairs(rolls) do
    local a=t-(213-r[2])*.091
    local u=r[1]+(2+sin(k*5))*cos(a)
    local v=r[2]+3*sin(a+.7*k)
    local w,h=r[3]+2*sin(a),r[4]+sin(a+.5*k)
    for y=round(v-h),round(v+h) do
      local dy=(y-v)/h
      local q=1-dy*dy
      for x=round(u-w),round(u+w) do
        local dx=(x-u)/w
        local m=q-dx*dx
        if m>0 then
          local b=y*320+x
          local lit=1.1-(dx-.2)^2-(dy+.48)^2
          local curl=max(0,1-6*(dx+.14)^2-10*(dy+.05)^2)
          mass[b]=(mass[b] or 0)+m*(r[5] or 1)
          light[b]=max(light[b] or 0,lit-.49*curl)
        end
      end
    end
  end
  for y=2,227 do
    local wave=t+y*.107
    for x=max(2,y-108),min(252,y+147) do
      local eddy=sin(.21*x+.14*y+t)+.5*sin(.59*x-.27*y+t)
      local u=x+round(2.4*sin(wave+x*.064)+2*eddy)
      local v=y+round(2.8*sin(x*.13-.041*y+t)+1.4*sin(.41*x+.25*y+t)+.7*cos(.9*y-x))
      local b=v*320+u
      local m=mass[b]
      if m then
        local froth=.45*eddy+.3*cos(x*.61+y*.28+t)+.22*sin(y*.88-x*.68+t)
        local alpha=round(8*min(1,m*1.35)*min(1,x/85,y/42)*(1+.09*froth))
        if alpha>0 then
          local d=abs(x-202+.47*(207-y))
          local temperature=(y-62)/32+.9+froth*.25-max(0,d-18)*.018
          local l=1.1+3.8*light[b]+froth*.76+max(0,1-d/17)*1.7*min(1,y/150)
          c:px(x,y,vapor[bound(temperature,6)][bound(l,6)][min(8,alpha)])
        end
      end
    end
  end
end

-- Lean the outer columns away from the vent. The narrow, firelit
-- fracture planes are brightest just under the mouth.
local function column(c,x,y,w,lean,hot)
  local base=hot and "ash" or "face"
  local lip=hot and "red" or "edge"
  local side=hot and "wine" or "slate"
  local h=245-y
  c:poly({{x,y+2},{x+3,y},{x+w-3,y},{x+w,y+2},{x+w+lean,245},{x+lean,245}},"outline")
  c:poly({{x+1,y+3},{x+w-2,y+2},{x+w+lean-1,245},{x+lean+1,245}},side)
  c:poly({{x+1,y+2},{x+w*.64,y+2},{x+w*.68+lean,245},{x+lean+1,245}},base)
  c:path({{x+1,y+3},{x+2,y+9},{x+1+lean*.68,y+h*.68}},hot and "rust" or "edge")
  c:line(x+1,y+2,x+w-2,y+2,lip)
  c:line(x+3,y+1,x+w*.58,y+1,hot and "heat" or "salt")
  local a=x+lean*.4
  c:path({{a+1,y+h*.43},{a+5,y+h*.38},{a+4,y+h*.32},{a+w*.7,y+h*.28}},side)
  c:line(a+2,y+h*.43,a+3,y+h*.43+2,hot and "rose" or "edge")
  -- Facets running down the red and blue planes split at different heights.
  for j=1,8 do
    local depth=6+round((h-9)*(.5+.47*sin(x*3.47+j*6.96)))
    local u=x+round(lean*depth/h)+2+round((w-6)*(.5+.47*sin(x+j*12.23)))
    local v=y+depth
    local tone=j%3==0 and (hot and "rust" or "edge") or side
    c:line(u,v,u+1,v+2,tone)
    c:line(u+1,v,u+2,v-2,tone)
  end
  if hot then
    c:path({{x+w-2,y+3},{x+w-2,y+9},{x+w-4,y+11},{x+w-4,y+15}},"rose")
    c:line(x+1,y+3,x+1,y+5,"heat")
  end
end

local function hatch(c)
  -- Elliptical lid tilts back on the trunnion. The exposed inner rim
  -- reflects the vent, the heavy steel shell picks up sea light.
  local function oval(cx,cy,w,h,col)
    local pts={}
    for i=0,48 do
      local a=tau*i/48
      pts[#pts+1]={cx+w*cos(a)+h*.43*sin(a),cy+h*sin(a)}
    end
    c:poly(pts,col)
  end
  oval(262,160,17,34,"outline")
  oval(262,160,16,33,"salt")
  oval(262,161,16,32,"slate")
  oval(258,161,17,34,"outline")
  oval(258,161,16,33,"iron")
  oval(257,162,16,32,"iron_l")
  oval(256,165,16,31,"leather")
  oval(252,163,16,34,"outline")
  oval(252,163,15,33,"red")
  oval(252,163,13,31,"wine")
  oval(253,162,12,29,"rust")
  oval(255,160,10,26,"wine")
  oval(256,158,8,23,"outline")
  c:path({{230,141},{232,152},{239,169},{251,187},{259,194}},"heat")
  for _,q in ipairs({{245,131},{254,137},{264,148},{272,162}}) do
    c:circle(q[1],q[2],1.7,"outline",true)
    c:line(q[1]-1,q[2]-1,q[1],q[2]-1,"goldlit")
  end
  c:rect(252,200,25,5,"outline")
  c:rect(253,201,23,2,"ochre")
  c:poly({{254,199},{257,190},{277,166},{284,170},{271,198}},"outline")
  c:poly({{256,198},{258,191},{277,168},{282,171},{269,198}},"bronze")
  c:line(258,191,277,168,"gold")
  c:line(260,191,278,169,"ochre")
  local function pin(x,y,r)
    for i,col in ipairs({"outline","ochre","bronze","gold"}) do
      c:circle(x,y,r-i+1,col,true)
    end
    c:line(x-1,y-2,x+1,y-2,"goldlit")
    c:px(x-1,y-1,"glint")
  end
  pin(263,194,7)
  c:rect(271,164,12,8,"outline")
  c:rect(272,165,10,4,"bronze")
  c:line(273,166,281,166,"gold")
  local x,y=290,166
  for i=0,5 do
    local a=i*tau/6+.22
    local u,v=x+12*cos(a),y+12*sin(a)
    c:line(x,y+1,u,v+1,"outline")
    c:line(x,y,u,v,"ochre")
  end
  for i,col in ipairs({"outline","bronze","gold","bronze","outline"}) do
    local r=16-i
    c:circle(x,y,r,col)
    c:circle(x,y,r-.5,col)
  end
  c:path({{278,161},{281,156},{286,153},{291,153}},"goldlit")
  pin(x,y,5)
end
for f=1,12 do
  local t=(f-1)*tau/12
  local c=s:cel("Fire mouth",f)
  for _,b in ipairs({{117,191,20,-7},{133,181,17,-4},{143,198,16,-2,true},
      {158,186,19,-2,true},{175,194,23,1,true},{211,181,20,2,true},
      {230,186,19,3,true},{245,192,17,2,true},{263,196,19,6},{280,218,14,9}}) do
    column(c,table.unpack(b))
  end
  steam(c,t)
  for i=1,26 do
    local q=(i*.373+(f-1)/12)%1
    local x=201+sin(7*i)*40-q*(28+i)
    local y=214-(52+i*2.7)*q
    if q<.85 then c:line(x,y,x-1,y-1,q<.43 and "flash" or "heat") end
  end
  for _,b in ipairs({{109,216,16,-6},{124,201,20,-5},{137,207,16,-5},
      {149,210,19,-4,true},{166,213,15,-3,true},{181,207,18,-2,true},
      {199,202,18,1,true},{217,209,15,1,true},{231,201,19,3,true},
      {249,204,17,4},{265,205,15,5},{279,229,18,6},
      {122,227,13,-4},{142,230,18,-3},{195,229,19,1,true},{262,224,16,2}}) do
    column(c,table.unpack(b))
  end
  -- Fissures under the hottest broken crest catch the flash second-hand.
  c:path({{198,206},{199,216},{197,222},{198,228}}, "red")
  c:line(198,207,199,211,sin(t)>.2 and "flash" or "heat")
  c:path({{218,213},{218,223},{220,225},{221,238}}, "rust")
  c:path({{165,215},{165,221},{162,224},{162,233}}, "rose")
  c:line(197,231,207,230,"heat")
  c:line(197,232,201,232,"red")
  hatch(c)
  s:duration(f,200)
end
s:tag("Loop",1,12)
return s

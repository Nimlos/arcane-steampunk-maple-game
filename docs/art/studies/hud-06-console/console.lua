-- HUD 06, static overlay. Local trial colours.
local s = px.sprite{w=640,h=360,palette={
  {"ink","#190f24"},{"shade","#532034"},{"bronze","#974624"},{"gold","#de8835"},
  {"light","#ffd473"},{"glint","#fff4c6"},{"depth","#120f29"},{"face","#252047"},
  {"map","#111337d9"},{"glass","#413368"},{"violet","#735795"},{"haze","#b9a2dd"},
  {"white","#fff7ff"},{"xp","#ffb700"},{"shine","#ffe748"},
  {"r1","#560b33"},{"r2","#90052b"},{"r3","#bf042a"},{"r4","#ea0d36"},
  {"r5","#ff3747"},{"r6","#ff8276"},{"r7","#ffddd7"},
  {"m1","#210e60"},{"m2","#34128a"},{"m3","#4c21c3"},{"m4","#6150f6"},
  {"m5","#8482ff"},{"m6","#b7baff"},{"m7","#eae5ff"}
}}
local c = s:cel("console",1)
local key = {i="ink",s="shade",b="bronze",g="gold",l="light",w="glint"}

-- Cut corners on the enamel plates. Light falls from the upper left.
local function plate(x,y,w,h,cut,inside)
  for v=0,h-1 do
    local inset=math.max(cut-v,cut+v-h+1,0)
    for u=inset,w-1-inset do
      local a,b=math.min(u,w-1-u),math.min(v,h-1-v)
      local edge=math.min(a,b,a+b-cut)
      local col=inside
      if edge==0 then col="ink"
      elseif edge==1 then col=(v<2 or u<2 and v<h/2) and "light" or "gold"
      elseif edge==2 then col="shade" end
      c:px(x+u,y+v,col)
    end
  end
end
local function pin(x,y)
  c:grid(x-3,y-3,{"..iii..",".ilwli.","ilggbgi","iwbibli",
     "ilbbbgi",".iglgi.","..iii.."},key)
end
plate(8,6,119,50,4,"map")
for _,x in ipairs({10,124}) do
  for _,y in ipairs({8,53}) do pin(x,y) end
end

-- Level and progress
plate(130,346,49,14,6,"face")
plate(462,346,49,14,6,"face")
pin(130,353)
pin(510,353)
plate(177,348,288,11,4,"face")
for y=351,355 do
  c:line(180,y,368,y,y==351 and "light" or y==355 and "gold" or "xp")
end
c:line(181,352,368,352,"shine")
c:line(367,351,367,355,"glint")
for x=188,360,12 do c:px(x,354,"light") end

for _,x in ipairs({236,261,379,404}) do
  plate(x-11,309,23,23,4,"face")
  for _,a in ipairs({-1,1}) do
    for _,b in ipairs({-1,1}) do c:px(x+a*9,320+b*9,"glint") end
  end
end

local function metal(u,v,r)
  local a=(2*v+u)/r
  if a < -2 then return "light" end
  if a < -1.6 then return "gold" end
  if a < -1.25 then return "glint" end
  if a < -0.75 then return "light" end
  if a < 0.6 then return "bronze" end
  if a < 1 then return "light" end
  if a < 1.65 then return "gold" end
  return "bronze"
end
local function well(x,y)
  for v=-12,12 do
    for u=-12,12 do
      local d=math.sqrt(v*v+u*u)
      if d<12.5 then
        c:px(x+u,y+v,d>=11.5 and "ink" or d>=10.3 and metal(u,v,12) or
          d>=9.6 and "bronze" or d>=8.7 and "depth" or "face")
      end
    end
  end
end
well(304,319)
well(334,319)
well(320,306)
pin(319,319)

local function globe(x,p,surface)
  local y=311
  local tint=function(i) return p..i end
  -- Refraction near the outside, caustic at the foot.
  for v=-36,36 do
    for u=-36,36 do
      local d=math.sqrt(v*v+u*u)
      if d<36 then
        local col
        if d>=29 then
          local brass=metal(u,v,35)
          col=d>=35 and "ink" or d>=34 and brass or d>=33 and "gold"
            or d>=32 and "bronze" or d>=31 and "shade" or d>=30 and "ink" or "light"
        else
          local height=math.sqrt(math.max(0,1-u*u/(29^2-surface^2)))*2.5
          if v<surface-height then
            col=d>27 and "violet" or d>25 and "haze" or d>22 and "violet"
              or v< -13 and "glass" or "face"
          elseif v<=surface+height then
            col=tint(math.abs(v-surface)>height-1 and 7 or u< -7 and 6 or 5)
          else
            local r=math.sqrt((u+2)^2+(v-18)^2)
            col=tint(d>28 and 1 or d>26 and 5 or d>24 and 4 or
              r<8 and 5 or r<15 and 4 or r<23 and 3 or 2)
          end
        end
        c:px(x+u,y+v,col)
      end
    end
  end
  -- Bright edge of the meniscus and reflected window lights.
  c:line(x-13,y+surface+2,x+10,y+surface+2,tint(7))
  c:line(x-19,y+surface,x-13,y+surface,"white")
  c:line(x+14,y+surface+1,x+18,y+surface+1,tint(7))
  c:line(x-13,y-22,x-9,y-23,"white")
  c:line(x-17,y+18,x-10,y+23,tint(6))
  for _,point in ipairs({{-21,10},{-20,12},{-17,15},{-11,19},{-8,20},{-5,16},{4,20},{18,14},{21,9},{12,-17},{8,-18},{-14,18},{8,14},{13,19},{16,16},{17,-16},{4,-20}}) do
    local a,b=x+point[1],y+point[2]
    c:px(a,b,"white")
    c:px(a,b+1,point[2]<0 and "haze" or tint(6))
  end
  for i=0,2 do c:line(x-16,y-20+i,x-10,y-23+i,"white") end
  c:line(x-21,y-14,x-18,y-18,"white")
  c:line(x-20,y-14,x-17,y-18,"white")
  c:line(x+13,y+22,x+20,y+15,tint(7))
  c:line(x+15,y+21,x+19,y+17,"white")
  c:line(x+13,y-22,x+18,y-18,"haze")
  c:line(x-13,y+21,x-19,y+15,tint(6))

  for _,u in ipairs({-12,9}) do
    c:line(x+u-2,y+18,x+u+2,y+18,tint(6))
    c:line(x+u,y+16,x+u,y+20,tint(7))
    c:px(x+u,y+18,"white")
  end
  for _,sign in ipairs({-1,1}) do
    local function stroke(col,...)
      local points,args={}, {...}
      for i=1,#args,2 do points[#points+1]={x+sign*args[i],y+args[i+1]} end
      c:path(points,col)
    end
    c:grid(x+sign*35-5,y-6,{
      "...iiiii...","..ilwwlgi..",".ilgggggbi.","iigibbibgii","ilgilwibggi",
      "iwgilwibgli","ilgilgibgli","iggiggibggi","ibgibbibgbi",".ibgggggbi.",
      "..iglllgi..","...ibbbi...","....iii...."},key)

    -- Fluted crown, chased in three rays either side.
    stroke("ink",0,-43,3,-43,6,-41,10,-39)
    for i=2,0,-1 do
      local a,b=2+i*4,-42+i*2
      for j=-2,2 do
        stroke(({"ink","light","gold","bronze","ink"})[j+3],1+j,-33,a+j,b)
      end
      stroke("ink",a-2,b,a,b-1,a+2,b)
      stroke("glint",a-1,b,a,b)
    end

    -- Paired flight feathers fan out above the curled feet.
    for i=2,0,-1 do
      local a,b=37-i*3,19+i*6
      for j=-2,3 do
        stroke(({"ink","light","gold","gold","bronze","ink"})[j+3],
          8,30+j+i*2,16,29+j+i*2,a-6,b+4+j,a-2,b+2+j,a,b+j)
      end
      stroke("glint",a-8,b+4,a-3,b+1,a,b-2)
      stroke("ink",a-2,b+5,a,b+3,a+1,b-2)
    end
    for i=-2,2 do
      stroke(({"ink","light","gold","bronze","ink"})[i+3],
        44,44+i,37,40+i,31,40+i,26,43+i,21,43+i,17,39+i,
        17,35+i,21,31+i,26,31+i,29,34+i)
    end
    stroke("ink",18,40,18,37,20,34,26,34,28,36)
    stroke("bronze",17,39,17,36,19,33,26,33,28,35)
    stroke("light",18,37,19,34,22,32,25,32)
    stroke("ink",44,42,45,46,39,45)
    stroke("ink",28,32,30,34,30,36,28,36)
    stroke("glint",31,39,36,39,40,41)
  end
  c:grid(x-4,y-35,{"..iiiii..",".ilgwlgi.","ilwwllggi",".iggggbi.","..iiiii.."},key)
  c:grid(x-15,y+35,{
    "..iiiiiiiiiiiiiiiiiiiiiiiiiii..",
    "...ibgggllgggggggggggggllgbi...",
    "...ibgggbbbbbbbbbbbbbbbbggbi...",
    "..igbbbbbbbbbbbbbbbbbbbbbbggi..",
    ".ilwwlllggggggggggggggllllllgi.",
    ".igggggbbbbbbbbbbbbbbbbbbbbgbi.",
    "..iiiiiiiiiiiiiiiiiiiiiiiiiii.."
  },key)
  key.f,key.j,key.h=tint(5),tint(3),tint(7)
  c:grid(x-7,y+27,{
    ".......i.......","......ili......",".....ilwgi.....","....ilgigli....",
    "...ilgifigli...","..ilgihfjibli..",".ilgihfffjibli.","ilgihwfffjjibgi",
    "iwgiwffffjjibgi","ilgiffffjjjibli",".igifffjjjibli.","..igifjjjibli..",
    "...igijjibli...","....igiibli....",".....igbli.....","......igi......",".......i......."
  },key)
end
globe(48,"r",-14)
globe(592,"m",-6)
return s

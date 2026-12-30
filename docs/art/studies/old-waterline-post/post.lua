-- Old Waterline, front elevation at 65 x 182. Split oak, aged brass and lake moss.
local palette={table.unpack((require("palette")))}
-- Study accents shared with the Fern Pools arch.
for _,p in ipairs({
  {"bark","#352c49"},{"grey","#4b3b51"},{"oak","#65505a"},{"warm","#8c655d"},
  {"cut","#b58463"},{"sun","#e8aa64"},{"spark","#fff5b4"},
  {"damp","#253233"},{"root","#394224"},{"shade","#576520"},{"green","#939523"},
  {"tip","#c2c728"},{"light","#f1ec46"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=65,h=182,palette=palette}
local c=s:cel("post",1)
local floor,sin=math.floor,math.sin
local function round(x) return floor(x+.5) end
local function ramp(t,n) return t[math.max(1,math.min(#t,round(n)))] end

-- Bark ridges split at different heights. The grain opens around a knot.
local wood={"outline","pants_d","bark","grey","oak","warm","cut","sun","skin_l"}
local splits={
  {10,8,7},{14,5,7},{20,3,6},{24,4,5},{29,2,5},
  {35,4,4},{39,3,3},{45,5,4},{48,6,3},{53,9,3},{55}
}
for y=2,179 do
  local flare=math.max(0,(y-88)/91)^2*8
  local prev
  for i,q in ipairs(splits) do
    local x=round(q[1]+(q[1]-32)*flare/22
       +.86*sin(y*.082+i*.7)+.42*sin(y*.24+i)+.18*sin(y*.66))
    if prev then
      local a=splits[i-1]
      local top=a[2]
      for xx=prev,x-1 do
        local d=xx-prev
        local edge=x-1-xx
        local start=top+(d==0 and i%3+2 or 0)+(edge==0 and 1 or 0)
        if y>=start then
          local chisel=sin(y*.19+i*7)+.56*sin(y*.42+xx*.36)+.33*sin(y*1.22+i)
          local v=a[3]+chisel*.83-.35*d
          if d==0 then v=chisel>1 and v-.8 or v-3.8
          elseif d==1 then v=v+.9 end
          if y==start and d>0 then v=10-i*.32 end
          if xx>49 and edge==0 then v=v+2.6 end
          if xx>42 and edge==1 and chisel>1 then v=v+1 end
          if y>46 and y<61 then v=v-(61-y)*.37 end
          if y>124 then v=v-(y-124)*.04 end
          c:px(xx,y,ramp(wood,v))
        end
      end
    end
    prev=x
  end
end
local function scar(points,col,lit)
  if lit then
    local edge={}
    for i,p in ipairs(points) do edge[i]={p[1]+1,p[2]} end
    c:path(edge,lit)
  end
  c:path(points,col)
end
scar({{28,4},{28,9},{30,12},{30,21}},"outline","cut")
scar({{39,6},{38,12},{36,14},{37,26}},"outline","oak")
scar({{19,57},{20,66},{18,73},{18,80},{16,85}},"leather_d","cut")
scar({{36,58},{36,68},{34,75},{34,86},{32,89},{32,96}},"outline","warm")
scar({{46,63},{46,75},{44,81},{45,94},{42,108},{42,116}},"outline","grey")
scar({{32,110},{32,116},{34,119},{33,134},{30,144}},"pants_d","cut")
scar({{22,74},{23,84},{26,90},{27,99},{25,107},{21,114},{21,123}},"hair_d","cut")
scar({{20,84},{17,92},{17,100},{19,108}},"leather","sun")
for i,col in ipairs({"warm","grey","leather_d","outline"}) do
  c:ellipse(22,96,5-i,11-2*i,col,true)
end
scar({{21,92},{20,95},{20,98},{22,101}},"cut")
scar({{22,94},{23,96},{22,98}},"grey")

-- Rolled edges bow towards the crown. The cast field carries both sockets.
local metal={"pants_d","leather_d","brass_d","brass","brass_l","spark"}
for x=7,57 do
  local bend=round(3*((x-32)/25)^2)
  local v=3.25+1.1*sin((x-5)*.136)+.46*sin(x*.45)
  for t=0,26 do
    local y=24+bend+t
    local gleam=sin(x*.8+y*.51)+.57*sin(x*1.6-y*.77)
    local colour=ramp(metal,v+.5*gleam-.042*(t-8))
    if gleam<-.7 or (x>35 and gleam<.12) then
      colour=gleam< -1.32 and "iron" or (x<36 and "rune_d" or "iron_d")
    end
    if t<4 or t>22 then
      local k=t<4 and t or t-23
      colour=ramp(metal,v+({1.6,.6,-.3,-2})[k+1]+.44*gleam)
    elseif t==4 then colour="leather_d" end
    if x==7 or x==57 then
      if t>3 and t<23 then colour=nil end
    end
    if colour then c:px(x,y,colour) end
  end
end

-- Repoussé scallop. Each flute has a dark return and an upper-left glint.
local fan={
 ".........###.........",
 "....##..#**g#..##....",
 "...#**g#*ygbd#*yg#...",
 "...#yygb*ygbd*ygd#...",
 ".##.bgyb*ygbdggbd.##.",
 "#**g#bgb*ygbdgbd#*yg#",
 "#yygg#gb*ygbggb#ygbd#",
 "#bbgyg#b*ybbgb#ygbbd#",
 ".##bgygb*ybbbgygb##..",
 ".#*g#bybbgbbgyb#gyd#.",
 ".#yygg#ybgbyy#ygbbd#.",
 "..#bbggbygbbggbbbd#..",
 "...##bb#***g#bb##....",
 ".....##*yygbd##......",
 ".......#ygbbd#.......",
 "........#bdd#........",
 ".........###........."
}
c:grid(22,29,fan,{["#"]="outline",d="leather_d",b="brass_d",g="brass",y="brass_l",
                  ["*"]="spark"})
for _,x in ipairs({17,47}) do
  c:circle(x,34,2,"leather_d",true)
  c:circle(x,33,1,"brass",true)
  c:px(x-1,33,"brass_l")
  c:px(x,32,"spark")
end

-- Overlapping cushions follow the damp seams down the flared foot.
local moss={"damp","root","shade","green","tip","light"}
for i,p in ipairs({{12,153},{7,165},{16,159},{51,168},{34,162},{47,157},{10,143},{16,136},{19,131},
                     {51,140},{44,134},{26,122},{17,119},{22,114},{25,110}}) do
  for j=0,9 do
    local x=p[1]+round(4*sin(i+j*3.7))
    local y=p[2]+round(6*sin(3*i+j*4.4))
    local r=1+((i+j)%5)//2
    local v=x<30 and 4.2 or 3.1
    c:circle(x,y+1,r,"damp",true)
    c:circle(x,y,r,ramp(moss,v-1),true)
    c:circle(x-1,y-1,r-1,ramp(moss,v+sin(j*3.7+i)),true)
    c:px(x-1,y-r,ramp(moss,v+1+sin(i+j)))
  end
end
c:outline("outline")
return s

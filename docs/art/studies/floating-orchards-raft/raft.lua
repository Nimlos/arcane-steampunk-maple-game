-- Garden lighter. The reflection has its own broken contours in the current.
local p={table.unpack((require("palette")))}
for _,q in ipairs({
  {"coal","#192127"},{"oak","#503935"},{"cut","#cd8850"},{"sun","#ffcb71"},{"spark","#fff4a8"},
  {"fern","#224023"},{"leaf","#516d1a"},{"bud","#98ad16"},{"tip","#e2df39"},
  {"pool","#102329"},{"deep","#172d2c"},{"wash","#254037"},{"peat","#404134"},
  {"silt","#635337"},{"dust","#927746"},{"reed","#525d23"},{"wave","#417063"}
}) do p[#p+1]=q end
local s=px.sprite{w=262,h=92,palette=p}
local c=s:cel("barge",1)
local curves=require("arcane.curves")
local sin,abs=math.sin,math.abs
local function round(x) return math.floor(x+.5) end
local function wobble(y) return round((sin(y*2.7)+sin(.71*y))*(y-36)/22) end
local function root(r,a,b,d,e)
  local path=curves.cubic(a,b,d,e,100)
  for j,k in ipairs({"pool","deep","peat","silt"}) do
    for i,q in ipairs(path) do
      local w=round(r*(1-.64*i/#path))
      local y=q[2]+round(w*(j-1)*.23)
      if j<4 or sin(i*.18)>-.15 then
        c:circle(q[1]+wobble(y),y,math.max(0,round(w*(1-(j-1)*.32))),k,true)
      end
    end
  end
end
root(6,{207,78},{196,58},{180,74},{185,45})
root(8,{218,49},{214,65},{208,63},{201,70})
root(9,{99,53},{154,57},{169,114},{225,45})
root(14,{119,90},{61,79},{78,62},{41,47})
root(13,{99,88},{88,65},{146,76},{129,45})
root(8,{102,74},{67,75},{109,64},{87,49})
root(6,{92,75},{55,78},{53,57},{65,45})
-- Water breaks the ends of the inverted trunk.
for y=76,91 do
  for x=53,153 do
    if y>85+3*sin(.17*x+1.6*y)+2*sin(y*3) then c:px(x,y,nil) end
  end
end
local submerged={
  outline="pool",coal="pool",oak="deep",leather="wash",leather_l="peat",
  cut="silt",sun="dust",spark="dust",fern="deep",leaf="wash",bud="reed",tip="reed"
}
local function dot(x,y,k)
  c:px(x,y,k)
  local v=74-y
  if y<37 and (v<54 or sin(v*2+x*.21)<.88) then
    c:px(x+wobble(v),v,submerged[k])
  end
end
local function bow(x) return round(5*((x-130)/125)^4) end
local function colour(t,v) return t[math.min(#t,math.max(1,round(v)))] end
local grass={"coal","fern","leaf","bud","tip"}
for x=7,253 do
  for y=16+round(sin(x*.34)+sin(x*.93)),26 do
    dot(x,y,colour(grass,3+sin(x*.41+y)+sin(x*.63-y*.6)))
  end
end
for i,x in ipairs({22,28,46,63,78,94,107,117,129,145,164,188,193,215,228,237}) do
  for j=-3,3 do
    local h=round(8+4*sin(7*i+j*4)-abs(j))
    for t=0,h do
      local xx=x+round(j*(t/h)^1.55*3)
      local y=19-t+round(abs(j)*(t/h)^4)
      for a=-1,1 do
        dot(xx+a,y,colour(grass,1.8+2*t/h+a*.8+sin(i+j)))
      end
    end
  end
end
-- Chopped timber ends and the hammered hoop.
local timber={"outline","oak","leather","leather_l","cut","sun","spark"}
local cuts={6,11,17,25,34,45,57,71,84,98,114,129,144,161,176,191,205,217,228,237,245,251,255}
for i=1,#cuts-1 do
  for x=cuts[i],cuts[i+1]-1 do
    local edge=math.min(x-cuts[i],cuts[i+1]-1-x)
    local top=22-round(bow(x)*.66)+math.max(0,2-edge)
    for y=top,36 do
      local v=3.1+sin(i*4)+.74*sin(x*1.3+y*.23)+.55*sin(x*.13)
      if y==top then v=5.8+sin(x*.72) elseif y==top+1 then v=v+1 end
      if edge==0 or y==36 then v=1 elseif y>30 then v=v-1.6 end
      dot(x,y,colour(timber,v))
    end
  end
end
for x=3,257 do
  local h=sin(x*.052-2)+.32*sin(x*.41)+.004*(x-120)
  for j,v in ipairs({1,6,4.7,4.3,4,3.8,4.7,1.5,1}) do
    dot(x,25+j-bow(x),colour(timber,v+h*.72))
  end
  if x%19==9 then
    local y=30-bow(x)
    for a=-1,1 do dot(x+a,y,"oak") end
    dot(x,y+1,"outline")
    dot(x,y,"sun")
    dot(x+1,y-1,"spark")
  end
end
-- Four broad forged straps with diamond bosses.
for _,x in ipairs({39,90,173,228}) do
  local dir=x<130 and 1 or -1
  for y=20-bow(x),36 do
    local dx=round((y-30)^2*.039)*dir
    for a,v in ipairs({1,2,4,6,4,5,6,3,1}) do
      dot(x+dx+a-5,y,colour(timber,v+sin(y*.57)+.38*sin(a+y)))
    end
  end
  for j=-3,3 do
    for a=-3+abs(j),3-abs(j) do
      dot(x+a,29+j-bow(x),colour(timber,7-abs(j)-abs(a)+a*.35-j*.54))
    end
  end
end
for _,g in ipairs({{0,37,18},{232,37,28},{5,44,12},{31,60,21},{148,63,25},{121,71,15},
  {53,74,22},{94,80,13},{114,83,28},{71,86,33},{98,89,17},{182,81,12},{218,65,21}}) do
  local x,y,w=table.unpack(g)
  c:line(x,y,x+w,y,"wave")
  c:line(x+4,y,x+w//2,y,y<40 and "sun" or "silt")
end
return s

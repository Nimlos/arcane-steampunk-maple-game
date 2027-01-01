-- Loom Reach, leftward flying roll. 180 x 52, sunset behind the stands.
-- Match the dyes in the loom study. The host supplies horizontal travel.
local palette = {table.unpack((require("palette")))}
for _,dye in ipairs({
  {"wine","#732f49"},{"madder","#ae3c4b"},{"coral","#dc574e"},{"poppy","#f77a59"},
  {"peach","#ffa770"},{"sun","#ffdd84"},{"silk","#fff3c6"},
  {"night","#302451"},{"dusk","#453472"},{"iris","#685197"},{"lilac","#a17aba"},
  {"straw","#df962e"},{"spark","#edbfff"},{"mana","#7835ba"},{"flare","#c26bf9"}
}) do palette[#palette+1]=dye end
local s=px.sprite{w=180,h=52,palette=palette}
local sin,cos,abs,min,max=math.sin,math.cos,math.abs,math.min,math.max
local function round(x) return math.floor(x+.5) end
local function shade(r,t) return r[max(1,min(#r,round(t)))] end
local indigo={"pants_d","night","dusk","coat","iris","lilac","skin_l"}
local coral={"wine","madder","coral","poppy","peach","sun"}
local thread={"hair_l","skin_d","skin","peach","sun","silk"}
local brass={"leather_d","leather","brass_d","brass","straw","brass_l","sun","silk"}

-- The lift bead loads the root of the silk. Farther down the strip a
-- smaller curl follows the crest, twisting the coral lining into view.
local function cloth(c,t)
  for x=27,177 do
    local u=(x-30)/147
    local a=u*9.5-t
    local wave=sin(a)
    local follow=sin(u*15-t-.7)
    local y=23+u*6+(2+7*sin(u*2.7))*wave+u*4*follow
    local taper=1-max(0,(u-.72)/.28)^1.55
    local h=(8.6+1.6*cos(a-.6)+1.2*follow)*taper
    local top,bottom=round(y-h),round(y+h)
    local lining=round(taper*(1+4*max(0,sin(a+1.6))))
    for j=top,bottom do
      local v=(j-top)/max(1,bottom-top)
      local edge=min(j-top,bottom-j)
      local k=x-12+round((v-.5)*cos(a)*4)
      local light=4.4+.9*cos(a+.8)+.4*follow-2*v
      local ramp=indigo
      if bottom-j<lining then
        ramp=coral
        light=light-.7
      elseif edge==1 or bottom-j==lining or k%54==3 or k%54==7 then
        ramp=thread
        light=light+.8
      elseif k%54>3 and k%54<7 then
        ramp=coral
      elseif edge>=2 then
        local d=abs(k%54-34)+abs(j-round(y))*2
        if d<3 or d>=6 and d<=9 then
          ramp=thread
          light=max(4,light+1)
        elseif d<=5 then
          ramp=indigo
          light=light-1
        elseif abs(k%54-19)+abs(j-round(y))*1.5<=3 then
          ramp=thread
        end
      end
      c:px(x,j,edge==0 and "night" or shade(ramp,light))
    end
  end
end

local function roller(c,t)
  local cy=23-round(2*sin(t))
  c:ellipse(18,cy,15,11,"night",true)
  for j=-10,10 do
    local w=round(14*math.sqrt(1-(j/11)^2))
    local light=j< -8 and 5 or j< -5 and 6 or j< -2 and 4 or j<4 and 3 or 2
    for i=-w,w do
      local seam=sin(t+.42*j-.12*i)
      local warp=i%5==1 and .8 or 0
      -- A woven stripe comes around the barrel beneath the clasp.
      local stripe=i>0 and seam>.95
      local ramp=stripe and thread or indigo
      c:px(18+i,cy+j,shade(ramp,light-.065*i+warp+(seam>.85 and 1 or 0)))
    end
  end
  -- Rolled brass lips, curved clasp, top-left reflections.
  for _,x in ipairs({4,13,31}) do
    local h=x==13 and 10 or 8
    for j=-h,h do
      local r=x+round((j/h)^2*(x==31 and -2 or 2))
      local v=j== -h and 8 or j< -h+4 and 6 or j<0 and 5 or j<h-2 and 3 or 4
      c:line(r-2,cy+j,r+2,cy+j,"leather_d")
      c:px(r-1,cy+j,shade(brass,v+1))
      c:px(r,cy+j,shade(brass,v))
      c:px(r+1,cy+j,shade(brass,v-1))
    end
  end
  c:line(10,cy-4,13,cy-8,"leather_d")
  c:line(13,cy-8,16,cy-4,"leather_d")
  c:line(10,cy-4,13,cy,"leather_d")
  c:line(13,cy,16,cy-4,"leather_d")
  c:line(12,cy-4,14,cy-4,"silk")
  c:line(13,cy-6,13,cy-2,"sun")
  c:px(13,cy-4,"coral")
  -- Glass lift bead slung below the winding drum.
  c:ellipse(18,cy+11,7,2,"leather_d",true)
  c:ellipse(18,cy+13,5,4,"coat_d",true)
  c:ellipse(18,cy+13,4,3,"mana",true)
  c:circle(18,cy+14,2,"flare",true)
  c:line(16,cy+14,20,cy+14,"spark")
  c:line(18,cy+13,18,cy+15,"silk")
  c:line(12,cy+11,24,cy+11,"straw")
  c:line(13,cy+10,23,cy+10,"brass_l")
  c:line(14,cy+10,17,cy+10,"silk")
  c:outline("outline")
end
for f=1,12 do
  local t=(f-1)*math.pi/6
  cloth(s:cel("silk",f),t)
  roller(s:cel("roll",f),t)
end
s:duration(200)
s:tag("Loop",1,12)
return s

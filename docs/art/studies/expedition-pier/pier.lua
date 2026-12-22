-- Arrival at the reed bank, y256. The hall is at x128 on this shore.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"tar","#24213b"},{"shade","#372947"},{"oak","#683a44"},{"cedar","#91503e"},
  {"rust","#b86b46"},{"apricot","#ec9958"},{"honey","#ffd273"},{"glint","#fff4b6"},
  {"smoke","#786287"},{"grout","#a1808a"},{"sand","#ffc88e"},{"rim","#ffe2a0"},
  {"leaf","#96b745"},{"pine","#206253"},{"fir","#154255"},{"lime","#d5d847"},
  {"rose","#ef7089"},{"petal","#ffdbe3"},{"pool","#203a54"},{"wake","#5dc7cd"},
  {"shine","#c1fcfa"},{"bud","#dd88fa"},{"blossom","#f7c7ff"},{"iris","#7e4eac"}
}) do p[#p+1]=v end
local s=px.sprite{w=640,h=360,palette=p}
local c=s:layer("pier")
local function hash(x,y)
  local n=(x*23884129+y*88431237+45)&0xffffffff
  n=((n ~ (n>>13))*1274126177)&0xffffffff
  return (n ~ (n>>16))%65521
end
local function band(x,y,w)
  c:fill(x,y,w,6,"tar")
  for i,v in ipairs({"honey","apricot","rust","cedar"}) do c:fill(x+1,y+i,w-2,1,v) end
  c:fill(x+3,y+1,2,3,"glint")
  c:px(x+w-4,y+2,"honey")
end
local function post(x,y,w,h)
  c:fill(x-w,y,2*w+1,h,"tar")
  for i=1,2*w-1 do
    local col=({"apricot","cedar","rust","oak","shade"})[1+i*5//(2*w)]
    c:fill(x-w+i,y,1,h,col)
    for j=0,h//6 do
      local b=hash(i+j,x)%(h-3)
      c:fill(x-w+i,y+b,1,3,"oak")
    end
  end
  band(x-w-2,y-2,2*w+5)
end
for x=19,469,55 do
  post(x,270,6,35)
  band(x-7,282,15)
  for _,d in ipairs({-1,1}) do
    for i=0,4 do c:line(x+d*5,289-i,x+d*20,271-i,i==4 and "rust" or "shade") end
  end
  for i=1,17 do
    local b=hash(x,i)
    c:fill(x+b%18-10,298+i%7,3+b%5,1,i%3==1 and "wake" or "pool")
  end
end
-- Bronze cleats and rope leave the width of the entrance unobstructed.
for _,x in ipairs({16,68,188,270,405,463}) do
  local h=x==270 and 24 or 18
  post(x,256-h,4,h)
  band(x-6,250,13)
  c:ellipse(x,254-h,4,3,"cedar",true)
  c:ellipse(x-1,253-h,3,2,"honey",true)
  c:px(x-2,252-h,"glint")
end
for _,span in ipairs({{16,68},{405,463}}) do
  local a,b=table.unpack(span)
  for x=a+5,b-5 do
    local y=239+math.floor(7*math.sin(math.pi*(x-a-4)/(b-a-8)))
    c:fill(x,y,1,3,"oak")
    c:px(x,y,x%3==0 and "apricot" or "honey")
  end
end
-- Brass-bound baggage and a folded picnic rug.
c:fill(224,241,29,15,"tar")
c:fill(225,242,27,13,"coat")
c:fill(225,242,27,2,"coat_l")
c:fill(224,246,29,1,"hair_d")
for _,x in ipairs({227,246}) do
  c:fill(x,241,3,15,"cedar")
  c:fill(x,242,1,13,"apricot")
  c:fill(x,245,3,3,"honey")
end
c:path({{234,242},{234,239},{241,239},{241,242}},"honey")
c:fill(235,246,5,3,"brass_l")
c:fill(237,247,1,2,"oak")
c:fill(0,256,640,20,"tar")
for x=0,639,24 do
  c:fill(x,256,23,11,"grout")
  c:fill(x,256,22,6,"sand")
  c:fill(x,256,22,2,"rim")
  c:fill(x,262,23,2,"rust")
  c:line(x+5,256,x,261,"grout")
  c:line(x+6,256,x+1,261,"glint")
  c:fill(x+2,266,16,1,"smoke")
end
c:fill(0,256,640,1,"glint")
band(-5,268,654)
for x=19,469,55 do
  c:fill(x-6,267,13,10,"tar")
  c:fill(x-5,267,11,8,"cedar")
  c:fill(x-3,267,7,8,"rust")
  c:circle(x,271,2,"honey",true)
  c:px(x-1,270,"glint")
end
band(80,256,96)
for x=83,173,10 do c:line(x,257,x-3,260,"cedar") end
-- The flowering bank overlaps the end of the pier, behind the path sign.
local function grass(x,y,r)
  for i=-r,r,2 do
    local n=hash(x+i,y)
    local u,v=x+i,y-4-n%r
    c:line(x,y,u,v,"fir")
    c:line(x+i//3,y,u,v,"pine")
    c:line(u,v,u+i//4,v-3,n%2==1 and "leaf" or "lime")
    if n%4==0 then
      c:ellipse(u+i//4,v-4,2,2,n%3==1 and "bud" or "rose",true)
      c:fill(u+i//4-1,v-6,2,2,"petal")
      c:px(u+i//4,v-4,"honey")
    end
  end
end
c:poly({{410,334},{486,265},{639,237},{639,359},{390,359}},"fir")
for _,block in ipairs({{440,310,25},{491,291,38},{596,300,50},{638,302,35},{536,307,31},{466,323,25}}) do
  local x,y,r=table.unpack(block)
  local function at(a,b) return {x+a*r//10,y+b*r//10} end
  c:poly({at(-10,6),at(-8,-3),at(-4,-7),at(3,-8),at(8,-4),at(10,4)},"tar")
  c:poly({at(-10,4),at(-7,-3),at(-4,-7),at(3,-8),at(8,-4),at(8,3)},"smoke")
  c:poly({at(-10,4),at(-7,-3),at(-4,-7),at(3,-8),at(5,-6),at(-2,-4)},"grout")
  c:path({at(-9,2),at(-7,-3),at(-4,-7),at(3,-8)},"rim")
  c:path({at(1,-6),at(0,-3),at(1,-2),at(-1,1)},"shade")
  for i=-r+4,r-4,5 do
    local h=hash(i,x)
    local v=y-r//2+math.abs(i)//2
    c:line(x+i,v,x+i+1,v+2+h%7,"fir")
    c:line(x+i,v,x+i-2,v-2,"leaf")
    if h%5==1 then grass(x+i,v,9) end
  end
end
for _,x in ipairs({422,456,514,571,614,630}) do grass(x,309,14+hash(x,4)%12) end
c:poly({{486,256},{639,256},{639,275},{603,282},{572,267},{546,285},{526,274},{487,268}},"fir")
for x=478,646,9 do
  local n=hash(x,4)
  grass(x,256,x>566 and x<610 and 5 or 10+n%17)
  c:fill(x,256,9,6+n%11,"pine")
  c:fill(x,256,9,4+n%3,"leaf")
  c:fill(x,256,9,2,"lime")
  c:fill(x,256,9,1,"glint")
  for j=0,8 do
    local k=hash(j,x)
    c:line(x+j,259,x+j-1,261+k%11,k%3==0 and "pine" or "leaf")
    if k%4==0 then c:px(x+j,260+k%5,"lime") end
  end
  if n%3~=2 then grass(x,292,10+n%15) end
end
for _,x in ipairs({37,161,319,386}) do
  local y=296+hash(x,0)%7
  c:ellipse(x,y,12,2,"pine",true)
  c:fill(x-10,y-2,18,1,"leaf")
  for i=-2,2 do
    c:line(x,y-1,x+3*i,y-9+math.abs(i)*2,"iris")
    c:line(x,y-1,x+3*i+1,y-9+math.abs(i)*2,"blossom")
  end
  c:fill(x-2,y-3,5,2,"glint")
  c:fill(x-7,y+3,11,1,"shine")
end
-- Luminous willow bells hang clear of the koi's eye and the exit.
for _,v in ipairs({{506,100},{517,111},{527,91},{568,143},{578,137},{609,165},{619,154}}) do
  local x,y=table.unpack(v)
  c:line(x,y-20,x,y-6,"pine")
  c:ellipse(x,y-2,4,6,"iris",true)
  c:poly({{x-3,y-4},{x,y-6},{x+3,y-4},{x+6,y+3},{x,y+1},{x-6,y+3}},"bud")
  c:path({{x-6,y+3},{x-1,y},{x,y+2},{x+2,y},{x+6,y+3}},"petal")
  c:line(x-2,y-4,x-2,y-1,"blossom")
  c:line(x,y+3,x,y+5,"glint")
  c:ellipse(x,y+10,1,2,"bud",true)
  c:px(x,y+9,"petal")
end
s:tag("Arrival",1,1)
s:duration(1,1000)
return s

-- Umbrella forest, across the ravine. Leave the sun shaft and spillways open.
local p={table.unpack((require("palette")))}
local function ramp(name,colors)
  for i,v in ipairs(colors) do p[#p+1]={name..i,"#"..v} end
end
ramp("near",{"345680","37638a","40759a","42859f","4d98a9","68afaf","94c5ad","c5dca0","ebea9f"})
ramp("far",{"4a739e","5180aa","5e90b4","639cba","73b1c2","89c6c3","b2d8be","d9e8af","f6f1be"})
local s=px.sprite{w=640,h=213,frames=1,palette=p}
local c=s:cel("umbrella",1)
local seed=3319
local function rand(n)
  seed=seed*48271%2147483647
  return seed%n
end
local function round(x) return math.floor(x+.5) end
local depth="far"

-- Each branch gets a narrow, broken ridge on its sunward edge.
local function limb(...)
  local points={...}
  for i=1,#points-3,3 do
    local x,y,r,u,v,q=table.unpack(points,i,i+5)
    local n=math.max(math.abs(x-u),math.abs(y-v))
    for k=0,n do
      local a,b=round(x+(u-x)*k/n),round(y+(v-y)*k/n)
      local w=round(r+(q-r)*k/n)
      if w==0 then c:px(a,b,depth.."2") else c:circle(a,b,w,depth.."1",true) end
      if w>=1 then c:circle(a-1,b,w-1,depth.."2",true) end
      if w>=2 then
        c:circle(a-w//2,b,w//2,depth.."3",true)
        if rand(5)>0 then c:px(a-w,b,depth.."4") end
        c:px(a+1+round(math.sin(b*.22)),b,depth.."2")
      end
    end
  end
end

-- Shelf of terminal fans. The fork at each elbow divides again inside the leaves.
local function shelf(x,y,w,h,light)
  for i=-w+3,w-3,6 do
    local a,b=x+i,y+round(h*i*i/(w*w))
    local ex,ey=a-i//5+rand(5)-2,b+6+rand(5)
    limb(x,y+h+11,1,x+i//2,y+h+7,1,ex,ey,0,a,b,0)
    limb(ex,ey,0,a+rand(15)-7,b-1,0)
    if rand(4)==0 then
      local len=9+rand(25)
      c:line(a,b,a,b+len,depth.."3")
      for j=2,len-2,3 do c:line(a+rand(3)-1,b+j,a,b+j+1,depth.."4") end
    end
  end
  for i=-w+3,w-3,4 do
    c:ellipse(x+i,y+round(h*i*i/(w*w))+rand(3),6,4+rand(3),depth.."3",true)
  end
  for i=-w,w,4 do
    local a=x+i
    local b=y+round(h*i*i/(w*w))+rand(5)-2
    local top=light+rand(3)-(i>0 and 1 or 0)
    local size=4+rand(4)
    for j=size,-size,-1 do
      local shade=math.max(2,top-(j+size)//2)
      local span=2+size-math.abs(j)
      for dx=-span,span,2 do
        if rand(8)>0 then
          local xx,yy=a+dx+rand(2),b+j+rand(3)-1
          local col=depth..math.min(9,shade+rand(2))
          c:line(xx,yy,xx+rand(3)-1,yy-1,col)
          if rand(3)>0 then c:px(xx-1,yy,col) end
        end
      end
    end
  end
end

-- Fine secondary growth seen through the haze.
limb(92,214,11,96,198,8,105,144,4,94,105,3,106,76,1)
limb(95,109,3,75,93,2,63,80,1)
shelf(63,65,41,9,5)
shelf(106,62,27,6,5)
limb(175,213,9,177,195,6,173,136,3,184,113,2,206,102,1)
shelf(206,83,28,8,5)
limb(388,210,12,393,172,8,384,120,5,387,103,3,397,93,1)
limb(386,108,2,399,100,2,418,96,0)
limb(385,115,3,378,98,1,364,91,0)
shelf(395,77,39,7,6)
limb(555,211,8,558,177,6,562,127,3,556,109,1,546,104,1)
shelf(546,89,22,6,6)
limb(561,136,3,563,122,1,572,116,1)
shelf(572,100,18,4,6)

depth="near"
-- The old tree turns twice before the leading limb reaches the canopy.
limb(296,211,19,302,177,15,322,135,12,317,110,10,322,69,8,336,41,5,340,12,3,332,-3,1)
limb(317,104,7,331,85,6,352,76,4,373,60,2,391,56,1)
limb(351,76,3,359,54,2,373,34,1)
limb(371,63,2,380,46,1,401,36,0)
limb(319,92,6,308,63,4,281,41,2,271,23,1)
limb(315,79,4,316,47,3,302,24,1)
limb(327,64,3,344,52,2,354,33,1)
limb(316,108,4,317,87,3,323,66,2,325,43,0)
shelf(388,44,34,7,5)
shelf(350,12,43,9,4)
shelf(295,22,29,6,4)
limb(267,208,10,261,169,8,247,124,5,244,102,3,229,83,1)
limb(248,125,4,258,106,3,276,98,1)
limb(256,109,2,261,93,1,254,86,0)
shelf(277,81,31,7,5)
shelf(226,66,24,5,4)

-- Right edge, with sun catching the tip nearest the falls.
limb(578,213,22,583,186,16,597,121,11,593,95,9,599,56,7,590,19,4,598,-5,2)
limb(596,117,6,573,93,4,565,70,2,548,62,1)
limb(590,103,4,581,76,3,564,66,1)
limb(565,70,2,560,51,1)
limb(596,86,5,610,68,4,631,55,2,638,43,1)
limb(593,69,3,581,46,2,562,40,0)
shelf(548,48,33,8,6)
shelf(578,38,28,6,6)
shelf(630,38,31,7,5)
return s

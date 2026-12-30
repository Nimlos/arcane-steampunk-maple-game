-- Flood Line, 312 by 226. Sun on the eastern face of a sandstone butte.
local palette={table.unpack((require("palette")))}
for i,v in ipairs({"#653349","#81394a","#983f46","#b44a40","#c95538",
  "#de673b","#ed7940","#f98f4a","#ffa65c","#ffbe73","#ffdc92"}) do
  palette[#palette+1]={"rock"..i,v}
end
local s=px.sprite{w=312,h=226,palette=palette}
local c=s:layer("mesa")
local sin,floor=math.sin,math.floor
local function col(v) return "rock"..math.max(1,math.min(11,floor(v+.5))) end

-- Each knuckle sets a ridge position, crown height, facet tone and outward lean.
-- The seam of harder rock is continuous across the fluted faces.
local function shelf(bottom,lip,seam,knots)
  for y=0,bottom do
    local prev
    for i,k in ipairs(knots) do
      local t=math.max(0,(y-k[2])/(bottom-k[2]))
      local r=floor(k[1]+k[4]*(.5*t+.5*t^3)+.64*sin(.2*y+4*i)+.35*sin(.54*y+i))
      if prev then
        local a=knots[i-1]
        for x=prev,r-1 do
          local d,e=x-prev,r-x-1
          local u=d/(r-prev)
          local w=.68*sin(x*.13+y*.31)+.46*sin(x*.37-y*.15)+.25*sin(y*.75+x*.53)
          local top=a[2]+floor((k[2]-a[2])*u+.51+.38*sin(.38*x))
          local h=y-top
          if h>=0 then
            local band=y-seam-floor(1.7*sin(x*.06)+.046*math.abs(x-139)+w*.5)
            local v=a[3]+.75*w+.56*sin(.084*y+i)+.45*sin(.21*x-.037*y)
            if band<0 then v=v-1.25 elseif band<2 then v=v+1.1 end
            if e<2+w and h<15+9*sin(i) then v=v-1.8 end
            if d<2+w+2*sin(.1*y+i) then v=v-1.65
            elseif d<4+w and w>.15 then v=v+1.1 end
            if h<lip+1+w*.8 then
              v=math.min(10,4.2+x*.022+.7*w+.55*sin(.15*x))
              if h==0 or h==1 and w>.35 then v=v+1.7 end
            elseif h<lip+3+w then v=v-1.1 end
            c:px(x,y,col(v))
          end
        end
      end
      prev=r
    end
  end
end

-- Recessed shoulders and raised cap.
shelf(146,3,68,{{55,48,3,-17},{63,43,4,-12},{94,41,6,-6},{146,40,4,0},
 {187,14,4,3},{199,13,7,5},{208,15,5,7},{217,16,9,10},{222,20,8,15}})
shelf(128,2,34,{{88,12,3,-20},{94,6,4,-13},{108,5,3,-13},{114,4,5,-12},
 {131,3,4,-4},{143,2,6,-3},{149,2,7,-4},{164,1,8,3},{171,3,5,4},
 {178,3,8,7},{191,5,9,9},{195,9,9,12}})
-- Broken apron, dipping down at the right.
shelf(177,5,112,{{43,114,3,-19},{52,105,4,-17},{83,104,4,-12},{91,98,5,-8},
 {113,94,4,-7},{145,89,6,-6},{177,90,7,7},{199,97,5,12},{216,99,7,11},
 {230,105,8,16},{238,112,9,25}})
shelf(206,9,157,{{30,154,3,-11},{52,144,5,-12},{91,138,4,-12},{113,137,6,-9},
 {145,133,7,-4},{189,132,9,12},{205,135,8,16},{242,143,9,21},{253,150,9,29}})
shelf(225,4,202,{{14,195,3,-14},{26,187,4,-10},{51,183,5,-10},{83,180,4,-8},
 {118,178,6,-7},{137,180,5,-4},{165,175,7,4},{191,176,6,7},{224,182,7,8},
 {264,186,8,17},{274,192,9,20},{294,201,9,18}})
-- Cast slivers below cracked plates.
local function shard(tone,...)
  local p={...}
  local points={}
  for i=1,#p,2 do points[#points+1]={p[i],p[i+1]} end
  c:poly(points,col(tone))
end
shard(8,108,11,127,10,117,12,110,12)
shard(10,156,9,168,10,169,17,166,12)
shard(3,128,29,131,37,128,56,128,41,123,40,128,39)
shard(8,150,35,162,34,152,37,150,53)
shard(10,164,45,171,52,171,60,167,51)
shard(6,181,38,185,59,182,55)
shard(9,204,21,216,22,217,27,213,24)
shard(2,77,54,81,73,78,67)
shard(8,104,97,128,94,117,97)
shard(10,160,91,178,91,185,94,168,92)
shard(4,193,101,207,104,209,111,205,107)
shard(10,168,145,192,146,197,153,187,148)
shard(9,226,164,259,168,246,168)
shard(4,126,185,151,183,148,185,134,186)
return s

-- Whale Stair, 640 x 256. Frozen ribs over the inlet and the exposed spine.
local palette = {table.unpack((require("palette")))}
local function ramp(prefix, hex)
  local colors = {}
  for color in hex:gmatch("%x+") do
    local name = prefix .. (#colors + 1)
    palette[#palette+1] = {name, "#" .. color}
    colors[#colors+1] = name
  end
  return colors
end
local bone = ramp("ivory", "513f50 715360 926e68 af8880 ce9e88 e7b699 fcd2b2 ffe9d2 fff6ea")
local shade = ramp("slate", "513f50 685365 826b7c 968196 b29aa5 c9afb1 dcbfc1 eed3cc ffe7df")
local mist = ramp("mist", "776c8d 8d83a4 9e94b3 ada6c4 c2b4c9 d4bfd1 e6c9d2 eed6e0 fce6e2")
local snow = ramp("ice", "80769e ada6cd c7c5e8 e4def5 fff4fa")
local moss = ramp("gold", "714029 a95e1b d88c19 ffbf29 ffe479")
local s = px.sprite{w=640,h=256,palette=palette}
local c = s:layer("Fossil")
local abs, floor, sin, sqrt = math.abs, math.floor, math.sin, math.sqrt
local function pick(r,t) return r[math.min(#r,math.max(1,floor(t+.5)))] end

-- A vertical process, a lateral spur and the cupped end of each centrum.
local function vertebra(x,y,k)
  local b = k<.6 and mist or bone
  local h = k<.6 and mist or shade
  local function face(color,pts)
    local p={}
    for i=1,#pts,2 do
      p[#p+1]={floor(x+k*pts[i]+.5),floor(y+k*pts[i+1]+.5)}
    end
    c:poly(p,color)
    c:path(p,color,true)
  end
  face(h[1],{-20,4,-18,-9,-8,-18,-5,-26,-8,-40,-4,-46,6,-50,13,-49,17,-44,
    13,-33,12,-21,17,-17,24,-19,30,-15,21,-11,19,-2,23,9,17,17,2,20,-13,19})
  face(h[3],{-6,-41,9,-49,15,-44,11,-32,11,-20,17,-15,28,-15,16,-7,11,8,
    16,15,2,18,-13,17,-19,2,-14,-12,-4,-20})
  face(h[2],{16,-10,22,-13,17,-4,20,9,14,14,11,8})
  face(h[4],{16,-6,16,5,19,10,16,11,13,5})
  face(b[5],{-18,1,-14,-9,-4,-18,-3,-30,-7,-41,2,-46,8,-47,5,-36,4,-26,
    8,-18,16,-15,10,-10,6,-1,6,9,11,15,2,16,-11,14})
  face(b[7],{-6,-40,-2,-44,2,-43,0,-31,2,-23,-1,-17,-9,-11,-4,-22,-4,-30})
  face(b[7],{-16,-2,-10,-11,3,-18,13,-15,6,-11,2,-4,-8,2,-4,12,-11,8})
  face(b[8],{-15,-5,-6,-12,4,-15,-5,-9,-10,-2,-10,3})
  face(b[4],{-2,-7,-4,1,-1,9,7,15,0,13,-6,4})
  face(h[2],{-12,16,-6,11,2,12,10,16,-1,14})
  face(snow[4],{-8,-41,-4,-46,5,-50,13,-49,16,-45,10,-46,4,-46,0,-43,-4,-44})
  face(snow[5],{-7,-42,-4,-46,6,-50,5,-48,-2,-45})
  face(snow[4],{-6,-12,3,-19,16,-18,22,-16,11,-16,7,-13,1,-14})
  face(snow[5],{-8,-11,3,-19,13,-19,4,-17})
end
for _,v in ipairs({
  {363,132,.19},{370,128,.22},{378,124,.26},{387,119,.29},{398,114,.34},
  {411,108,.4},{426,101,.46},{443,94,.53},{463,86,.61},{487,77,.74},
  {518,67,.89},{555,56,1.05},{601,43,1.31},{658,26,1.57}
}) do vertebra(table.unpack(v)) end

-- Sample the cross section in elliptical coordinates. Growth lines follow
-- the turn of the bone and the seam between the sunlit ridge and cool belly.
local function rib(x,y,rx,ry,angle,width,depth,patches)
  local b = depth>3 and mist or bone
  local h = depth>2 and mist or shade
  for py=0,y do
    for px=math.max(0,x-width),math.min(639,x+rx*2) do
      local u,v=(x+rx-px)/rx,(y-py)/ry
      local t=math.atan(v,u)/angle
      if t>=0 and t<1 then
        local d=(sqrt(u*u+v*v)-1)*ry
        local a=t*angle*ry
        local r=width*(1-.64*t)*math.min(1,sqrt((1-t)*19))
        local flake=sin(a*.12+depth)+.55*sin(a*.33)
        local cap=math.max(0,math.min(1,(t-.28)*5))*(.21*r+1+.56*flake)
        local edge=r+cap-d
        if d>=-r and edge>=0 then
          local g=d+1.3*sin(a*.027+depth+d*.2)+.4*sin(a*.13+d*.4)
          local seam=d/r-.01-.32*t+.06*sin(a*.041)+.025*flake
          local chip=sin(floor(g*.6)*4.5+floor(a*.12+g*.28)*2.1)
          local grain=.32*sin(g*1.1)+.26*sin(g*2.7)+.39*chip
          local col
          if edge<.85 then col=t>.38 and snow[4] or b[3]
          elseif d+r<1 then col=h[1]
          elseif d>r then col=pick(snow,5.6-t*2.6-.9*d/r+edge/(cap+1)+.23*flake)
          elseif d>r-1.1 and cap>1 then col=h[2]
          elseif seam>0 then
            local light=7.6-2.9*(t^3)+grain+.5*sin(a*.043+1)
            if seam<.1 then light=light-2.2 end
            if sin(g*1.46)>.81 and sin(a*.046+g*.15)>.55 then light=light-2 end
            col=pick(b,light)
          else
            local light=4.35+grain+.55*sin(g*.44)+.42*sin(a*.035)
            if seam>-.11 then light=light-2 end
            if d+r<r*.22 then light=light-1.1 end
            if d+r<1.9 then light=light+1.4 end
            col=pick(h,light)
          end
          c:px(px,py,col)
        end
      end
    end
  end
  -- Amber lichen on the cracks where the snow melts.
  for _,patch in ipairs(patches or {}) do
    local mid,ridge,size=table.unpack(patch)
    for i=-size,size do
      local t=mid+i/(angle*ry)
      local d=width*(1-.64*t)*ridge
      local xx=floor(x+rx-(1+d/ry)*rx*math.cos(t*angle))
      local yy=floor(y-(ry+d)*sin(t*angle))
      local w=(1-abs(i)/size)*size*.21
      local dy=floor(w*(1.9+sin(i*.67)+sin(i*1.72)))
      if i%11==1 then dy=dy+floor(w*2.35) end
      for j=-floor(w+.6*sin(i)),dy do
        local light=3.85+.86*sin(i*1.71+j*.9)+.85*sin(i*.44-j*2)-j*.26
        if j==dy then light=1 elseif j==dy-1 then light=2 end
        c:px(xx,yy+j,pick(moss,light))
        if mid<.3 then c:px(xx-floor(j*.4),yy+j,pick(moss,light)) end
      end
    end
  end
end
rib(385,197,47,28,1.51,4,7)
rib(365,199,62,40,1.51,5,6)
rib(344,202,69,55,1.57,6,5)
rib(309,209,82,79,1.65,8,4)
rib(257,211,105,103,1.68,11,3)
rib(181,218,148,136,1.77,15,2,{{.65,.96,12}})
rib(101,255,177,210,1.77,23,1,{{.16,.11,13},{.56,.95,17},{.76,.97,9}})
rib(-107,255,370,339,1.9,37,0)
rib(9,255,219,264,2.38,34,0,{{.1,.07,21},{.23,.14,18},{.31,.96,15},{.45,.95,25}})
return s

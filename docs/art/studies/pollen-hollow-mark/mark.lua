-- Pollen Hollow. A single overhanging bough with three fluted cups.
local palette = {table.unpack((require("palette")))}
local function ramp(name,values)
  local colors = {}
  for i,hex in ipairs(values) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return colors
end
local wood = ramp("bark",{"38273e","53394a","725055","996652","bd8652","e7ac65","ffdb80"})
local leaf = ramp("sepal",{"403340","5c5142","80713e","a59241","c8b34e","e9d76d","fff1a7"})
local blush = ramp("silk",{"81546a","a06d82","b98ca1","d1a2b3","e4b7ba","f7cfb5","ffe2ad","ffefa9","fff7c0","fffee4"})
local gold = ramp("nectar",{"8c4544","bb5b31","e1862b","ffb337","ffd862","ffee98","fffbcc"})
local s = px.sprite{w=366,h=180,palette=palette}
local c = s:layer("flowering branch")
local sin,cos,abs,sqrt,floor = math.sin,math.cos,math.abs,math.sqrt,math.floor
local function round(x) return floor(x+.5) end
local function dot(x,y,r,t)
  x,y=round(x),round(y)
  if x>=0 and x<366 and y>=0 and y<180 then
    c:px(x,y,r[math.max(1,math.min(#r,round(t)))])
  end
end

-- Sweep shaded sections along a bending stem or pointed leaf.
local function sweep(x,y,dx,dy,bow,w,endw,r,isLeaf)
  local n=sqrt(dx*dx+dy*dy)
  for i=0,round(n*3) do
    local u=i/round(n*3)
    local f=sin(u*math.pi)
    local width=isLeaf and (.55+w*f^.83*(1.3-.6*u)) or w+(endw-w)*u
    for j=-round(width*2),round(width*2) do
      local v=j*.5
      local h=v/width
      local d=v+bow*f
      local shade=4-2*h+.75*sin(.31*i+v)
      if isLeaf then
        shade=3.7-1.6*h+1.1*u+.5*sin(u*18-abs(v)*.9)
        if abs(v)<.6 then shade=6.4-2*u end
      elseif r==wood then
        shade=shade-.9+.96*sin(v*1.6+sin(i*.042+v*.54)*1.5)
      end
      if abs(v)>width-.6 then shade=1 end
      dot(x+dx*u-d*dy/n,y+dy*u+d*dx/n,r,shade)
    end
  end
end
local function blade(x,y,dx,dy,b,w)
  sweep(x,y,dx,dy,b,w,0,leaf,true)
end
sweep(-12,89,132,-110,-13,22,10,wood)
sweep(3,53,206,-43,-15,12,5,wood)
sweep(131,10,176,35,-11,6,2,wood)
sweep(210,16,56,-23,10,3,1,wood)
sweep(268,30,66,21,-4,2,1,wood)
blade(19,-4,-12,43,5,10)
blade(22,-6,25,48,-4,12)
blade(144,4,-21,23,4,8)
blade(144,4,10,42,-5,9)
blade(154,2,24,24,-4,7)
blade(250,6,-3,31,-4,7)
blade(269,29,-10,28,4,7)
blade(273,30,8,21,-3,6)
blade(307,40,25,19,-3,6)
blade(9,67,13,35,3,9)

-- Shoulder profile from the calyx out to the flared lip.
local profile={.03,.05,.08,.115,.16,.22,.33,.50,.605,.65,.66}
local function bell(cx,cy,w,h,tilt,phase)
  local function at(u,y)
    return cx+w*u+tilt*y,cy+h*y
  end
  local rims={{},{},{}}
  for x=-w,w do
    local u=x/w
    local a=abs(u)
    local i=math.min(9,floor(a*10))
    local top=profile[i+1]+(a*10-i)*(profile[i+2]-profile[i+1])
    local front=.69-.062*cos(u*9+phase)+.022*sin(u*18)+.039*a+.014*sin(u*30+phase)
    local back=.711+.255*sqrt(1-u*u)+.025*cos(u*19+phase)+.014*sin(u*34)
    local curl=math.max(0,(a-.91)/.09)
    top=top+.045*curl^3
    back=math.max(top,back-.045*curl^3)
    front=math.max(top,math.min(front,back))
    for k,height in ipairs({top,front,back}) do
      local xx,yy=at(u,height)
      rims[k][#rims[k]+1]={round(xx),round(yy)}
    end
    for j=round(h*top),round(h*back) do
      local y=j/h
      local fold=u/(.34+.87*y)+phase*.03
      local flutes=cos(fold*18+sin(y*6+phase))+.43*sin(fold*36)
      local grain=.32*sin(fold*74+sin(y*14))
      local col,light=blush,8.1-1.7*u-2.9*a*a+flutes+grain
      local edge=round(h*front)-j
      if edge<0 then
        local depth=back-y
        col=gold
        light=7.25-2.8*a-7*depth+1.1*cos(25*u/y+phase)+grain
        if a>.72 or (light<4 and depth<.09) then
          col=blush
          light=light+1.4
        end
        if j==round(h*back) then col,light=blush,2
        elseif depth<.025 then col,light=blush,9 end
      else
        light=light-math.max(0,4-12*y)-1.5*math.max(0,(y-.46)*4)
        if edge==0 then light=2
        elseif edge<.035*h then light=9.9-a
        elseif edge<.075*h then light=light-1+sin(u*19)
        end
      end
      if j==round(h*top) or a==1 then col,light=blush,1 end
      local xx,yy=at(u,y)
      dot(xx,yy,col,light)
    end
  end
  for k,points in ipairs(rims) do
    c:path(points,blush[k==1 and 1 or 2])
  end
  for _,st in ipairs({{-.24,.87},{.15,.84},{-.12,.96},{.32,.90},{.035,1.00}}) do
    local endX,endY=at(st[1],st[2])
    local startX,startY=at(st[1]*.17,.69-.062*cos(st[1]*1.53+phase)+.022*sin(st[1]*3.06)+.015)
    local side=st[1]<0 and -1 or 1
    sweep(startX,startY,endX-startX,endY-startY,side*w*.018,1.1,1,gold)
    local radius=w*.036
    for j=-round(radius*2),round(radius*2) do
      for i=-round(radius),round(radius) do
        local q=(i*i+j*j*.25)/(radius*radius)
        local light=4.5-i*.76-j*.22+sin(i*3+j*5)*.8
        if q<1.17 then
          dot(endX+i-.34*j,endY+j,gold,q>.62 and 1.4 or light)
        end
      end
    end
  end
  local function calyx(x,y,b,r)
    blade(cx,cy,x*w,h*y,b*w,r*w)
  end
  calyx(-.38,.15,.057,.063)
  calyx(.38,.17,-.065,.063)
  calyx(.055,.218,-.013,.071)
end

sweep(282,32,14,14,-4,4,3,leaf)
bell(296,45,58,98,8,-.4)
sweep(173,6,36,13,-6,5,4,leaf)
bell(209,18,62,107,6,.45)
sweep(92,-8,15,20,-4,6,5,leaf)
bell(107,11,91,154,-4,.3)
return s

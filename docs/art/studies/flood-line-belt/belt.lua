-- Flood Line, side elevation. Sun gilds the heart-shaped leaves on the canyon wall.
local p={table.unpack((require("palette")))}
for i,v in ipairs({"#48292b","#242e28","#354124","#4e6023","#728022",
                    "#9ca220","#c7c623","#ebe029","#fff255","#fff99a"}) do
  p[#p+1]={"ivy"..i,v}
end
local s=px.sprite{w=240,h=65,palette=p}
local function round(v) return math.floor(v+.5) end
local blades={
 {"43","32"," 1"},
 {" 43","4332","3322"," 321","  2"},
 {" 344 3","4442343","3323332","2323332"," 23232","  222","   2"},
 {"  444  43"," 443324343","4333233332","3332333332","3323233322",
  "232322332"," 23222332","  222232","   2222","    22","     2"},
 {" 34443","44332443","332223332","2223333332","  22233332","     22232","        2"},
}
local function blade(c,x,y,side,size,base)
  for j,row in ipairs(blades[size]) do
    for k=1,#row do
      local v=tonumber(row:sub(k,k))
      if v then
        local u=x+side*(k-((size==4 and 5) or (size==3 and 4) or (size==2 and 2) or 1))
        if u>=0 and u<240 then
          c:px(u,y+j-1,"ivy"..math.max(1,math.min(10,base+v)))
        end
      end
    end
  end
end

-- Crown centres, height, light, run of hanging growth below each.
local sprays={
  {5,13,2,9},{20,12,3,14},{33,10,3,28},{46,12,4,11},
  {58,9,5,45},{72,11,4,18},{85,13,3,8},{97,12,2,14},
  {109,13,1,6},{122,11,2,24},{134,10,3,11},{148,8,6,36},
  {162,10,5,15},{175,12,4,10},{187,13,2,18},{201,12,2,8},
  {214,10,3,27},{226,11,3,14},{236,13,2,10}
}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("Ivy",f):clear()
  local phase=(f-1)*math.pi/6
  for i,t in ipairs(sprays) do
    local x,y,b,n=table.unpack(t)
    local function rib(j)
      local r=j/n
      return x+round(1.7*math.sin(j*.24+i)+2.4*r*r*math.sin(phase-x*.05-r))
    end
    for j=0,n do
      c:px(rib(j)+1,y+j+2,"ivy1")
      c:px(rib(j),y+j,"ivy3")
    end
    for j=n,0,-4 do
      local side=((n-j)%8==0) and 1 or -1
      local size=j==n and 1 or j>n-10 and 2 or j>n-17 and 3 or 4
      local u=rib(j)+side*(size-1)
      blade(c,u+1,y+j+2,side,size,-3)
      blade(c,u,y+j,side,size,b-2+side)
    end
  end
  for i,t in ipairs(sprays) do
    local x,y,b=table.unpack(t)
    for k=-8,8,4 do
      blade(c,x+k,y+6+(k*i)%5,1,3,-2)
      blade(c,x+k,y+2+(k*i)%4,-1,4,0)
    end
    blade(c,x-4,y-4,-1,2,b-1)
    blade(c,x+3,y-3,1,2,b)
  end
  for i,t in ipairs(sprays) do
    local x,y,b=table.unpack(t)
    local w=round(.67*math.sin(phase-x*.05))
    blade(c,x-2,y+2,-1,5,b-1)
    blade(c,x+1,y+i%4,1,5,b)
    blade(c,x+w-2,y+3+i%4,i%2==0 and 1 or -1,i%3==0 and 3 or 4,b-1)
    blade(c,x+w+3,y-2+i%4,1,i%2==0 and 3 or 2,b)
    blade(c,x+w-2,y-3+i%3,-1,i%4==0 and 3 or 2,b+1)
    if i%3==0 or i==5 or i==13 then
      blade(c,x+w-6,y-5,-1,1,b+1)
      blade(c,x+w-8,y-3,-1,2,b)
    end
  end
end
s:tag("Loop",1,12)
return s

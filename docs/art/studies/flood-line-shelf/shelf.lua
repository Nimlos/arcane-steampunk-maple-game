-- Flood Line. 128 x 34 one-way sandstone shelf in side elevation.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"wine","#502337"},{"cut","#6e2831"},{"dusk","#80303a"},
  {"brick","#963837"},{"clay","#aa4235"},{"red","#bf5037"},
  {"bluff","#d7623d"},{"chip","#e97c47"},{"apricot","#ffad5c"},
  {"golden","#ffcc74"},{"sand","#ffe59c"},{"sun","#fff3ba"},
  {"stem","#183838"},{"ivy","#086249"},{"leaf","#21945b"},
  {"lime","#9fc832"}
}) do p[#p+1]=v end
local s=px.sprite{w=128,h=34,palette=p}
local c=s:cel("terrain",1)

-- Split slabs. The worn ends fall away faster than the central beds.
local ramp={"wine","cut","dusk","brick","clay","red","bluff","chip"}
local slabs={
  {1,25,15,8,2,6},{25,39,20,3,1,5},{39,74,27,9,3,5},
  {74,98,22,4,2,6},{98,117,18,3,1,5},{117,127,13,1,0,4}
}
for i,a in ipairs(slabs) do
  local left,right,bottom,dip,angle,tone=table.unpack(a)
  for y=5,bottom do
    local l=left-(y-6)*angle//7
    local r=right-(y-6)*(slabs[i+1] and slabs[i+1][5] or 2)//7
    for x=math.max(l,1),math.min(r,126) do
      local u=(x-l)/(r-l)
      local base=bottom-math.floor(u*dip)
      if i<3 then base=bottom-math.floor((1-u)*dip) end
      if i==1 then base=math.max(10,base) end
      local depth=base-y
      if depth>=0 then
        local k=tone
        local seam=y+(x-l)//4
        if x-l<5 then k=k+1 end
        if u>.64 then k=k-1 end
        if seam>16 then k=k-1 end
        if seam==17 and u<.73 then k=k+2 end
        if seam==16 then k=2 end
        if y<=10 then k=u<.64 and 8 or 6 end
        if r-x<3 then k=k-2 end
        if depth<3 then k=2 end
        if depth==0 or x==r or x==l then k=1 end
        c:px(x,y,ramp[math.max(1,k)])
      end
    end
  end
end

-- Level back edge and broken front lip.
for x=0,127 do
  local y=6+math.floor(math.sin(x*.17)+math.sin(x*.39)*.55)
  c:line(x,0,x,y,"sand")
  c:px(x,y+1,"golden")
  c:px(x,y+2,"apricot")
  c:px(x,y+3,"bluff")
end
c:fill(0,0,128,1,"sun")
for _,a in ipairs({{3,2,18},{31,3,12},{43,2,8},{72,4,13},{86,1,23},{118,3,8}}) do
  c:fill(a[1],a[2],a[3],1,"sun")
end
for _,a in ipairs({{8,5,7},{21,2,9},{51,4,15},{65,3,7},{97,4,14},{112,2,4}}) do
  c:fill(a[1],a[2],a[3],1,"golden")
end
for _,a in ipairs({{8,8,7},{25,6,9},{44,8,5},{67,6,8},{89,7,10},{113,8,5}}) do
  local x,y,w=table.unpack(a)
  c:fill(x,y,w,1,"apricot")
  c:fill(x-2,y+1,w-2,1,"bluff")
  c:fill(x-3,y+2,4,1,"clay")
end

-- Small alternating leaves hang from damp joints.
local function ivy(x,y,n)
  c:fill(x,y,1,n*3+2,"stem")
  for i=0,n-1 do
    local d=i%2==0 and -1 or 1
    local t=y+i*3
    c:line(x,t,x+3*d,t,"ivy")
    c:line(x+d,t+1,x+3*d,t+1,"leaf")
    c:line(x+2*d,t+2,x+3*d,t+2,"ivy")
    c:px(x+3*d,t+3,"stem")
    c:line(x+d,t,x+2*d,t,i<2 and "lime" or "leaf")
  end
  c:fill(x-1,y+n*3,2,2,"ivy")
  c:px(x-1,y+n*3,"leaf")
end
ivy(20,12,4)
ivy(26,12,2)
ivy(47,20,4)
ivy(96,14,2)
ivy(103,13,4)
ivy(110,13,2)
return s

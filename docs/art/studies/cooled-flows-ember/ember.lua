-- Cooled Flows, 640 x 130 side elevation. Salt and sunset over wet basalt.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"joint","#100f1a"},{"black","#191924"},{"dark","#202131"},{"rock","#29293c"},
  {"facet","#35354b"},{"chip","#49465b"},{"pool","#233248"},{"wash","#354963"},
  {"wet","#486582"},{"wine","#503644"},{"clay","#895451"},{"apricot","#ce7950"},
  {"sun","#ffb65c"},{"light","#ffe5a0"},{"crystal","#fffcf4"},{"rose","#f6caba"},
  {"coal","#70262a"},{"red","#9c2c21"},{"rust","#c73719"},{"fire","#ea4314"},
  {"flare","#ff5e13"},{"orange","#ff7c15"},{"core","#ff9721"},{"gold","#ffd268"},
  {"rim1","#61323a"},{"rim2","#783332"},{"rim3","#973729"}
}) do p[#p+1]=v end
local s=px.sprite{w=640,h=130,palette=p}
local c=s:layer("terrain")
local function n(a,b)
  local z=((a*95221+b*6371+379)*712627)&0xffffffff
  return ((z~(z>>15))*59393>>12)%997
end
local cols={0,18,37,85,110,128,161,190,208,251,265,299,333,350,375,401,450,470,493,505,534,557,571,604,621,640}
local basalt={"joint","black","dark","rock","facet","chip"}
local damp={"joint","black","dark","pool","wash","wet"}
local bevel={"wine","clay","apricot","sun","light"}
for i=1,#cols-1 do
  local a,b=cols[i],cols[i+1]
  local w=b-a
  local mid=w*(.44+n(i,8)%30*.01)
  local bottom=91+n(12,i)%19
  local shine=n(i,4)%3
  for x=a,b-1 do
    local u=x-a
    local d=math.min(u,w-1-u)
    local endY=bottom+math.min(4,d)+n(x//5,2)%3
    local cap=14+math.min(3,d//3)+n(i,2)%3
    for y=11,endY do
      local flake=n((x+y//3)//4,(y-x//3)//6)
      local chip=n(x//2,y//3)%7
      local k=u<mid+chip//4 and 4 or 2
      if u<w*.19 then k=3 end
      if u>w*.85 then k=3 end
      if flake%4==0 or (chip==1 and flake%2==0) then k=k-1 elseif flake%5==1 then k=k+1 end
      if u==math.floor(mid) and flake%3==0 then k=k+1 end
      if d<=1+chip//5 or y>endY-3 then k=1+flake%2 end
      if d==0 then k=1 end
      local ramp=y>79+flake%12 and damp or basalt
      local col=ramp[math.max(1,math.min(6,k))]
      if y<cap and d>0 then
        local level=1+shine+flake%2
        if y<cap-2 then level=level-2 end
        if u<mid and y>=cap-2 and shine==2 then level=math.min(4,level+1) end
        if u>mid then level=level-1 end
        if y==cap-1 and (chip<3 or shine==2) then level=level+1 end
        col=bevel[math.max(1,level)]
      elseif y<cap+shine*4 and u==math.floor(mid) then
        col=y<cap+3 and "apricot" or "clay"
      end
      c:px(x,y,col)
    end
  end
end
for x=0,639 do
  local h=n(x//3,2)%3
  c:fill(x,8,1,4,"rose")
  c:fill(x,8-h//2,1,2+h//2,"crystal")
  c:px(x,10,h==0 and "crystal" or "rose")
  c:px(x,11,n(x//5,1)%3==0 and "skin_l" or "skin_d")
  if n(x,4)%11==0 then c:fill(x,6,1,3,"crystal") end
end
local veins={
  {35,45,2,6,-3,4,0,9,-3,3,1,7},
  {166,35,-2,7,-5,6,0,5,-2,3,0,6},
  {265,67,0,-8,4,-6,-2,-4,1,-7},
  {403,54,1,5,4,5,-2,6,0,11,-2,5},
  {460,29,2,5,8,7,-1,8,2,6,0,7},
  {470,41,4,-3,1,-6},
  {558,58,-1,8,-3,3,0,5}
}
-- Stagger the peaks. The heat reaches the lower joints first.
local peaks={8,1,5,10,3,4,0}
local edge={"wine","wine","rim1","rim1","rim2","rim2","rim3"}
local heat={"coal","red","rust","fire","flare","orange","core","sun","gold"}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  local rock=s:cel("terrain",f)
  for i,v in ipairs(veins) do
    for _,off in ipairs({-1,1,0}) do
      local x,y=v[1]+off,v[2]
      for j=3,#v,2 do
        local X,Y=x+v[j],y+v[j+1]
        local t=f-1-peaks[i]+(y+Y-2*v[2])*.065
        local k=4+math.floor(3*math.cos(t*math.pi/6)+.5)
        local tip=j==3 or j==#v-1
        local level=tip and 1+(k-1)//2 or 2+(k+1)//2
        rock:line(x,y,X,Y,off~=0 and edge[k] or heat[level])
        if off==0 and (j==7 or (#v==6 and j==5)) then
          rock:fill(x,y,1,3,heat[k+2])
        end
        x,y=X,Y
      end
    end
  end
end
s:duration(200)
s:tag("Loop",1,12)
return s

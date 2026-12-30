-- Cooled Flows, 144 x 38. Salt-capped basalt landing in side elevation.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"joint","#100f1a"},{"black","#191924"},{"dark","#202131"},{"rock","#29293c"},
  {"facet","#35354b"},{"chip","#49465b"},{"pool","#233248"},{"wash","#354963"},
  {"wine","#503644"},{"clay","#895451"},{"apricot","#ce7950"},{"sun","#ffb65c"},
  {"crystal","#fffcf4"},{"rose","#f6caba"},{"hot","#782728"},{"fire","#ff4c14"}
}) do p[#p+1]=v end
local s=px.sprite{w=144,h=38,palette=p}
local c=s:layer("terrain")
local basalt={"joint","black","dark","rock","facet","chip"}
local copper={"wine","clay","apricot","sun","skin_l"}
-- Left boundary, facet break, deepest point, sun strength.
local blocks={{0,7,13,2},{11,20,20,1},{29,34,25,3},{40,55,33,1},
              {65,71,26,2},{79,89,37,3},{96,109,26,2},{118,122,19,1},
              {128,137,15,3},{144}}
for i=1,#blocks-1 do
  local a,m,h,l=table.unpack(blocks[i])
  local b=blocks[i+1][1]-1
  for x=a,b do
    local d=math.min(x-a,b-x)
    local endY=h-math.max(0,4-d)-math.abs(x-m)//3
    local lip=4+math.min(2,d//3)+i%2
    for y=3,endY do
      local slab=(x+y//3)//4
      local flake=(slab*7+(y-x//3)//4*3+slab*slab*3+(x//3)*(y//4))%11
      local k=x<m and 4 or 2
      if x-a<3 or b-x<2 then k=3 end
      if flake<3 then k=k-1 elseif flake>8 then k=k+1 end
      if x==m-1 and flake>4 then k=5 end
      local col=basalt[k]
      if y>endY-6 and x<m then col=flake<5 and "pool" or "dark" end
      if y>endY-3 then col="black" end
      if d==0 or y==endY then col="joint"
      elseif y<lip then
        local v=l+(x<m and 0 or -1)+(y==lip-1 and 1 or -1)
        col=copper[math.max(1,v+(flake>8 and 1 or 0))]
      elseif x==m and y<lip+l then col=l>2 and "apricot" or "clay" end
      c:px(x,y,col)
    end
  end
end
for x=0,143 do
  c:px(x,0,"crystal")
  c:px(x,1,(x//3+x//7)%3==0 and "rose" or "crystal")
  c:px(x,2,(x//4+x//9)%3==0 and "skin_d" or "rose")
end
c:line(39,10,39,14,"hot")
c:line(39,14,37,16,"fire")
c:line(37,17,38,21,"hot")
c:line(96,11,96,16,"hot")
c:line(96,16,93,20,"fire")
c:line(93,20,94,23,"fire")
c:line(94,24,93,28,"hot")
return s

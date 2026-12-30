-- Storm Crowns | suspended resin cone, 30 x 44, top centre pivot.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"wine","#502139"},{"umber","#873014"},{"rust","#c4500d"},
  {"resin","#f9890a"},{"gold","#ffbd22"},{"honey","#ffdf55"},
  {"glint","#fff7ad"},{"air","#ff951418"},{"halo","#ff9c1626"}
}) do p[#p+1]=v end
local s=px.sprite{w=30,h=44,palette=p}
local tones={"wine","umber","rust","resin","gold","honey","glint"}
local shell={
  "...111...","..12321..",".1344321.","134665321","245776431",
  "145665421",".1455421.","..14421..","...131...","....1...."
}
local swing={0,-1,-2,-2,-1,1,3,4,3,2,1,0}
for f,d in ipairs(swing) do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("Cone",f):clear()
  local function dot(x,y,t)
    c:px(15+x+math.floor(d*y/39+.5),y,t)
  end
  for y=6,43 do
    for x=-14,14 do
      local r=x*x/130+(y-24)^2/361
      if r<=1 then dot(x,y,r<.72 and "halo" or "air") end
    end
  end
  for y=0,13 do
    local x=y<3 and 0 or y>7 and 0 or 1
    dot(x-1,y,"leather_l")
    dot(x,y,"leather")
    dot(x+1,y,"hair_d")
  end
  -- Downturned edges on the flanks, bright exposed facets in the centre.
  local function scale(x,y,lean,shade)
    for row,line in ipairs(shell) do
      for i=1,#line do
        local n=tonumber(line:sub(i,i))
        if n then
          local t=tones[math.max(1,n-shade)]
          dot(x+i-5+math.floor(lean*(row-3)/6+.5),y+row-1,t)
        end
      end
    end
  end
  scale(0,31,0,1)
  scale(-3,27,-1,1)
  scale(3,27,1,1)
  scale(-5,22,-2,1)
  scale(5,22,2,1)
  scale(0,23,0,0)
  scale(-6,16,-3,1)
  scale(6,16,3,2)
  scale(-3,18,-1,0)
  scale(3,18,1,1)
  scale(-5,11,-4,1)
  scale(5,11,4,2)
  scale(0,13,0,0)
  scale(-3,8,-3,2)
  scale(3,8,3,2)
end
s:tag("Loop",1,12)
return s

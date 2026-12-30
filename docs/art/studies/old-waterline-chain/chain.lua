-- Old Waterline, 164 x 68. Five open links and six edge-on links in sunset light.
local palette={table.unpack((require("palette")))}
palette[#palette+1]={"spark","#fff5b4"}
palette[#palette+1]={"tarnish","#53908a"}
local s=px.sprite{w=164,h=68,palette=palette}
local metal={"leather_d","brass_d","brass","brass_l","spark"}
local salt={"pants_d","iron_d","rune_d","tarnish","iron_l"}
local sin,sqrt=math.sin,math.sqrt

-- The two centres of each rounded end define the straight run between them.
-- For an edge-on link the two sides coincide.
local function link(id,x1,y1,x2,y2,r)
  local c=s:cel("link"..id,1)
  local dx,dy=x2-x1,y2-y1
  for y=math.min(y1,y2)-r-3,math.max(y1,y2)+r+3 do
    for x=x1-r-3,x2+r+3 do
      local u=((x-x1)*dx+(y-y1)*dy)/(dx*dx+dy*dy)
      local t=math.max(0,math.min(1,u))
      local a,b=x-x1-t*dx,y-y1-t*dy
      local d=sqrt(a*a+b*b)
      local edge=d-r
      if math.abs(edge)<=2.48 then
        local light=(.56*a-.83*b)/math.max(.01,d)
        local shine=light*edge
        local wear=sin(x*.6+y*.38)+.58*sin(x*1.1-y*.82+id)
        local v=2.73+shine+light*.43+wear*.35+(x-82)*.002
        if r==0 then
          -- A narrow reflection along the top of each connector.
          local lip=(a*dy-b*dx)/sqrt(dx*dx+dy*dy)
          v=2.72+.35*shine+.68*lip+wear*.42
          if lip>1.1 and t>.58 and t<.8 then v=5 end
        end
        if r>0 and (u<-.53 or u>1.53) then v=v-1.6 end
        local ramp=wear<-.54 and salt or metal
        c:px(x,y,ramp[math.max(1,math.min(5,math.floor(v+.5)))])
      end
    end
  end
  c:outline("outline")
end

link(1,17,22,25,32,7)
link(2,43,45,55,50,7)
link(3,76,55,88,55,7)
link(4,109,50,121,45,7)
link(5,139,32,147,22,7)

link(6,7,7,15,19,0)
link(7,28,34,41,44,0)
link(8,58,51,73,55,0)
link(9,91,55,106,51,0)
link(10,123,44,136,34,0)
link(11,149,19,157,7,0)
return s

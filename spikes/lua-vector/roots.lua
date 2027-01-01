local function root(a,b,e,d,r,flow)
  local function line(offset,w,color)
    local path=string.format("M%d %gC%d %g %d %g %d %g",a[1],a[2]+offset,
        b[1],b[2]+offset,e[1],e[2]+offset,d[1],d[2]+offset)
    c:draw(path,color,w)
  end
  line(1,r+2,ink)
  line(0,r+1,flow and deep or peat)
  line(-.5,r*.63,flow and violet or brown)
  line(-.8,.7,flow and lit or "leather_l")
end
local function bead(x,y)
  c:draw(string.format("M%d %dq-5 8 0 8q5 0 0-8",x,y),deep)
  c:ellipse(x-.3,y+4.8,1.1,1.8,violet,true)
  c:circle(x-1,y+4,.3,lit,true)
end

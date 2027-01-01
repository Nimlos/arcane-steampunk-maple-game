local function tuft(x,y,h)
  for i=-4,4 do
    local n=hash(x+i,y)
    local u=x+2*i
    local a,b=u+2*i,y-math.max(2,h*(7-math.abs(i))/8-n%3)
    local function blade(dx,col,w)
      c:draw(string.format("M%g %gQ%g %g %g %g",u+dx,y,u+dx,b-3,a+dx,b),col,w)
    end
    blade(0,dusk,1.9)
    blade(-.5,gold,.95)
    if n%3==0 then c:ellipse(a,b,1,.6,lit,true) end
    if h>=11 and i%3==0 then
      for j=0,2 do
        c:ellipse(a+j%2,b-j*2,1.4,.75,orchid,true)
        c:circle(a+j%2-.7,b-j*2-.5,.2,lit,true)
      end
    end
  end
end

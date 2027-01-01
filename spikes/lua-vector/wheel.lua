  c:circle(cx,cy,8,"umber",true)
  local function at(a,r)
    return {cx+r*math.cos(a+phase),cy+r*math.sin(a+phase)}
  end
  for i=0,7 do
    local a=i*pi/4
    local col=i>3 and "gleam" or "amber"
    c:poly({at(a,5.6),at(a,7.6),at(a+.32,7.6),at(a+.32,5.6)},col)
    if i%2==0 then c:path({at(a,0),at(a,6.6)},"gold") end
  end
  c:circle(cx,cy,6,"gold")
  c:circle(cx,cy,2.7,"amber",true)
  c:circle(cx-1,cy-1,1,"gleam",true)

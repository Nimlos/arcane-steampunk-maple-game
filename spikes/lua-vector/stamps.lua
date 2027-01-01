-- Replace selected pixel stamps at their original animated anchors.
function stamp(c,x,y,rows,map)
  local function shape(d,color,w)
    local path=string.format('M%g %g',x,y)..d
    assert(not d:find("[A-Y]"),"expected relative coordinates")
    c:draw(path,color,w)
  end
  if c.layer=="head" then
    shape("m-.3 3q0-3.5 3.8-3.5t3.9 4.1l.5 1-1 .6q-.6 2.8-3.1 2.3l-2-.9Z","ink")
    shape("m1.2 3.3q2-3.1 5-.9l.9 2.1-.9.4q.1 2.1-2 1.8l-1.9-1Z","peach")
    shape("m3.7 3.4 2.4-1 .8 2-1 .3q.3 1.5-1.2 1.6Z","cream")
    shape("m.1 4.9q-.6-4.8 3.1-5 3.1-.3 3.7 2.7l-2.2-1.1.4 1.4-1.8-.6-.6 2.2-.9-.6-.4 1.9Z","chestnut")
    shape("m.3 3.8q0-4.4 4.6-3.4l1.3 1.1q-3.7-1.5-5.9 2.3Z","amber")
    shape("m.8 2.3q.8-2 3-1.7l-1.7.3Z","copper")
    shape("m3.7 3.3 1.9-.3-.4 1.6-.9.1Z","ink")
    c:ellipse(x+5.25,y+3.45,.05,.06,"milk",true)
  elseif c.layer=="collar" then
    shape("m-.6 4.9q-.4-2.9 2.6-3.9l-1.8-1.6q5.8 1.8 10.4 0l-1.4 4.6-3.7.4q-2.5-2.4-5.5.6Z","ink")
    shape("m.2 3.6q.8-2.6 4.4-2.6l-2.5-.7q3.9 1.2 7.4.1l-1.5 2.2-2.7.4q-2.2-1.6-5.1.6Z","milk")
    shape("m.3 3.4q1.4-3 5.6-.8l-1.1.8q-2.1-1.4-4.5 0Z","fold")
    c:circle(x+7.5,y+2.25,1.05,"boot",true)
    c:circle(x+7.4,y+2.1,.62,"sun",true)
    c:circle(x+7.5,y+2.3,.15,"russet",true)
  elseif c.layer=="bag and vial" then
    shape("m-.3-.5 5.8.2.3 5.7-5.7-.1Z","ink")
    shape("m.4.4 4.3.2-.2 3.8h-4Z","hide")
    shape("m.4.4 4.3.2-.3 1.3-2.6.7-1.3-.9Z","russet")
    shape("m.7.4 3.6.2","copper",.55)
    c:circle(x+2.3,y+2.3,.25,"sun",true)
    shape("m5 1.6h2.7l.3 4.1-1.4 1-1.5-1Z","ink")
    shape("m5.7 2.5h1.4v2.9l-.7.4-.7-.5Z","wine")
    shape("m5.6 2h1.6","sun",.7)
    shape("m6 3.2v1.1","glass",.55)
  elseif c.layer:find("arm") then
    c:circle(x+1.5,y+1.5,1.7,"ink",true)
    c:circle(x+1.5,y+1.5,.85,map.p,true)
    c:circle(x+1,y+1,.18,map.a,true)
  elseif c.layer:find("leg") and #rows==4 then
    shape("m-.4-.4h3.8l.6 1.5q2.5.3 2.5 2.4h-7Z","ink")
    shape("m.2.1h2.5l.8 1.7 1.7.5h-5Z",map.h)
    shape("m2.8 1.3 2.7.7",map.c,.7)
  elseif c.layer=="Bellfruit" then
    shape("m9-.5c-6 .5-3 6.5-9 12.5q-2 8 6 6q4 4 7 0q9 1 4-8c-4-5-2-10-8-10.5","hair_d")
    shape("m9 .5c-4 .5-3 5.5-8 11.5q-2 6 5 5q3 4 7 0q7 1 3-6c-4-5-2-10-7-10.5","brass")
    shape("m9 1q-2 6-3 15q-5 1-4-4q4-6 5-10Z","brass_l")
    shape("m9 2q5 8 3 14q-2 4-5 0q2-4 2-14","brass_l")
    shape("m4 10q2-2 3-6","linen_l",1.3)
    shape("m9 13q1-2 1-5","skin_l",1)
  else
    return false
  end
  return true
end

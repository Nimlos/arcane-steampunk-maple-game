-- Two young fiddleheads growing behind the low cup, at (578,134).
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#182438","#103c39","#05584d","#00725b","#09976d",
                    "#4e9229","#8cac1c","#d6d624","#ffef56","#ffffba"}) do
  p[#p+1]={"bud"..i,hex}
end
local s=px.sprite{w=52,h=122,frames=1,palette=p}
local c=s:cel("Rachis",1)
local function round(x) return math.floor(.5+x) end
local function dab(x,y,r,col)
  for dy=math.ceil(y-r),math.floor(y+r) do
    local h=math.sqrt(math.max(0,r*r-(dy-y)^2))
    for dx=math.ceil(x-h),math.floor(x+h) do
      c:px(dx,dy,"bud"..col)
    end
  end
end
local function shoot(cx,cy,r,foot,lean,bend,width)
  local function stem(t)
    local u=1-t
    return foot*u^3+3*lean*u*u*t+3*bend*u*t*t+(cx+r)*t^3,
           cy+(113-cy)*u, width*(1-.39*t)
  end
  local function coil(t)
    local a=t*math.pi*2.7
    local d=r*(1-.92*t)
    return cx+d*math.cos(a),cy-d*math.sin(a),width*.61*(1-.7*t)
  end
  -- The shadow stays tucked under the long rib, turning gold as it unfurls.
  for _,band in ipairs({
    {1,0,0,1,2,6},{.82,0,0,2,3,7},{.64,-.10,.04,3,6,8},
    {.47,-.22,-.13,6,7,9},{.25,-.42,-.22,7,9,10}
  }) do
    for i=0,430 do
      local x,y,w
      if i<160 then x,y,w=stem(i/160) else x,y,w=coil((i-160)/270) end
      local col=band[i<52 and 4 or i<164 and 5 or 6]
      dab(x+w*band[2],y+w*band[3],math.max(.55,w*band[1]),col)
    end
  end
  -- Closed pinnae rising along the inner edge.
  for j=0,4 do
    local x,y,w=stem(.55+j*.085)
    x,y=round(x-w*.88),round(y)
    c:line(x+1,y+3,x-2,y,"bud2")
    c:line(x-2,y,x-2,y-2,"bud6")
    c:line(x-1,y-2,x,y,"bud8")
    c:line(x-1,y,x,y+1,"bud7")
    c:px(x-2,y-3,"bud10")
  end
  for i=1,8 do
    local x,y,w=coil(.048*i)
    local a=i*.048*math.pi*2.7
    x,y=round(x+math.cos(a)*w*.83),round(y-math.sin(a)*w*.83)
    c:line(x-1,y,x,y,"bud10")
    c:px(x,y+1,"bud8")
  end
  for i=0,5 do
    local x,y,w=stem(.18+.118*i)
    c:line(round(x+.43*w),round(y),round(x+.5*w),round(y-2),"bud4")
    c:px(round(x-w*.42),round(y+2),"bud9")
  end
end
shoot(24,21,14.5,31,26,47,5.6)
shoot(19,52,10.5,26,21,35,4.3)
return s

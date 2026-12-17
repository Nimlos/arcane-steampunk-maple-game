-- Character 03. The row carries focus, so each key keeps its own metal finish.
local s = px.sprite{w=17, h=17, palette={
  {"ink","#17132b"}, {"bronze","#6c4732"}, {"brass","#b67e46"},
  {"light","#e9ac68"}, {"plum","#49304b"}, {"well","#281a36"},
  {"lip","#835258"}, {"ivory","#fff1d8"}, {"edge","#cf9063"},
  {"slate","#55465e"}, {"dull","#9c8ba3"}, {"flat","#231c34"},
}}

local function key(frame, name, plus, state)
  local c = s:cel("key", frame)
  local down, off = state == "pressed", state == "disabled"
  local function line(x, y, width, colour)
    for i=x,x+width-1 do c:px(i,y,colour) end
  end
  local function plate(top, bottom, inset, colour)
    for y=top,bottom do
      local x = inset + math.max(0, 3-inset-math.min(y-top,bottom-y))
      line(x,y,17-2*x,colour)
    end
  end

  plate(0,16,0,off and "slate" or "bronze")
  plate(1,15,1,"ink")
  if off then
    -- Four breaks in the rim and a thin, flat sign.
    plate(2,14,2,"flat")
    for _,v in ipairs{0,16} do
      line(7,v,3,"ink")
      for y=7,9 do c:px(v,y,"ink") end
    end
    line(4,8,9,"dull")
    if plus then for y=4,12 do c:px(8,y,"dull") end end
  else
    local top = down and 2 or 0
    plate(top,top+14,0,down and "brass" or "light")
    plate(top+1,top+14,1,"brass")
    plate(top+1,top+13,1,"ink")
    plate(top+2,top+12,2,down and "well" or "plum")
    line(4,top+2,9,down and "ink" or "lip")
    -- Small brass corner studs around the enamel.
    for _,x in ipairs{2,14} do
      for _,y in ipairs{top+2,top+12} do c:px(x,y,"light") end
    end
    local function sign(y, colour)
      line(3,y,11,colour)
      line(4,y-1,9,colour)
      line(4,y+1,9,colour)
      if plus then
        for i=-4,4 do line(7,y+i,3,colour) end
      end
    end
    local y = top+7
    if not down then sign(y+1,"edge") end
    sign(y,"ivory")
  end
  s:tag(name,frame,frame)
end

for i,state in ipairs{"available","pressed","disabled"} do
  key(2*i-1,"minus-"..state,false,state)
  key(2*i,"plus-"..state,true,state)
end
return s

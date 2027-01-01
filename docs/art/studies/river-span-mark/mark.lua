-- Sunken Noon. A single tight run of slats suspended on twisted hemp.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"pitch", "#32232b"}, {"knot", "#503234"}, {"oak", "#704330"},
  {"cut", "#985733"}, {"grain", "#be7a44"}, {"sap", "#e7a458"},
  {"rim", "#ffd77a"}, {"sun", "#fff4bd"}, {"honey", "#e59529"},
  {"bronze", "#9f531a"}, {"gold", "#ffcb46"}, {"glint", "#ffffea"}
}) do palette[#palette+1] = colour end
local s = px.sprite{w=640,h=16,palette=palette}
local c = s:layer("tread")
local function row(x,y,n,colour)
  for i=x,x+n-1 do c:px(i,y,colour) end
end

-- Rope shows in the gaps. The five-pixel twist divides the full span.
local cord = {"oak","grain","rim","sap","cut"}
for x=0,639 do
  for y=0,3 do c:px(x,y,cord[(x+y)%5+1]) end
  c:px(x,4,"pitch")
  c:px(x,5,"outline")
end

local depths = {7,7,8,7,8,7,7,7,8,8,7}
for i=0,39 do
  local x=16*i
  local h=depths[i%#depths+1]
  local knot=3+(i*5)%8
  local lit=(i*3)%7<4
  -- Chamfered cedar end, a thin sunward bevel above shaded grain.
  for y=1,h-2 do row(x,y,15,"outline") end
  row(x+1,h-1,13,"outline")
  row(x,0,14,lit and "sun" or "rim")
  row(x+1,0,3+i%6,lit and "glint" or "sun")
  row(x+1,1,13,lit and "sap" or "grain")
  row(x+1,1,knot-1,"rim")
  row(x+1,2,13,lit and "cut" or "oak")
  row(x+1,3,13,"oak")
  for y=4,h-3 do row(x+1,y,13,"knot") end
  row(x+1,h-2,12,"pitch")
  row(x+1,2,1,"grain")
  row(x+1,3,1,"cut")
  row(x+knot,2,3,"oak")
  row(x+knot-1,3,3,"knot")
  row(x+knot-2,4,3,"oak")
  row(x+11,4,3,"pitch")
  if i%3==0 then row(x+3,3,2,"cut") end
  if i%4==1 then
    -- A rolled brass strap and rivet clamp every fourth board.
    local a=x+5
    for y=1,7 do row(a,y,5,"outline") end
    row(a+1,8,3,"outline")
    row(a,0,5,"gold")
    row(a+1,0,3,"glint")
    for y=1,6 do
      c:px(a+1,y,y<4 and "gold" or "honey")
      c:px(a+2,y,"honey")
      c:px(a+3,y,"bronze")
    end
    row(a+1,1,3,"sun")
    c:px(a+2,3,"glint")
    c:px(a+2,4,"oak")
    row(a+1,6,3,"bronze")
    row(a+1,7,3,"knot")
  end
end
return s

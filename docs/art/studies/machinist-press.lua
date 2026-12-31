-- Escape drill, side view. The warning arrow points at the 24 px
-- striking plate. Place the bottom centre (20,48) on the impact line.
local palette = require("palette")
for _,swatch in ipairs({
  {"ember","#ab2831"}, {"flare","#ff5924"}, {"heat","#ffa128"},
  {"hot","#fff6aa"},
}) do palette[#palette+1] = swatch end
local s = px.sprite{w=40, h=48, palette=palette}
local c = s:layer("striker")
local function band(x,y,w,h)
  c:fill(x,y,w,h,"brass_d")
  c:fill(x+1,y,w-4,h-1,"brass")
  c:line(x,y,x+w-3,y,"brass_l")
  c:line(x+2,y,x+4,y,"hot")
  c:line(x,y+1,x,y+h-2,"brass_l")
  c:line(x,y+h-1,x+w-1,y+h-1,"outline")
end

-- The two small cylinders guide the ram on its downward stroke.
for _,x in ipairs({4,30}) do
  c:fill(x+1,7,4,27,"iron_d")
  c:line(x+2,7,x+2,32,"iron_l")
  c:fill(x,12,6,13,"brass_d")
  c:fill(x+1,12,3,13,"brass")
  c:line(x+1,12,x+1,23,"brass_l")
  c:fill(x+1,15,4,7,"outline")
  c:fill(x+2,16,2,5,"flare")
  c:line(x+2,16,x+2,18,"hot")
  band(x-1,10,8,4)
  band(x-1,23,8,4)
end
c:fill(8,28,24,6,"iron_d")
c:line(8,29,31,29,"iron_l")
c:fill(14,3,12,32,"iron_d")
c:fill(15,4,6,28,"iron")
c:fill(16,3,2,28,"iron_l")
c:fill(10,9,20,19,"pants_d")
band(12,2,16,4)
band(9,8,22,4)
band(9,24,22,4)

-- An incandescent arrow recessed in the front face.
c:fill(12,12,16,12,"outline")
c:fill(16,13,8,6,"ember")
c:fill(18,13,4,5,"heat")
c:fill(19,13,2,5,"hot")
for i=0,5 do
  c:line(13+i,17+i,26-i,17+i,"flare")
  if i<5 then c:line(15+i,17+i,24-i,17+i,"heat") end
  if i<3 then c:line(17+i,17+i,22-i,17+i,"hot") end
end
c:line(19,23,20,23,"ember")

-- A broad crosshead and hot diagonal stripes over the iron shoe.
band(5,32,30,4)
c:fill(7,36,26,6,"pants_d")
for x=8,31 do
  for y=36,41 do
    local stripe=(x+y)%8
    if stripe<4 then
      c:px(x,y,y==36 and "hot" or y==41 and "ember" or
           stripe==0 and "flare" or "heat")
    end
  end
end
c:fill(9,42,22,5,"iron_d")
c:line(9,42,30,42,"outline")
c:line(9,43,30,43,"iron")
c:line(9,43,17,43,"iron_l")
c:line(9,45,30,45,"ember")
c:line(9,46,30,46,"flare")
c:line(11,46,27,46,"heat")
c:outline("outline")
c:line(8,47,31,47,"outline")
return s

-- First Crossing: approved beginner traveller, right-facing, 64x64 transparent.
-- Anchor (32,56), floor y56; no foot may reach below y55.
-- Original joint drawings; head, torso, collar and palette from approved pose 4.
local palette=require('palette')
for _,v in ipairs({
 {'blood','#a40f30'},{'ruby','#ed3040'},{'wine','#560e2c'},
 {'ink','#21182f'},{'boot','#43263a'},{'hide','#874039'},{'red','#c35b39'},
 {'copper','#f39248'},{'sun','#ffdd8a'},{'milk','#fff1ce'},{'shade','#a76c63'},
 {'sand','#e8af83'},{'sail','#fcd598'},{'indigo','#292052'},{'iris','#433197'},
 {'blue','#6654cc'},{'lilac','#ac88ff'},{'purple','#b73aff'},{'ice','#ffd2ff'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
local function round(x) return math.floor(x+0.5) end
-- Two sustained droplets separate from the flecks and turn down.
-- Positions relative to the impact point. Keep the final fall inside y42.
local spray={
 {{-2,-2},{-4,-5},{-6,-7},{-8,-7},{-10,-5},{-11,-2},{-12,3},{-13,9}},
 {{1,-2},{3,-4},{5,-5},{7,-4},{9,-2},{10,2},{11,8},{12,15}},
 {{0,-2},{-1,-5},{-1,-8},{-2,-9},{-2,-8},{-3,-6}},
 {{-2,-1},{-5,-2},{-7,-2},{-9,0},{-10,3}},
 {{2,-1},{4,-2},{7,-1},{9,2}},
 {{-1,0},{-3,1},{-4,4},{-5,8}},
 {{1,1},{2,2},{3,5},{4,10},{5,15}},
 {{1,-1},{2,-3},{3,-4}}
}
for i=1,8 do
 local c=s:cel('contact spray',i)
 for j,path in ipairs(spray) do
  if path[i] then
   local x,y=36+path[i][1],26+path[i][2]
   local u,v=table.unpack(path[i-1] or {0,0})
   if j<=2 and i<#path then
    local dx,dy=x-u-36,y-v-26
    c:line(x-round(dx*.4),y-round(dy*.4),x,y,'blood')
    c:px(x,y+1,'wine')
   end
   c:px(x,y,i<#path and 'ruby' or 'blood')
  end
 end
 s:duration(i,50)
end
s:tag('Splatter',1,8)
return s

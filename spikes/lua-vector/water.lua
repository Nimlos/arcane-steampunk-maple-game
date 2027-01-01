-- Retain the depth ramp and the authored reflections. Replace the short
-- scanning rectangles with longer, tapered facets.
 for y=0,259 do
   local base=math.max(1,math.floor(8.7-y/32+.32*math.sin(y*.23)))
   c:fill(0,y,960,1.3,'lake'..base)
   if y%3==0 then
     for i=0,12 do
       local k=hash(i,y)
       local x=i*82+k%69-24
       local len=8+k%47+y/10
       local level=math.max(1,math.min(10,base+(k%2==1 and 1 or -1)))
       c:draw(string.format('M%d %dh%.1fl-5 1.1Z',x,y,len),'lake'..level)
     end
   end
 end

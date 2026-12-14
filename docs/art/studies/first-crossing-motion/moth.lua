-- Lantern moth. Left-facing, 64 px encounter study, anchor at the thorax.
local palette=require('palette')
for _,v in ipairs({
 {'rim','#211936'},{'deep','#342458'},{'sea','#206078'},{'jade','#47b9ad'},
 {'foam','#b7f5cf'},{'honey','#ffbf56'},{'light','#fff2c4'},{'rust','#b44d37'},
 {'plum','#71366f'},{'flare','#ff8874'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
-- Wingtip, trailing streamer, body rise and head tuck.
local poses={
 {11,-17,9,0,0},{16,-13,10,-1,0},{19,-4,11,-1,0},{17,5,12,0,0},
 {12,10,14,1,0},{17,4,14,1,0},{19,-5,13,1,0},{16,-14,11,0,0},
 {8,-16,10,0,2},{5,-18,8,-1,3},{6,-16,5,-2,3},{10,-11,5,-2,2},
 {16,-3,8,-1,1},{16,7,12,1,0},{19,-5,13,1,0},{16,-14,11,0,0},
}
for i,v in ipairs(poses) do
 local u,w,t,b,h=table.unpack(v)
 local c=s:cel('lantern moth',i)
 local function p(col,...)
  local a,pts={...},{}
  for j=1,#a,2 do pts[#pts+1]={32+a[j],32+a[j+1]+b} end
  c:poly(pts,col)
 end
 local function l(col,x,y,X,Y)c:line(32+x,32+y+b,32+X,32+Y+b,col)end
 local function r(col,x,y,W,H)c:fill(32+x,32+y+b,W,H,col)end
 -- Far wing, forked tail and amber abdomen.
 p('rim',-3,0,u-7,w-2,u-5,w+5,4,4)
 p('plum',-2,-1,u-7,w+1,u-6,w+4)
 p('rim',0,1,13,2,11,6,16,t,9,t-2,5,6,1,6)
 p('sea',3,4,10,5,14,t-1,10,t-3)
 l('honey',9,t-3,13,t-1)
 p('rim',-5,-3,5,-4,12,0,8,4,0,5,-6,3)
 p('rust',0,-2,10,0,7,3,0,4)
 l('honey',2,2,7,1)
 l('rim',-1,3,-4,7);l('rim',2,3,1,6)
 -- Wing panels hinge above the thorax. A gold eyespot moves with the tip.
 local mid=math.floor(w*0.6)
 p('rim',-3,0,3,mid-3,u,w,u-2,w+6,10,mid+4,6,mid+3,4,3)
 p('sea',0,-1,4,mid-2,u-2,w+1,u-4,w+5,9,mid+2,5,mid+1)
 l('jade',1,-2,4,mid-2);l('foam',4,mid-2,u-2,w+1)
 l('jade',3,0,u-5,w+3)
 r('deep',u-6,w+1,4,4);r(i==9 and 'light' or 'honey',u-5,w+2,2,2)
 -- Feathered feelers and glowing eye. The eye closes on contact.
 local x=-8+h
 l('rim',x+2,-3,x-3,-9);l('rim',x-3,-9,x-6,-10)
 l('rim',x+4,-3,x+2,-11);r('honey',x-6,-11,2,2);r('honey',x+1,-12,2,2)
 p('rim',x-1,-2,x+3,-6,1,-4,2,2,-3+h,5,x,3)
 l('jade',x+1,-3,x+4,-5);l('foam',x+1,-3,x+2,-4)
 r('rust',x+1,-1,4,3)
 if h>1 then l('light',x+1,0,x+4,1)
 else r('honey',x+1,-2,3,3);r('light',x+1,-2,2,2) end
 l('honey',0,-4,0,1)
 s:duration(i,i<=8 and 67 or ({50,33,34,33,50,50,50,50})[i-8])
end
s:tag('Hover',1,8)
s:tag('Recoil',9,16)
return s

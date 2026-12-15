-- Original #117 UI: native comparison and transparent parts; master palette only.
local s=px.sprite{w=640,h=360,palette=require('palette')}
local mat=require('arcane.materials')
local ramp={'outline','brass_d','brass','brass_l','linen','linen_l'}
local glyph={["3"]="11110 00001 00001 01110 00001 00001 11110",["+"]="00000 00100 00100 11111 00100 00100 00000",A='01110 10001 10001 11111 10001 10001 10001',B='11110 10001 10001 11110 10001 10001 11110',C='01111 10000 10000 10000 10000 10000 01111',D='11110 10001 10001 10001 10001 10001 11110',E='11111 10000 10000 11110 10000 10000 11111',F='11111 10000 10000 11110 10000 10000 10000',G='01111 10000 10000 10111 10001 10001 01111',H='10001 10001 10001 11111 10001 10001 10001',I='111 010 010 010 010 010 111',L='10000 10000 10000 10000 10000 10000 11111',M='10001 11011 10101 10101 10001 10001 10001',N='10001 11001 10101 10011 10001 10001 10001',O='01110 10001 10001 10001 10001 10001 01110',P='11110 10001 10001 11110 10000 10000 10000',R='11110 10001 10001 11110 10100 10010 10001',S='01111 10000 10000 01110 00001 00001 11110',T='11111 00100 00100 00100 00100 00100 00100',U='10001 10001 10001 10001 10001 10001 01110',V='10001 10001 10001 10001 10001 01010 00100',W='10001 10001 10001 10101 10101 11011 10001',X='10001 10001 01010 00100 01010 10001 10001',Y='10001 10001 01010 00100 00100 00100 00100',K='10001 10010 10100 11000 10100 10010 10001', ['0']='01110 10001 10011 10101 11001 10001 01110',['1']='010 110 010 010 010 010 111',['2']='01110 10001 00001 00010 00100 01000 11111',['4']='10010 10010 10010 11111 00010 00010 00010',['6']='01110 10000 10000 11110 10001 10001 01110',['7']='11111 00001 00010 00100 01000 01000 01000',['8']='01110 10001 10001 01110 10001 10001 01110',['/']='00001 00001 00010 00100 01000 10000 10000',['-']='000 000 000 111 000 000 000'}
local function text(c,x,y,str,col,scale)
 scale=scale or 1
 for ch in str:gmatch('.') do
  local g=glyph[ch]; local j=0;local width=3
  if g then for row in g:gmatch('%S+') do width=#row;for i=1,#row do if row:sub(i,i)=='1' then c:fill(x+(i-1)*scale,y+j*scale,scale,scale,col) end end;j=j+1 end end
  x=x+(width+1)*scale
 end
end
local function diamond(c,x,y,col)
 c:poly({{x,y-3},{x+3,y},{x,y+3},{x-3,y}},'outline');c:path({{x,y-2},{x+2,y},{x,y+2},{x-2,y}},col,true);c:px(x,y,'linen_l')
end
local function fan(c,x,y,dx,dy)
 for i=0,3 do local a=x+dx*(3+i*3);local b=y+dy*(12-i*3);c:poly({{x,y},{a,b},{a-dx*2,b+dy}},'brass');c:line(x+dx,y,a+dx,b,'brass_l') end
 mat.rivet(c,x,y,ramp,true)
end
local function panel(c,x,y,w,h)
 c:path({{x+7,y},{x+w-8,y},{x+w-1,y+7},{x+w-1,y+h-8},{x+w-8,y+h-1},{x+7,y+h-1},{x,y+h-8},{x,y+7}},'outline',true)
 c:line(x+7,y+1,x+w-8,y+1,'brass_l');c:line(x+1,y+7,x+1,y+h-8,'brass')
 c:line(x+7,y+h-2,x+w-8,y+h-2,'brass_d');c:line(x+w-2,y+7,x+w-2,y+h-8,'brass_d')
 c:path({{x+7,y+3},{x+w-8,y+3},{x+w-4,y+7},{x+w-4,y+h-8},{x+w-8,y+h-4},{x+7,y+h-4},{x+3,y+h-8},{x+3,y+7}},'brass_d',true)
 fan(c,x+5,y+5,1,1);fan(c,x+w-6,y+5,-1,1);fan(c,x+5,y+h-6,1,-1);fan(c,x+w-6,y+h-6,-1,-1)
end
local function row(c,x,y,w,h,state)
 local edge=state=='selected' and 'brass_l' or state=='disabled' and 'iron_d' or 'brass_d'
 c:fill(x+2,y+2,w-4,h-4,state=='selected' and 'coat_d' or 'pants_d');c:rect(x+1,y+1,w-2,h-2,edge)
 if state=='selected' then c:line(x+3,y+3,x+3,y+h-4,'brass_l');c:poly({{x+7,y+h//2-4},{x+12,y+h//2},{x+7,y+h//2+4}},'brass_l')
 elseif state=='disabled' then c:rect(x+7,y+h//2-3,7,7,'iron');c:line(x+7,y+h//2+3,x+13,y+h//2-3,'iron_l') end
end
local function scroll(c,x,y,h,overflow)
 c:fill(x,y,7,h,'outline');c:line(x+3,y+2,x+3,y+h-3,'iron_d')
 local ty=overflow and y+20 or y+1;local th=overflow and 36 or h-2
 c:fill(x+1,ty,5,th,overflow and 'brass_d' or 'iron_d');c:line(x+1,ty,x+4,ty,overflow and 'brass_l' or 'iron');c:line(x+1,ty+1,x+1,ty+th-1,overflow and 'brass' or 'iron')
 for i=-1,1 do c:line(x+2,ty+th//2+i*3,x+4,ty+th//2+i*3,overflow and 'brass_l' or 'iron') end
end
local function globe(frame,x,y,amount,mana,labels)
 local c=s:cel('glass-and-liquid',frame);local b=s:cel('brass-and-controls',frame);local cx,cy=x+36,y+36
 -- Fixed sphere, directional curved bands, and a shallow elliptical meniscus.
 -- All tones are from the lock; HP uses its warm red/copper ramp.
 c:circle(cx,cy,28,'outline',true)
 local level=27-math.floor(54*amount)
 for yy=-27,27 do for xx=-27,27 do
  if xx*xx+yy*yy<=27*27 then
   local col='pants_d'
   if (xx+8)^2+(yy+10)^2<25^2 then col='pants' end
   if (xx+10)^2+(yy+14)^2<15^2 then col='pants_l' end
   if (xx+6)^2+(yy+7)^2>31^2 then col='outline' end
   if xx*xx+yy*yy<=26*26 and yy>=level then
    col=mana and 'coat_d' or 'hair_d'
    if (xx+6)^2+(yy+7)^2<29^2 then col=mana and 'coat' or 'hair' end
    if (xx+10)^2/19^2+(yy+8)^2/23^2<1 then col=mana and 'coat_l' or 'hair_l' end
    if not mana and (xx+12)^2/10^2+(yy+7)^2/15^2<1 then col='skin_d' end
    -- A submerged crescent curves into the shaded right side, inside the rim.
    if xx>0 and yy>3 and (xx+4)^2+(yy+5)^2>20^2 and (xx+4)^2+(yy+5)^2<24^2 then
     col=mana and 'coat_d' or 'hair_d'
    end
    -- Refraction forms a short, curved pool of light near the lower left.
    if yy>12 and (xx+5)^2+(yy-1)^2<22^2 and (xx+5)^2+(yy-1)^2>18^2 and xx<7 and xx>-15 then
     col=mana and 'coat_l' or 'skin_d'
    end
   end
   c:px(cx+xx,cy+yy,col)
  end
 end end
 if amount>0 and amount<1 then
  c:ellipse(cx,cy+level+1,25,4,mana and 'coat_l' or 'skin_d',true)
  c:ellipse(cx+1,cy+level,22,2,mana and 'coat' or 'hair_l',true)
  c:path({{cx-24,cy+level},{cx-20,cy+level+2},{cx-12,cy+level+4},{cx+8,cy+level+4},{cx+18,cy+level+2},{cx+24,cy+level}},mana and 'coat_l' or 'skin_l',false)
  c:path({{cx-22,cy+level+1},{cx-18,cy+level+3},{cx-11,cy+level+4},{cx-5,cy+level+4}},'linen',false)
 end
 -- Broken reflections follow the glass curvature, independent of fill height.
 -- Inset reflection is separated from the crown and rim by dark glass.
 c:poly({{cx-20,cy-4},{cx-20,cy-11},{cx-17,cy-16},{cx-12,cy-19},{cx-7,cy-20},{cx-8,cy-16},{cx-13,cy-13},{cx-16,cy-9},{cx-17,cy-4}},'iron_l')
 c:poly({{cx-19,cy-10},{cx-16,cy-15},{cx-12,cy-18},{cx-8,cy-19},{cx-9,cy-16},{cx-14,cy-13},{cx-17,cy-9}},'linen_l')
 c:line(cx-20,cy-1,cx-20,cy+3,'linen_l')
 c:path({{cx+24,cy+3},{cx+23,cy+10},{cx+20,cy+15}},mana and 'coat_l' or 'skin_d',false)
 if amount>0 then
  c:ellipse(cx+10,cy+14,2,2,mana and 'coat_l' or 'skin_d',false)
  c:px(cx+9,cy+13,mana and 'linen' or 'skin_l')
  c:line(cx-8,cy+19,cx-6,cy+18,mana and 'linen' or 'skin_l')
 end
 b:circle(cx,cy,31,'outline',false);b:circle(cx,cy,30,'brass_d',false);b:circle(cx,cy,29,'brass',false)
 for i=0,40 do local a=math.pi*(.94+i/64);b:px(math.floor(cx+30*math.cos(a)+.5),math.floor(cy+30*math.sin(a)+.5),'brass_l') end
 b:circle(cx,cy,32,'brass_d',false)
 fan(b,cx,y+5,-1,1);fan(b,cx+1,y+5,1,1)
 b:path({{x+4,y+55},{x+13,y+66},{cx,y+70},{x+59,y+66},{x+68,y+55}},'brass',false);diamond(b,x+6,y+71,'brass_l');diamond(b,x+66,y+71,'brass_l')
 -- Values sit below the glass (last liquid pixel y+62), never across the fill.
 b:fill(x+9,y+65,55,14,'outline');b:line(x+10,y+64,x+62,y+64,'brass_d')
 if labels then text(s:cel('sample-labels',frame),x+14,y+69,(mana and ({'0/80','40/80','80/80'}) or ({'0/120','60/120','120/120'}))[amount==0 and 1 or amount==.5 and 2 or 3],'linen_l') end
end
-- Create layers in compositing order, including empty cels in both frames.
for _,name in ipairs({'backing','glass-and-liquid','brass-and-controls','sample-labels'}) do for f=1,2 do s:cel(name,f) end end
for frame=1,2 do
 local back=s:cel('backing',frame)
 if frame==1 then back:fill(0,0,640,360,'outline');back:fill(5,35,300,220,'pants_d');back:fill(316,35,319,220,'pants_d') end
 local c=s:cel('brass-and-controls',frame)
 panel(c,4,34,302,222);panel(c,315,34,321,222)
 row(c,20,76,254,36,'normal');row(c,20,117,254,36,'selected');row(c,20,158,254,36,'disabled')
 scroll(c,282,76,118,true);scroll(c,294,76,118,false)
 c:line(21,65,272,65,'brass_d');diamond(c,147,65,'brass');c:line(332,65,618,65,'brass_d');diamond(c,475,65,'brass')
 for j,amount in ipairs({0,.5,1}) do globe(frame,330+(j-1)*96,77,amount,false,frame==1);globe(frame,330+(j-1)*96,163,amount,true,frame==1) end
 globe(frame,4,278,.5,false,frame==1);globe(frame,564,278,1,true,frame==1)
 panel(c,82,325,476,29)
 for j=0,5 do row(c,216+j*35,290,29,28,j==2 and 'selected' or 'normal') end
 if frame==1 then local t=s:cel('sample-labels',frame)
 text(t,16,12,'BRASS INTERFACE','brass_l',2);text(t,422,15,'117 / NATIVE 640 X 360','linen')
 text(t,23,48,'LIST STATES','linen_l');text(t,333,48,'HP / MP   EMPTY HALF FULL','linen_l')
 text(t,40,87,'AVAILABLE ROW','linen_l',2);text(t,40,128,'SELECTED ROW','brass_l',2);text(t,40,169,'DISABLED','iron_l',2)
 text(t,23,212,'GOLD SCROLL / GREY FITS','linen');text(t,23,232,'FOCUS HAS POINTER + RULE','linen')
 text(t,122,268,'HUD EDGE PLACEMENT / CENTRE STAYS CLEAR','linen');text(t,249,337,'LV 12       67 / 100','linen_l')
 end
end
s:duration(1,1000);s:duration(2,1000);s:tag('native-comparison',1,1);s:tag('transparent-parts',2,2)
return s

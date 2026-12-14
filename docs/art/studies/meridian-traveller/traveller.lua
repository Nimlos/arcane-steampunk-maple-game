-- Three arrival outfits, one traveller. Frames are alternatives, not a walk cycle.
local palette=require('palette')
for _,v in ipairs({
 {'ink','#21182f'},{'boot','#43263a'},{'hide','#874039'},{'red','#c35b39'},
 {'copper','#f39248'},{'sun','#ffdd8a'},{'milk','#fff1ce'},{'shade','#a76c63'},
 {'sand','#e8af83'},{'sail','#fcd598'},{'indigo','#292052'},{'iris','#433197'},
 {'blue','#6654cc'},{'lilac','#ac88ff'},{'purple','#b73aff'},{'ice','#ffd2ff'},
 {'sea','#235260'},{'aqua','#499592'},{'fog','#a2d8be'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
for i,name in ipairs({'Sunset mantle','Viaduct courier','Glasswing'}) do
 local c=s:cel('cloth behind',i)
 s:duration(i,3000)
 s:tag(name,i,i)
 local function p(k,...)
  local xy={...}; local pts={}
  for n=1,#xy,2 do pts[#pts+1]={xy[n],xy[n+1]} end
  c:poly(pts,k)
 end
 local function r(k,x,y,w,h)c:fill(x,y,w,h,k)end
 local function d(k,x,y)c:px(x,y,k)end
 local function line(k,x,y,u,v)c:line(x,y,u,v,k)end
 -- Three different outer contours, lit along the windward edge.
 if i==1 then
  p('ink',33,19,24,22,14,28,8,28,4,34,11,33,8,39,19,37,29,32)
  p('iris',32,20,20,25,9,29,6,32,14,31,10,38,19,36,29,31)
  p('blue',28,22,20,25,9,29,7,31,16,29)
  p('indigo',29,25,18,33,14,33,12,36,22,33)
  line('sun',9,28,15,27); line('brass_l',15,27,26,21)
  line('brass',11,37,18,36);line('sun',19,35,25,32)
  p('brass_l',15,31,19,29,17,32,15,34)
 elseif i==2 then
  p('ink',31,20,23,17,15,18,9,15,14,21,22,22,27,25)
  p('red',30,20,23,18,15,19,12,17,15,20,23,21,27,24)
  line('copper',16,18,23,17)
  p('hide',30,21,21,23,13,28,20,27,23,25)
  line('copper',14,27,24,23)
 else
  p('ink',32,22,26,25,21,34,12,44,21,42,18,47,30,39,34,30)
  p('iris',31,24,25,29,22,35,14,43,23,40,20,45,29,38)
  line('lilac',15,42,23,33);line('brass_l',21,44,29,38)
  p('blue',26,31,21,39,18,41,23,39)
 end
 c=s:cel('boots and stance',i)
 -- Far leg takes a step. Back heel bears the weight.
 p('ink',29,31,37,31,41,42,42,51,46,53,46,55,37,55,35,45,30,40)
 p('pants',32,34,36,34,40,42,37,45,34,39)
 p('boot',36,44,40,43,41,51,44,53,39,53)
 line('hide',37,44,40,43);line('brass',39,49,41,48)
 line('leather_l',42,52,44,53)
 p('ink',27,31,36,32,34,39,30,45,27,52,31,54,30,55,21,55,22,49,24,42)
 p('pants_d',28,34,34,34,32,39,28,44,25,43)
 p('pants',27,36,31,37,26,43,25,42)
 line('pants_l',26,39,25,42)
 p('boot',25,43,29,44,26,51,28,54,22,53)
 line('hide',24,44,22,51);line('leather_l',24,43,28,44)
 line('brass',24,47,27,48);d('sun',24,47)
 line('hide',22,53,27,53)
 c=s:cel('torso',i)
 p('ink',30,18,36,18,38,21,40,26,37,31,39,36,32,35,25,38,27,25)
 p('indigo',29,23,36,21,38,26,35,31,37,35,32,33,26,36)
 p('sand',34,22,37,23,38,26,35,30,32,28)
 line('milk',36,23,37,26)
 if i==2 then
  p('sea',29,21,34,20,35,26,32,32,24,31,26,26)
  line('aqua',26,25,30,21);line('fog',26,26,25,29)
  p('sea',30,32,36,31,39,38,33,36,29,39)
  line('aqua',34,33,37,37)
 elseif i==3 then
  p('shade',30,22,33,23,35,32,29,39,31,33,26,36)
  p('sail',30,22,33,25,32,32,27,35)
  p('milk',35,32,37,31,39,38,36,36)
 end
 line('leather',29,23,36,30);line('brass',29,22,36,29)
 r('ink',27,30,11,3);r('hide',28,30,9,1);r('sun',35,30,2,2)
 -- Windblown head, open profile and a single dark eye.
 c=s:cel('head',i)
 if i==1 then
  p('hair_d',31,13,26,10,20,12,24,12,20,16,26,15,24,18,30,16)
  p('red',29,13,26,11,23,12,26,12,22,15,27,14)
  line('copper',22,11,26,10);r('sun',28,12,1,3)
 elseif i==3 then
  p('indigo',32,11,26,14,23,22,28,20,31,17)
  line('blue',26,15,24,20)
 end
 c:grid(29,8,{
  '...hrrrh....',
  '.hrccrrrrh..',
  'hrcrrrhhrrh.',
  'hrrrhrrhhhrh',
  'hrrhdssllh..',
  'hrrhdsseesh.',
  '.hhdssseslh.',
  '.hdssgssslh.',
  '..hhdsgsssh.',
  '...hdgsssh..',
  '...hdgggh...',
  '...hdddh....'
 },{h='ink',r=i==3 and 'indigo' or 'hair',c=i==3 and 'blue' or 'copper',
 d='hair_d',g='skin_d',s='skin',l='skin_l',e='outline'})
 if i==2 then
  p('ink',27,12,29,9,36,8,39,11,42,12,37,13,32,12)
  line('aqua',29,10,36,9);line('brass',30,11,39,11);d('sun',36,10)
 end
 c=s:cel('collar and arm',i)
 if i==3 then
  p('ink',24,16,31,18,37,20,40,25,34,24,27,26,22,24,25,21)
  p('shade',25,17,31,19,36,20,38,24,33,23,26,25,23,24,26,21)
  p('milk',25,17,30,20,35,21,31,22,23,24,27,21)
  line('sun',24,24,31,23)
 else
  p('ink',28,17,34,19,39,18,38,22,31,24,26,22)
  p(i==1 and 'iris' or 'red',29,18,34,20,38,19,37,21,30,23,27,21)
  line(i==1 and 'blue' or 'copper',29,19,34,21)
 end
 r('brass',34,21,3,3);d('sun',35,21);d('ice',35,22)
 p('ink',29,23,33,23,34,28,41,33,40,36,38,36,29,30,28,27)
 p('shade',30,24,32,24,33,28,38,32,36,33,30,29)
 p('linen_l',30,24,32,24,32,28,34,30,31,29,29,26)
 line('milk',29,24,29,26)
 line('brass',33,32,35,30)
 line('leather_l',36,32,38,31)
 r('boot',38,33,3,2);r('skin',39,33,2,2);d('skin_l',39,33);d('skin_d',39,35)
 if i==2 then line('leather',26,28,23,31);d('sun',25,29) end
 c=s:cel('waylight',i)
 -- Travel case, exposed violet glass and a small arc of reflected light.
 local x=i==2 and 21 or 25
 r('ink',x,30,7,6);r('leather',x+1,31,5,4)
 line('leather_l',x,31,x+5,31);d('sun',x+3,32)
 r('ink',x+5,33,4,5);r('brass',x+6,32,2,6)
 d('lilac',x+5,35);d('lilac',x+8,35);r('purple',x+6,34,2,3);r('ice',x+6,34,1,2)
 d('lilac',x+7,36);d('sun',x+6,37)
end
return s

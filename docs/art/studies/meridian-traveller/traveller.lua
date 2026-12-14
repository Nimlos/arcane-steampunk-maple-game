-- Four arrival outfits, one traveller. Frames are alternatives, not a walk cycle.
local palette=require('palette')
for _,v in ipairs({
 {'ink','#21182f'},{'boot','#43263a'},{'hide','#874039'},{'red','#c35b39'},
 {'copper','#f39248'},{'sun','#ffdd8a'},{'milk','#fff1ce'},{'shade','#a76c63'},
 {'sand','#e8af83'},{'sail','#fcd598'},{'indigo','#292052'},{'iris','#433197'},
 {'blue','#6654cc'},{'lilac','#ac88ff'},{'purple','#b73aff'},{'ice','#ffd2ff'},
 {'sea','#235260'},{'aqua','#499592'},{'fog','#a2d8be'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=64,h=64,palette=palette}
for i,name in ipairs({'Sunset mantle','Viaduct courier','Glasswing','First crossing'}) do
 local beginner=i==4
 local mantle=i==1 or beginner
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
 -- Wind pulls the fabric away from the narrow shoulder line.
 if mantle then
  p('indigo',32,17,23,21,15,24,10,24,5,29,12,28,8,33,18,31,26,26)
  p('iris',31,17,22,22,12,25,7,28,15,26,10,32,20,29,26,24)
  p('blue',28,20,19,24,12,25,9,27,17,25)
  if beginner then
   -- Plain wool with a turned hem. Save the gold insignia for advancement.
   line('brass_l',10,24,15,24);line('sail',16,23,30,17)
   line('blue',11,31,18,29);line('lilac',18,29,21,28)
   line('indigo',15,27,19,26)
  else
   line('brass_l',10,24,15,24);line('sun',16,23,30,17)
   line('brass',11,32,18,30);line('sun',19,30,24,27)
   p('brass_l',16,27,20,25,17,28,14,29)
  end
 elseif i==2 then
  p('hide',32,17,24,15,18,16,12,14,17,18,25,18,30,20)
  line('red',14,15,19,17);line('copper',19,16,24,15)
  line('red',24,16,31,18)
  p('red',31,18,23,20,16,24,24,22)
  line('copper',19,22,25,20)
 else
  p('indigo',32,21,24,31,14,41,23,38,19,44,31,34)
  p('iris',30,25,25,31,17,39,26,35,21,42,30,34)
  line('lilac',16,40,25,30);line('brass_l',21,42,28,36)
 end
 c=s:cel('boots and stance',i)
 -- Front knee extends into a straight, weight-bearing shin.
 p('ink',31,28,35,28,39,40,41,53,44,54,44,55,38,55,37,42)
 line('pants',34,31,38,41);line('pants_d',33,32,37,41)
 line('boot',38,42,40,53);line('hide',38,46,39,52)
 line('brass',38,48,40,47);line('leather_l',41,53,43,54)
 -- Back foot rolls off the toe. Keep open space between the legs.
 p('ink',30,28,34,29,30,40,24,52,27,54,26,55,21,53,26,40)
 p('pants_d',31,30,33,31,29,40,27,41)
 line('pants',30,32,27,40)
 line('boot',28,42,23,51);line('hide',26,42,22,51)
 line('leather_l',26,42,28,43);line('brass',24,47,25,48)
 line('hide',22,52,25,54)
 c=s:cel('torso',i)
 p('ink',32,14,35,14,35,17,37,19,36,23,35,27,36,31,30,30,29,25,30,18)
 r('skin_d',33,15,2,3)
 p('sand',32,18,35,18,36,20,34,27,31,26)
 line('milk',35,19,35,22)
 local cloth=i==2 and 'sea' or (i==3 and 'shade' or 'indigo')
 p(cloth,30,18,32,18,33,26,30,31,28,33,30,25)
 if i==2 then
  p('sea',31,28,35,28,37,33,33,31,29,34)
  line('aqua',30,21,28,27);d('fog',30,20)
 elseif i==3 then
  p('sail',30,19,32,20,31,28,27,34,30,26)
  p('milk',34,28,35,29,37,34,34,32)
 end
 line('leather',31,18,35,25)
 r('ink',29,26,7,2);r('hide',30,26,5,1);d('sun',34,26)
 c=s:cel('head',i)
 if mantle then
  p('hair_d',32,11,28,9,23,12,26,12,22,15,28,13,27,15)
  line('red',24,12,28,10);line('copper',26,10,28,9)
  r('sun',30,11,1,2)
 elseif i==3 then
  p('indigo',33,10,30,12,27,18,31,16)
  line('blue',30,13,28,16)
 end
 -- Eight-pixel profile. Forehead, eye and chin each have one clear step.
 c:grid(31,8,{
  '..hrrh..',
  '.hcrrrh.',
  'hrrhhrrh',
  'hrhdslh.',
  'hhssseh.',
  '.hgdsss.',
  '..hgdsh.',
  '..hddh..'
 },{h='ink',r=i==3 and 'indigo' or 'hair',c=i==3 and 'blue' or 'copper',
 d='skin_d',g='hair_d',s='skin',l='skin_l',e='outline'})
 if i==2 then
  p('ink',29,11,32,8,36,8,38,10,41,11,32,11)
  line('aqua',31,9,35,8);line('brass',31,10,37,10)
 end
 c=s:cel('collar and arm',i)
 if beginner then
  -- A folded linen collar echoing Glasswing, kept below the jaw.
  p('ink',28,16,33,17,36,16,36,19,32,19,27,21,29,18)
  p('shade',29,17,34,18,35,17,34,19,28,20)
  line('milk',29,17,33,18);line('linen_l',28,19,32,18)
  d('sail',35,17)
 elseif i==3 then
  p('ink',26,14,33,17,36,17,37,20,33,19,26,22,28,18)
  p('shade',27,15,33,17,35,18,30,20,27,21,29,18)
  p('milk',27,15,32,17,34,18,28,20,30,18)
  line('sun',27,21,32,19)
 else
  p('ink',29,15,33,16,37,15,36,18,31,19,29,18)
  line(i==1 and 'blue' or 'copper',30,16,34,17)
  line(i==1 and 'iris' or 'red',31,18,36,16)
 end
 r('brass',33,18,2,2);d('sun',33,18)
 if beginner then d('lilac',34,18) end
 p('ink',31,19,33,20,33,25,39,30,38,32,36,31,30,26)
 line('linen_l',31,20,31,25);line('shade',32,21,32,25)
 line('sand',32,26,36,29);line('brass',35,29,36,28)
 d('skin_l',38,30);d('skin_d',38,31)
 c=s:cel('waylight',i)
 local x=i==2 and 24 or 27
 line('leather_l',30,24,x+1,28)
 r('ink',x,27,5,5);r('leather',x+1,28,3,3)
 line('leather_l',x,28,x+3,28);d('sun',x+2,29)
 local u=x+5
 r('ink',u-1,30,3,4);d('brass_l',u,29)
 r('purple',u,30,1,3);d('ice',u,31);d('lilac',u+1,32)
 d('sun',u,33)
end
return s

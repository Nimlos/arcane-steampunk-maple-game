-- Dewclaw: organic freshwater contact animal; left facing, native 64x64.
-- Fixed host anchor (32,56). Six-pose scuttle translates -2 px per pose.
local s=px.sprite{w=64,h=64,palette=require('palette')}
local curves=require('arcane.curves')
local function draw(f,b,lean,slosh,gait,hurt,dead)
 local c=s:cel('animal',f)
 local function poly(col,pts) c:poly(pts,col) end
 local function line(col,x,y,X,Y)c:line(x,y,X,Y,col)end
 local function limb(hx,hy,kx,ky,fx,fy,near)
  poly('outline',{{hx-1,hy-1},{hx+2,hy},{kx+2,ky},{fx+1,fy},{fx-1,fy},{kx-1,ky+1}})
  line(near and 'skin_d' or 'leather',hx,hy,kx,ky)
  line(near and 'leather_l' or 'leather_d',kx,ky,fx,fy-1)
 end
 -- Alternating tripods. Stance toes move +2 locally to cancel host -2.
 for near=0,1 do
  for j=0,2 do
   local base=23+j*11+near*2
   local phase=gait and ((gait-1+near*3)%6+1) or 2
   local dx=({-2,0,2,2,0,-2})[phase]
   local fy=({55,55,55,51,49,51})[phase]
   if not gait then dx=0;fy=55 end
   local fx=base+dx
   local kx=base+(j-1)*3+lean
   if dead>0 then fx=base;fy=55;kx=base+(j-1)*2 end
   local ky=50+b
   if gait and phase>3 then
    -- Fold outwards, leaving open windows beneath the shell.
    kx=kx+(j-1)*3;ky=47+b
   end
   limb(29+j*5+lean,46+b,kx,ky,fx,fy,near==1)
  end
 end
 local x=lean
 -- Low abdomen and uneven crescent shell: open sky remains above the cup.
 poly('outline',{{22+x,42+b},{26+x,38+b},{43+x,39+b},{49+x,44+b},{47+x,49+b},{39+x,52+b},{28+x,51+b},{22+x,47+b}})
 poly('leather_d',{{24+x,43+b},{30+x,40+b},{44+x,41+b},{47+x,45+b},{44+x,49+b},{30+x,50+b},{24+x,47+b}})
 local shell=curves.contour({
  {{25+x,34+b},{25+x,44+b},{39+x,48+b},{46+x,33+b}},
  {{46+x,33+b},{53+x,45+b},{46+x,50+b},{35+x,49+b}},
  {{35+x,49+b},{25+x,49+b},{20+x,42+b},{25+x,34+b}},
 },12)
 poly('outline',shell)
 poly('leather_l',{{25+x,37+b},{27+x,43+b},{33+x,46+b},{41+x,44+b},{46+x,37+b},{48+x,42+b},{46+x,46+b},{40+x,48+b},{31+x,47+b},{25+x,43+b},{24+x,40+b}})
 poly('skin_d',{{25+x,38+b},{28+x,44+b},{34+x,46+b},{31+x,46+b},{26+x,43+b}})
 line('skin_l',25+x,38+b,26+x,41+b)
 line('skin',27+x,43+b,31+x,45+b)
 line('leather_d',35+x,48+b,43+x,46+b)
 line('leather_d',44+x,42+b,46+x,43+b)
 line('skin_d',44+x,41+b,46+x,42+b)
 -- A heavy dark-purple droplet; short wet highlight, no atmospheric halo.
 local dx=35+x+slosh
 local dy=38+b+math.min(dead,2)
 if dead<2 then
  poly('outline',{{dx,dy-6},{dx+2,dy-3},{dx+4,dy},{dx+4,dy+3},{dx+2,dy+5},{dx-3,dy+5},{dx-5,dy+2},{dx-4,dy-1}})
  poly('coat_d',{{dx,dy-4},{dx+1,dy-1},{dx+3,dy+1},{dx+2,dy+4},{dx-2,dy+4},{dx-4,dy+2},{dx-3,dy}})
  poly('coat',{{dx,dy-3},{dx+1,dy},{dx+1,dy+2},{dx-3,dy+2},{dx-2,dy}})
  line('coat_l',dx-2,dy,dx-2,dy+2)
  line('rune_l',dx-2,dy-1,dx-1,dy-1)
  c:px(dx-2,dy,'linen_l'); c:px(dx,dy+3,'coat_l')
  line('coat_l',32+x,45+b,36+x,46+b)
 else
  -- The bead slumps into the shell before its light goes out.
  c:ellipse(35+x,43+b,4,2,'outline',true)
  c:ellipse(35+x,43+b,3,1,'coat_d',true)
  if dead==2 then line('coat_l',33+x,42+b,35+x,42+b) end
 end
 -- Peering eye stalk and small far pincer; front points left.
 line('outline',25+x,44+b,21+x,38+b)
 c:fill(19+x,37+b,4,4,'outline')
 if hurt or dead>0 then line('skin_d',19+x,39+b,21+x,39+b)
 else c:fill(19+x,38+b,2,2,'linen');c:px(19+x,38+b,'linen_l') end
 poly('outline',{{24+x,46+b},{19+x,44+b},{15+x,45+b},{14+x,48+b},{18+x,49+b},{22+x,48+b}})
 line('leather_l',16+x,46+b,20+x,46+b)
 -- Broad uneven crusher claw, with a transparent notch between its fingers.
 local cy=dead>0 and 1 or (hurt and -2 or 0)
 if gait then cy=({-1,-4,-2,1,3,1})[gait] end
 poly('outline',{{25+x,46+b},{20+x,45+b},{16+x,42+b+cy},{10+x,42+b+cy},{8+x,44+b+cy},{8+x,48+b+cy},{12+x,51+b+cy},{18+x,51+b+cy},{22+x,49+b}})
 poly('skin_d',{{10+x,44+b+cy},{15+x,43+b+cy},{19+x,46+b},{20+x,49+b},{13+x,50+b+cy},{10+x,48+b+cy}})
 line('skin',11+x,44+b+cy,15+x,44+b+cy)
 line('leather',13+x,49+b+cy,18+x,49+b+cy)
 c:fill(8+x,46+b+cy,5,1,nil)
 line('outline',9+x,45+b+cy,13+x,45+b+cy)
 line('outline',9+x,47+b+cy,12+x,47+b+cy)
 -- Short feeler, attached at the mouth, moves after the shell.
 line('outline',22+x,43+b,17+x,41+b)
 line('leather_l',17+x,41+b,14+x,40+b+slosh+(gait and ({0,-2,-1,1,2,1})[gait] or 0))
end
local f=0
local function pose(ms,b,x,slosh,gait,hurt,dead)
 f=f+1;draw(f,b,x,slosh,gait,hurt,dead or 0);s:duration(f,ms)
end
for _,v in ipairs({{0,0},{0,-1},{-1,-1},{-1,0},{-1,1},{0,1},{0,0},{0,0}}) do pose(150,v[1],0,v[2]) end
s:tag('Idle',1,8)
for i=1,6 do
 pose(70,({0,-2,-1,1,-1,0})[i],({-1,0,1,1,0,-1})[i],({0,1,1,0,-1,-1})[i],i)
end
s:tag('Walk',9,14)
pose(50,1,1,-1,nil,true)
pose(80,0,3,-2,nil,true)
pose(90,1,2,1,nil,true)
pose(100,0,1,1)
pose(160,0,0,0)
s:tag('Hurt',15,19)
pose(60,1,1,-1,nil,true)
pose(90,0,2,-2,nil,true)
pose(110,1,1,1,nil,true,1)
pose(140,2,0,1,nil,true,2)
pose(180,3,0,0,nil,true,3)
pose(700,3,0,0,nil,true,3)
s:tag('Defeat',20,25)
return s

-- Tough Dewclaw: original organic geometry, anchor (32,56), host-owned travel.
local s = px.sprite{w=64,h=64,palette=require('palette')}
local function draw(c,right,mode,phase)
  local recoil=mode=='hurt' or mode=='defeat'
  local top=recoil and 30 or (mode=='patrol' and 25 or 26)
  local dy=recoil and 1 or 0
  -- Raise the patrol belly edge to expose articulated legs below the crescent.
  local function belly(y) return mode=='patrol' and y-math.max(0,math.min(3,y-45)) or y end
  local function X(x) return right and 63-x or x end
  local function poly(p,col)
    local q={} for _,v in ipairs(p) do q[#q+1]={X(v[1]),v[2]} end c:poly(q,col)
  end
  local function line(x,y,a,b,col) c:line(X(x),y,X(a),b,col) end
  local function dot(x,y,col) c:px(X(x),y,col) end
  -- Alternating tripods behind the shell and tucked pincer.
  for group=0,1 do
    local k=((phase or 0)+group*4)%8
    local stance=k<4
    local shift=mode=='patrol' and (stance and math.floor(k*1.5+0.5)-2 or math.floor((7-k)*1.5+0.5)-2) or 0
    local lift=mode=='patrol' and not stance and ((k==4 or k==7) and 2 or 4) or 0
    for n=0,2 do
      local root=27+n*9
      local toe=26+n*9+shift+(group==1 and -2 or 0)
      local y=55-lift
      -- Exposed knee and angled shin; preserve the original contact samples.
      local knee=toe+(group==0 and (mode=='patrol' and 3 or 2) or -3)
      local ky=mode=='patrol' and (stance and 50 or y-3) or 52
      poly({{root-1,46},{root+1,47},{knee+1,ky},{toe+1,y-1},
            {toe+1,y},{toe-1,y},{knee-1,ky+1},{knee-1,ky-1}},'outline')
      line(root,48,knee,ky,group==0 and 'brass' or 'leather')
      line(knee,ky,toe,y-1,group==0 and 'brass_l' or 'leather_l')
    end
  end
  poly({{23,41+dy},{29,38+dy},{36,40+dy},{45,38+dy},{49,36+dy},{50,41+dy},{51,43+dy},{51,belly(46)+dy},{47,belly(49)+dy},{39,belly(51)+dy},{28,belly(50)+dy},{23,belly(47)+dy}},'outline')
  poly({{25,42+dy},{30,40+dy},{37,43+dy},{45,41+dy},{49,39+dy},{49,44+dy},{46,belly(47)+dy},{38,belly(49)+dy},{29,belly(48)+dy},{25,belly(46)+dy}},'leather')
  poly({{25,42+dy},{31,41+dy},{38,44+dy},{45,43+dy},{49,40+dy},{48,44+dy},{44,belly(46)+dy},{35,belly(46)+dy},{29,44+dy}},'leather_l')
  line(29,41+dy,36,43+dy,'brass'); line(37,belly(46)+dy,44,45+dy,'brass')
  line(30,belly(48)+dy,35,belly(49)+dy,'leather_d')
  line(28,45+dy,31,belly(46)+dy,'brass')
  line(39,belly(48)+dy,43,belly(47)+dy,'leather_d')
  -- Rounded violet belly, narrow neck and open hooked return.
  poly({{34,top+1},{36,top},{39,top},{41,top+2},{42,top+6},{44,top+9},{46,39+dy},{46,42+dy},{43,45+dy},{37,45+dy},{33,43+dy},{33,40+dy},{35,38+dy},{38,top+7},{39,top+4},{38,top+2},{36,top+2},{36,top+4},{34,top+3}},'outline')
  poly({{35,top+1},{38,top+1},{40,top+3},{40,top+6},{42,top+10},{44,39+dy},{44,42+dy},{41,44+dy},{37,43+dy},{35,41+dy},{36,39+dy},{39,top+7},{40,top+4},{38,top+1}},mode=='defeat' and 'coat_d' or 'coat')
  poly({{35,40+dy},{37,42+dy},{41,43+dy},{44,41+dy},{43,44+dy},{38,44+dy},{35,42+dy}},'coat_d')
  line(36,42+dy,38,43+dy,'coat_l')
  line(39,44+dy,42,44+dy,'coat')
  -- Redraw highlights on screen upper-left for each facing.
  if right then
    line(41,top+4,42,top+7,'coat_l')
    line(43,37+dy,44,40+dy,'coat_l'); line(42,42+dy,44,41+dy,'coat_l')
    line(39,top+2,40,top+4,'linen'); line(47,44+dy,49,42+dy,'brass_l')
  else
    line(38,top+7,36,38+dy,'coat_l')
    line(35,39+dy,37,36+dy,'coat_l'); line(35,40+dy,36,42+dy,'coat_l')
    line(35,top+1,38,top+1,'linen'); dot(35,top+2,'coat_l'); line(26,42+dy,30,42+dy,'brass_l')
  end
  for _,x in ipairs({21,28}) do
    poly({{x,43+dy},{x-1,38+dy},{x-2,37+dy},{x-2,34+dy},{x+1,33+dy},{x+3,35+dy},{x+2,38+dy},{x+3,41+dy}},'outline')
    line(x,38+dy,x+1,41+dy,'brass')
    if not recoil then
      dot(right and x+1 or x-1,35,'linen_l'); dot(right and x+1 or x-1,36,'brass_l')
    else line(x-1,36+dy,x+1,36+dy,'leather_l') end
  end
  line(29,40+dy,32,34+dy,'outline'); line(30,39+dy,32,35+dy,'brass_l')
  -- Left edge x12: six pixels inward from the B3 x6 extremity.
  poly({{25,44+dy},{23,42+dy},{18,41+dy},{14,43+dy},{12,46+dy},{16,46+dy},{18,44+dy},{21,45+dy},{22,48+dy},{20,51+dy},{16,51+dy},{15,49+dy},{12,49+dy},{13,52+dy},{17,54+dy},{22,54+dy},{26,51+dy},{27,47+dy}},'outline')
  poly({{24,45+dy},{21,43+dy},{17,43+dy},{15,44+dy},{18,44+dy},{21,46+dy},{23,48+dy},{21,52+dy},{17,52+dy},{14,50+dy},{15,52+dy},{18,53+dy},{22,52+dy},{25,49+dy}},'leather_l')
  line(16,43+dy,20,43+dy,right and 'brass' or 'brass_l')
  line(24,46+dy,25,48+dy,right and 'brass_l' or 'leather')
end
local frame=0
local function clip(name,right,keys,ticks)
  local first=frame+1 local elapsed=0
  for i,key in ipairs(keys) do
    frame=frame+1; draw(s:cel('creature',frame),right,key[1],key[2])
    local a=math.floor(elapsed*1000/60+0.5); elapsed=elapsed+ticks[i]
    s:duration(frame,math.floor(elapsed*1000/60+0.5)-a)
  end
  s:tag(name,first,frame)
end
for _,right in ipairs({false,true}) do
  local suffix=right and '_right' or '_left'
  clip('idle'..suffix,right,{{'idle'}},{24})
  local keys={} local ticks={} for p=0,7 do keys[#keys+1]={'patrol',p};ticks[#ticks+1]=2 end
  clip('patrol'..suffix,right,keys,ticks)
  clip('turn'..suffix,right,{{'idle'}},{45})
  clip('hurt'..suffix,right,{{'hurt'},{'hurt'},{'idle'}},{2,4,2})
  clip('defeat'..suffix,right,{{'hurt'},{'defeat'},{'defeat'}},{4,8,30})
end
return s

-- Spindrift above the fixed breaker. Stations follow the outer edge only.
local p={table.unpack((require("palette")))}
for i,v in ipairs({"#568ea9","#8ebccd","#b7e0e6","#e7f7f5","#fff1d2","#fffef8"}) do
  p[#p+1]={"salt"..i,v}
end
local s=px.sprite{w=352,h=128,palette=p}
local function rnd(x) return math.floor(.5+x) end
local sin=math.sin
local edge={
  {110,57,3},{103,54,6},{107,49,7},{112,44,7},{117,39,10},
  {125,32,8},{132,27,6},{142,21,9},{152,16,6},{163,11,5},
  {177,7,3},{186,6,3},{197,7,3},{209,9,4},{223,12,6},
  {237,17,5},{249,21,3},{262,26,6},{277,30,4},{290,34,2},
  {305,39,3},{320,43,2},{335,46,1},{348,47,1}
}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("salt",f):clear()
  local a=(f-1)*math.pi/6
  local function dab(x,y,w,h,t)
    x,y=rnd(x),rnd(y)
    if y<0 or x<0 or x>=352 then return end
    if w<.5 then c:px(x,y,"salt"..t)
    else c:ellipse(x,y,rnd(w),math.min(y,rnd(h)),"salt"..t,true) end
  end
  -- Submerged fringe, aerated core, then the sunlit edges.
  for layer=1,3 do
    for i=1,#edge-1 do
      local l,r=edge[i],edge[i+1]
      for j=0,9 do
        local u=j/10
        local x,y=l[1]+(r[1]-l[1])*u,l[2]+(r[2]-l[2])*u
        local q=i+u
        local h=(l[3]+(r[3]-l[3])*u)*(1+.15*sin(a+q*2))
        local k=sin(q*71)+.5*sin(q*17+a)
        local d=math.min(1,h/4)
        local b=x+sin(q*2+a)*d
        if layer==1 then
          dab(x,y,2*d,2*d,1)
          dab(b,y+2+k*d,1.8*d,d,k>.3 and 3 or 2)
          if k>.85 then dab(b-1,y+5*d,0,0,3) end
        elseif layer==2 then
          dab(b,y-h*.39,3*d,.63*h,k>.5 and 4 or 3)
          dab(b-1,y-h*.72+k,2*d,.36*h,4)
        else
          local yy=y-h+k*d
          dab(b,yy,2.2*d,1.7*d,k>.1 and 5 or 6)
          dab(b-1,yy-1,1*d,d,6)
          if k>.7 then dab(b+1,yy+3*d,d,2*d,6) end
          if i%2==0 then
            local t=((f+j*5+i)%12)/12
            local dx=(i<9 and -1 or 1)*(5+j%6)
            dab(x+t*dx,y-h+1-4*t*(1-t)*(4+j%7)+t*t*5,
              (j==4 or j==9) and 1 or 0,1,6)
          end
        end
      end
    end
  end
  -- Beads peeling from the falling lip.
  for j=1,19 do
    local t=((f+5*j)%12)/12
    local x=101+j%10-(j%8+3)*t
    local y=52+17*t*t+4*sin(j)
    dab(x,y,t<.5 and 1 or 0,1,j%3==0 and 5 or 4)
  end
end
s:tag("Loop",1,12)
return s

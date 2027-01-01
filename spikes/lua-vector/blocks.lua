-- Keep the placement and hash of the masonry, simplify the pixel noise to
-- cut facets and replace the sampled circular distance field with SVG arcs.
local function block(x,y,w,h,tone)
  local k=hash(x,y)
  c:fill(x,y,w,h,"deep")
  if w<3 or h<3 then return end
  c:fill(x+1,y+1,w-2,h-2,stone[tone-1])
  c:poly({{x+1,y+1},{x+w-2,y+1},{x+w-3,y+h-3},{x+2,y+h-2}},stone[tone])
  c:path({{x+1,y+h-3},{x+1,y+1},{x+w-3,y+1}},stone[math.min(9,tone+2)])
  if k%3==0 and h>8 then c:path({{x+w/2,y},{x+w/2+2,y+3},{x+w/2,y+5}},'seam') end
end
local function vault(x,y,r,width,n,main)
  local a=main and -.41 or 0
  local b=pi-a
  local function point(t,d) return x+d*cos(t),y-d*sin(t) end
  local function rim(offset,w,col)
    local d=r+offset
    local u,v=point(a,d)
    local j,k=point(b,d)
    c:draw(string.format('M%.2f %.2fA%g %g 0 %d 0 %.2f %.2f',u,v,d,d,main and 1 or 0,j,k),col,w)
  end
  for j=0,79 do
    local t,f=a+(b-a)*j/80,a+(b-a)*(j+1)/80
    c:poly({{point(t,r)},{point(t,r+width)},{point(f,r+width)},{point(f,r)}}, "deep")
  end
  for i=-3,n+2 do
    local t=math.max(a,(i+.055)*pi/n)
    local f=math.min(b,(i+.975)*pi/n)
    if t<f then
      local function wedge(l,h,col)
        local p={}
        for j=0,4 do p[#p+1]={point(t+(f-t)*j/4,r+l)} end
        for j=4,0,-1 do p[#p+1]={point(t+(f-t)*j/4,r+h)} end
        c:poly(p,col)
      end
      local k=hash(i,x)
      wedge(1,width-1,stone[4+k%2])
      wedge(1,7,stone[2+k%2])
      if main then
        wedge(10,17,stone[5+k%2])
        wedge(22,37,stone[4+k%2])
      end
      c:path({{point(f,r+7)},{point(f,r+width-2)}},i>n/2 and 'sun' or 'chalk')
      c:path({{point(t,r+2)},{point(t,r+width)}},'deep')
    end
  end
  rim(4,1,"slate")
  rim(6,1,"chalk")
  rim(width-2,2,"sun")
  if main then
    rim(9,1,"deep")
    rim(11,1,"chalk")
    rim(19,4,"deep")
    rim(19,2,"amber")
    rim(20,1,"gold")
    rim(38,1,"chalk")
  end
end

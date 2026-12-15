-- Joint and cloth helpers for native-scale side views.
local M = {}
local function round(x) return math.floor(x+0.5) end

-- One-based loop pose. Sample successively later responses down a strip of cloth.
function M.folds(samples, frame)
  local n = #samples
  assert(n > 0, 'expected cloth samples')
  return samples[(frame-2)%n+1], samples[(frame-3)%n+1], samples[(frame-4)%n+1]
end

-- Positive when the knee is forward of the hip-ankle line in a right-facing stance.
function M.bend(hx, hy, key)
  local ax,ay,kx,ky=table.unpack(key)
  return (kx-hx)*(ay-hy)-(ax-hx)*(ky-hy)
end

-- First Crossing trouser and boot cut. Override individual palette keys via colours.
function M.leg(c, near, hx, hy, key, floor, colours)
  local ax,ay,kx,ky,roll=table.unpack(key)
  local function colour(name) return colours and colours[name] or name end
  local function line(name,x,y,u,v) c:line(x,y,u,v,colour(name)) end
  local function p(name,...)
    local xy,pts={...},{}
    for j=1,#xy,2 do pts[#pts+1]={xy[j],xy[j+1]} end
    c:poly(pts,colour(name))
  end
  p('ink',hx-2,hy-1,hx+2,hy,kx+2,ky,ax+1,ay+1,ax-2,ay+1,kx-2,ky)
  p(near and 'pants' or 'pants_d',hx-1,hy,hx+1,hy,kx+1,ky,kx-1,ky)
  line(near and 'pants' or 'pants_d',kx,ky,ax,ay)
  -- A single lit seam, with the far leg held in shadow for depth.
  if near then line('pants_l',hx-1,hy+2,kx-1,ky-1) end
  local bx=round(kx+(ax-kx)*0.25)
  local by=round(ky+(ay-ky)*0.25)
  p('ink',bx-2,by,bx+1,by,ax+1,ay+2,ax-2,ay+2)
  line(near and 'hide' or 'boot',bx-1,by+1,ax-1,ay)
  line('boot',bx,by+1,ax,ay+1)
  line(near and 'leather_l' or 'leather_d',bx-1,by,bx+1,by)
  local strapx=round(bx+(ax-bx)*0.6)
  local strapy=round(by+(ay-by)*0.6)
  line(near and 'brass' or 'leather',strapx-1,strapy,strapx,strapy)
  local heel=ay+3
  local toe=ay+3
  if roll=='hang' then
   p('ink',ax-2,ay,ax+1,ay,ax+2,ay+6,ax,ay+6,ax-2,ay+2)
   line(near and 'hide' or 'boot',ax-1,ay+1,ax+1,ay+5)
   line(near and 'leather_l' or 'leather_d',ax,ay+3,ax+1,ay+4)
   return
  end
  if roll=='heel' then toe=floor-3
  elseif roll=='toe1' then toe=floor-1
  elseif roll=='toe2' then toe=floor-1; heel=ay+2
  elseif roll=='push' then heel=ay+1; toe=floor-1
  elseif roll=='trail' then heel=ay+1; toe=ay+6
  elseif roll=='skim' then heel=ay+2; toe=ay+5
  elseif roll=='reach' then toe=ay+1 end
  if roll=='push' or roll=='trail' or roll=='skim' then
   -- Keep the toe low as the heel peels away from the floor.
   p('ink',ax-2,ay,ax+1,ay,ax+4,toe-2,ax+4,toe,ax+3,toe,ax-2,heel)
   line(near and 'hide' or 'boot',ax,ay+1,ax+3,toe-1)
   line(near and 'leather_l' or 'leather_d',ax+2,toe-3,ax+3,toe-2)
   return
  end
  p('ink',ax-2,ay,ax,ay,ax+1,toe-2,ax+3,toe-1,ax+4,toe,ax+1,toe,ax-2,heel)
  line(near and 'hide' or 'boot',ax-1,ay+1,ax+1,toe-1)
  line(near and 'leather_l' or 'leather_d',ax+1,toe-1,ax+2,toe-1)
end

return M

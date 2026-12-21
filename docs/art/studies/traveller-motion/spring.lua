-- Traveller, right-facing at 1x. A springy ground run in a 64x64 cell.
-- Each sample is one pixel of travel. Both steps share a ground at y56.
local palette = require("palette")
for _, entry in ipairs({
  {"ink","#21182f"}, {"boot","#43263a"}, {"hide","#874039"},
  {"copper","#f39248"}, {"sun","#ffdd8a"}, {"milk","#fff1ce"},
  {"shade","#a76c63"}, {"sand","#e8af83"}, {"sail","#fcd598"},
  {"indigo","#292052"}, {"iris","#433197"}, {"blue","#6654cc"},
  {"lilac","#ac88ff"}, {"purple","#b73aff"},
}) do palette[#palette+1] = entry end
local s = px.sprite{w=64, h=64, palette=palette}
local function round(x) return math.floor(x+0.5) end
local function mix(a,b,t) return a+(b-a)*t end

-- Curves pass through the drawn joint positions. Tangents span the keys on
-- either side, wrapping continuously through the heel strike at distance 0.
local function track(keys, distance)
  local n = #keys
  local t = distance/72*n
  local k = math.floor(t)
  local a,b,c,d = keys[(k-1)%n+1],keys[k%n+1],keys[(k+1)%n+1],keys[(k+2)%n+1]
  t = t-k
  local values = {}
  for i,v in ipairs(b) do
    local u,w = (c[i]-a[i])/2, (d[i]-v)/2
    values[i] = v + t*(u + t*(3*(c[i]-v)-2*u-w + t*(2*(v-c[i])+u+w)))
  end
  return table.unpack(values)
end

-- One leg, every 3 px. Knee drives first, heel folds up to clear the
-- passing shin, then the boot opens ahead of the knee and sweeps back.
-- Knee x/y and ankle x/y. The stance boot is pinned separately below.
local legs = {
  {40,40,40,52}, {40,41,37,52}, {39,42,34,52}, {38,42,31,52},
  {36,42,28,51}, {33,41,25,50}, {29,40,22,48}, {27,39,19,46},
  {26,38,16,43}, {26,38,15,40}, {27,38,16,38}, {29,39,18,37},
  {32,41,21,37}, {35,42,24,38}, {38,42,27,40}, {40,41,29,42},
  {42,39,32,44}, {43,36,35,45}, {44,34,38,44}, {44,33,41,43},
  {44,32,44,43}, {44,33,46,44}, {43,35,46,46}, {41,38,43,49},
}
-- Elbow and fist relative to the shoulder. At full reach the forearm
-- folds up. The wrist trails the elbow on the way back past the belt.
local arms = {
  {-9,3,-6,10}, {-8,5,-4,11}, {-5,7,1,11}, {0,8,7,7},
  {4,7,10,3}, {6,5,10,0}, {6,5,10,-1}, {5,6,10,1},
  {2,8,8,4}, {-3,8,3,9}, {-7,6,-2,11}, {-8,4,-4,10},
}
-- Hips, shoulders, crown, forward lean. Two landings per stride. The head
-- trails the compression of the knees and travels a smaller vertical arc.
local body = {
  {29.5,20,8,4}, {31.7,21.5,9,5}, {31,22,10,5},
  {29,20,9,4}, {27.6,19,7.5,4}, {27.8,18.8,7,4},
}

-- Boot stamps at the ankle. Peel the heel off the floor while staying
-- on the same toe, then point it down and back under the thigh.
local flat = {".hhb...",".bhhlh.","bbbbbbb"}
local roll = {".hhb...",".bhhh..","..bblh.","....bbb"}
local lift = {".hhb...",".bhhb..","..bhh..","...blh.",".....bb"}
local push = {".hhb...",".bhhb..","..bhh..","...bhh.","....blh",".....bb"}
local trail = {".hhb...",".bhhb..","..bhb..","...bhl.","....bh.","....bb."}
local point = {".hhb...",".bhb...","..bhb..","..bhl..","...bh..","...bb.."}
local kick = {".hhb...",".hhb...",".lhb...",".hb....",".hb....",".bb...."}
local reach = {".hhb.ll",".bhhhhb",".bbbb.."}
local function boot(t)
  if t < 10 then return flat end
  if t < 14 then return roll end
  if t < 17 then return lift end
  if t < 22 then return push end
  if t < 26 then return trail end
  if t < 31 then return point end
  if t < 44 then return kick end
  if t < 49 then return point end
  if t < 52 then return trail end
  if t < 55 then return push end
  if t < 59 then return lift end
  if t < 62 then return roll end
  if t < 64 then return flat end
  if t < 71 then return reach end
  return flat
end

-- Fill a tapered segment perpendicular to the joint line, so even a
-- horizontal shin keeps its volume. The outline is added after the bend.
local function limb(c,x,y,u,v,r1,r2,col)
  local length = math.sqrt((u-x)^2+(v-y)^2)
  local nx,ny = (y-v)/length,(u-x)/length
  c:poly({{round(x+nx*r1),round(y+ny*r1)},{round(u+nx*r2),round(v+ny*r2)},
          {round(u-nx*r2),round(v-ny*r2)},{round(x-nx*r1),round(y-ny*r1)}},col)
end

local function leg(c,t,near,hip,start)
  local hx = near and 33 or 31
  local kx,ky,ax,ay = track(legs,t)
  local stamp = boot(t)
  if not near and start > 0 then
    -- Bring the trailing boot up from a low push instead of snapping
    -- straight from the standing pose to the high heel of the loop.
    kx,ky = mix(kx,32,start),mix(ky,41,start)
    ax,ay = mix(ax,27,start),mix(ay,49,start)
    if start > 0.6 then stamp = push end
  end
  if t < 20 then
    ax,ay = 40-t,55-#stamp
  else
    ay = math.min(ay,54-#stamp)
  end
  kx,ky,ax,ay = round(kx),round(ky),round(ax),round(ay)
  assert((kx-hx)*(ay-hip) >= (ax-hx)*(ky-hip), "knee at "..t)
  limb(c,hx,hip,kx,ky,1.45,0.9,near and "pants" or "pants_d")
  if near then
    c:line(hx-1,hip+1,kx-1,ky-1,"pants_l")
  end
  local bx,by = round(mix(kx,ax,0.23)), round(mix(ky,ay,0.23))
  c:line(kx,ky,bx,by,"pants_d")
  limb(c,bx,by,ax,ay,1,0.78,near and "boot" or "hair_d")
  c:line(bx-1,by,ax-1,ay,near and "hide" or "boot")
  c:line(bx-1,by,bx,by,near and "leather_l" or "leather")
  c:px(round(mix(bx,ax,0.65))-1,round(mix(by,ay,0.65)),near and "brass" or "leather")
  c:grid(ax-2,ay,stamp,near and {b="boot",h="hide",l="leather_l"}
                                or {b="hair_d",h="boot",l="leather"})
  c:outline("ink")
end

local function arm(c,t,near,sx,sy,start)
  local ex,ey,wx,wy = track(arms,t+3)
  ex,ey = mix(ex,-1,start),mix(ey,7,start)
  wx,wy = mix(wx,2,start),mix(wy,11,start)
  ex,ey,wx,wy = sx+round(ex),sy+round(ey),sx+round(wx),sy+round(wy)
  limb(c,sx,sy,ex,ey,1.1,0.8,near and "shade" or "boot")
  c:line(sx,sy,ex,ey,near and "linen_l" or "linen_d")
  limb(c,ex,ey,wx,wy,0.8,0.6,"boot")
  c:line(ex,ey,wx,wy,near and "leather_l" or "hide")
  local cx,cy = round(mix(ex,wx,0.68)),round(mix(ey,wy,0.68))
  c:px(cx,cy,near and "brass_l" or "brass")
  c:fill(wx,wy,2,2,near and "sand" or "skin_d")
  c:px(wx,wy,near and "milk" or "skin_l")
  c:outline("ink")
end

-- Upper and lower folds of the indigo mantle. The gold edging and the
-- violet lining follow the same curve as it runs out to the split hem.
local function mantle(c,x,y,t,start,land,turn)
  local function wave(delay) return math.sin((t-delay)*math.pi/18) end
  local a = 19+round(1.6*wave(4)+2*start-2*land)
  local b = 22+round(2.3*wave(10)+4*start-9*land)
  local u = 9+round(1.4*wave(20)+8*start+3*land)
  local v = 25+round(3*wave(19)+math.sin(t*math.pi/36)+8*start-17*land)
  local curl = round(1.5*wave(24))
  -- The hem is still travelling in the old direction when the body
  -- pivots. Gather at the back, then let the bottom corner fly free.
  local j,k = 28,20
  if turn == 1 then
    j,a,k,b,u,v,curl = 37,y+1,42,y+3,50,y+5,1
  elseif turn == 2 then
    j,a,k,b,u,v,curl = 31,y+1,27,y+4,22,y+12,1
  elseif turn == 3 then
    j,a,k,b,u,v,curl = 28,y,22,y+3,14,y+9,1
  end
  local dir = turn == 1 and -1 or 1
  local function tip(dx,dy) return {u+dx*dir,v+dy} end
  c:poly({{x,y-3},{j,a},{k,b},tip(5,-2),tip(-2,curl),
          tip(6,0),tip(-1,5+curl),{k-dir,b+7},{j-2*dir,a+8},{x,y+3}},"indigo")
  c:poly({{x-1,y-2},{j,a+1},{k-dir,b+1},tip(5,-1),tip(8,0),
          tip(3,3+curl),{k-dir,b+5},{j-2*dir,a+6}},"iris")
  c:path({{x-2,y-3},{j,a},{k,b},tip(5,-2)},"sail")
  c:path({{j+dir,a+2},{k-dir,b+2},tip(4,-1),tip(0,curl)},"blue")
  c:path({{j-2*dir,a+5},{k-2*dir,b+5},tip(3,3+curl)},"blue")
  c:line(k+dir,b+4,k-2*dir,b+5,"lilac")
  c:outline("ink")
end

local function face(c,x,y,t,turn)
  local endY = 12+round(2.2*math.sin((t-11)*math.pi/18))
  local tie = y+2+round(math.sin((t-4)*math.pi/18))
  -- Hair follows the turn closer to the neck than the heavy mantle.
  if turn then
    endY,tie = y+8-turn,y+3
  end
  c:poly({{x+1,y+4},{x-4,tie-1},{x-8,endY-1},{x-11,endY+1},
          {x-6,endY+1},{x-10,endY+3},{x-3,tie+3},{x-1,y+4}},"hair_d")
  c:path({{x-2,tie+1},{x-5,tie},{x-9,endY+1}},"hair_l")
  c:line(x-4,tie,x-6,tie+1,"copper")
  c:fill(x-1,y+2,1,2,"sun")
  -- The First Crossing eight-pixel profile is the identity reference.
  c:grid(x,y,{
    '..hrrh..','.hcrrrh.','hrrhhrrh','hrhdslh.',
    'hhssseh.','.hgdsss.','..hgdsh.','..hddh..',
  },{h="ink",r="hair",c="copper",d="skin_d",g="hair_d",s="skin",l="skin_l",e="outline"})
end

local f = 0
local function draw(t,clip,turn)
  f = f+1
  local start = clip == "Launch" and (1-t/18)^2 or 0
  local land = clip == "Recover" and (1-t/18) or 0
  local function layer(name) return s:cel(name,f) end
  local hip,sy,top,lean = track(body,t*2)
  lean = mix(lean,1,start)
  hip,sy,top = hip+2*land,sy+2*land,top+2*land
  if turn then
    lean = lean-(4-turn)
    hip,sy,top = hip+1,sy+1,top+1
  end
  hip,sy,top = round(hip),round(sy),round(top)
  local sx = 32+round(lean)
  local twist = round(math.cos((t+4)*math.pi/36))
  arm(layer("far arm"),(t+36)%72,false,sx+1+twist,sy,start)
  mantle(layer("mantle"),sx,sy,t,start,land,turn)
  leg(layer("far leg"),(t+36)%72,false,hip,start)
  leg(layer("near leg"),t,true,hip,start)

  local c = layer("torso")
  c:poly({{sx,top+6},{sx+2,top+6},{sx+3,sy},{35,hip-3},
          {35,hip+1},{29,hip},{sx-4,sy}},"ink")
  c:fill(sx,top+7,2,3,"skin_d")
  c:poly({{sx-2,sy},{sx+2,sy-1},{34,hip-4},{31,hip-4}},"sand")
  c:line(sx+2,sy,sx,sy+3,"milk")
  c:poly({{sx-3,sy-1},{sx-1,sy},{31,hip-3},{29,hip+1},{27,hip+2},{29,hip-2}},"indigo")
  c:line(sx-3,sy,29,hip-2,"iris")
  c:line(sx-2,sy,35,hip-4,"leather")
  c:line(sx-1,sy+1,34,hip-4,"brass")
  c:fill(29,hip-3,7,1,"hide")
  c:px(34,hip-3,"sun")
  face(layer("head"),sx,top,t,turn)

  local bag = round(29.5+1.6*math.sin((t-3)*math.pi/18))
  c = layer("bag and vial")
  c:line(sx-3,sy+1,28,bag,"leather_l")
  c:grid(27,bag-2,{"iiiii..","illli..","ihshig.","ihhhivi","iiiiivi","....izi","....isi"},
    {i="ink",l="leather_l",h="leather",s="sun",g="brass_l",v="purple",z="lilac"})
  arm(layer("near arm"),t,true,sx-2-twist,sy,start)
  c = layer("collar")
  c:grid(sx-6,sy-4,{"iii.....ii",".immlliimi",".ilmmmgvi.","illhiibi..","ii........"},
    {i="ink",m="milk",l="linen_l",b="brass",h="shade",g="sun",v="lilac"})
  -- Distribute fractional milliseconds for the study player only.
  s:duration(f,round((t+1)*1000/150)-round(t*1000/150))
end

-- Each turn tag spans a stride. The host samples the current distance
-- in one tag per two ticks through the reversal.
local function clip(name,length,turn)
  local first = f+1
  for t=0,length-1 do draw(t,name,turn) end
  s:tag(name,first,f)
end
clip("Run",72)
clip("Launch",18)
clip("Recover",18)
for stage=1,3 do clip("Turn"..stage,72,stage) end
return s

-- Fern Pools, over current at (0,312), under the rocks and their wakes.
-- Caelbridge's ripples, concentrated into broken columns of reflected light.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"sky1","#87d9ff2a"},{"sky2","#77d6ff87"},{"sky3","#a2f6ffdf"},
  {"sky4","#efffff"},{"leaf1","#faff8531"},{"leaf2","#ffdf6474"},
  {"leaf3","#fff88df2"},{"leaf4","#ffffdf"},{"rose1","#ffae7228"},
  {"rose2","#ffad7877"},{"rose3","#ffda9eee"},{"rose4","#fff4dc"}
}) do p[#p+1]=v end
local s=px.sprite{w=640,h=48,frames=1,palette=p}
local function round(x) return math.floor(x+.5) end

-- Centre, top/bottom row, colour, half-width, offset, maximum intensity.
local paths={
  {129,6,26,"sky",4,9,2},{176,5,47,"leaf",10,0,4},
  {230,7,23,"rose",4,1,3},{257,6,32,"leaf",7,4,3},
  {320,9,22,"leaf",6,2,2},{339,15,46,"sky",6,11,3},
  {396,17,45,"rose",5,0,4},{419,4,47,"sky",11,7,4},
  {463,12,42,"sky",4,4,2},{503,5,21,"leaf",6,9,3}
}
-- Brightest crests, with a thin flash at the peak of the swell.
local crests={
  {173,12,4,5,"leaf"},{178,18,8,7,"leaf"},{174,23,11,9,"leaf"},
  {181,29,1,8,"leaf"},{175,34,6,6,"leaf"},{184,42,10,5,"leaf"},
  {258,16,2,5,"leaf"},{230,14,9,3,"rose"},{396,27,6,5,"rose"},
  {399,34,0,4,"rose"},{418,7,10,5,"sky"},{422,14,2,6,"sky"},
  {415,20,7,8,"sky"},{427,27,11,6,"sky"},{414,33,3,7,"sky"},
  {420,41,8,9,"sky"},{314,36,0,3,"sky"},{474,22,5,3,"sky"},
  {537,12,7,3,"sky"},{118,9,2,3,"sky"},{203,22,5,3,"sky"}
}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("glitter",f):clear()
  local function wave(offset) return math.sin(math.pi*(f-1+offset)/6) end
  -- Soft points of sky between the columns.
  for i=1,187 do
    local x=69+(i*137)%502
    local y=4+(i*37+i*i%31)%44
    local h=wave(i*5+x)
    local w=round((1+h)*(1+i%4)*.68)
    x=x+round(2*wave(i*5+x-3))
    if w>0 then
      c:fill(x,y,w,1,h>.65 and "sky2" or "sky1")
      if h>.92 then c:px(x+w+2,y,"sky3") end
    end
  end
  for _,v in ipairs(paths) do
    local x,top,bottom,hue,r,phase,level=table.unpack(v)
    for y=top,bottom do
      local k=(y*y*17+y*11+x*13)%43
      local a=wave(phase-y+k%4)
      local u=x+round(r*((k%9-4)*.13+.28*wave(phase-y-3)))
      local w=round(r*(.38+k%7*.1+a*.23))
      c:fill(u-w,y,2*w+1,1,hue.."1")
      if k%4>1 or (k%4==1 and level==4) then
        local m=round(w*(.48+a*.32))
        c:fill(u-m,y,2*m+1,1,hue.."2")
        if a>.3 and level>2 then
          c:fill(u-m//2,y,1+m//2,1,hue.."3")
        end
        c:fill(u+w+3,y,1+k%3,1,hue.."2")
      end
    end
  end
  for _,v in ipairs(crests) do
    local x,y,peak,r,hue=table.unpack(v)
    local t=(f-1-peak+6)%12-6
    if math.abs(t)<4 then
      local light=math.cos(math.pi*t/8)^2
      local w=round(light*r)
      local u=x+t
      c:fill(u-w-2,y,2*w+5,1,hue.."2")
      c:fill(u-w,y,2*w+1,1,hue.."3")
      if light>.7 then
        c:fill(u-w//2,y,1+w,1,hue.."4")
        c:px(u-w-4,y,hue.."3")
        if t==0 and r>=5 then
          c:line(u-1,y-1,u-1,y+1,hue.."4")
          c:px(u-1,y-2,hue.."3")
        end
      end
    end
  end
end
return s

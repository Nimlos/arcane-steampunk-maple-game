-- Lantern Fen, 285 x 192, side elevation. Two living sheaves woven together
-- behind the path. Blue-hour greens and brass match the seed lanterns.
local palette = {table.unpack((require("palette")))}
local function ramp(name, colours)
  for i,hex in ipairs(colours) do palette[#palette+1] = {name..i, "#"..hex} end
end
ramp("leaf",{"142538","173538","25473a","375c3e","577744","809444","acb74e","dedb74"})
ramp("tie",{"463140","704127","a06327","d18d34","f2ba4a","ffdc7f","fff3bd"})
ramp("silk",{"91635e","c18b64","e3ac72","f8ce87","ffe8ae"})
local s=px.sprite{w=285,h=192,palette=palette}
local c=s:layer("structures")
local sin,cos,pi=math.sin,math.cos,math.pi
local function round(x) return math.floor(x+.5) end
local function shade(name,n,m) return name..math.max(1,math.min(round(n),m)) end
local function curve(t,q)
  local u=1-t
  local function at(j)
    return u^3*q[j]+3*u*u*t*q[j+2]+3*u*t*t*q[j+4]+t^3*q[j+6]
  end
  return at(1),at(2)
end

-- Sweep a folded blade along a cubic. A narrow, bright ridge travels
-- between the waxy upper face and its cooler, turned-under edge.
local function blade(q,root,tip,light)
  local last={}
  for i=0,240 do
    local t=i/240
    local x,y=curve(t,q)
    local a,b=curve(t+.001,q)
    local length=math.sqrt((x-a)^2+(y-b)^2)
    local nx,ny=(b-y)/length,(x-a)/length
    local radius=root*(1-t)+tip*t
    if tip==0 then radius=radius*(.54+sin(pi*t)^.8) end
    for j=-10,10 do
      local f=j/10
      local v=light-f*(nx+ny)*1.3+.68*sin(t*5+root)+.28*sin(t*14+f*3)
      if j==-10 or j==10 then v=1
      elseif j>=2 and j<=4 then v=v+1.65
      elseif j==-4 then v=v-.9 end
      if radius<1.4 then v=light-.7 end
      local px,py=round(x+f*radius*nx),round(y+f*radius*ny)
      if last[j] then c:line(last[j][1],last[j][2],px,py,shade("leaf",v,8)) end
      last[j]={px,py}
    end
  end
end

-- Dry, nodding seed heads. Each spikelet hangs below a fine curved stalk.
local function plume(q,count,length)
  local x,y=curve(0,q)
  for i=1,120 do
    local a,b=curve(i/120,q)
    c:line(x,y,a,b,i<57 and "leaf4" or "silk3")
    x,y=a,b
  end
  for i=count,1,-1 do
    local t=i/count
    local a,b=curve(.49+.51*t,q)
    local h=length*(1.12-.46*t+.16*sin(4*i))
    local d=h*(.68+.24*sin(i))
    local k=i%3==0 and 1 or 0
    c:line(a,b,a-d*.6,b+h*.4,"silk2")
    c:line(a-d*.6,b+h*.4,a-d,b+h,"silk"..(2+k))
    c:line(a,b-1,a-d*.6,b+h*.4-1,"silk"..(4+k))
    c:line(a-d*.6,b+h*.4-1,a-d,b+h-2,"silk"..(3+k))
  end
end

-- Loose stems behind the two feet and the windblown fan at the right shoulder.
blade({42,191,41,134,25,129,20,115},4,0,3)
blade({55,191,23,148,72,132,42,99},5,0,3)
blade({39,191,47,158,24,147,10,151},5,0,3)
blade({74,191,76,154,94,152,104,135},6,0,3)
blade({233,191,229,144,210,136,208,92},4,0,3)
blade({237,191,209,152,197,158,184,158},6,0,3)
blade({257,191,250,124,282,82,272,52},6,0,3)
blade({263,191,256,134,278,123,282,111},5,0,4)
blade({228,106,261,64,255,41,240,23},5,0,4)
blade({230,104,228,60,184,32,151,64},5,0,4)
blade({224,100,215,75,211,65,188,60},4,0,4)
blade({236,113,250,60,280,79,283,99},6,0,4)
plume({243,90,244,27,229,15,211,5},10,9)
plume({229,98,220,53,185,20,155,40},13,8)
plume({248,97,273,32,251,26,232,18},8,7)
plume({161,81,136,50,123,31,104,43},10,7)
plume({131,78,94,66,59,57,38,77},13,8)
plume({151,76,116,76,85,54,67,81},10,7)

-- Three canes from each root. The inner strands lift and cross before the
-- shoulders, then tuck under the opposite bundle at the crown.
blade({73,191,52,111,97,75,161,83},7,5,3)
blade({240,191,245,122,218,87,151,81},6,6,3)
blade({53,191,49,135,80,74,164,76},6,4,4)
blade({259,191,268,113,219,71,150,76},6,5,4)
blade({59,191,80,129,45,92,155,75},5,4,4)
blade({249,191,236,132,255,93,154,77},5,4,4)
blade({84,191,59,125,110,80,160,79},4,3,4)
blade({233,191,256,129,197,76,157,83},5,3,4)
blade({66,191,50,121,92,67,159,79},5,4,5)
blade({255,191,252,116,223,86,157,78},5,4,5)
blade({84,109,60,86,29,100,24,128},4,0,5)
blade({88,106,63,131,39,119,38,166},4,0,4)
blade({161,77,129,78,96,55,66,99},5,0,5)
blade({159,81,104,59,71,91,57,134},3,0,5)
blade({158,80,193,58,224,73,226,101},5,0,5)
blade({164,81,197,79,189,104,202,112},4,0,4)
blade({228,105,202,90,199,88,186,97},3,0,4)
blade({246,149,265,117,261,107,277,104},4,0,4)
blade({63,191,50,164,38,152,27,157},4,0,4)
blade({75,191,79,165,83,166,96,155},4,0,4)
blade({249,191,230,167,225,172,221,148},4,0,4)
blade({257,191,261,175,275,156,282,160},5,0,4)

-- Rolled brass hoops. Sample in local coordinates to keep the fine lips
-- continuous even where the diagonal straps turn along the bend.
local function hoop(x,y,angle,r)
  local dx,dy=cos(angle),sin(angle)
  for j=-r-5,r+5 do
    for i=-r-5,r+5 do
      local u,v=i*dx+j*dy,j*dx-i*dy
      local row=round(v+1.5*(1-(u/r)^2))
      local edge=math.abs(row)
      if edge<=6 and math.abs(u)<=r+(edge>=4 and 1 or 0) then
        local value=4.2+1.4*cos(3*u/r+.85)+.68*sin(8*u/r)-row*.13
        if edge==6 or edge==3 or math.abs(u)>=r-.6 then value=1
        elseif row==-5 or row==4 then value=value+1.6
        elseif row==-4 or row==-2 or row==5 then value=value-1.6 end
        c:px(x+i,y+j,shade("tie",value,7))
      end
    end
  end
  for _,u in ipairs({4-r,r-4}) do
    c:grid(round(x+u*dx)-2,round(y+u*dy)-3,
      {".aaa.","adfca","aecba","acbba",".aaa."},
      {a="tie1",b="tie2",c="tie3",d="tie5",e="tie4",f="tie7"})
  end
end
hoop(84,105,.65,13)
hoop(159,79,1.72,11)
hoop(227,105,-.75,13)
hoop(247,148,-.16,15)
return s

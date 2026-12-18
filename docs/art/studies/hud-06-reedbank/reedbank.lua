-- Reedbank. 640 x 360 side elevation for the HUD study, in high summer.
local palette = {table.unpack((require("palette")))}
local function ramp(hex)
    local r = {}
    for h in hex:gmatch("%x+") do
        table.insert(palette,{h,"#"..h})
        table.insert(r,h)
    end
    return r
end
local air = ramp("5383eb 598ff6 6097fa 69a0ff 75aaff 84afff 93baff a1c5ff b7ceff c8d7ff")
local halo = ramp("83adff 99b6ff b6bcff d8c5fa f7d2df ffe4bc fff4c3 fffff0")
local cloud = ramp("98b4fd b1c4ff c6d1ff dccfff f5daef ffeadf fff9e7")
local range = {
    ramp("829ff1 90a7f9 a4bcff bddaff e3e4ff"),
    ramp("537cdb 628fe9 749ef2 8dbafb b6d7f8"),
    ramp("3563bf 4277da 508ae5 6da9ee 93c5fc"),
    ramp("3064ad 3a79be 4c96d2 71b4dd b9dcdf"),
}
local lake = ramp("112450 163572 1e4797 2156bc 296ace 347add 388ae3 479bea 55adf5 67bdf7 86cdf8 a1dcff c8eeff")
local sun = ramp("8caffc b6c5ff f4c8ed ffdbc7 fff7bd ffffe7")
local mana = ramp("523597 6d43ca 844aff 9a7aff c194ff e3b6ff f9dcff fffaff")
local rock = ramp("221831 302441 413454 554662 715974 90717f c2907a f3c08e ffe0ad")
local grass = ramp("102a34 194338 396033 627327 929222 c5b214 f2d324 ffee51 fff99d fffff1")
local reed = ramp("253a45 375952 709057 bcc353 d29d44 f8be55 ffe08c fff3be fffff2")
local petals = ramp("61327d 893db0 c557d9 f597f6 ffe5fa")
local sprite = px.sprite{w=640,h=360,palette=palette}
local c = sprite:layer("sky")
local floor, sin, cos, abs, sqrt = math.floor, math.sin, math.cos, math.abs, math.sqrt
local seed = 448
local function rand(n)
    seed = (48271*seed)%2147483647
    return floor(seed*n/2147483647)
end
local function shade(r,t)
    return r[math.max(1,math.min(#r,floor(t+.5)))]
end
local function dot(x,y,k) c:px(x,y,k) end
local function oval(x,y,w,h,k) c:ellipse(x,y,w,h,k,true) end
local function star(x,y,r,k)
    c:line(x-r,y,x+r,y,k)
    c:line(x,y-r,x,y+r,k)
    dot(x,y,sun[6])
end

-- Sun and clouds. Break each cloud into overlapping banks of lit lobes.
for y=0,148 do
    for x=0,639 do
        local d = sqrt((x-193)^2+(y-47)^2)
        local haze = (((x*71+y*33+x*y*113) % 271)^2 % 147 / 146 - .5)*.8
        local k = shade(air,2+y/15+sin(x*.033+y*.04)*.36+sin(x*.08-y*.12)*.13+haze)
        if d<43 then k=shade(halo,1+7*(1-d/43)^1.55+haze) end
        if d>=36 and d<56 then k=shade(air,5+(y-47)/17+sin(x*.033+y*.04)*.36+haze) end
        dot(x,y,d<11 and halo[8] or k)
    end
end
local function cumulus(x,y,w,h)
    for i=1,5 do
        for j=1,27 do
            local t = rand(100)*.01
            local f = sin(math.pi*t)
            local u = floor(x+w*(t-.5)+i*2)
            local v = floor(y-f*f*h*(.5+rand(6)/10)+i*2)
            local r = 1+rand(3)+floor(h*f*.23)
            local l = 6-i*.7+rand(3)*.65
            oval(u-1,v-1,r+2,r,shade(cloud,l+1))
            oval(u+1,v+1,r+2,r,shade(cloud,l-.8))
            oval(u-2,v,r/2,r/2,shade(cloud,l))
        end
    end
    for i=1,32 do
        c:fill(x-w*.7+rand(floor(w*1.4)),y+rand(11),2+rand(7),1,cloud[1+rand(4)])
    end
end
for _,a in ipairs{{73,95,148,13},{151,78,59,9},{308,50,91,21},{253,86,117,19},
    {221,108,148,7},{391,105,143,6},{494,96,98,10},{581,84,86,15}} do
    cumulus(table.unpack(a))
end
c = sprite:layer("far")
for i,r in ipairs(range) do
    for x=0,639 do
        local function ridge(u)
            return 102+i*11+sin(u*.039+i)*5+sin(u*.08-i)*2.8+sin(u*.27+i)*1.3
                -math.max(0,14-abs(u-147+i*18)*.28)-math.max(0,18-abs(u-414-i*28)*.36)
        end
        local h = floor(ridge(x))+rand(2)
        for y=h,150 do
            local u = x+(y-h)*.68
            local t = 2.7+.45*(ridge(u-3)-ridge(u+2))+sin(u*.64)*.6+(y-h)/9
            dot(x,y,shade(r,t))
        end
        if i>2 then
            local v = h+rand(4)
            oval(x,v,3,2+rand(3),r[2+rand(2)])
            oval(x-1,v-2,2,1,r[3+rand(2)])
        end
    end
end

-- Ripples take the sky colour near the shore. In the lower pool the bank
-- screens the sky, leaving the ribbons of reflected light visible.
for y=150,359 do
    local x=-10
    local wave=sin(y*.23)*.69+sin(y*.91)*.44+rand(4)*.35
    while x<640 do
        local n=3+rand(19)
        local a=(y<306 and 7 or 2)+wave+sin(x*.054+y*.26)+sin(x*.031-y*.4)*.7+rand(5)*.49
        c:fill(x,y,n,1,shade(lake,a-1.6))
        x=x+n
    end
    local u=197+sin(y*.31)*3+rand(16)
    for j=1,14 do
        local dx=rand(41)-rand(41)
        if (y<300 or rand(3)==0) and (y<205 or j%3==0) then
            c:fill(u+dx*.74,y,1+rand(10),1,shade(sun,5-abs(dx)/5+rand(4)-2))
        end
    end
end
for i=1,1470 do
    local x,y=rand(640),150+rand(210)
    local k=shade(lake,(y<295 and 8 or 4)+rand(6))
    c:fill(x,y,1+rand(9),1,k)
    if i%4==0 then dot(x-2,y,sun[5]) end
    if i%51==0 then star(x,y,2,sun[6]) end
end

-- The current winds between the drifting outcrops.
for n=-5,5 do
    for y=151,262 do
        local t=math.sqrt(y-150)
        local x=199+59*sin(t*1.02-4)+n*(1+t*.23)
        if rand(8)>abs(n) then
            c:fill(x,y,2+rand(9),1,shade(mana,6-abs(n)+rand(3)))
        end
    end
end

-- Amber reed plumes, iris blades and spires of tiny flowers.
local function sedge(x,y,h,p)
    for i=-6,6 do
        local w=i*h*.134+rand(7)-3
        local len=h*(1.14-.075*abs(i)-rand(26)/100)
        for j=0,h do
            local t=j/h
            local u=x+w*t*t
            local v=y-len*(1-(1-t)^1.55)+t^5*abs(i)*1.02
            local b=i%2==0 and 1 or 0
            c:fill(u,v,2,2,p[1+b])
            dot(u,v,p[3+b])
            if i%2==0 and t>.58 then
                local l=math.min(2,floor((1-t)*9))
                c:fill(u-l,v,2*l+1,2,p[5+rand(2)])
                c:fill(u-l,v-1,l+1,1,p[7+rand(3)])
            end
        end
    end
end
local function bloom(x,y,h)
    for i=-1,1 do
        local l=h-rand(6)
        c:line(x+i*3,y,x+i*5,y-l,grass[2])
        c:line(x+i*3-1,y,x+i*5-1,y-l,grass[6])
        for j=0,3 do
            local u,v=x+i*5+j%2*2-1,y-l+j*3
            oval(u,v,2,2,petals[2])
            c:fill(u-1,v-1,2,2,petals[3+rand(2)])
            dot(u-1,v-1,petals[5])
        end
    end
end
local pale={range[4][1],range[4][2],range[4][3],range[4][5],rock[7],rock[8],rock[9],sun[5],sun[6]}
for _,a in ipairs{{10,194,88},{86,176,48},{482,180,66},{605,198,62}} do
    local x,y,w=table.unpack(a)
    for j=1,10 do
        local u=x+rand(w)-w//2
        sedge(u,y+rand(5),11+rand(14),pale)
    end
    for j=1,60 do
        local u=x+rand(w*2)-w
        c:fill(u,y+rand(9),rand(7)+1,1,rand(3)==0 and sun[5] or lake[4+rand(6)])
    end
end

c=sprite:layer("near")
local function vine(x,y,h,light)
    for i=0,h,3 do
        local u=x+sin(i*.28)*1.5
        local d=i%6==0 and 1 or -1
        c:line(u,y+i,u,y+i+2,grass[2])
        c:line(u+d,y+i,u+3*d,y+i+4,shade(grass,light+rand(3)))
        c:line(u,y+i,u+2*d,y+i+4,shade(grass,light+2))
    end
end
local function bead(x,y)
    oval(x,y,2,3,mana[6])
    oval(x,y-1,1,2,mana[2])
    dot(x-1,y-1,mana[8])
    dot(x,y+1,mana[8])
end
local function arc(points,w)
    for i=w,0,-1 do
        for dx=-i,i do
            for j=2,#points do
                local a,b=points[j-1],points[j]
                c:line(a[1]+dx,a[2],b[1]+dx,b[2],shade(mana,8-6*i/w))
            end
        end
    end
end
local function stone(x,y,w,h,t)
    oval(x,y,w,h,rock[1])
    oval(x-1,y-1,w-1,h-1,shade(rock,t))
    c:poly({{x-w,y},{x-w+2,y-h+2},{x,y-h},{x+w-2,y-h+3},{x-1,y-h//2}},shade(rock,t+1))
    c:line(x-w+1,y-2,x-w+4,y-h+2,shade(rock,t+3))
    dot(x-w+4,y-h+2,shade(rock,t+5))
    c:line(x,y+h-2,x+3,y,shade(rock,t-1))
end
local function turf(x,y)
    local l=rand(7)+3+sin(x*.26)*2
    for j=0,l do
        dot(x,y+j,shade(grass,8-j*.8+rand(3)-1))
    end
    c:line(x,y,x+rand(6)-2,y-rand(5),grass[6+rand(3)])
    if rand(4)==0 then c:fill(x,y+1,3,1,grass[10]) end
end
local function island(x,y,w)
    for i=-w,w do
        local h=(1-(i/w)^2)*w*.55
        c:fill(x+i,y,1,5+h+rand(3),rock[1])
        if i%5==0 then
            stone(x+i,y+h*.63+3,5,4+floor(h*.27),2+rand(3))
            if rand(3)>0 then vine(x+i,y+h,rand(14)+6,2) end
            if rand(6)==0 then bead(x+i,y+h+18) end
        end
    end
    local h=floor(w*.56)
    arc({{x-19,y+6},{x-14,y+11},{x-6,y+12},{x,y+h}},2)
    arc({{x+17,y+5},{x+12,y+11},{x+4,y+h-6},{x,y+h}},2)
    arc({{x+3,y+5},{x-2,y+12},{x,y+h},{x+3,y+h+6},{x-6,y+h+17},
        {x-5,y+h+21},{x+2,y+h+26},{x,y+h+32}},3)
    c:path({{x-2,y+h},{x-4,y+h+7},{x+5,y+h+15},{x+4,y+h+19},{x-4,y+h+26}},mana[7])
    bead(x,y+h+34)
    star(x,y+h,3,mana[8])
    sedge(x+6,y,w//2+6,reed)
    bloom(x-15,y,16)
    for i=-w,w do
        if abs(i)>w*.66 and rand(6)==0 then vine(x+i,y,12+rand(19),4) end
        turf(x+i,y)
    end
end
island(507,102,36)
island(416,137,42)
island(317,171,47)

-- Gnarled willow bark. Each branch narrows toward its last knot.
local function bough(points,w)
    for k=1,7 do
        for i=2,#points do
            local a,b=points[i-1],points[i]
            local n=math.max(abs(a[1]-b[1]),abs(a[2]-b[2]))
            for j=0,n do
                local t=j/n
                local r=w*(1-(i-2+t)/#points)+sin(j*.32)
                local u,v=a[1]*(1-t)+b[1]*t,a[2]*(1-t)+b[2]*t
                oval(u-r*(k-1)*.10,v-r*(k-1)*.10,r*(1-(k-1)*.15),
                    r*(1-(k-1)*.15),rock[({1,2,4,3,5,6,8})[k]])
            end
        end
    end
end
for j=1,77 do
    local x=rand(211)
    if x>143 then x=x+304 end
    vine(x,-4,rand(65),1)
end
bough({{653,230},{604,191},{628,146},{611,83},{624,38},{584,-24}},27)
bough({{626,81},{594,49},{574,19},{529,12},{476,25},{454,8},{414,-3}},15)
bough({{610,163},{578,198},{542,206},{513,233}},12)
bough({{-20,127},{12,77},{35,38},{83,23},{118,27},{153,-5}},18)
arc({{630,200},{614,178},{627,151},{625,131},{614,108},{617,97},{610,74},{592,60},{571,28}},2)
arc({{610,74},{612,62},{605,43},{592,42},{567,20},{522,13}},1)
c:path({{592,193},{612,173},{615,154},{610,142},{617,134},{617,122},{608,100}},rock[3])
c:path({{577,199},{595,192},{605,182},{606,173},{611,167},{613,154}},rock[7])
c:path({{628,80},{627,95},{632,103},{630,122},{635,134},{634,155},{618,181},{629,192}},rock[5])
bough({{606,177},{574,186},{563,200},{535,214}},6)
bough({{621,183},{637,198},{649,211}},8)
for _,a in ipairs{{13,151},{29,106},{74,123},{101,75},{144,52},{246,30},{360,42},
    {395,69},{449,48},{482,54},{534,72},{575,86},{627,63}} do
    for i=-3,3 do
        vine(a[1]+i*5,-3,math.max(5,a[2]-rand(32)-abs(i)*6),rand(5)+2)
    end
end

-- Hanging bells store drops of mana under the canopy.
local function bell(x,y)
    c:line(x+2,0,x,y,grass[2])
    c:line(x+1,0,x-1,y,grass[5])
    for i=-1,1 do
        local u=x+6*i
        local h=12+8*(1-abs(i))
        c:line(u,y,u,y+h,mana[6])
        bead(u,y+h)
        for t=0,9 do
            local w=1+math.min(t,3)
            local a=u+i*(t*t*.045-3)
            c:fill(a-w,y+t,2*w,1,shade(mana,1+t*.66))
            c:fill(a-w+1,y+t,w,1,shade(mana,3+t*.46))
            c:fill(a-w+1,y+t,1,1,shade(mana,5+t*.34))
        end
        c:line(u,y+10,u+3*i,y+8,sun[6])
    end
    star(x,y+9,3,sun[5])
end
bell(49,87)
bell(526,37)
bell(553,44)

-- Smaller stones lose contrast in the mist above the far shore.
for _,a in ipairs{{111,146,17},{168,134,14},{217,144,9}} do
    local x,y,w=table.unpack(a)
    for i=-w,w do
        local h=floor(4+(w-abs(i))*.42)
        c:fill(x+i,y,1,h+rand(3),range[2][1+rand(2)])
        if rand(4)==0 then c:fill(x+i,y,1,h+rand(10),range[4][1]) end
    end
    sedge(x,y,w//2+3,pale)
    for i=-w,w do
        c:fill(x+i,y-rand(2),1,3,range[4][5])
        dot(x+i,y-1,sun[5])
    end
    c:path({{x-6,y+3},{x,y+8},{x+5,y+4}},mana[6])
    c:path({{x,y+8},{x-1,y+13},{x+2,y+18},{x,y+23}},mana[6])
    star(x,y+8,2,mana[8])
    star(x,y+23,3,mana[7])
end

local function ground(x)
    return floor(257-math.max(0,math.min(23,(x-375)*.54))-math.max(0,math.min(21,(x-495)*.51)))
end
for _,x in ipairs{0,31,226,257,286,385,432,467,487,548,615,642} do
    local y=ground(x)
    if (x%2==0 and x~=0) or x==31 then bloom(x,y,19+rand(12))
    else sedge(x,y,26+rand(21),reed) end
end
for x=0,639 do
    local y=ground(x)
    if x%3==0 then c:line(x,y,x+rand(9)-4,y-rand(10),grass[3+rand(4)]) end
    c:fill(x,y,1,310-y,rock[1])
end
for j=1,10 do
    for x=0,650,11 do
        local y=ground(x)+j*9
        if y<307 then stone(x+rand(5),y,6+rand(7),6+rand(4),2+rand(3)) end
    end
end
-- Hairline seams flow down through the stone and feed the pool below.
for _,x in ipairs{112,364,539} do
    local y=ground(x)
    arc({{x+34,y+5},{x+22,y+13},{x+14,y+14},{x,y+22},{x-3,292},{x+2,300}},1)
    bead(x+2,304)
    for j=1,27 do
        c:fill(x+rand(14)-7,311+rand(45),1+rand(4),1,mana[2+rand(5)])
    end
end
for x=0,639 do
    if rand(10)==0 then vine(x,ground(x)+3,rand(14)+3,2) end
    turf(x,ground(x))
end
-- Sidelit sparks on the lifted edges and above the meadow.
for _,a in ipairs{{275,174},{339,170},{432,136},{489,103},{13,257},{66,256},
    {210,256},{307,257},{358,256},{424,234},{558,211},{622,187}} do
    star(a[1],a[2],3,sun[6])
end
return sprite

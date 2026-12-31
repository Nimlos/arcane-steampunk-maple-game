-- Grand Assembly. Fold out of the three plates, brace, snap and fold back.
-- (104,88) is the ground anchor. All solid layers sit behind live targets.
local palette=require("palette")
for _,sw in ipairs({
    {"violet","#942bff"},{"iris","#433197"},{"lilac","#ac88ff"},
    {"glint","#ffd2ff"},{"milk","#fff1ce"},{"sun","#ffdd8a"},
    {"gold","#ffaf16"},{"umber","#90401e"},{"amber","#d37428"},
    {"deep","#4b107e"},{"alloy","#343050"},{"edge","#9187a3"},
    {"ink","#21182f"},{"rose","#ee63ff"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=208,h=96,palette=palette}
s:tag("Grand Assembly",1,8)
local layers={"legs","levers","shell","jaw","light"}
for _,name in ipairs(layers) do s:layer(name) end
local c
local function round(x) return math.floor(x+0.5) end

-- One local drawing for each pair of castings. Angle turns the two
-- pincers inwards, independently of the folding double-jointed arms.
local function mount(x,y,d,k,a)
    local u,v=k*math.cos(a or 0),k*math.sin(a or 0)
    return function(t,...)
        local p,xy={}, {...}
        for i=1,#xy,2 do
            local r,b=xy[i],xy[i+1]
            p[#p+1]={x+d*round(u*r-v*b),y+round(v*r+u*b)}
        end
        c:poly(p,t)
    end
end
local function pin(x,y,r)
    c:circle(x,y,r,"ink",true)
    c:circle(x,y,r-1,"umber",true)
    c:circle(x,y-1,r-2,"gold",true)
    c:line(x-r+2,y-1,x-1,y-r+2,"milk")
    c:circle(x,y,r-3,"alloy",true)
    c:line(x-1,y,x,y-1,"edge")
end

local function leg(x,y,d,i,reach,floor,sink)
    -- The stilt hinges out under load without moving its toe.
    local toe=x+d*(round((46-i*12)*reach)+7-i*3)
    local knee=toe-d*(7-i*3-sink)
    local bend=floor-18+i*2+sink
    local hip=x+d*(29-i*7)
    local metal=i==0 and "gold" or "brass"
    -- Upper link, cast knee cap and a dark hooked stilt.
    c:line(hip,y,knee,bend,"ink")
    c:poly({{hip-d*4,y+1},{hip+d*3,y-3},{knee+d*3,bend-4},
        {knee-d*3,bend+1}},"alloy")
    c:line(hip+d*3,y-2,knee+d*2,bend-3,"edge")
    c:poly({{hip-d*4,y},{hip+d*4,y-4},{knee+d*2,bend-10},
        {knee-d*5,bend-6}},"umber")
    c:poly({{hip,y},{hip+d*3,y-3},{knee+d*2,bend-10},
        {knee-d*2,bend-8}},metal)
    c:line(hip+d*3,y-4,knee+d*2,bend-11,"sun")
    c:poly({{knee+d*3,bend-2},{toe-d*2,bend+6},{toe,floor},
        {knee-d*3,bend+2}},"alloy")
    c:line(knee+d*3,bend,toe-d*2,bend+6,"edge")
    pin(knee,bend,4)
end

local function lever(x,y,u,v,r)
    local len=math.sqrt((x-u)^2+(y-v)^2)
    local p=mount(x,y,1,1,math.atan(v-y,u-x))
    p("ink",0,-r,len,-r, len,r,0,r)
    p("alloy",0,1-r,len,1-r,len,r-2,0,r-2)
    p("edge",0,2-r,len,2-r,len,4-r,0,4-r)
    p("umber",0,-r,len*0.68,-r-1,len*0.48,r,0,r)
    p("gold",0,-r,len*0.64,-r-1,len*0.53,1,0,r-2)
    p("sun",1,1-r,len*0.63,-r-1,len*0.58,2-r,2,4-r)
end

local function claw(x,y,d,k,a,gap)
    local palm=mount(x,y,d,k,a)
    palm("ink",-11,-6,-5,-12,6,-11,11,-4,9,7,0,13,-9,8)
    palm("amber",-10,-6,-3,-11,5,-10,2,-1,-8,3)
    palm("sun",-9,-6,-3,-11,3,-10,-3,-8)
    for side=-1,1,2 do
        -- A thick gold shell crosses the dark pivot and ends in a fine tooth.
        local b=mount(x,y,d,k*(side==1 and 0.88 or 1),a+side*gap)
        local function plate(t,...)
            local p={...}
            for i=2,#p,2 do p[i]=p[i]*side end
            b(t,table.unpack(p))
        end
        plate("umber",-5,5,0,14,9,19,17,20,23,17,28,12,30,6,
            23,10,19,9,17,7,13,9,9,5,6,-2,0,-4)
        plate("amber",-4,5,1,13,10,18,18,19,25,14,29,8,
            22,11,18,10,15,12,10,10,5,0,0,-2)
        plate("gold",-4,4,1,12,9,17,17,18,24,14,28,10,
            19,14,13,13,8,9,4,0)
        plate("sun",-3,4,2,12,10,16,19,17,24,14,17,15,11,13,4,7,2,1)
        plate("milk",2,10,8,14,13,15,9,15,5,13)
        plate("gold",12,10,16,8,17,10,14,11)
        plate("brass_d",2,6,6,10,8,14,5,12)
    end
    pin(x,y,math.max(4,round(7*k)))
end

local function lens(x,y,k,f)
    local r=round(13*k)
    c:circle(x,y,r+1,"ink",true)
    c:circle(x,y,r,"umber",true)
    c:circle(x,y,r-2,"deep",true)
    c:circle(x,y-1,r-3,"iris",true)
    local p=mount(x,y,1,k)
    p("lilac",-9,-4,-4,-9,2,-9,7,-6,9,-3,3,-1,-6,-1)
    p("deep",-10,-2,-4,-3,4,-1,10,-3,8,5,3,9,-5,9,-9,5)
    p("violet",-9,-1,-3,-2,3,0,9,-2,6,4,1,6,-5,5)
    p("rose",-9,-2,-3,-3,3,-1,9,-3,4,0,-5,-1)
    p("glint",-8,-4,-5,-7,-3,-6,-5,-2,-7,-2)
    p("milk",-6,-6,-4,-6,-6,-4)
    c:px(x+3,y+4-f%4,"glint")
end
local function shell(y,k,f)
    local x=104
    c:ellipse(x,y,round(43*k),round(17*k),"ink",true)
    for d=-1,1,2 do
        -- Twin mana windows between the ribs.
        lens(x+d*round(25*k),y,k,f)
        local p=mount(x,y,d,k)
        p("umber",13,-9,24,-15,37,-13,45,-6,39,-6,36,-8,26,-9,20,-7,14,-4)
        p("gold",15,-10,24,-15,37,-13,43,-7,33,-11,25,-11,17,-6)
        p("sun",18,-11,24,-15,34,-13,25,-13)
        p("umber",8,8,24,10,35,8,41,4,36,13,16,16,8,17)
        p("gold",10,8,24,10,35,8,40,6,36,10,24,13,15,12)
        p("sun",14,8,25,10,34,8,25,11)
        p("amber",33,-10,39,-8,42,0,39,9,33,12,37,5,37,-4)
        p("sun",33,-10,36,-10,40,-4,40,1,37,-5)
        p("ink",2,-22,13,-21,23,-19,36,-14,22,-12,12,-7,0,-6)
        p("umber",0,-23,10,-22,21,-20,35,-14,21,-14,12,-10,0,-9)
        p("gold",0,-23,10,-22,21,-20,34,-14,21,-16,10,-12,0,-11)
        p("sun",0,-23,10,-22,21,-20,28,-17,11,-19,0,-17)
        p("milk",0,-22,8,-22,16,-20,6,-21,0,-19)
        p("amber",11,-16,18,-20,16,-17,22,-17)
        p("umber",0,16,18,11,15,17,7,21,0,21)
        p("gold",0,16,18,11,12,16,5,19,0,19)
        p("sun",0,16,15,12,9,16,0,17)
        if k>0.6 then
            local u,v=x+d*round(24*k),y-round(17*k)
            c:circle(u,v,2,"umber",true)
            c:line(u-1,v-1,u+1,v-1,"sun")
        end
    end
    -- Repeat the three separate brass leaves from the hovering wheel.
    local r=round(17*k)
    c:circle(x,y,r+1,"ink",true)
    c:circle(x,y,r,"alloy",true)
    c:circle(x,y,r-2,"ink",true)
    local pitch=math.pi*2/3
    for v=-r,r do
        for u=-r,r do
            local dist=math.sqrt(v*v+u*u)/k
            local offset=(math.atan(v,u)+math.pi/2+pitch/2)%pitch-pitch/2
            if dist>=10 and dist<=15.6 and math.abs(offset)<0.77 then
                local t="gold"
                if dist>14 or offset>0.59 then t=(v+u<0) and "milk" or "umber"
                elseif dist<11.5 then t=(v+u<0) and "amber" or "sun"
                elseif v+u<-10 or offset< -0.57 then t="sun" end
                c:px(x+u,y+v,t)
            end
        end
    end
    local p=mount(x,y,1,k)
    p("glint",0,-9,7,0,0,9,-7,0)
    p("violet",0,-7,5,0,0,7,-5,0)
    p("deep",0,0,5,0,0,7)
    p("rose",0,0,0,-7,-5,0)
    p("milk",-5,-2,0,-8,-2,-3)
end

-- Opaque sparks travel out from the front pair of stilts as they set.
-- Keep the contact on row 86 and under the monsters and their bars.
local function plant(f)
    for d=-1,1,2 do
        local p=mount(104+d*53,86,d,1)
        if f==1 then
            p("amber",-8,0,0,-2,13,-1,8,1,-2,1)
            p("sun",0,0,6,-6,4,-1,17,-2,10,0)
            p("milk",-2,0,2,-3,6,0)
        else
            p("amber",5,0,22,-2,17,0)
            p("sun",9,-1,14,-3,12,-1)
            p("sun",6,-6,10,-10,9,-7)
            p("milk",17,-5,20,-7,19,-5)
        end
    end
end

-- A loaded strike compresses both pistons. Two short brass arcs follow
-- the wrists in, then chips fly past the elbows as the chest springs up.
local function contact(f)
    for d=-1,1,2 do
        local p=mount(104,74,d,1)
        if f==14 then
            p("violet",32,7,48,3,68,-7,61,1,48,7)
            p("glint",35,6,49,3,64,-4,54,3,47,5)
            p("gold",56,-5,82,-23,72,-12)
            p("milk",57,-5,72,-15,67,-10)
            p("sun",61,1,89,-6,78,-1)
            p("rose",0,2,20,-12,9,0,28,5,8,5)
            p("milk",0,2,15,-8,6,2,18,4,0,5)
        else
            p("lilac",50,6,66,2,74,-2,67,4)
            p("glint",61,4,72,0,70,2)
            p("gold",75,-15,89,-27,85,-20)
            p("sun",85,-6,97,-10,91,-6)
            p("sun",62,-23,66,-31,65,-25)
            p("rose",0,3,12,-5,6,2,10,4,0,5)
        end
    end
    local r=f==14 and 12 or 6
    c:line(104,76-r,104,76+r,"glint")
    c:circle(104,76,f==14 and 4 or 2,"milk",true)
end

-- Shoulder height, scale, stance, feet, elbow offset and wrist offset,
-- foreclaw rotation, opening and optional knee compression. Landing
-- starts on update 12. The feet stay planted as the shell springs open.
local keys={
    {41,.68,1,86,33,40,44,32,-.60,.05,1},
    {47,.90,1,86,46,49,60,40,-.10,.15,4},
    {35,1,1,86,52,36,70,30,.05,.22},
    {39,1,1,86,51,46,62,54,.78,.12},
    {42,1,1,86,48,55,30,62,2.70,-.16},
    {33,1,.96,86,48,48,31,58,2.64,-.10},
    {30,.76,.64,65,35,40,37,40,1.56,.04},
    {35,.37,0,0},
}
local function grounded(f,key)
    local h,k,reach,floor,ex,ey,wx,wy,a,gap,sink=table.unpack(key)
    if f~=8 then
        for d=-1,1,2 do
            c=s:cel("legs",f)
            for i=2,0,-1 do
                leg(104,h+round(10*k),d,i,reach,floor-i*4,sink or 0)
            end
            c=s:cel("levers",f)
            local elbow,wrist=104+d*ex,104+d*wx
            lever(104+d*round(32*k),h,elbow,ey,7)
            lever(elbow,ey,wrist,wy,6)
            pin(elbow,ey,6)
            c=s:cel("jaw",f)
            claw(wrist,wy,d,k,a,gap)
        end
    end
    c=s:cel("shell",f)
    shell(h,k,f)
    for _,name in ipairs({"legs","levers","shell","jaw"}) do
        s:cel(name,f):outline("outline")
    end
    c=s:cel("light",f)
    if f==1 or f==2 then
        plant(f)
    elseif f==14 or f==15 then
        contact(f)
    elseif f==5 or f==6 or f==8 then
        local y=f==8 and h or wy+12
        local r=f==6 and 4 or 9
        c:line(104-r,y,104+r,y,"glint")
        c:line(104,y-r,104,y+r,"glint")
        c:circle(104,y,2,"milk",true)
    end
    s:duration(f,(f==1 or f==14) and 33 or 50)
end
for f,key in ipairs(keys) do grounded(f,key) end
-- The host brings the lock up from the shoulder. Keep its axis at
-- (104,37) through the last launch cel and the first spread pose.
s:tag("Launch",9,13)
local swatch={
    i="ink",b="umber",g="amber",a="gold",s="sun",w="milk",
    u="glint",v="violet",r="rose",d="deep",p="iris",l="lilac",
}
c=s:cel("shell",9)
c:grid(99,32,{
    "...iiiii...",
    "..iwssagi..",
    "..igbbgbi..",
    ".ii.idi.ii.",
    "isidvrvdiwi",
    "iaivrurvigi",
    "igiddvddibi",
    "ibgiidiigbi",
    ".isai.iabi.",
    "..ibi.ibi..",
    "...i...i...",
},swatch)
c=s:cel("shell",10)
c:grid(95,29,{
    "......iiiiiii......",
    ".....iwsssaagi.....",
    "....isagbbbbagi....",
    ".....ibi...ibi.....",
    "..iii..iidi...iii..",
    ".isaiiidlurdiisagi.",
    "iwgi.idulrlvdi.igi.",
    "iai.iplurrrvdi.iabi",
    "igi.illrvvvdpi.iagi",
    "igi.idddvddpdi.igbi",
    "isai.idvvvpdi.igbbi",
    ".iaai.iddddi.igbbi.",
    "..iggi.iiii.igbbi..",
    "...ibi.iaaai.ibi...",
    "....i.igsssgi.i....",
    ".......ibbbi.......",
    "........iii........",
},swatch)

-- The canted knees clear the lower rim before the legs telescope.
-- Both claws rise folded against the shell, then pivot outward.
local function unhinge(f)
    local rising=f==12
    local h=37
    for d=-1,1,2 do
        c=s:cel("legs",f)
        for i=0,2 do
            local x=104+d*((rising and 13 or 17)-i*(rising and 4 or 5))
            local y=h+(rising and 8 or 10)-i
            local p=mount(x,y,d,1)
            if rising then
                p("alloy",-2,-3,2,0,-1,4,-6,6,-3,2)
                p("edge",1,1,-1,4,-4,5)
            else
                p("alloy",-4,-4,1,-3,3,2,4,10,0,6,-2,2)
                p("edge",1,1,2,2,3,7)
                p("amber",-4,-5,0,-4,1,-1,-3,0)
            end
            c:circle(x,y,2,"ink",true)
            c:circle(x,y,1,"amber",true)
            c:px(x-1,y-1,"sun")
        end
        c=s:cel("levers",f)
        local ex,ey=104+d*(rising and 17 or 23),h+(rising and 5 or 3)
        local wx,wy=104+d*(rising and 21 or 30),h-(rising and 2 or 3)
        lever(104+d*14,h,ex,ey,4)
        lever(ex,ey,wx,wy,4)
        pin(ex,ey,4)
        c=s:cel("jaw",f)
        if rising then
            claw(wx,wy,d,.32,-1.57,-.09)
        else
            claw(wx,wy,d,.46,-1.03,-.08)
        end
    end
end
for f=9,13 do
    if f>=12 then unhinge(f) end
    if f>=11 then
        c=s:cel("shell",f)
        shell(37,({.34,.40,.50})[f-10],f)
        for _,name in ipairs({"legs","levers","shell","jaw"}) do
            s:cel(name,f):outline("outline")
        end
    end
    s:duration(f,f<12 and 33 or 50)
end

-- Replace only the five updates of pose 5 for a confirmed catch.
s:tag("Loaded strike",14,15)
grounded(14,{47,1,1,86,52,58,29,63,2.77,-.18,4})
grounded(15,{39,1,1,86,49,52,30,61,2.69,-.14,1})
return s

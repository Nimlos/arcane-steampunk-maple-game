-- Alder Bank. Clear water slips over the moss and pools around five corks.
-- 562 x 62, viewed from the side at (146,68) when the camera is at x640.
local p = {table.unpack((require("palette")))}
local tones = {
    -- Dark fold, shaded water, current, refracted light, sunlit shallows.
    {"#086373",190}, {"#008992",196}, {"#10B7AD",197},
    {"#27E2C7",183}, {"#80FFD9",168},
    -- Transparent hem, skylight, froth, white tips.
    {"#67FFDC",86}, {"#92F5ED",217}, {"#D6FBFF",239}, {"#FAFFFF",255}
}
-- Discrete steps to dissolve the ends of the branch into the background.
local ink = {}
for fade=1,8 do
    ink[fade]={}
    for i,tone in ipairs(tones) do
        local name="river"..fade.."_"..i
        ink[fade][i]=name
        p[#p+1]={name,tone[1]..string.format("%02x",tone[2]*fade//8)}
    end
end
local s=px.sprite{w=562,h=62,palette=p}
local function round(v) return math.floor(v+.5) end
local function wave(t) return math.sin(math.pi*t/6) end

-- Screen x, crest and underside. The shallow inlet exposes the fork of the
-- tree. Deeper, hanging lobes follow the floats past the end of the branch.
local outline={
    {146,94,95},{157,90,94},{186,79,91},{205,82,96},{226,86,103},
    {267,84,102},{320,100,120},{338,99,120},{374,91,108},{401,97,113},
    {429,95,111},{468,105,125},{509,98,116},{531,102,120},{561,112,128},
    {580,111,127},{618,99,119},{650,107,124},{676,100,109},{707,96,98}
}
local top,base,colour={},{},{}
for i=2,#outline do
    local a,b=outline[i-1],outline[i]
    for x=a[1],b[1] do
        local u=(x-a[1])/(b[1]-a[1])
        u=u*u*(3-2*u)
        top[x]=a[2]+(b[2]-a[2])*u
        base[x]=a[3]+(b[3]-a[3])*u
        colour[x]=ink[round(math.min(8,(x-146)/4,(707-x)/7))]
    end
end

for f=1,12 do
    if f>1 then s:dup_frame(1) end
    s:duration(f,200)
    local c=s:cel("river",f):clear()
    local lip={}
    local function dot(x,y,tone)
        if colour[x] then c:px(x-146,y-68,colour[x][tone]) end
    end
    for x=146,707 do
        local ripple=wave(x/5-f)+.45*wave(x/2-2*f)
        local y0=round(top[x]+ripple*.8)
        local depth=math.max(1,round(base[x]+.45*wave(x/4-f))-y0)
        lip[x]=y0
        -- Amber corks show through a dark fold just below the white lip.
        -- The lower edge catches green light reflected from the leaves.
        local fold=wave(x/7-f)+.45*wave(x/2-f)
        for y=1,depth do
            local v=5*y/depth+.46*fold+.32*wave(x/3+y/2-f)
            local tone=v<.9 and 1 or v<1.9 and 2 or v<3 and 3 or v<4.2 and 4 or 5
            if y==depth then tone=6 end
            dot(x,y0+y,tone)
        end
        local shine=wave(x/4-f)+.6*wave(x/1.6-f)
        dot(x,y0,shine>.45 and 9 or shine>-.8 and 8 or 7)
        if shine>-.1 then dot(x,y0+1,shine>1 and 8 or 7) end
        if shine>.55 then dot(x,y0-1,8) end
    end

    -- Short, tapering shards of light slide along separate streamlines.
    for j=1,96 do
        local phase=f+j*7
        local centre=164+(j*151)%527+round(4*wave(phase))
        local level=(j*17%11+2)/15
        local radius=3+j%7+round(2*wave(phase+2))
        for dx=-radius,radius do
            local x=centre+dx
            local y=round(lip[x]+level*(base[x]-lip[x])+.8*wave(phase+dx/3))
            local tone=level<.52 and 4 or 7
            if j%3==0 then tone=level<.5 and 2 or 3 end
            if j%7==0 then tone=7 end
            dot(x,y,tone)
            if dx*dx<radius and j%3==1 then dot(x,y-1,7) end
        end
    end

    -- Broken bow wave wraps in front of each cork even at the high bob.
    for i,cx in ipairs({226,320,401,468,561}) do
        for dx=-22,22 do
            local x=cx+dx
            local y=lip[x]-1-round((dx/18)^2)
            local v=wave(dx/2-f+i)+.5*wave(dx-f)
            dot(x,y,v>.4 and 9 or 7)
            if y<lip[x]-1 then dot(x,y+1,7) end
            if v>.95 then dot(x,y-1,8) end
        end
    end

    -- The wave breaks in each gap between corks. Flecks lift, travel to
    -- the right and vanish back into the crest at staggered intervals.
    for j,root in ipairs({191,269,367,433,509,607,653,674,686}) do
        local phase=f+5*j
        local x0=root+round(3*wave(phase))
        local h=(j==1 and 2 or 4)+round(2*wave(phase+2))
        for dx=-17,7 do
            local x=x0+dx
            local rise=round(h*(1-(dx<0 and -dx/17 or dx/7))^1.5)
            for k=1,rise do dot(x,lip[x]-k,k==rise and 9 or k+1==rise and 8 or 7) end
        end
        for n=1,6 do
            local t=((phase+5*n)%12)/12
            local x=x0-10+n*2+round(10*t)
            local y=lip[x]-round(4*t*(1-t)*(h+1+n*5%7))
            dot(x,y,9)
            if n%3==0 then dot(x-1,y+1,8) end
            if n==3 then dot(x,y+1,7) end
        end
    end
end
return s

-- Fern pools, 640x34 at (0,230). The shallow reach behind the grassy shelf.
-- Adapted from the broken sky reflections in Glasswater's water-surface study.
local palette={table.unpack((require('palette')))}
local ramp={'#16446a','#155479','#186183','#176e96','#2081a6','#2597b5',
            '#33b2c8','#5acfe2','#8ce4f7','#c1faff','#f8ffff'}
for i,rgb in ipairs(ramp) do palette[#palette+1]={'reach'..i,rgb} end
local s=px.sprite{w=640,h=34,palette=palette}
local function hash(a,b)
    local n=(a*374761393+b*668265263+1447)&0xffffffff
    n=((n ~ (n >> 13))*1274126177)&0xffffffff
    return (n ~ (n >> 16))%997
end
local function bob(phase,amplitude)
    return math.floor(.5+amplitude*math.sin(math.pi*phase/6))
end
-- Narrow openings in the canopy between the dark reflected fern stems.
local function tone(x,y)
    local light=math.max(0,1-math.abs(x-407)/76,1-math.abs(x-220)/52,1-math.abs(x-549)/63)
    return math.floor(4.5+light*2.7-(y-5)/10)
end
for f=1,12 do
    if f>1 then s:dup_frame(1) end
    s:duration(f,200)
    local c=s:cel('channel',f):clear()
    local function bar(x,y,w,level)
        c:fill(x,y,w,1,'reach'..math.min(11,math.max(1,level)))
    end
    -- A dark, stepped far bank with occasional cold skylight at its lip.
    local x=0
    while x<640 do
        local h=hash(x,27)
        local y,w=2+h%4,9+h%29
        bar(x,y,w,4)
        bar(x+2,y,3+h%6,7)
        for row=y+1,5 do bar(x,row,w,3) end
        x=x+w
    end
    for y=5,33 do
        x=-hash(y,17)%17-17
        while x<640 do
            local h=hash(x,y)
            local w=5+h%(11+y//3)
            local level=tone(x+w//2,y)+(h//61)%3-1
            bar(x,y,w,level)
            if h%4==0 then bar(x+bob(f+h,2),y,2+w//2,level+1) end
            x=x+w
        end
    end
    -- Sliding slivers split away from longer facets, then rejoin.
    for i=1,85 do
        local h=hash(i,29)
        local left=hash(i,31)%640
        local y=5+h%23
        for j=0,2 do
            local k=hash(i,j)
            local phase=f+h+j
            local a=left+k%16-8+bob(phase,2)
            local b=y+j*2+k%2
            local w=4+k%13+bob(phase+2,2)
            local level=tone(a,b)+1+k%3
            bar(a,b,w,level)
            if j==1 then
                bar(a+w+2,b,2+k%4,level)
                bar(a+2,b,2+k%3,level+1+bob(phase,1))
            end
        end
    end
    -- Small glints stay cool beneath the luminous cascades.
    for i,x0 in ipairs({22,78,152,185,208,234,281,332,358,389,412,437,456,503,538,564,586,621}) do
        local h=hash(i,44)
        local y=6+h%17
        local a=x0+bob(f+i,3)
        local n=5+bob(f+i+2,3)
        bar(a-n,y,n*2,8)
        bar(a-1,y,n,10+bob(f+i,1))
        bar(a+n+3,y,2,9)
        bar(a-5,y+2,3+n,7)
    end
end
return s

-- Fern Pools, near channel at (0,311). Adapted from the sliding facets
-- of Glasswater's water-surface. The shore, wakes and glitter sit above.
local palette={table.unpack((require('palette')))}
local ramp={'#112442','#132e52','#153961','#17486e','#16547a','#146487',
            '#137594','#148da3','#1da4b6','#36c0ca','#67d8df'}
for i,rgb in ipairs(ramp) do palette[#palette+1]={'current'..i,rgb} end
local s=px.sprite{w=640,h=49,palette=palette}
local function hash(a,b)
    local n=(a*374761393+b*668265263+1447)&0xffffffff
    n=((n ~ (n >> 13))*1274126177)&0xffffffff
    return (n ~ (n >> 16))%997
end
local function sway(t,r)
    return math.floor(.5+r*math.sin(math.pi*t/6))
end
-- Narrow pools of sky beneath the fern cups, broadening past the bank shadow.
local function tone(x,y)
    local function pool(cx,w,h)
        return h*math.max(0,1-math.abs(x-cx)/(w+y*.38))
    end
    local light=math.max(pool(174,35,3),pool(242,26,2),pool(340,48,3.8),
                         pool(413,38,5.5),pool(501,32,2))
    local bank=math.max(0,3-y*.24)
    return math.floor(4.5+light-bank-math.max(0,y-30)*.075)
end
for f=1,12 do
    if f>1 then s:dup_frame(1) end
    s:duration(f,200)
    local c=s:cel('current',f):clear()
    local function bar(x,y,w,level)
        c:fill(x,y,w,1,'current'..math.min(11,math.max(1,level)))
    end
    for y=0,48 do
        local x=-hash(y,17)%21-21
        while x<640 do
            local h=hash(x,y)
            local w=6+h%(12+y//3)
            local level=tone(x+w//2,y)+(h//61)%3-1
            bar(x,y,w,level)
            x=x+w
        end
    end
    -- Split each reflection into a crest with shorter strokes on either
    -- side. The phase travels down the group as the crest stretches.
    for i=1,158 do
        local h=hash(i,29)
        local left=hash(i,31)%640
        local y=h%44
        local span=10+y//4
        for j=0,2 do
            local k=hash(i,j)
            local t=f+h-j
            local a=left+k%span-span//2
            local b=y+j*2+k%2
            local x=a+sway(t,2+y//24)
            local w=4+k%span+sway(t+2,2)
            local level=tone(a,b)+k%3
            if h%5==0 then level=level-2 end
            bar(x,b,w,level)
            if j==1 then
                bar(x+w+3,b,2+k%5,level)
                bar(x+1,b,3+k%4,level+1+sway(t,1))
            end
        end
    end
end
return s

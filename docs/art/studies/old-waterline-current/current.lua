-- The Old Waterline, shallow foreground at (0,307). Broken teal crests
-- drift over sunlit stones, leaving the lake's reflections visible.
local palette={table.unpack((require("palette")))}
local ramp={
    "0d344baa","144656ca","29616ac3","547e73bc","9ca373ae","fed483af",
    "10475c60","4bb7aa57","72d1b865","acf3d982","c9f9eabc","fff0bccf"
}
for i,rgba in ipairs(ramp) do palette[#palette+1]={"eddy"..i,"#"..rgba} end
local s=px.sprite{w=640,h=53,palette=palette}

-- Seed and phase convention from Fern Pools' current.
local function hash(a,b)
    local n=(a*374761393+b*668265263+1447)&0xffffffff
    n=((n ~ (n >> 13))*1274126177)&0xffffffff
    return (n ~ (n >> 16))%997
end
local function sway(t,r)
    return math.floor(.5+r*math.sin(math.pi*t/6))
end
local function bar(c,x,y,w,tone)
    if w<1 then return end
    x=x%640
    c:fill(x,y,w,1,"eddy"..tone)
    if x+w>640 then c:fill(0,y,x+w-640,1,"eddy"..tone) end
end

-- Irregular submerged slabs. The top plane catches the light on the right.
local stones={{24,46,16,5},{53,38,19,4},{88,51,9,3},{161,42,24,6},
              {258,36,14,4},{312,50,21,5},{421,44,17,4},{527,38,20,5},
              {550,42,7,2},{622,51,15,4}}
local bed=s:cel("bed",1)
for i,p in ipairs(stones) do
    local x,y,w,h=table.unpack(p)
    bar(bed,x-w-4,y+h-1,2*w,1)
    for dy=-h,h do
        local r=math.floor(w*math.sqrt(1-(dy/(h+.5))^2))
        local left=x-r+hash(i,dy)%3-dy//2
        local right=x+r-dy//2
        bar(bed,left,y+dy,right-left,dy<h-1 and 2 or 1)
        if dy<h-1 then
            local a=left+r//3
            bar(bed,a,y+dy,right-a,dy<0 and 4 or 3)
            if dy<=0 then bar(bed,x+r//4,y+dy,r*2//3,5) end
        end
    end
end
for f=2,12 do s:dup_frame(1) end
s:duration(250)
s:tag("Loop",1,12)
for f=1,12 do
    local c=s:cel("current",f)
    for i,p in ipairs(stones) do
        local x,y,w,h=table.unpack(p)
        local t=f+i*5
        bar(c,x+w//3+sway(t,2),y-h+1,3+sway(t+2,3),6)
        bar(c,x-w//2+sway(t,2),y+1,w//2+sway(t+1,2),9)
    end
    -- Stagger the short strokes behind each crest as it stretches.
    for i=1,102 do
        local h=hash(i,87)
        local left=hash(i,39)%640
        local y=6+h%44
        local span=7+y//5
        for j=0,2 do
            local k=hash(i,j)
            local t=f+h-j
            local x=left+k%span-span//2+sway(t,1+y//22)
            local b=y+j+k%2
            local w=3+k%span+sway(t+2,2)
            local level=h%4==0 and 7 or 8
            bar(c,x,b,w,level)
            if j==1 then
                bar(c,x+w+3,b,2+k%4,level)
                bar(c,x+w//3,b,2+k%4,level+sway(t,1)+1)
            end
        end
    end
    -- Narrow tongues of foam lick the edge of the bank near screen y310.
    for i=0,31 do
        local h=hash(i,37)
        local t=f+h
        local x=i*20+h%6+sway(t,2)
        local y=2+h%3
        local w=8+h%13+sway(t+2,3)
        bar(c,x-4,y,w+5,9)
        bar(c,x,y,w//2,10)
        bar(c,x+w//3,y,3+sway(t,3),h%5==1 and 12 or 11)
        bar(c,x+w-1,y+1,3+h%6,9)
        bar(c,x+3,y+3,2+h%5,8)
    end
end
return s

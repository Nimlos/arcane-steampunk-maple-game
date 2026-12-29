-- Fern Pools, 68 x 19. Broken reflection below a tipping cup on the stream.
local p={table.unpack((require('palette')))}
for i,alpha in ipairs({'ff','96','43'}) do
    for name,rgb in pairs({wash='#39e1e9',sky='#81fbff',sun='#faffff'}) do
        p[#p+1]={name..i,rgb..alpha}
    end
end
local s=px.sprite{w=68,h=19,palette=p}
-- Each facet carries a shorter band of sky and a sliding white crest.
-- Rows give y, left edge, width, crest offset and crest width.
local facets={
    {1,25,16,5,4}, {3,12,16,8,4}, {3,30,24,4,11},
    {4,22,25,6,9}, {6,3,10,3,3}, {6,16,24,7,10}, {6,44,19,3,6},
    {7,27,22,6,6}, {9,20,13,4,4}, {9,36,19,6,5},
    {11,12,8,2,2}, {11,23,21,5,8}, {12,32,8,3,2},
    {14,26,13,4,4}, {14,43,9,3,2}, {17,30,10,3,3},
}
local drift={0,1,2,1,-1,-2}
for f=1,12 do
    if f>1 then s:dup_frame(1) end
    s:duration(f,200)
    local c=s:cel('spill',f):clear()
    if f<=6 then
        local tone=math.max(1,f-3)
        for i,facet in ipairs(facets) do
            local y,x,w,offset,crest=table.unpack(facet)
            local swell=drift[(f+y)%6+1]
            local tilt=drift[(f+i)%6+1]
            x=x+swell
            -- Light reaches the nearest ripples last and lingers there.
            if y<10+f*5 and y>(f-4)*4 then
                c:fill(x,y,w,1,'wash'..tone)
                c:fill(x+2+tilt//2,y,w-4,1,'sky'..tone)
                if i%4~=f%4 then
                    c:fill(x+offset+tilt,y,math.max(1,crest+swell),1,'sun'..tone)
                end
            end
        end
    end
end
return s

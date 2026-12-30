-- Storm Crowns. Side view of a wind-bent walking limb, 320 x 34.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({{"ice","#8494be"},{"blue","#bac9ea"},{"snow","#eff1fa"}}) do
    palette[#palette+1]=p
end
local s=px.sprite{w=320,h=34,palette=palette}
local c=s:cel("terrain",1)
local sin,round=math.sin,function(n) return math.floor(n+.5) end
local bark={"outline","hair_d","leather_d","hair","leather","hair_l","leather_l","skin_d"}
local function band(stations,shift)
    for i=2,#stations do
        local a,b=stations[i-1],stations[i]
        for x=a[1],b[1] do
            local t=(x-a[1])/(b[1]-a[1])
            local top=round(a[2]+t*(b[2]-a[2]))
            local bot=round(a[3]+t*(b[3]-a[3]))
            local u=math.pi*2*x/319
            for y=top,bot do
                local d=y-top
                local v=d/math.max(bot-top,1)
                local grain=d+1.6*sin(5*u+v*5)+.6*sin(14*u+v*8)
                local split=sin(grain*1.52)+.42*sin(grain*2.7+u*21)
                local light=6.6-5.8*v+shift+1.36*split+.88*sin(9*u+3*v)
                if split<-.95 then light=light-2 end
                if y==bot then light=1 end
                c:px(x,y,bark[math.max(1,math.min(8,round(light)))])
            end
        end
    end
end
-- Bare twigs fork beneath the two thicker joints.
band({{22,9,15},{40,14,22},{48,24,28},{59,26,28},{73,22,22}},-2)
band({{49,25,27},{54,29,30},{64,32,32}},-2)
band({{172,13,13},{188,22,24},{203,20,25},{220,11,19},{229,9,12}},-2)
band({{187,23,24},{196,28,29},{209,28,28}},-2)
band({{257,9,14},{269,15,20},{279,22,26},{290,22,24},{300,19,19}},-1)
band({{279,24,25},{287,28,29},{293,28,28}},-2)
band({{0,2,16},{11,2,16},{24,1,13},{38,2,19},{50,3,18},{64,1,12},
    {80,1,15},{93,2,21},{106,2,20},{129,1,13},{141,2,14},{158,1,11},
    {173,2,14},{187,1,18},{203,1,14},{219,2,19},{232,1,21},{248,2,15},
    {266,1,12},{282,2,17},{297,2,13},{311,2,16},{319,2,16}},0)
-- The bark rolls up over the two knots.
for _,p in ipairs({{96,12},{227,13}}) do
    local x,y=p[1],p[2]
    band({{x-23,6,6},{x-11,y-4,y},{x-5,y-7,y+3},{x+3,y-7,y+5},
          {x+14,y-3,y+1},{x+24,6,6}},0)
    for i,col in ipairs({"leather","hair_l","hair_d","outline"}) do
        c:ellipse(x,y-1,8-i*2+1,5-i,col,true)
    end
    c:path({{x-6,y-3},{x-3,y-5},{x+1,y-5}},"skin_d")
end
c:path({{7,10},{20,7},{29,8},{40,13},{48,13}},"hair_d")
c:path({{27,7},{33,8},{40,11}},"skin_d")
c:path({{136,11},{151,7},{160,7},{172,10}},"hair_d")
c:path({{145,7},{153,5},{158,5}},"leather_l")
c:path({{254,9},{264,7},{271,7},{282,12}},"hair_d")
-- Meltwater collects under the sheltered bends.
for _,p in ipairs({{70,12,8,1},{75,13,18,2},{81,14,9,1},{241,16,14,2},{248,15,8,1}}) do
    local x,y,h,r=table.unpack(p)
    for j=0,h do
        local w=round(r*(1-j/h))
        for k=-w,w do
            local col=k==w and "ice" or "blue"
            if k==-w and j>2 and j<h*.68 then col="snow" end
            c:px(x+k,y+j,col)
        end
    end
end
-- Snow is level at the feet, scalloped on the windward face.
for x=0,319 do
    local u=math.pi*2*x/319
    local h=round(4+1.1*sin(6*u)+.72*sin(16*u)+.38*sin(31*u))
    for y=0,h do
        local col="snow"
        if y==h then col="ice"
        elseif y>1+.6*sin(10*u+y) then col="blue" end
        c:px(x,y,col)
    end
end
return s

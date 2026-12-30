-- Cooled Flows, curling breaker. One frame at (296,120).
local s = px.sprite{w=352,h=128,palette=require("palette")}
local c = s:layer("breaker")
local sin, floor = math.sin, math.floor
local dark,deep,sea,lit,flash = "pants_d","pants","rune_d","rune","rune_l"

-- Shadow at the foot of the wave and the receding shoulder.
c:poly({{7,104},{134,100},{182,6},{210,9},{252,22},{278,30},
    {311,41},{337,46},{349,47},{349,124},{178,124},{75,120},{32,116}},sea)

-- Follow the streamlines up from the shallows and around the hollow lip.
-- Each station has coordinates for the inside edge and the far shoulder.
local stations = {
    {5,104,10,109}, {42,101,65,117}, {87,96,137,123},
    {116,87,204,120}, {138,77,260,101}, {151,62,307,70},
    {146,50,304,42}, {136,45,270,29}, {122,46,221,11}, {104,54,182,6}
}
local function curve(i,k,u)
    local a,b = stations[math.max(1,i-1)][k], stations[i][k]
    local d,e = stations[i+1][k], stations[math.min(#stations,i+2)][k]
    return b+u*.5*((d-a)+u*(2*a-5*b+4*d-e+u*(3*b-3*d+e-a)))
end

-- Map depth and distance along the curl onto each pixel.
local face = {}
for i=1,#stations-1 do
    for j=0,180 do
        local u=j/180
        local x,y=curve(i,1,u),curve(i,2,u)
        local dx,dy=curve(i,3,u)-x,curve(i,4,u)-y
        for k=0,400 do
            local v=k/400
            local bend=4*v*(1-v)*u*u*(i==9 and 1 or 0)
            local px,py=floor(.5+x+dx*v-4*bend),floor(.5+y+dy*v-8*bend)
            face[py*352+px]={i+u,v}
        end
    end
end

-- Sun passes through the thin wall. Keep the thicker water dark.
for index,point in pairs(face) do
    local x,y=index%352,index//352
    local t,v=table.unpack(point)
    local band=69*v+1.05*sin(2*t+9*v)+.26*sin(5*t-17*v)
    local ridge=sin(band)+.55*sin(2.4*band+t)+.5*sin(6*t+band*.6)
    local light=1.88-2.98*v+.69*sin(t*1.05-.8)+ridge*.67
    if t<3 then light=light-(3-t)*.79 end
    if t>6.5 then light=light+.85*sin((t-6.5)*.95) end
    -- Short facets catch the sun at different angles along a single swell.
    local facet=sin(10*t+v*60)+.58*sin(5*t-105*v)+.51*sin(21*t+v*109)
    local fine=sin(band*4+sin(t*12)+.35*sin(x*.93+y*.47))
    if facet>1.3 then light=light+.87 elseif facet<-.96 then light=light-.68 end
    light=light+.22*fine
    local col=sea
    if light<-.9 then col=deep end
    if light<-1.92 then col=dark end
    if light>1.29 then col=lit end
    if light>2.77 or (v<.035 and t>3) then col=flash end
    if v<.18 and t>2.7 and t<6.2 and ridge+.3*fine>.49 then col="brass_l" end
    c:px(x,y,col)
end

-- Below the shoulder a fold rises back into shadow, breaking the long arcs.
local function shard(col,points)
    local path={}
    for i=1,#points,2 do path[#path+1]={points[i],points[i+1]} end
    c:poly(path,col)
end
shard(deep,{293,37,310,43,338,48,349,49,349,64,323,63,308,71,317,57,310,46})
shard(dark,{302,42,326,50,315,49,322,56,310,44})
shard(sea,{317,45,349,51,349,56,335,54})
shard(lit,{285,34,308,41,330,46,317,45,302,41,306,44})
shard(lit,{308,52,312,58,306,67,307,61})
shard(deep,{195,122,239,107,300,75,322,67,349,64,349,124,201,124})
shard(sea,{179,120,222,107,282,84,301,71,314,68,295,81,257,100,267,98,214,119})
shard(dark,{229,123,271,102,288,89,321,74,306,76,335,68,317,79,296,100,305,96,274,115})
shard(sea,{260,123,303,105,327,81,349,69,349,124})
shard(deep,{288,121,312,109,343,81,349,79,349,104,319,118,329,109})
shard(sea,{310,110,336,88,324,103})
shard(lit,{174,119,237,101,278,85,257,95,242,99,247,99,210,111,225,108,193,118})
shard(lit,{263,92,302,70,291,80,281,85,286,80})
shard(lit,{293,78,313,66,325,63,313,69})
shard(lit,{324,70,341,63,349,64,349,67,338,66})
shard(lit,{315,100,325,85,342,77,329,86})
shard(lit,{262,119,293,106,308,94,303,101,285,112})
shard(lit,{299,119,330,107,315,115})
shard(lit,{326,119,349,104,349,109})
shard(lit,{337,95,349,81,347,88})
shard(sea,{252,117,272,106,281,100,275,107})
shard(sea,{275,103,297,85,312,80,296,89,298,90})

shard(deep,{179,122,210,113,199,119,228,112,193,124})
shard(lit,{191,122,222,113,210,119})
shard(sea,{215,123,238,115,233,119,253,112,238,122})
shard(sea,{300,121,349,112,340,118,349,117,349,124})
shard(dark,{333,99,347,85,340,95})
shard(dark,{329,51,349,57,349,61,340,59})
shard(sea,{319,60,327,59,337,61,326,62,317,65})
shard(lit,{337,48,349,50,349,51})
shard(flash,{197,114,221,107,211,111})
shard(flash,{242,100,258,94,251,98})
shard(flash,{271,88,284,81,279,85})
shard(flash,{305,71,313,66,317,66})
shard(flash,{321,90,328,84,326,87})
shard(flash,{283,111,294,105,290,109})

-- Split reflections on the low toe and along the shoulder.
for _,p in ipairs({
    {11,105,14,lit},{19,107,7,flash},{31,104,10,lit},{43,104,7,sea},
    {41,109,8,lit},{50,114,13,deep},{57,110,18,sea},{66,112,8,lit},
    {61,102,11,flash},{69,101,5,"brass_l"},{74,116,17,deep},
    {89,111,9,lit},{94,118,12,sea},{88,97,8,flash},{100,108,8,lit},
    {113,119,17,lit},{131,117,9,lit},{150,121,18,deep},{161,118,10,lit},
    {241,121,10,lit},{263,116,6,lit},{322,48,5,lit},{307,74,6,lit},
    {320,71,5,lit},{341,64,5,flash},{341,114,8,lit}
}) do
    c:fill(p[1],p[2],p[3],1,p[4])
end
c:outline("outline")
return s

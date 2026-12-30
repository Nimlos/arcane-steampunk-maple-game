-- Broken reflections under the floating orchards.
local palette={table.unpack((require("palette")))}
local function ramp(name,colors)
    for i,c in ipairs(colors) do palette[#palette+1]={name..i,"#"..c} end
end
ramp("jade",{"0e1e23","102729","133030","163939","1a4341","20504a",
    "295c55","336a61","40786b","528979","63998a","71ab96","88c6a9","a4d7b6","c4e6bb"})
ramp("beam",{"172627","1c302c","253a30","2c4537","36513d","455e42",
    "516d4e","647c56","758e63","879e71","99ad80","aabe89","c7cf91","e3d994","ffe8a0"})
ramp("sun",{"a9aa70","dab85b","f7d565","ffed99","fff9c4"})
local s=px.sprite{w=640,h=188,palette=palette}
local c=s:cel("lagoon",1)
local sin,abs,floor=math.sin,math.abs,math.floor
local function noise(a,b)
    local n=(a*47611+b*871123+7981)&0xffffffff
    n=((n ~ (n>>9))*12913581)&0xffffffff
    return ((n ~ (n>>15))%997)/997
end
local function crown(x,center,width)
    return math.max(0,1-abs(x-center)/width)
end
-- Overlapping curtains of jade. The gaps beneath two shafts of sun
-- pick up yellow ochre, particularly in the shallows on the right.
for y=0,187 do
    local depth=math.max(0,1-y/96)
    local near=math.max(0,(y-145)/42)
    for x=0,639 do
        local shift=noise(x//21,y)-.5
        local u=floor(x+sin(y*.43+x*.045)+shift*(2+y*.024)+sin(y*.13)*1.3)
        local aperture=crown(u,410,97)+.65*crown(u,182,76)+.5*crown(u,561,42)
        local beam=crown(u,474,39)+.56*crown(u,378,46)+.45*crown(u,68,31)
        local grain=noise(u//11,37)*2.7+noise(u//4,9)*1.8-2.25
        local v=1.55+depth*7.7+near*2.7+aperture*(depth*5+1)+beam*2.7
        v=v+grain*(.48+depth*.7)+noise(x//16,y//3)*.95-.4+sin(u*.082)*.6
        if y<3 then v=v+1.6 end
        local gold=beam+noise(u//5,42)*.58+shift*.16>.94
        c:px(x,y,(gold and "beam" or "jade")..math.max(1,math.min(15,floor(v+.5))))
    end
end
-- Horizontal ribbons break the mirrored columns at the distant bank.
for i=1,130 do
    local x=floor(640*noise(i,5))
    local y=floor(17*noise(i,21)^2)
    c:fill(x,y,2+i%19,1,"jade"..math.min(15,9+i%4+floor(3*crown(x,415,100))))
end
-- Tiny paired gold slivers with a bright lip on the windward side.
for i,p in ipairs({
    {11,16,20},{52,8,7},{86,23,11},{148,13,16},{275,6,9},{348,15,28},
    {377,26,18},{403,9,10},{460,5,12},{488,23,31},{537,11,15},{604,17,25},
    {3,33,23},{40,48,30},{117,41,12},{191,57,20},{243,32,14},{316,54,24},
    {464,56,36},{589,40,9},{604,53,31},{93,129,20},{387,135,13},
    {159,153,23},{220,176,37},{350,166,28},{462,171,24},{484,160,14},{546,181,15}
}) do
    local x,y,w=table.unpack(p)
    c:fill(x,y,w,1,"sun"..(1+i%2))
    c:fill(x+w//4,y,w//2,1,"sun"..(3+i%2))
    c:fill(x+w+2,y,2,1,"sun3")
    if w>=18 then
        c:fill(x+w//3,y-1,w//4,1,"sun3")
        c:fill(x+w//2,y,3,1,"sun5")
        c:fill(x+w//2-3,y+1,w//3,1,"sun2")
        c:fill(x-5,y,3,1,"sun1")
    end
end
return s

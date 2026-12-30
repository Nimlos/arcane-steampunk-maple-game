-- Fern Pools, exposed roots on the bank, 51 x 39. The crown enters at (38,0).
-- Reedbank Trail's tapered cubics, with small feeders following the stone seams.
local curves = require('arcane.curves')
local p = {table.unpack((require('palette')))}
p[#p+1] = {'bark', '#d38b52'}
p[#p+1] = {'ridge', '#efbe73'}
local s = px.sprite{w=51, h=39, frames=1, palette=p}
local c = s:cel('roots',1)

local function root(width, start, bend, turn, tip)
    local path = curves.cubic(start,bend,turn,tip,64)
    for i,q in ipairs(path) do
        local r = math.floor(width*(1-(i-1)/#path))
        c:circle(q[1]+1,q[2]+1,r,'outline',true)
    end
    for i,q in ipairs(path) do
        local r = math.floor(width*(1-(i-1)/#path))
        c:circle(q[1],q[2],r,'leather_d',true)
        if r>0 then c:circle(q[1]-1,q[2],r-1,'leather',true) end
    end
    for i,q in ipairs(path) do
        local r = math.floor(width*(1-(i-1)/#path))
        local k = i<39 and 'leather_l' or 'leather'
        if width>1 and i<48 then
            k = (i<15 or (i>21 and i<33)) and 'bark' or 'leather_l'
        end
        c:px(q[1]-r,q[2],k)
    end
end

-- Far side of the fork, hooking around the right stone.
root(0.9,{43,12},{42,17},{47,18},{44,21})
root(1.6,{40,4},{46,9},{40,11},{48,16})
root(0.9,{35,20},{37,24},{33,26},{37,30})
root(0.9,{32,24},{29,27},{33,31},{30,34})
root(1.9,{36,9},{30,17},{39,18},{28,29})

-- Fine roots disappearing behind the diagonal trunk.
root(0.9,{11,24},{8,27},{13,32},{7,36})
root(0.9,{14,22},{9,23},{9,26},{2,27})
root(1.3,{18,19},{7,24},{12,28},{1,34})
root(0.9,{17,30},{18,33},{14,34},{15,37})
root(1.5,{18,19},{12,25},{20,29},{11,37})
root(0.9,{23,27},{25,31},{20,31},{22,35})
root(1.8,{24,16},{17,24},{29,24},{18,34})
root(1.4,{27,16},{26,20},{31,20},{26,25})

-- Crown and sunlit ridges.
root(1.7,{40,1},{41,11},{33,14},{41,21})
root(2.6,{38,2},{33,20},{15,14},{8,30})
root(1.4,{34,10},{26,14},{26,9},{21,15})
c:path({{36,5},{34,9},{29,13},{25,15}},'bark',false)
c:line(30,12,32,10,'ridge')
c:line(16,19,20,17,'ridge')
c:line(12,23,14,21,'bark')
c:line(21,21,21,23,'bark')
c:line(34,17,34,19,'bark')
c:px(16,27,'bark')
return s

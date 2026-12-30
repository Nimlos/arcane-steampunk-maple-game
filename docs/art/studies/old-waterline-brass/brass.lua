-- Old Waterline. Brass socket, captive eye and hanging ring.
local palette={table.unpack((require("palette")))}
palette[#palette+1]={"spark","#fff5b4"}
local s=px.sprite{w=24,h=42,palette=palette}
local c=s:cel("brass",1)
local shades={["#"]="outline",d="leather_d",b="brass_d",g="brass",y="brass_l",
              ["*"]="spark",p="rune_d",i="iron_d",t="iron",l="iron_l"}

-- Flanged socket set into the band.
c:grid(6,1,{
 "....#####....",
 "..##ggy**##..",
 ".#ppbggyyyg#.",
 ".#tbdddbgyg#.",
 "#ipd####dbyy#",
 "#ib######bgg#",
 "#ib######bbg#",
 ".#db####dbb#.",
 ".#dbbbbbbdp#.",
 "..##ddddi##..",
 "....#####...."
},shades)

-- Warm sky on the outer right and the lower inside lip.
c:grid(1,12,{
 "........######........",
 "......##bbbggg##......",
 ".....#ptggddbyyy#.....",
 "....#ptgbd##ddgy*#....",
 "...#ptgb##..##dgy*#...",
 "..#ipgb#......#dgy*#..",
 "..#tgb#........#bgy#..",
 ".#itgb#........#dgyy#.",
 ".#pgb#..........#bgy#.",
 "#iptb#..........#bgyy#",
 "#itgb#..........#dggy#",
 "#itgb#..........#dbgy#",
 "#ibgy#..........#dbgy#",
 "#ibgy#..........#dptg#",
 "#ipty#..........#iptg#",
 "#iptg#..........#ipbg#",
 "#ipgy#..........#dbgg#",
 "#ibgy#..........#dbgg#",
 ".#bgy#..........#dbb#.",
 ".#dgyy#........#dbgb#.",
 "..#bgy#........#bgp#..",
 "..#dgy*#......#bgpb#..",
 "...#bgyy##..##bgpb#...",
 "....#dbgyyygggtpb#....",
 ".....#dbbgggptib#.....",
 "......##dbbppb##......",
 "........######........"
},shades)

-- The turned eye passes in front of the heavy ring.
c:grid(8,5,{
 "...#####...",
 "..#gy**y#..",
 "..#bgygyy#.",
 "...##dbgy#.",
 ".....#dgyy#",
 ".....#dbgy#",
 ".....#ipty#",
 ".....#iptg#",
 ".....#ibgg#",
 ".....#dbgg#",
 ".....#dbg#.",
 "....#dgbb#.",
 "..#ptgbbd#.",
 "..#ipggb#..",
 "...#dbb#...",
 "....###...."
},shades)
return s

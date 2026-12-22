-- The swallow compass. An apprentice traveller at the edge of a sky port.
-- Right-facing 64 x 64 study. Feet centred at (32,56). Light from high left.
local base = require("palette")
local palette = {table.unpack(base)}
-- Local colours for this direction study. A letter is one painted pixel.
local ramps = {
  -- Night ink, blue-black curls, storm cloth, glancing sky light
  {"x","#151327"},{"n","#201e38"},{"v","#303055"},{"b","#414775"},
  {"u","#656ea0"},{"t","#389aab"},{"T","#8ae3cd"},
  -- Warm brown skin, freckles and rolled sleeves
  {"m","#642c32"},{"s","#a14334"},{"a","#da7041"},{"p","#ffab60"},
  {"h","#ffd78e"},{"w","#fff4d2"},{"c","#e9b881"},{"d","#b77b59"},
  -- Vermilion lining, saffron oilskin, brass
  {"r","#571c30"},{"R","#982033"},{"f","#df3a28"},
  {"o","#b04c18"},{"k","#e5780b"},{"y","#ffae16"},{"g","#ffe273"},
  -- Leather, bright leather edge and metal reflections
  {"l","#402033"},{"j","#76362e"},{"e","#b55a32"},{"i","#f78d44"},
  -- Fire in the compass glass
  {"q","#10506a"},{"z","#088e92"},{"A","#1cddbb"},{"B","#86ffd2"},{"W","#f3ffdc"},
}
local key = {}
for _,swatch in ipairs(ramps) do
  palette[#palette+1] = swatch
  key[swatch[1]] = swatch[1]
end
local s = px.sprite{w=64,h=64,palette=palette}

-- Two profiles. Lowering the chin foreshortens the cheek, tips the pin
-- and brings the far curl over the brow.
local function head(c,x,y,down,blink,wind)
  if down then
    c:grid(x,y,{
      "..............gt......",
      "...............bt.....",
      ".......ggggxxx.nt.....",
      "....gyybvvnxxxnn......",
      "...gbvnnvvbbvvnbt.....",
      "..yvvnnbbuuvvnnnvt....",
      ".gvnvbvvbnnaaaaaab....",
      "gvnnbvnnvvaapappavt...",
      "bvnbvnggvnxmaaxxaax...",
      "vnbvbnkygnavapaaxx....",
      "nvbbvnggynsavxwwxxp...",
      "nvnvnnypsmmvaapwqaph..",
      ".vnvnvmsssvxaaasapx...",
      ".nnxnxxnxsaapaammx....",
      "...nx.xxmssaaapxx.....",
      "........xmmssxx.......",
      "..........xssx........",
    },key)
    if blink then c:grid(x+13,y+9,{"apaax","aapap","aaxxsa"},key) end
  else
    c:grid(x,y,{
      ".............ygt......",
      "...............bt.....",
      "........yyggxxnt......",
      ".....gybbvvnxxxn......",
      "...ggbvvnnbbbvvnbt....",
      "..ybvnnvvbuuvvnaaat...",
      "..gvvvbvvbvnnaaxxaax..",
      ".gvnvbvvbnvnapaaaap...",
      "gbvnnggbvvnaaxxxxt....",
      ".vnbvbkygnasaxwwxxa...",
      "ynvbbngggnsavapwqphm..",
      ".nvnnnnypsmxaaasapax..",
      "..nvvnvmnasvaaasaax...",
      ".nnxnxxxmxsaaaamwwx...",
      "..nnnx.xxmsaaaammx....",
      ".........xmsaapxx.....",
      "..........xssx........",
    },key)
    if blink then c:grid(x+13,y+8,{"aapap","aapap","aaxxp"},key) end
  end
  if wind < 0 then
    c:grid(x-4,y+3,{"..gg......","...nygggyy",".....vvb..","...bvvv...","ygbv......",".nvb......","..nn......"},key)
  elseif wind > 0 then
    c:grid(x-3,y+5,{"....gyb",".gggbv.","gyv....","t......","..bv...",".bn....","n......"},key)
  else
    c:grid(x-3,y+5,{"..yggyb","gybv...","tbv....",".......","..bv...",".bn....","n......"},key)
  end
end

local function jacket(c,x,y)
  c:grid(x,y,{
    ".......xlssx..",
    "....xxllsaax..",
    "..xjexlclxslx.",
    "..xejjdwcxxcx.",
    ".xejjdwwccxdx.",
    ".xjjdwwcdcwcx.",
    "xjjdcdccdcwcx.",
    "xldddcccdcccx.",
    "xlldddcddcdxx.",
    "xnxxlllllllx..",
    "xvvljeejjggyxx",
    "xvvnxllllgogtx",
    "xnnnnnxnnxttx.",
  },key)
end

local function nearArm(c,x,y)
  c:grid(x,y,{
    "....xdwcwx",
    "...xccwwcx",
    "...cdccwdx",
    "...xcwwwhx",
    "....xcddx.",
    "....xaasx.",
    "...xpaasx.",
    "...xpasx..",
    "...xaasx..",
    "..xpasx...",
    "..xpasx...",
    "..xpaaax..",
    "..xaaspx..",
    "..xaamx...",
    "...xxx....",
  },key)
end

local function bag(c,x,y)
  c:grid(x,y,{
    ".........cwx",
    ".....hccjchx",
    ".whhcwwdjwdx",
    "wddwccdljxxx",
    "wmhwdmljeiex",
    "cwwdljjjeejx",
    "..xlieejjjjx",
    ".xjeijjllljx",
    ".xejggglljex",
    "xejlgogjjjex",
    "xljjkyklljex",
    "xljjliljjllx",
    ".xlllllllxx.",
    "..xxxxxxx...",
  },key)
end

local function legs(c,x,y)
  c:grid(x,y,{
    "............xnvnvnvnxx....",
    "...........xnvvnvnvnvtx...",
    "..........xnvbvnvnvnvtx...",
    ".........xnvbvnvvnvvvvt...",
    "........xnvbvnvvnnvbvvtx..",
    ".......xnvbvnvvnnnvvbvvtx.",
    "......xnvbvnvvnnnxnvvvbbt.",
    ".....xnvbvnvvnnnxnnvvvbbtx",
    "....xnvbvnvvnnnx.xnnnvvvvt",
    "...xnvbvnvvnnnx..xnvnnnvvx",
    "..xnbbnnvvnnnx...xvvnnbvtx",
    ".yvbvnnvvvnnx.....xvnnvvx.",
    "yvvnnvvvnnnx......xnvvvnx.",
    "gxnvvvnnnxx.......xnvnnx..",
    ".xvvnnnnx.........xvvccx..",
    "hccvvnnx.........xccwhhhx.",
    ".wcccddx.........xcwwwcdx.",
    "..xpdccx..........xddaxx..",
    ".xpasx.............xpasx..",
    ".haax..............xaasx..",
    "xpasx..............xpasx..",
  },key)
end

local flat = {
  "..yjejjx....",
  ".ijljlgyx...",
  ".xljjejjx...",
  ".xjjejyjx...",
  ".xlljelgyx..",
  "xljjljeiix..",
  "xljjeejjeijx",
  "xlljjjljjjlx",
  "xxx..xxxxxx.",
}

-- Five hand-drawn folds take each edge from a tight curl to full stretch.
-- The inner ends sit under the hood and the rolled chart. The smaller
-- tab at the back is caught by each gust before the scalloped lower hem.
local topFold = {
  {
    ".....ggggg................",
    "...ggyyykyyg..............",
    "..gykkokkyyyyg............",
    ".gykoRokkkkyyyg...........",
    "gyoRrrRookkkkyyyggg.......",
    "gfr..rrRffoookkyyyyyyg....",
    "r.....rrRfffoooookkyyyyg..",
    "......rRRoofkkyyykkkkkkkgg",
    ".......rrRfooyyyyyyyyykkoo",
    "........rRfoookkkkkkkkkool",
    "..........rrrrroooooooooll",
  },{
    "......gggggg..............",
    "....ggyyyykyyg............",
    "..ggyykkokkyyyyg..........",
    ".gykkokRkkkkyyykyggg......",
    "gyokRrrRookkkykkkkkyyygg..",
    "gfr..rrRffoookkkyyyyyyyygg",
    "r.....rrRRffoookkyyykkkkko",
    "......rrRffoookkyyyyyyyyyk",
    ".......rrRfooyyyyyyyyyoogy",
    "........rRfoookkkkkkkkoool",
    "..........rrrooooooollll..",
  },{
    "........gyyyyggg..........",
    "......gyykkyyyyyyg........",
    "....gykkookkkkyyyyyg......",
    "..gykkokkyyykkkkyyyyyyyggg",
    ".ygkoRkkkkyyykkkkkkkyyyyyo",
    "ygkRrrRookkkykkkkkkkooooyy",
    "ofRrrrRffoookyykkkkkkkyyyy",
    "r....rrRRfffffookkkkkkykko",
    "......rRRooyyyyyyyyyyyyoog",
    ".......rrRRooyyykkkkkkkkko",
  },{
    "..........gggggg..........",
    ".......gggyyyyyyyygggg....",
    ".....ggyykkkyyyyyyyyyyyggg",
    "...ggykookkkkkkkkyyyyyykkk",
    "..gykkokRkkkkkkkkkkkkkkooo",
    ".gykoRrrRoookkkyyykkoookkk",
    "gyorrr..rrRffoookkkyyyyyyy",
    "goR.......rrRfffoooooookko",
    "r..........rrRfffooyyyyyoy",
    ".............rRfooyyykkkko",
  },{
    "...........ggggggg.........",
    "........gggyyyyyyyyyggggggg",
    "......gyykkkyyyyyyyyyyykkko",
    "....gyykkokkkkkkkkkkkkkkkoo",
    "...gykkkoRookkkkkkkkooooyy.",
    "..gykkoRrrRfoooookkkkkkyyy.",
    ".gykoRrrr.RRRffoooooooookk.",
    "gyorrrr....rrRffffffffffoo.",
    "goR..........rrRRooyyyyyyy.",
    "or............rrRRooyyykkk.",
  }
}
local lowerFold = {
  {
    ".........ggggggg................",
    "......gggyyyykkkyyyygg...........",
    "...gggyykkkyyyyyyyyyyyyggggggg...",
    "..gyykkkookkkyyyyyykkyyykykkkko..",
    ".gykkkkoookkyyyykkyykyykoooyyykk.",
    "gokkykkkkyyykkkookyyykkyykkool...",
    "rrrRgyyykkkoookkkyykkkykkolll....",
    "...rRgykkokkkkkkyykkkgyox.......",
    "....rfgykkggkkkkkykkgorx........",
    "...RffggyRrggkkkkggyRx..........",
    "..RfRrrRRrrRRggggyRx............",
    "..fRr....rrrRfffrRx.............",
    "..r.......rRfffRx...............",
    "...........rRffx................",
    ".............rx.................",
  },{
    "..........gggggygggg............",
    "......ggggyyykkkyyyyygggggg.....",
    "....ggyykkkyyyyyyyyyyyyyykyygggg",
    "..ggykkoookkkyyyyyykkyyykykkkkoo",
    ".gykkkkoookkyyyykkyykyykoooyyykk",
    "ggokkykkkkyyykkkookyyykkyykkool.",
    "grrRgyyykkkoookkkyykkkykkolll...",
    "....rgykkokkkkkkyykkkgyox.......",
    "....rfgkkggkkkkkykkgorx.........",
    "....RffggRrggkkkkggyRx..........",
    "...RfRrRRrrRRggggyRx............",
    "...frR....rrRfffrRx.............",
    "...r.......rRfffRx..............",
    "............rRffx...............",
    "..............rx................",
  },{
    "...........gggyyyyyggggggggg....",
    ".......ggyyykkkkkyyyyyygyyykkyyy",
    "....ggyykookkkkkkkkyyyykkyykkkyy",
    "..gyykkkookkkyyyyyykkykkykkkoyyy",
    ".gykkkkoookkyyyykkyykyykoooyyykk",
    "ggokkykkkkyyykkkookyyykkoyyykkko",
    "ggrrRkyyyykkkoookkkyykkogykkolll",
    "g....rgyykkokkkkkkyykkggyox.....",
    ".....rfgykkggkkkkkykkgorx.......",
    ".....RffggyRrggkkkkggyRx........",
    "....RfRrrRRrrRRggggyRx..........",
    "....ffRr..rrrRfffrRx............",
    "....fR......rRfffRx.............",
    ".....r.......rRffx..............",
    "...............rx...............",
  },{
    "..............ggyyyyyygggggggggg",
    "..........ggggyykkkyyyyyyyykkkyy",
    ".......gggyykkokkkkyyyyyyykkkyyk",
    "....gggyykkookkkyyyyyykkykkkkyyy",
    "...gyykkkoookkkyyyyykkyykkyykkko",
    "..gykkkkoookkyyyykkyykyykoookkol",
    ".ggokkykkkkyyykkkookyyykkoykkoll",
    ".ggrrrkyyyyykkkoookkykkkgyox....",
    "gg....rgyykkokkkkkkykkgorx......",
    "g.....rfgykkggkkkkggyRx.........",
    ".....RffggyRrRggggyRx...........",
    "....RfRrrRRrrRfffrRx............",
    "....ffR.....rRfffRx.............",
    "....fR.......rRffx..............",
    "....r..........rx...............",
  },{
    ".................gggyyyyyggggggg",
    "..............ggyyyyyyyyyyykkkyy",
    "..........gggyyykkkkyyyyykkkyykk",
    ".......gggyykkkkyyyyyyykkkkyykoo",
    ".....ggyykkkkkkyyykkkkykkkkykooo",
    "...ggyykookkkyyykkkookyyykkoooll",
    "..gyyykoookkyykkkoookkkyykkolll.",
    ".gyyykkkookkkokkkkkkyykkggyox...",
    ".ggrrrykkykkggkkkkkykkgorx......",
    "gyR...rgyyyyRrggkkkkggyRx.......",
    "go....rffggyRrRRggggyRx.........",
    "r....RffRrrRrrRfffrRx...........",
    ".....ffR....rRfffRx.............",
    ".....fR......rRffx..............",
    ".....R.........rx...............",
  }
}
local function cape(c,x,y,t)
  local function wave(delay)
    return math.sin((t-delay)*math.pi/12)
  end
  local a,b = wave(0),wave(2)
  local function fold(v)
    if v < -0.82 then return 1 end
    if v < -0.33 then return 2 end
    if v <  0.33 then return 3 end
    if v <  0.82 then return 4 end
    return 5
  end
  local upper,lower = fold(a),fold(b)
  local p = x+(upper>=4 and 1 or 0)
  local q = x+(lower>=4 and 1 or 0)
  local v = y+math.floor(a*1.2+0.5)
  local w = y+8+math.floor(b*1.6+0.5)
  c:poly({{p+9,v+5},{p+21,v+3},{p+26,y+6},{q+21,w+5},{q+10,w+4}},"o")
  c:grid(p,v,topFold[upper],key)
  c:grid(q,w,lowerFold[lower],key)
end

local function hood(c,x,y)
  c:grid(x,y,{
    ".....yyg......ggg........",
    "...ggRrrrgggyyyyygg......",
    "..gkRrryyyyyykkyyyykx....",
    "..yokyyykkkkoooooyyyox...",
    ".gyyykkkoooollllokkygy...",
    "gykkoooolllkkkyyyykooxy..",
    ".yooollkkyyyyyyykkkoxgygx",
    "..ollggyyykkkkykkkogxrrkg",
    "....gyyykkkkyyykkogxlkkgy",
    "...gyykkkkyyykoooglx.gygx",
    "..gykkkkyyykooogglx...gx.",
    ".gyyykkkkoooogglx........",
    "....gggkkkogg............",
    ".......ggg...............",
  },key)
end

-- The instrument stays level on her fingers. As the forearm lowers, the
-- elbow opens and the rolled sleeve travels out a pixel past the strap.
local function hold(sleeve,hand,lift,reach,light)
  local x,y = 45+reach,20-lift
  local elbow = 25-math.floor(lift/2)
  sleeve:poly({{35,21},{41,elbow-3},{43,elbow},{41,elbow+3},{38,elbow+3},{35,24}},"x")
  sleeve:poly({{35,22},{40,elbow-2},{41,elbow+1},{39,elbow+2},{37,elbow+1}},"d")
  sleeve:line(36,22,39,elbow,"c")
  sleeve:poly({{40,elbow-1},{x+1,y-1},{x+2,y+2},{42,elbow+2}},"x")
  sleeve:poly({{41,elbow-1},{x+1,y},{x+1,y+2},{42,elbow+1}},"s")
  sleeve:poly({{41,elbow-1},{x,y},{x+1,y+1},{42,elbow}},"a")
  sleeve:line(41,elbow-1,x,y,"p")
  sleeve:grid(38,elbow-2,{"..h.","cwh.","wwch","ccdc",".ddx"},key)
  hand:grid(x,y-6,{
    "..........ggx",
    ".........gjlx",
    "........yklex",
    "...xxxxgyiij.",
    ".xgBATggyixx.",
    ".xkygykexlgox",
    "paplljjpixxx.",
    "aahppppax....",
    "aaasssx......",
  },key)
  local glass = {"qzt","zAT","BAW","WWW"}
  hand:grid(x+3,y-2,{glass[light]},key)
  if light==4 then
    hand:line(x+1,y-1,x+3,y-1,"B")
    hand:px(x+7,y-2,"T")
  end
  return x+4,y-2
end

-- The two blades share a pivot. The short blade is seen across the long
-- wing on the downstroke. Offsets are measured from the bright centre.
local wings = {
  {"........W.....",".W......AB....","..WB....zBB...","...BWB...AWB..",
   "....zBWBAWqB..","..AAABBWWWWWB.","....BAAAAq....","..BB..z.......",
   ".A............"},
  {"..............","..............",".........B....","WB......ABB...",
   "..BWBABAWWqB..","....zABWWWWWB.","..ABBAAAzq....",".B...Bq.......","A............."},
  {"..............","..............","..............","..............",
   "........WWqB..","....BAABWWWWB.",".BWBABBBBzq...","...zBBz.AA....",
   "..BAq....q...."},
  {"..............","..............","..............","..............",
   "........WWqB..","....ABBBWWWWB.",".BWBABBBAzq...","...zAABBAA....",
   "....BWz.BA....","...BBq..B.....","..BA..........",".W............"},
}
local function swallow(c,x,y,beat)
  local frame = ({1,2,3,4,3,2})[beat%6+1]
  c:grid(x-8,y-5,wings[frame],key)
end

-- Route back to the glass and take-off, in screen coordinates. Offset
-- the gliding poses after launch to give the needle a moment of weight.
local flight = {
  {56,8},{56,8},{57,8},{57,8},{57,8},{57,9},
  {56,9},{56,9},{55,8},{55,7},{55,7},{55,7},
  {55,7},{55,8},{56,8},{56,8},{56,8},{55,8},
  {55,7},{55,7},{55,8},{53,8},{51,10},{50,13},{49,17},
}
local launch = {
  {49,14},{50,11},{52,8},{54,6},{55,6},{56,6},
  {57,7},{57,7},{57,8},{57,8},{57,9},{57,9},
  {56,9},{55,8},{55,8},{55,7},{55,7},{55,7},
  {55,7},{56,8},{56,8},{56,8},{56,8},{56,8},
}
local function guide(c,t,x,y)
  if t<=20 or t>=51 then
    local pos = t<=20 and flight[t+1] or launch[t-47]
    swallow(c,pos[1],pos[2],t)
    local rise = t%8
    c:px(x+math.floor(rise*rise/12),y-2-rise,rise<4 and "B" or "A")
    local spark = (rise+4)%8
    c:px(x-2+math.floor(spark*spark/12),y-2-spark,"A")
  elseif t<25 then
    -- Fold to a downward point before dropping into the glass.
    local pos = flight[t+1]
    local fold = {
      {"BA....B.","..BA.BA.","...BWBAA",".A.BWB..","..AB....","...W...."},
      {"A...B...","BA..B...","..BBBBA.","..BWBA..","..BW....","..B....."},
      {"B....B","BA..A.",".BAAB.","..WW..","..WB..","..B..."},
      {"A..A",".BB.",".WW.",".B.."},
    }
    c:grid(pos[1]-2,pos[2]-2,fold[t-20],key)
  elseif t<=27 or (t>=45 and t<=47) then
    c:grid(x-3,y-4,{".B.....","....A..","...W...","..BWB..","ABWWWBA"},key)
  elseif t>=48 then
    local pos = launch[t-47]
    c:grid(pos[1]-3,pos[2]-3,{".....B.","B...AB.",".BA.BB.",".ABWWBA","..BW...","..A...."},key)
    c:line(x,y-1,pos[1]-1,pos[2]+2,"B")
  end
end

local function standingLegs(cel)
  legs(cel("Breeches"),17,27)
  cel("Back boot"):grid(14,47,flat,key)
  cel("Front boot"):grid(36,47,flat,key)
end

local function bearing(t)
  local function cel(name) return s:cel(name,t+1) end
  local lift,reach,light = 0,0,2
  if t>=19 and t<28 then
    lift=({0,1,1,1,1,1,0,-1,-2})[t-18]
    light=t<24 and 2 or 4
  elseif t>=28 and t<48 then
    lift = t<42 and -3 or ({-2,-2,-2,-1,-1,1})[t-41]
    light = t<30 and 3 or t<40 and 1 or t<45 and 2 or 4
    reach = t>=30 and t<45 and -1 or 0
  elseif t>=48 and t<=55 then
    lift=({2,2,2,1,1,1,0,0})[t-47]
    reach=t<52 and 1 or 0
    light=t<51 and 4 or 3
  end
  local cx,cy=hold(cel("Far sleeve"),cel("Compass"),lift,reach,light)
  cape(cel("Storm cape"),2,14,t+1)
  standingLegs(cel)
  local dip = (t>=27 and t<=45 or t>6 and t<=13) and 1 or 0
  jacket(cel("Shirt"),25,17)
  bag(cel("Chart case"),17,25+dip)
  nearArm(cel("Near sleeve"),25,22+dip)
  hood(cel("Hood"),15,14+dip)
  local face = cel("Face")
  local nod = t>=24 and t<=47
  local blink = t==25 or t==26 or t==43 or t==44
  local x,y = nod and 22 or 21,3+dip+(nod and 1 or 0)
  head(face,x,y,nod,blink,math.floor(math.sin(t*math.pi/12)+0.5))
  if light==4 then
    face:line(x+16,y+5,x+18,y+6,"T")
    face:px(x+16,y+(nod and 11 or 10),"T")
  end
  guide(cel("Needle"),t,cx,cy)
  s:duration(t+1,60)
end
for t=0,71 do bearing(t) end
s:tag("Bearing",1,72)

-- One stride, sixteen drawings. Each step moves the host 40 px. The
-- pressed sole, raised heel, toe push and folded instep have different cuts.
local soles = {
  flat = flat,
  roll = {
    "..iejj......",".ejjlgyx....",".xjjejjx....","xjljejyx....",
    "xljjlelix...","xljlejgyx...","xljejjleiix.","xxljjjjjeejx",
    ".xllljjjjjlx","....xxxxxxx.",
  },
  push = {
    "..yjj......",".iejjgy....","xjljejx....","xljljejx...",
    "xljjelyx...",".xjjjeljx..","..xljjiyx..","...xjljee...",
    ".....xleijx.",".....xljjjjx","......xxxxx.",
  },
  trail = {
    ".....yj....","...iejjx...",".xeljljyx..","xljjjejjx..",
    "xljjelgx...",".xjjjeix...","...xjljix..","....xleijx.",
    "....xljjjx.",".....xxxx..",
  },
  hang = {
    ".....ijjx.","...yjjjex.",".xjljllej.","xljjejyjx.",
    "xljjjjgx..",".xllejix..",".xljjlix..","..xljjeix.",
    "..xljjjjx.","...xxxxx..",
  },
  curl = {
    "...xyjeix.","..xljejjy.",".xljjjjlh.",".xljljgey.",
    ".xlejeeix.",".xjjlgyx..",".xljeix...",".xljjjx...",
    ".xlljjx...","..xxxx....",
  },
  raise = {
    "..xijjj.....","..xjelgyx...",".xljjjljx...","xljjjejyx...",
    "xljjjelgyyix","xlljjjjjejex","xlljjjjjjllx",".xxxllllxxx.",
    ".xx..xxx....",
  },
}
-- Knee, ankle and toe drawing. The opposite leg is half a cycle ahead.
local feet = {
  {41,39,42,47,"flat"}, {40,41,37,47,"flat"},
  {38,42,32,47,"flat"}, {35,41,27,46,"roll"},
  {31,40,22,45,"push"}, {27,39,17,42,"trail"},
  {25,37,15,37,"hang"}, {25,37,16,34,"curl"},
  {28,39,19,34,"curl"}, {32,41,22,35,"curl"},
  {37,41,27,37,"hang"}, {41,38,32,40,"trail"},
  {43,34,37,41,"push"}, {44,31,42,40,"roll"},
  {44,31,45,41,"raise"}, {43,35,45,45,"raise"},
}
local elbows = {
  {22,26,26,34},{23,28,28,35},{26,29,32,35},{30,30,38,32},
  {34,29,42,27},{38,27,45,22},{40,26,46,19},{42,25,47,18},
  {42,26,47,19},{41,28,47,21},{39,29,46,24},{37,30,45,28},
  {33,30,41,32},{28,28,36,32},{24,26,30,33},{22,25,26,33},
}
local function round(x) return math.floor(x+0.5) end
local function axis(x,y,u,v)
  local length=math.sqrt((u-x)^2+(v-y)^2)
  local dx,dy=(y-v)/length,(u-x)/length
  return function(t,r)
    return {round(x+t*(u-x)+r*dx),round(y+t*(v-y)+r*dy)}
  end
end
local function tube(c,p,start,tip,colour)
  c:poly({p(0,start),p(1,tip),p(1,-tip),p(0,-start)},colour)
end

local function runLeg(c,pose,hip,near)
  local x = near and 34 or 31
  local k,l,u,v,stamp = table.unpack(pose)
  local thigh,shin = axis(x,hip,k,l),axis(k,l,u,v)
  -- Breeches open over the knee and gather under the cuff.
  tube(c,shin,1.8,1.3,"m")
  c:path({shin(0.25,1),shin(1,1)},near and "a" or "s")
  c:path({shin(0.25,0),shin(1,0)},near and "p" or "a")
  c:poly({thigh(0,3.8),thigh(0.65,4.2),thigh(1,3),shin(0.36,2.4),
          shin(0.43,-2.5),thigh(1,-3.3),thigh(0.5,-4),thigh(0,-3.7)},
         near and "v" or "n")
  c:circle(k,l,3.5,near and "v" or "n",true)
  c:poly({thigh(0,1.6),thigh(0.7,2),shin(0.23,1.6),shin(0.22,-1),
          thigh(0.5,-0.5)},near and "n" or "x")
  if near then
    c:poly({thigh(0.1,-2),thigh(0.72,-3),thigh(1,-1.7),thigh(0.48,-1)},"b")
    c:path({thigh(0.33,-3.4),thigh(0.8,-3.8)},"t")
    c:path({thigh(0.55,3.3),thigh(0.82,3.3)},"b")
  end
  c:poly({shin(0.27,3),shin(0.27,-3),shin(0.5,-2.7),shin(0.5,2.7)},
         near and "c" or "d")
  c:path({shin(0.37,2),shin(0.37,-1)},near and "w" or "c")
  c:outline("x")
  c:grid(u-5,v,soles[stamp],key)
  if not near then
    c:replace("e","j"):replace("i","e"):replace("y","i")
  end
end

local function runArm(c,pose,near)
  local x = near and 34 or 38
  local u,v,a,b = table.unpack(pose)
  local sleeve,arm = axis(x,21,u,v),axis(u,v,a,b)
  tube(c,sleeve,2.4,1.7,near and "c" or "d")
  c:path({sleeve(0.4,-1),sleeve(0.9,-1)},near and "w" or "c")
  tube(c,arm,1.5,1.1,near and "s" or "m")
  c:path({arm(0,0),arm(1,0)},near and "a" or "s")
  local side = a>u and -1 or 1
  c:path({arm(0.2,side),arm(0.9,side)},near and "p" or "a")
  c:path({sleeve(0.8,-2),sleeve(0.8,2)},near and "w" or "c")
  c:grid(a-1,b-1,{"ppp.","ahaa","saas",".sm."},key)
  if not near then c:replace("p","a"):replace("h","p") end
  c:outline("x")
end

local function runningBody(cel,hip,dip,lag,near,far,arm,other,lean,phase)
  runArm(cel("Far sleeve"),other,false)
  cape(cel("Storm cape"),2,11+lag,phase)
  runLeg(cel("Back boot"),far,hip,false)
  runLeg(cel("Front boot"),near,hip,true)
  local body=cel("Shirt")
  body:poly({{30,hip+1},{32,19+dip},{38,18+dip},{41,22+dip},{37,hip+2}},"x")
  body:poly({{31,hip},{33,20+dip},{38,19+dip},{40,22+dip},{36,hip+1}},"d")
  body:line(39,20+dip,37,hip-3,"w")
  body:line(31,hip-2,37,hip-2,"l")
  body:line(33,hip-1,36,hip-1,"j")
  body:px(36,hip-2,"g")
  body:line(30,hip-3,36,19+dip,"l")
  body:line(30,hip-4,35,19+dip,"e")
  body:grid(34,hip-4,{"iggx","gqAg","gzBe","xkkx"},key)
  bag(cel("Chart case"),17,23+lag)
  runArm(cel("Near sleeve"),arm,true)
  hood(cel("Hood"),15+math.min(lean,3),13+dip)
  head(cel("Face"),21+lean,3+dip,false,false,lag)
end

-- Snap the lid shut and hook the compass onto the belt. The off hand
-- stays behind the loose sleeve until the clasp takes the weight.
local stow = {
  {"........gx..",".......ygx..","......yklx..",".xggAgjj....",
   ".xkyyiix....","paplljjpx...","aappppax....","aassssx....."},
  {"............","............","..gggggx....",".gykkyyyx...",
   ".xkyyyox....","paplljjpx...","aappppax....","aassssx....."},
  {"............","...gyyx.....","..gkygyx....",".xggyikx....",
   ".xooooox....","paplljpx....","aappppax....","aassssx....."},
  {"............","..igggx.....",".gktAygx....",".gyAzoyx....",
   ".xkkkyxx....","ppljjp......","apppax......","asssx......."},
}
local function stowCompass(sleeve,hand,i)
  local elbow = ({25,26,27,28,29,30,30})[i]
  local x,y = table.unpack(({{45,20},{45,20},{44,21},{42,23},{39,25},{36,26},{34,27}})[i])
  local upper = axis(35,21,41,elbow)
  local fore = axis(41,elbow,x+1,y+1)
  tube(sleeve,upper,2.4,2,"d")
  tube(hand,fore,2.4,1.8,"x")
  tube(hand,fore,1.6,1.2,"s")
  hand:path({fore(0,0),fore(1,0)},"a")
  hand:path({fore(0.2,1),fore(1,1)},"p")
  sleeve:grid(38,elbow-2,{"..h.","cwh.","wwch","ccdc",".ddx"},key)
  sleeve:outline("x")
  if i<=5 then
    hand:grid(x,y-5,stow[math.min(4,i)],key)
  else
    hand:grid(x,y-1,{"iggx..","gqAgpa","gzBeaa","xkksas",".aaaam","..ssx."},key)
  end
end

-- Load the forward leg before the first step. The back heel peels off
-- first. The anchor stays put through the first eight poses, then moves
-- 1, 2, 5, 9, 14, 19, 24, 29 and 34 pixels from its starting point.
local launchKeys = {
  -- hip, dip, lag, recovery leg, support leg, near arm, far arm
  {30,2,1,{26,40,19,46,"roll"}, {41,38,41,47,"flat"}, {29,29,34,35},{40,29,37,29}},
  {32,3,2,{28,41,18,45,"push"}, {42,39,40,47,"flat"}, {32,29,39,34},{38,29,35,31}},
  {33,4,3,{30,42,16,43,"trail"},{43,40,39,47,"flat"}, {36,30,43,29},{35,29,34,33}},
  {33,4,3,{32,43,18,41,"hang"}, {42,42,36,47,"flat"}, {38,30,45,26},{32,29,35,35}},
  {32,3,2,{35,42,23,40,"hang"}, {39,42,32,47,"flat"}, {39,30,46,25},{30,29,34,36}},
  {31,2,2,{39,39,28,40,"hang"}, {36,42,27,46,"roll"}, {38,30,46,27},{33,29,39,35}},
  {30,1,1,{42,35,34,41,"trail"},{31,40,22,45,"push"}, {35,29,43,31},{37,28,44,30}},
  {28,0,0,{44,32,40,40,"roll"}, {27,39,17,42,"trail"},{29,27,37,32},{41,27,48,25}},
  {27,-1,0,{44,32,44,41,"raise"},{25,37,15,37,"hang"},{24,26,30,33},{45,26,51,19}},
  {28,-1,0,{43,35,45,45,"raise"},{25,37,16,34,"curl"},{22,25,26,33},{47,24,52,16}},
}

local function checkBelt(cel,phase,down,blink,wind)
  cape(cel("Storm cape"),2,14,phase)
  standingLegs(cel)
  jacket(cel("Shirt"),25,17)
  bag(cel("Chart case"),17,25)
  nearArm(cel("Near sleeve"),25,22)
  hood(cel("Hood"),15,14)
  head(cel("Face"),21,down and 4 or 3,down,blink,wind)
end

local function depart(t)
  local f = 73+t
  local function cel(name) return s:cel(name,f) end
  if t<=6 then
    stowCompass(cel("Far sleeve"),cel("Clasp"),t+1)
    checkBelt(cel,t+1,t>=4,t==3,1)
  else
    local hip,dip,lag,near,far,arm,other = table.unpack(launchKeys[t-6])
    local lean=math.min(t-6,5)
    runningBody(cel,hip,dip,lag,near,far,arm,other,lean,(t-17)*1.5)
  end
  local needle=cel("Needle")
  local beat = round(t*17/16)
  swallow(needle,t<6 and 56 or 57,8+round(math.sin(t*math.pi/8)),beat)
  needle:px(50-t%4,9,t%4==0 and "B" or "A")
  s:duration(f,t<7 and 60 or t<10 and 50 or 33)
end
for t=0,16 do depart(t) end
s:tag("Depart",73,89)

local function stride(cel,t)
  local back = (t+8)%16
  local hip = ({29,31,32,31,30,28,27,28})[t%8+1]
  local dip = ({0,1,2,2,1,0,-1,-1})[t%8+1]
  local lag = ({-1,-1,0,1,1,1,0,0})[t%8+1]
  local u,v,a,b = table.unpack(elbows[back+1])
  local rise = back>=4 and back<=10
  local other = {u+5,v-(rise and 1 or 0),a+(back==12 and 2 or 5),b-(rise and 2 or 0)}
  runningBody(cel,hip,dip,lag,feet[t+1],feet[back+1],elbows[t+1],other,5,t*1.5)
  return lag
end

local function run(t)
  local f = 90+t
  local function cel(name) return s:cel(name,f) end
  local lag = stride(cel,t)
  local needle=cel("Needle")
  swallow(needle,57,8+lag,math.floor(t*12/16))
  needle:px(50-t%4,9+lag,t%4==0 and "B" or "A")
  s:duration(f,round((t+1)*1000/30)-round(t*1000/30))
end
for t=0,15 do run(t) end
s:tag("Follow",90,105)

-- Brake on the near foot. The far boot swings past it and takes the
-- remaining momentum. End with the same two contacts as Bearing.
-- Elbow and wrist coordinates diverge from the run as her arms balance.
local braking = {
  -- hip, dip, lag, lean, near leg, far leg, near arm, far arm
  {30,1,1,4,feet[5],               {44,35,39,41,"push"}, elbows[5],{38,29,43,32}},
  {29,0,1,3,feet[6],               {46,34,44,41,"roll"}, {38,27,45,23},{34,28,40,34}},
  {28,0,1,2,{25,37,15,39,"hang"}, {46,36,49,45,"raise"},{40,26,47,21},{30,26,35,34}},
  {29,1,1,1,{25,37,14,39,"hang"}, {45,38,49,47,"flat"}, {41,26,48,22},{28,27,32,34}},
  {31,2,2,0,{25,38,14,41,"trail"},{43,39,46,47,"flat"}, {42,28,48,24},{27,27,30,35}},
  {32,3,3,0,{26,40,15,43,"trail"},{43,40,44,47,"flat"}, {42,29,47,26},{27,28,30,35}},
  {32,3,3,0,{26,40,16,44,"push"}, {42,40,42,47,"flat"}, {40,30,45,29},{29,29,32,35}},
  {31,2,3,0,{26,40,19,45,"push"}, {41,40,41,47,"flat"}, {38,30,43,31},{33,29,34,34}},
  {30,1,2,0,{26,40,19,46,"roll"}, {41,39,41,47,"flat"}, {34,30,39,34},{37,29,36,32}},
  {29,1,2,0,{26,39,19,47,"flat"}, {40,38,41,47,"flat"}, {31,29,34,35},{40,29,37,30}},
  {29,0,2,0,{26,39,19,47,"flat"}, {40,38,41,47,"flat"}, {29,28,31,35},{41,29,37,28}},
}

local function arrive(t)
  local f = 106+t
  local function cel(name) return s:cel(name,f) end
  -- Carry the first plant straight through from Follow.
  if t<4 then
    stride(cel,t)
  elseif t<15 then
    local hip,dip,lag,lean,near,far,arm,other = table.unpack(braking[t-3])
    runningBody(cel,hip,dip,lag,near,far,arm,other,lean,t+2)
  else
    if t<22 then
      stowCompass(cel("Far sleeve"),cel("Clasp"),22-t)
    else
      hold(cel("Far sleeve"),cel("Compass"),0,0,2)
    end
    local phase = t+1
    local wind = round(math.sin(phase*math.pi/12))
    checkBelt(cel,phase,t<=18,t==19,wind)
  end
  local needle = cel("Needle")
  if t<22 then
    local x = t<10 and 57 or t<14 and 56 or t<19 and 55 or 56
    local y = 8+round(math.sin((t-3)*math.pi/8))
    local beat = t<15 and round(t*0.6) or t-6
    swallow(needle,x,y,beat)
    needle:px(50-t%4,9,t%4==0 and "B" or "A")
  else
    guide(needle,48+t,49,18)
  end
  s:duration(f,t<8 and 33 or t<12 and 42 or t<15 and 50 or 60)
end
for t=0,23 do arrive(t) end
s:tag("Arrive",106,129)
return s

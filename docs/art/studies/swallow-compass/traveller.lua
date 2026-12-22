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
local function guide(c,t,x,y,target)
  if t<=20 or t>=51 then
    local pos = t<=20 and flight[t+1] or launch[t-47]
    swallow(c,pos[1],pos[2],t)
    local rise = t%8
    c:px(x+math.floor(rise*rise/12),y-2-rise,rise<4 and "B" or "A")
    local spark = (rise+4)%8
    c:px(x-2+math.floor(spark*spark/12),y-2-spark,"A")
  elseif t<25 then
    -- Fold to a downward point before dropping into the glass.
    local pos = target or flight[t+1]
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
    local pos = target or launch[t-47]
    c:grid(pos[1]-3,pos[2]-3,{".....B.","B...AB.",".BA.BB.",".ABWWBA","..BW...","..A...."},key)
    if target then
      c:px(pos[1]-3,pos[2]+3,"B")
      c:px(pos[1]-5,pos[2]+4,"A")
    else
      c:line(x,y-1,pos[1]-1,pos[2]+2,"B")
    end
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
  local u,v,a,b,hand,x,y = table.unpack(pose)
  local sleeve = axis(x or (near and 34 or 38),y or 21,u,v)
  local arm = axis(u,v,a,b)
  tube(c,sleeve,2.4,1.7,near and "c" or "d")
  c:path({sleeve(0.4,-1),sleeve(0.9,-1)},near and "w" or "c")
  if pose[8] then
    -- The sleeve turns out of the hood. Show the deep fold at the
    -- armpit, the pale linen on top and the rolled cuff at the elbow.
    c:poly({sleeve(0,2),sleeve(0.3,-1),sleeve(0.7,1),sleeve(1,1.5)},"d")
    c:path({sleeve(0.2,-1),sleeve(0.45,-1),sleeve(0.6,0)},"w")
    c:path({sleeve(0.67,1),sleeve(0.67,-1)},"d")
  end
  tube(c,arm,1.5,1.1,near and "s" or "m")
  c:path({arm(0,0),arm(1,0)},near and "a" or "s")
  local side = a>u and -1 or 1
  c:path({arm(0.2,side),arm(0.9,side)},near and "p" or "a")
  c:path({sleeve(0.8,-2),sleeve(0.8,2)},near and "w" or "c")
  if hand then
    c:grid(a-2,b-4,hand,key)
  else
    c:grid(a-1,b-1,{"ppp.","ahaa","saas",".sm."},key)
  end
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
  bag(cel("Chart case"),17,23+math.max(lag,dip-2))
  runArm(cel(arm[8] and "Lead arm" or "Near sleeve"),arm,true)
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

-- In-game trial. She listens with her thumb hooked over the belt and
-- one arm loose. The case stays clipped through the remaining poses.
local function listen(cel)
  local sleeve=cel("Far sleeve")
  sleeve:grid(37,21,{
    "ddccx..","ddcwcx.","ccccwx.","xwcccx.",
    ".dxddx.",".xaspx.",".xaapx.","xaapx..",
    "aapx...","aapx...","saxx...","xx.....",
  },key)
  checkBelt(cel,1,false,false,0)
  cel("Clasp"):grid(34,26,{"iggxap","gqAgpa","gzBeaa","xkkxsm"},key)
end

-- Fingers turn outward to reach, flatten at contact, then relax. Origins
-- are the wrist at (2,4). A false entry keeps the original runner's fist.
local reach = {
  "......h","....hpp","..hppa.",".hppa..","ppaass.",".aass..","..sm...",
}
local spread = {
  ".......",".......","..hpp..",".ppapph","ppaassp",".aaas..","..saaa.",
}
local palm = {
  "...ph.","...pa.",".p.pa.",".pppa.","pahpa.","paasa.",".ass..",
}
local cup = {
  "....h.","...pa.","hp.pa.",".appa.","pppa..","aas...","ss....",
}
local fist = {
  "......",".phpp.","ppappa","paapaa",".aasas",".ssam.","..sm..",
}

-- The gameplay host owns world movement. Each drawing uses the same
-- pivot. A key gives hip height, shoulder dip, cloth lag, lean, both
-- legs, both arms, expression and any deviation in the bird's flight.
local function animate(name,first,times,poses,phase)
  assert(#times==#poses)
  local ms=0
  for i,keyframe in ipairs(poses) do
    local f=first+i-1
    local function cel(name) return s:cel(name,f) end
    local hip,dip,lag,lean,leg,other,arm,back,mood,bird=table.unpack(keyframe,1,10)
    local beat=round(ms/48)
    if hip then
      runningBody(cel,hip,dip,lag,leg,other,arm,back,lean,phase+ms/30)
      local face,x,y=cel("Face"),21+lean,3+dip
      if mood=="brace" or mood=="wince" then
        face:grid(x+13,y+8,{"aapap","aaxxp","xxaap"},key)
      end
      if mood=="wince" then
        face:grid(x+14,y+12,{"asmm","mwwm","mmx."},key)
      elseif mood=="drive" or mood=="brace" then
        face:grid(x+13,y+6,{"axxaap","aaaxx."},key)
        face:grid(x+15,y+13,{"mam","aax"},key)
      end
    else
      listen(cel)
    end
    local needle=cel("Needle")
    if bird and bird[3] then
      guide(needle,bird[3],36,hip-3,bird)
    else
      local x,y=table.unpack(bird or {56,8+round(math.sin(ms/145))})
      swallow(needle,x,y,beat)
      if not bird or bird[1]>15 then
        needle:px(x-7-beat%4,y+1,beat%4==0 and "B" or "A")
      end
    end
    s:duration(f,times[i])
    ms=ms+times[i]
  end
  s:tag(name,first,first+#times-1)
end
local rest={}
local listening={ [10]={11,7} }
animate("Listen",130,{100},{listening},1)

-- Take the long leg through a hanging toe and a folded instep. At
-- the apex the front hand opens toward the swallow. Air catches the
-- cape on the descent, then spills out as the knees take the weight.
animate("Jump",131,{50,50,50,67,66,67},{
  {29,1,1,3, {28,39,20,44,"push"}, {42,36,41,44,"roll"}, {37,29,44,25},{31,27,25,32}, "drive",{56,11}},
  {28,0,2,4, {28,38,19,41,"trail"},{43,33,40,42,"roll"}, {40,27,47,21},{30,26,23,30}, nil,{57,12}},
  {27,-1,2,4,{27,37,17,38,"hang"}, {43,30,39,39,"roll"}, {42,23,49,17},{29,25,22,29}, nil,{58,11}},
  {27,-1,1,4,{26,36,16,35,"curl"}, {43,29,38,38,"trail"},{41,22,46,19,reach},{30,24,21,28}, nil,{58,9}},
  {28,0,0,3, {26,37,16,34,"curl"}, {43,30,39,39,"trail"},{41,21,46,17,reach},{30,24,21,27}, nil,{58,7}},
  {29,0,-1,3,{27,38,17,34,"curl"}, {43,32,41,41,"roll"}, {41,21,47,16,reach},{30,23,21,26}, nil,{57,6}},
},-4)
animate("Fall",137,{67,66,67,67,66},{
  {29,1,-1,3,{27,38,17,35,"curl"}, {43,34,43,42,"roll"}, {42,22,49,17,spread},{29,23,20,24}, nil,{57,6}},
  {29,1,-2,2,{27,38,17,37,"hang"}, {43,35,45,43,"raise"},{42,23,50,20,spread},{29,22,20,22}, nil,{57,6}},
  {29,1,-3,1,{27,38,17,40,"trail"},{42,36,44,44,"raise"},{41,24,49,24,spread},{29,22,20,20}, "drive",{57,6}},
  {29,1,-3,1,{26,38,18,42,"trail"},{41,37,43,45,"raise"},{39,26,47,27,spread},{29,21,20,19}, "drive",{56,7}},
  {29,1,-3,1,{26,38,19,44,"push"}, {41,38,41,46,"flat"}, {37,27,44,30,spread},{29,21,20,18}, "drive",{56,8}},
},7)
animate("Land",142,{50,50,67,83,300},{
  {32,3,-2,3,{27,41,19,46,"roll"}, {43,40,41,47,"flat"},{35,30,41,35,spread},{29,24,21,23}, "drive",{56,6}},
  {36,7,0,5, {30,45,19,47,"flat"}, {46,42,41,47,"flat"},{34,35,40,41,spread,35,28},{32,29,24,30,false,39,27}, "brace",{56,7}},
  {34,5,3,4, {29,43,19,47,"flat"}, {44,41,41,47,"flat"},{32,33,36,40,false,34,26},{37,31,43,34,false,40,26}, "drive",{56,9}},
  {30,1,3,1, {27,40,19,47,"flat"}, {41,39,41,47,"flat"},{29,29,31,36},{41,30,39,33}, nil,{56,9}},
  rest,
},18)

-- Press the forward foot into the floor. The rear heel lifts but the
-- last toe stays at x24. With the wrist at (52,23) the heel of the hand
-- meets the first star of Impact at (55,22) on pose five.
local heel={26,39,19,47,"flat"}
local step={28,40,19,46,"roll"}
local toe={29,40,19,45,"push"}
local guard={30,1,1,0,heel,{41,39,41,47,"flat"},{29,29,34,32},{41,28,42,30}}
local relax={29,0,2,0,heel,{40,38,41,47,"flat"},{28,29,30,35},{41,29,39,30}}
local press={44,39,44,47,"flat"}
animate("BasicAttack",147,{33,33,50,34,50,33,34,33,50,50,50,50},{
  guard,
  {32,3,1,-1,heel,{43,39,42,45,"raise"},{25,28,32,28,cup,31,25,true},{42,27,45,22}, "drive"},
  {33,4,0,-2,{28,42,19,47,"flat"},{44,38,44,44,"raise"},{22,28,28,27,cup,31,25,true},{42,26,47,22}, "drive"},
  {32,3,2,2, step,{45,39,44,47,"flat"},{34,30,42,27,cup},{37,29,33,32}, "drive"},
  {31,2,3,6, toe,press,{45,24,52,23,palm,37,23},{31,27,24,32}, "drive",{57,7}},
  {31,2,2,6, toe,press,{45,24,52,23,palm,37,23},{30,26,23,31}, "drive",{57,7}},
  {32,3,0,5, step,{45,40,44,47,"flat"},{44,26,50,24,palm,36,24},{30,26,23,30}, "drive",{57,7}},
  {32,3,-1,3,step,{45,40,44,47,"flat"},{39,29,45,25,cup},{31,26,25,29}, "drive"},
  {31,2,0,2, heel,{44,39,43,45,"raise"},{34,30,41,27,cup},{34,27,37,31}},
  guard,
  relax,
  rest,
},-6)

-- Contact from the front. Pull the chin away, then fold around the
-- hurt side. Her eye squeezes shut before the back foot catches her.
animate("Hurt",159,{33,34,50,50,33,50,50,67,66,67},{
  {30,1,0,-2,heel,{41,39,41,47,"flat"},{31,29,37,25,cup},{41,27,46,24}, "wince"},
  {29,0,2,-5,heel,{42,37,44,44,"raise"},{29,26,36,21,cup,30,21},{41,24,47,19,spread}, "wince",{56,9}},
  {28,-1,2,-6,heel,{42,35,46,41,"raise"},{29,25,35,20,palm,29,20},{40,23,47,19,spread}, "wince",{55,10}},
  {30,1,1,-5,heel,{43,37,45,44,"raise"},{28,27,36,22,palm,30,21},{40,25,47,22,spread}, "wince",{54,10}},
  {33,4,-1,-2,{28,42,19,47,"flat"},{45,41,44,47,"flat"},{30,31,38,27,cup,32,25},{42,29,48,27,spread}, "wince",{54,8}},
  {35,6,-1,2,{29,44,19,47,"flat"},{46,42,44,47,"flat"},{32,34,39,31,cup,34,27},{42,31,47,31,spread,39,26}, "brace",{55,7}},
  {34,5,1,3,{29,43,19,47,"flat"},{45,41,44,47,"flat"},{32,33,39,30,cup,34,26},{42,31,45,33}, "brace"},
  {32,3,3,2,{28,41,19,47,"flat"},{43,39,42,45,"raise"},{30,31,38,30,false,34,24},{41,30,43,33}, "drive"},
  {30,1,2,1,heel,{41,39,41,47,"flat"},{29,30,35,33},{40,29,39,31}, "drive"},
  rest,
},3)

-- The needle dives into the dial during the wind-up. The uppercut clears
-- the flash above her head. She holds the push on her front toe for two
-- poses, and the swallow unfolds again on the way down.
animate("HeavyStrike",169,{50,50,66,67,34,33,50,50,34,33,33,50,50,66,67,67},{
  {30,1,1,0, heel,{41,39,41,47,"flat"},{29,29,35,30,fist,33,23,true},{41,28,43,27}},
  {31,2,0,-1,heel,{43,39,42,45,"raise"},{26,29,33,30,fist,32,24,true},{42,27,46,22}, "drive",{53,10,21}},
  {34,5,-1,-3,{28,43,19,47,"flat"},{45,40,44,44,"raise"},{23,31,29,33,fist,30,27,true},{42,28,48,24,false,37,25}, "drive",{50,15,22}},
  {36,7,0,-3,{30,45,19,47,"flat"},{46,42,44,47,"flat"},{22,32,27,36,fist,29,29,true},{42,29,47,26,cup,37,27}, "drive",{46,22,23}},
  {37,8,2,0, {31,46,19,47,"flat"},{47,43,44,47,"flat"},{25,34,30,38,fist,32,30,true},{43,29,47,28,cup,39,28}, "brace",{40,29,24}},
  {35,6,4,4, {30,44,19,46,"roll"},{46,42,44,47,"flat"},{34,35,42,36,fist,35,28,true},{39,31,36,35,false,40,26}, "drive",{36,32,25}},
  {31,2,4,7, toe,press,{45,28,52,24,fist,38,24,true},{31,27,24,32}, "drive",{36,28,30}},
  {28,0,3,7, {27,38,18,42,"trail"},{43,37,44,47,"flat"},{47,22,52,15,fist,39,22,true},{30,26,23,29}, "drive",{36,25,30}},
  {26,-2,2,5,{27,36,17,39,"hang"},{42,35,44,45,"push"},{45,16,49,9,fist,38,20,true},{29,25,22,28}, "drive",{36,23,30}},
  {26,-2,1,4,{27,36,17,39,"hang"},{42,35,44,45,"push"},{43,15,47,8,fist,37,20,true},{29,24,22,26}, "drive",{36,23,30}},
  {28,0,-1,3,{27,38,18,42,"trail"},{42,37,44,46,"roll"},{43,17,47,10,fist,36,21,true},{29,24,22,26}, "drive",{36,25,30}},
  {31,2,-2,4,toe,press,{43,23,48,17,fist,36,23,true},{30,25,24,28}, "drive",{36,28,46}},
  {33,4,0,3, {28,42,19,47,"flat"},{44,40,43,45,"raise"},{39,29,45,24},{34,28,31,32}, "drive",{41,24,48}},
  {31,2,2,1, heel,{42,39,41,47,"flat"},{33,30,39,27},{39,28,41,32}, nil,{48,16,49}},
  {29,0,2,0, heel,{40,38,41,47,"flat"},{28,29,30,35},{41,29,39,30}, nil,{53,10,50}},
  rest,
},-6)

-- The two hands turn around the small pressure star. The far hand
-- lets go first. On pose eight align the near palm with the wave root
-- at (56,26), then ride the recoil with the elbow before stepping back.
animate("PalmWave",185,{50,50,50,50,33,34,33,50,50,50,50,50,50,50,50,50},{
  {30,1,1,0, heel,{41,39,41,47,"flat"},{29,29,35,30,cup,33,23,true},{42,28,42,26}},
  {31,2,1,-1,heel,{42,39,41,47,"flat"},{27,28,35,25,cup,32,24,true},{43,27,42,21,palm}},
  {32,3,0,-2,{28,41,19,47,"flat"},{43,39,42,45,"raise"},{26,29,34,26,cup,31,25,true},{44,27,42,21,palm}},
  {34,5,-1,-2,{29,43,19,47,"flat"},{44,39,43,44,"raise"},{25,29,33,27,cup,31,26,true},{43,28,41,22,palm,38,25}, "drive"},
  {35,6,0,-1,{30,44,19,47,"flat"},{46,41,44,47,"flat"},{25,30,33,28,cup,31,27,true},{43,29,42,23,palm,39,26}, "drive"},
  {35,6,2,1, {30,44,19,47,"flat"},{46,41,44,47,"flat"},{29,31,37,28,cup,32,27,true},{44,30,45,24,cup,40,27}, "drive"},
  {34,5,4,4, {30,43,19,46,"roll"},{46,41,44,47,"flat"},{38,32,45,28,cup,35,26,true},{39,31,44,34,false,40,26}, "drive"},
  {32,3,4,6, toe,{45,40,44,47,"flat"},{46,27,53,27,palm,38,25,true},{30,26,23,30}, "drive",{57,7}},
  {32,3,3,6, toe,{45,40,44,47,"flat"},{46,27,53,27,palm,38,25,true},{30,25,22,28}, "drive",{57,7}},
  {33,4,0,5, toe,{45,40,44,47,"flat"},{45,28,52,27,palm,37,25,true},{30,25,22,27}, "drive",{57,7}},
  {33,4,-2,4,step,{45,40,44,47,"flat"},{43,29,50,27,cup,36,25,true},{30,24,23,26}, "drive"},
  {32,3,-2,3,step,{45,40,44,47,"flat"},{39,30,46,27,cup,35,24,true},{31,25,25,28}, "drive"},
  {31,2,0,2, heel,{44,39,43,45,"raise"},{34,30,41,27,cup},{34,27,37,31}},
  guard,
  relax,
  rest,
},-8)
return s

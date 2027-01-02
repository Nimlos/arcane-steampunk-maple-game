-- Veyra's fruit cart. Side elevation in summer light, 100 × 64.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink",     "#21182f"}, {"claret",   "#481f33"}, {"umber",   "#723038"},
  {"walnut",  "#99442a"}, {"cider",    "#c16b32"}, {"reed",    "#e59247"},
  {"maple",   "#ffbc6b"}, {"straw",    "#ffdf9a"}, {"flash",   "#fff9db"},
  {"copper",  "#a54b1c"}, {"amber",    "#ed861b"}, {"honey",   "#ffbc23"},
  {"gold",    "#ffdf58"}, {"glaze",    "#fff7af"},
  {"berry",   "#8b1636"}, {"crimson",  "#d51b32"}, {"apple",   "#ff3931"},
  {"blush",   "#ff8270"}, {"sash",     "#f52556"}, {"rose",    "#ff5a6e"},
  {"peel",    "#df6a18"}, {"lemon",    "#ffb918"}, {"zest",    "#ffea46"},
  {"holly",   "#164339"}, {"leaf",     "#43962e"}, {"sprout",  "#b4e934"},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=100,h=64,palette=palette}
local key = {
  i="ink", b="claret", u="umber", w="walnut", c="cider", r="reed",
  m="maple", t="straw", f="flash", C="copper", o="amber", h="honey",
  g="gold", G="glaze", B="berry", d="crimson", a="apple", p="blush",
  S="sash", R="rose", P="peel", l="lemon", z="zest",
  v="holly", e="leaf", L="sprout",
}
local tau = 2*math.pi

-- The sunlight stays put on the polished outer hoop.
local hoop = {
  "......iiiiiii......",
  "....iigffGGggii....",
  "...iGGghhhhooogi...",
  "..iGghiiiiiiiohhi..",
  ".iGohi.......ihooi.",
  ".iGhi.........iCoi.",
  "igoi...........iCoi",
  "ighb...........iCoi",
  "iGhb...........iCoi",
  "iGhb...........iCoi",
  "ighb...........iCoi",
  "ihob...........iCoi",
  "ihoi...........iCoi",
  ".ihCi.........iCoi.",
  ".iooCi.......iCohi.",
  "..iooCiiiiiiiCooi..",
  "...iCoCCCuCCCohi...",
  "....iioooooooii....",
  "......iiiiiii......",
}

local function wheel(c,x,phase)
  -- A 22.5° step is under half a spoke with five arms. Sample
  -- along the long axis so even the steepest turns keep a line
  -- of continuous brass. The first arm has a lighter inlay.
  local faces = {}
  for i=0,4 do
    local angle=tau*(i/5-phase)
    local dx,dy=math.cos(angle),math.sin(angle)
    local scale=math.max(math.abs(dx),math.abs(dy))
    local tone=dx+dy<0 and "gold" or "honey"
    local ox,oy=0,1
    if math.abs(dy)>math.abs(dx) then ox,oy=1,0 end
    for step=2,math.floor(7.25*scale) do
      local ax,ay=x+step*dx/scale,54+step*dy/scale
      c:px(ax-ox,ay-oy,"ink")
      c:px(ax+ox,ay+oy,"copper")
      faces[#faces+1]={ax,ay,i==0 and "glaze" or tone}
    end
  end
  c:grid(x-9,45,hoop,key)
  for _,point in ipairs(faces) do c:px(table.unpack(point)) end
  c:grid(x-3,51,{
    "..bub..",
    ".bfGhb.",
    "bGghhob",
    "ughoCCu",
    "bhoCghb",
    ".bCoub.",
    "..bib..",
  },key)
end

local function chassis(c)
  -- Low tie beam set back in the shadow of the load.
  c:fill(4,45,84,8,"ink")
  c:fill(5,47,82,4,"claret")
  c:line(5,49,86,49,"walnut")
  c:line(5,50,86,50,"cider")
  c:line(35,50,39,50,"reed")
  c:line(62,50,71,50,"walnut")
  c:line(5,51,86,51,"umber")
  for _,x in ipairs({6,32,64}) do
    c:grid(x,46,{
      "ibbbi",
      "iuuui",
      "icwui",
      "itroi",
      "imCci",
      "icwui",
      "ibbbi",
    },key)
  end

  -- Cut ends, planed rail, then brass shoes over the two through bolts.
  c:fill(1,40,92,7,"ink")
  c:fill(2,41,90,4,"cider")
  c:line(2,41,91,41,"straw")
  c:line(6,42,82,42,"maple")
  c:line(10,43,38,43,"reed")
  c:line(3,44,89,44,"walnut")
  c:line(2,45,91,45,"claret")
  c:line(9,41,16,41,"flash")
  c:line(23,41,26,41,"maple")
  c:line(70,41,84,41,"reed")
  c:line(12,43,17,43,"cider")
  c:line(27,44,31,44,"cider")
  c:line(68,42,71,42,"reed")
  c:line(77,43,82,43,"reed")
  c:grid(1,40,{
    ".iiiiii",
    "ifGghoi",
    "ighboCi",
    "iohoCui",
    "iCccuwi",
    ".bbbbb.",
  },key)
  c:grid(86,40,{
    "iiiiii.",
    "ighhhoi",
    "ihoCuCi",
    "ioCCwui",
    "iCuubbi",
    "ibbbbi.",
  },key)
  for _,x in ipairs({33,67}) do
    c:grid(x,41,{"tmrm","cggc","rhuu","wuuw"},key)
  end

  -- Cranked handle, with a dark wood grip under the porter's glove.
  c:grid(90,36,{
    ".....iiiii",
    "....igrrwi",
    "...ihoCubi",
    "..ioCuiiii",
    ".ihCbi....",
    ".oCbi.....",
    ".Cbi......",
    ".bi.......",
  },key)
end

-- Two brass tacks hold the silk to the sill. The bottom corner lags
-- a little behind the load. The porter's hand and the deck stay level.
local function pennant(c,phase)
  for y=0,13 do
    local depth=y/13
    local ripple=math.sin(tau*(phase-depth*.3))
    local drift=math.floor(depth*depth*(1+ripple)+.5)
    local l,r,row=40+y+drift,66-y+drift,41+y
    c:line(l,row,r,row,"ink")
    if y<13 then
      c:line(l+1,row,r-1,row,"honey")
      c:px(l+1,row,y<6 and "glaze" or "gold")
      c:px(r-1,row,"amber")
    end
    if y<11 then
      c:line(l+3,row,r-3,row,"sash")
      c:px(l+2,row,y%3==0 and "copper" or "honey")
      c:px(r-2,row,y%3==0 and "copper" or "gold")
      if y<7 then
        c:line(l+3,row,l+6,row,"rose")
        c:line(r-6,row,r-3,row,"crimson")
      end
      if y>4 then c:px(l+3,row,"crimson") end
    end
  end
  c:grid(40,40,{"iiii","ifhg",".ho."},key)
  c:grid(63,40,{"iiii","ghoi",".oC."},key)
end

-- Two willow hampers leave a full forty pixels between the rims.
local function hampers(c)
  c:grid(2,30,{
    "iiiiiiiiiiiiiiiiiiiiiiiiiiii",
    "ifmhtmmmmmmrmmmmmrrmmhohhroi",
    "iroCwrrrrrccrccccccccowcCCui",
    "ibbbiubbbbbbbbbbbbbbbbubbbbi",
    ".imwbrrcwrcccrwcrrcwcrbicri.",
    ".itwbrmmwmmrmrwmrrcwrmbicwi.",
    ".imwbrcrwrrccrwcrrcwrcbicwi.",
    ".irwbwcwwwcwwwcwccwwwwbiwwi.",
    ".ihommmmrrrrrrrrrrrrrcccoCi.",
    ".ibbbuuuuuuuuuuuuuuuuuuubbi.",
  },key)
  c:grid(70,29,{
    "iiiiiiiiiiiiiiiiiiiiiii",
    "ifhgtmmmmmtmmrmrrrrhooi",
    "iooCcrrrrmrrcccccccCwci",
    "iCuuwwuuuuuuuuuuuuuuubi",
    ".ibwubbbbbbbbbbbbbbuui.",
    ".imwbrccwcrrcwrrccbcwi.",
    ".itwbmrmwmmrrwrrrcbrwi.",
    ".imwbrccwcrrcwrrccbcui.",
    ".irwwwcwwwcwwwcwccbwui.",
    ".ihommrrrrrrrrrrcccoCi.",
    ".ibuuuuuuuuuuuuuuuubbi.",
  },key)
end

local function harvest(c)
  local function apple(x,y)
    c:grid(x,y,{
      "..ii.ii..",
      ".ippbaai.",
      "ipfpaaddi",
      "ipaaaaddb",
      "iaaadddBi",
      ".idddBBi.",
      "..iibii..",
    },key)
  end
  local function quince(x,y)
    c:grid(x,y,{
      "...iii...",
      ".iizzlii.",
      "iGzzzzlli",
      "ifGzzllPi",
      "izzlllPPi",
      ".illPPPi.",
      "..iiiii..",
    },key)
  end

  -- A single leafy sprig rises clear of the pile at the front.
  c:fill(9,24,16,6,"claret")
  c:grid(8,17,{
    ".........vvvv",
    ".....v..vLLev",
    ".....vvveeev.",
    "...iiiivvvv..",
    ".ivLLeiiv....",
    "iLfeeevei....",
    "iLeeeeevi....",
    "iveeeevvi....",
    ".ivvvvii.....",
  },key)
  apple(14,20)
  apple(20,22)
  quince(4,24)
  apple(10,25)
  apple(15,26)
  apple(21,25)

  c:fill(75,23,12,6,"claret")
  c:grid(75,16,{
    "vvv..ii.",
    "vLLvib..",
    ".vevi...",
    "..vvb...",
  },key)
  quince(75,19)
  apple(82,21)
  quince(71,23)
  quince(78,24)
  apple(84,24)
  hampers(c)
end

for f=0,15 do
  local c=s:cel("cart",f+1)
  chassis(c)
  harvest(c)
  wheel(c,20,f/16)
  wheel(c,80,f/16+.04)
  pennant(c,f/16)
end
s:duration(50)
s:tag("Cart",1,16)
return s

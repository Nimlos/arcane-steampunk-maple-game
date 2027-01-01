-- Keelward bakehouse, side elevation. A miniature dock hoist delivers
-- three steaming pies in a willow basket. 48 × 176, lit from upper left.
-- Visual target: keelward-v1
local motion = require("arcane.motion")
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink",     "#21182f"}, {"claret",   "#491e33"}, {"umber",   "#713039"},
  {"walnut",  "#91433b"}, {"hazel",    "#ae5741"}, {"reed",    "#cf793e"},
  {"wheat",   "#ec9c54"}, {"straw",    "#ffce7e"}, {"flash",   "#fff9d6"},
  {"shadow",  "#38325a"}, {"slate",    "#565789"},
  {"ice",     "#b4c6ff"}, {"snow",     "#fffdff"}, {"sky",     "#e5f2ff"},
  {"copper",  "#b35127"}, {"amber",    "#f18c23"}, {"honey",   "#ffbc34"},
  {"glaze",   "#ffe87c"}, {"berry",    "#a4213e"}, {"cherry",  "#dd3049"},
  {"melon",   "#ff796e"}, {"cream",    "#fff2dd"}, {"fold",    "#dda6a2"},
  {"mist1",   "#fff7e93a"}, {"mist2",   "#fff8e972"}, {"mist3",   "#ffffe8ae"},
  {"mist4",   "#fffde6e3"},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48,h=176,palette=palette}
local key = {
  k="ink", b="claret", u="umber", w="walnut", h="hazel", r="reed",
  y="wheat", t="straw", f="flash", s="shadow", i="slate",
  a="ice", n="snow", v="sky", c="copper", o="amber", g="honey",
  p="glaze", d="berry", e="cherry", m="melon", C="cream", F="fold",
}
local function round(x) return math.floor(x+.5) end

-- The two straps bite into the end of the rafter. Snow slips down the
-- steep pitch above the wheel and hooks over the right eave.
local function brackets(c)
  for i,tone in ipairs({"ink","wheat","hazel","umber","ink"}) do
    c:line(4,20+i,16,8+i,tone)
  end
  for i,tone in ipairs({"ink","wheat","hazel","walnut","umber","ink"}) do
    c:line(1,7+i,33,7+i,tone)
  end
  c:grid(1,6,{
    "..nnnnnnnn....",
    ".nvvaavvvvana.",
    "kkkkaaakkkkkkk",
    "ktyhkyyyyyyrrh",
    "kyhwkhhhrrrhhh",
    "krhwkwwwwwhhhh",
    "khwwkuuubbbuuu",
    "kruwk",
    "krhwk",
    "kthwk",
    "krhwk",
    "krwwk",
    "khuuk",
    "kkkkk",
  },key)
  for _,y in ipairs({7,19}) do
    c:grid(1,y,{
      "kkkkkk",
      "kfytck",
      "kgskwk",
      "kocuwk",
      "kbuubk",
      ".kkkk.",
    },key)
  end
  c:grid(10,8,{"kkk","ktk","kok","kwk","kck","kkk"},key)
  for d=-12,12 do
    local x,y=24+d,1+math.floor(math.abs(d)*.7)
    local sun=d<=0
    c:line(x,y+1,x,13,"ink")
    c:px(x,y,sun and "snow" or "sky")
    c:px(x,y+1,sun and "sky" or "ice")
    c:px(x,y+2,sun and "ice" or "slate")
    if math.abs(d)<12 then
      c:px(x,y+4,sun and "wheat" or "reed")
      c:px(x,y+5,sun and "hazel" or "walnut")
      c:px(x,y+6,"umber")
    end
  end
  c:grid(34,9,{"..an","..iv",".ksi","wbka","bkk.","kk.."},key)
  c:grid(13,10,{"ik","ky","kr","wu","bk","kk"},key)
end

local function drum(c,travel)
  c:grid(18,7,{
    "....kkkkk....",
    "..kkfppgokk..",
    ".kfpggoocwwk.",
    ".kpgukkkkock.",
    "ktguksssskuwk",
    "kggkssisskcuk",
    "kgckssiskkcuk",
    "kockssssskowk",
    "kouwkssskgowk",
    ".kocbkkkcguk.",
    ".kwoocccoywk.",
    "..kkwooyukk..",
    "....kkkkk....",
  },key)
  -- A single eccentric pin turns with the take-up reel. Its highlight
  -- travels while the reflection on the outer cheek stays put.
  local angle = math.pi*2*travel/32
  local x,y=24+round(3*math.cos(angle)),13+round(3*math.sin(angle))
  c:px(x,y-1,"flash")
  c:px(x,y,"amber")
  c:grid(22,11,{".kkk.","kfpgk","kgock","kcuwk",".kkk."},key)
  c:grid(22,19,{"kkkkk","ktyck","kocwk","kbbbk"},key)
end

local function tackle(c,lip)
  c:fill(23,21,3,lip-40,"ink")
  c:line(24,22,24,lip-22,"wheat")
  for y=lip-25,24,-14 do
    c:px(24,y,"reed")
    c:px(24,y-1,"straw")
  end
  -- The handle bends round the pies, with its darker face to the right.
  for k=0,2 do
    local x=12+k
    c:path({{x,lip},{x,lip-2},{x+2,lip-9},{x+7,lip-14},{x+10,lip-15},{x+12,lip-15}},
           k==1 and "wheat" or "ink")
    c:path({{48-x,lip},{48-x,lip-2},{46-x,lip-9},{41-x,lip-14},{38-x,lip-15},{36-x,lip-15}},
           k==1 and "hazel" or "ink")
  end
  c:grid(20,lip-23,{
    "..kkkkk..",
    "..kfygk..",
    "..kogck..",
    "..kuubk..",
    "...kgkk..",
    "..kfk.kk.",
    "..kgkkok.",
    "kkkocuckk",
    "ktyhucwwk",
    "kkkkkkkkk",
  },key)
end

local function pies(c,lip)
  for _,x in ipairs({12,27}) do
    c:grid(x,lip-6,{
      "...bbbb...",
      ".bbppggb..",
      ".bfgcgocb.",
      "bpgcggoocb",
      "btppgggycb",
      "bchycocwub",
      ".bbbbbbbb.",
    },key)
  end
  c:grid(18,lip-8,{
    "....bbbbb....",
    "...bffppgb...",
    "..bfpcpgcob..",
    ".bfpcggcgocb.",
    ".bpoggggoocb.",
    "btpppgggggywb",
    "bcyoyoyoyycub",
    ".buhhwwwwwub.",
    "..bbbbbbbbb..",
  },key)
end

local function willow(c,lip)
  c:grid(11,lip,{
    "kkkkkkkkkkkkkkkkkkkkkkkkkkk",
    "kfyyttttttytyyytyyyryyrruck",
    "kogyhyrhyrhyhryhrhrwrhwhcck",
    ".kuubbbbbuuuuuuuuuuuuububk.",
    ".ktyrhhryyhryyyrwryrhwhhuk.",
    "..krhhwrhhwhrhhwwhhhwuuwk..",
    "..khyyrhyywhryhryyrhhrruk..",
    "...khrhhrhwuhhwhhhwwuhuk...",
    "...kryywhrrwryyrhrrhwubk...",
    "....kuuuuuuuuuuuuuuuubk....",
    ".....kyrhrrhrrhhrhhwwk.....",
    "......kkkkkkkkkkkkkkk......",
  },key)
  -- The handle sockets sit in front of the two smaller crusts.
  c:grid(12,lip-3,{"ktk","kyk","kck","kkk","kpg","kgc","kwk"},key)
  c:grid(34,lip-3,{"khk","krk","kwk","kkk","tgk","cok","kwk"},key)
end

local function gingham(c,lip,lift)
  -- A corner folds over the lip and flutters free of the left rail.
  c:grid(14,lip-1,{
    "..bbbbbbbbb..",
    ".bCCmmCCmmCb.",
    ".bCCmmCCmmFb.",
    ".bmmeemmeemd.",
    ".bmmeemmeemd.",
    ".bCCmmCCmmFd.",
    "..bCmmCCmmd..",
  },key)
  if lift>=5 then
    c:grid(15,lip+6,{"bmeemmedb",".bddddbb."},key)
  elseif lift>=2 then
    c:grid(16,lip+6,{"bmeemmed","..dFdd..","...b...."},key)
  else
    c:grid(17,lip+6,{"beemmed",".demmd.","..dFd..","...b..."},key)
  end
end

local function drop(f)
  return round(108*(motion.ease((f-14)/25)-motion.ease((f-56)/20)))
end

-- Three curls drift out of phase. Descending pies leave longer trails.
-- Paint behind the handle so its silhouette stays sharp against the snow.
local function steam(c,f,lip,speed)
  for j=-1,1 do
    local phase = (f/16+j*.34)%1
    local height = 7+round(speed*.4+1.5*math.sin(phase*math.pi*2))
    for t=0,height do
      local turn=2*math.pi*(t/7-phase)
      local x=24+j*6+round(.9*math.sin(turn)+t*.13)
      local y=lip-8+math.abs(j)*2-t
      local intensity=math.min(4,1+round((1-t/height)*3))
      c:px(x,y,"mist"..intensity)
      if t>0 and t<height-1 then
        c:px(x+1,y,"mist1")
      end
    end
  end
end

for f=0,79 do
  local c=s:cel("structures",f+1)
  local travel=drop(f)
  local lip=52+travel
  local speed=travel-drop(f-1)
  brackets(c)
  steam(c,f,lip,speed)
  tackle(c,lip)
  drum(c,travel)
  pies(c,lip)
  willow(c,lip)
  gingham(c,lip,drop(f-1)-drop(f-2))
end
s:duration(100)
s:tag("Pies",1,80)
return s

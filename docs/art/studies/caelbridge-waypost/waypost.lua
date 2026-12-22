-- Glasswater Landing, 80x64. Enamel reedbank fingerpost under the ferry semaphore.
local p = {table.unpack((require("palette")))}
for _,v in ipairs({
  {"tar","#24213b"},{"shade","#372947"},{"oak","#683a44"},{"cedar","#91503e"},
  {"rust","#b86b46"},{"apricot","#ec9958"},{"honey","#ffd273"},{"glint","#fff4b6"},
  {"leaf","#96b745"},{"lime","#d5d847"},{"pool","#203a54"},{"wake","#5dc7cd"},
}) do p[#p+1] = v end
local s = px.sprite{w=80,h=64,palette=p}
local c = s:layer("waypost")

local function bolt(x,y)
  c:fill(x-1,y-1,3,3,"oak")
  c:fill(x-1,y-1,2,2,"honey")
  c:px(x-1,y-1,"glint")
end
local function band(x,y,w)
  c:fill(x,y,w,6,"outline")
  for i,tone in ipairs({"honey","apricot","rust","cedar"}) do
    c:fill(x+1,y+i,w-2,1,tone)
  end
  c:fill(x+3,y+1,2,3,"honey")
  c:fill(x+3,y+1,1,2,"glint")
  c:fill(x+w-4,y+2,2,3,"oak")
end

-- Hewn post with a flared shoe and a brass collar below the board.
for i,tone in ipairs({"outline","apricot","rust","cedar","cedar","rust",
                      "cedar","oak","oak","shade","outline"}) do
  c:fill(33+i,22,1,40,tone)
end
c:path({{36,52},{36,45},{37,43},{37,40}},"oak")
c:path({{39,48},{40,49},{40,55}},"oak")
c:fill(35,34,9,3,"shade")
c:fill(35,37,7,1,"oak")
band(32,29,16)
c:fill(32,56,16,6,"shade")
c:fill(33,56,3,5,"cedar")
band(31,53,18)
band(29,58,22)
bolt(40,61)

-- The semaphore feet land on this bolted rail.
band(26,3,29)
bolt(29,6)
bolt(51,6)

-- Shaped hardwood backing, relieved brass edge and recessed enamel.
local function board(y,x,shoulder,tip,tone)
  c:poly({{x,y+2},{x+2,y},{shoulder,y},{tip,18},{shoulder,36-y},
          {x+2,36-y},{x,34-y}},tone)
end
board(7,9,55,71,"outline")
board(8,10,55,69,"cedar")
board(9,11,54,67,"honey")
board(10,12,54,65,"tar")
board(11,13,53,63,"pool")
c:path({{11,10},{13,8},{55,8},{68,18}},"apricot")
c:fill(14,8,17,1,"glint")
c:fill(14,26,40,1,"rust")
c:fill(12,28,44,1,"oak")
bolt(14,14)
bolt(14,22)

-- Cattails over a pair of ripples, painted in the landing's marsh colours.
c:grid(18,11,{
  ".....h...........",
  "....ghh......h...",
  "....ghh.....ghh..",
  "....haa.....ghh..",
  "....haa..L..haa..",
  "L....l..Ll..haa..",
  "LL...l..Ll...l..L",
  ".LL..l.Ll..L.l.Ll",
  "..Ll.l.Ll..LllLl.",
  "...LllLl....llL..",
  "....lll.....ll...",
  ".wwwwwwww..wwwww.",
  ".....wwwwww......",
},{h="honey",a="apricot",g="glint",L="lime",l="leaf",w="wake"})
c:grid(39,13,{
  "..........ggg.......",
  "...........gggg.....",
  "............ggggg...",
  ".............gggggg.",
  "gggggggggggggggggggg",
  "ggggggggggggggggggggg",
  "hhhhhhhhhhhhhhhhhhhh",
  ".............hhhhhh.",
  "............hhhhh...",
  "...........hhhh.....",
  "..........hhh.......",
},{g="glint",h="honey"})
return s

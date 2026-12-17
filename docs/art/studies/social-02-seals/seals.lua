-- Social 02. Each enamel uses a shadow, body and lit facet.
local s = px.sprite{w=24,h=24,palette={
  {"k","#190f24"},{"s","#422137"},{"o","#875024"},{"g","#d79337"},
  {"y","#ffcc65"},{"l","#ffedaa"},{"w","#fffbdf"},{"f","#cef5ff"},
  {"A","#114347"},{"B","#16769c"},{"C","#4dc9d6"},
  {"D","#71252d"},{"E","#dc5520"},{"F","#ffa641"},
  {"G","#800f42"},{"H","#df2d68"},{"I","#ff819e"},
  {"J","#232265"},{"K","#3458c6"},{"L","#75abff"},
  {"M","#432064"},{"N","#8841c5"},{"O","#ce8bff"},
  {"P","#14423e"},{"Q","#158760"},{"R","#65df85"},
  {"S","#703620"},{"T","#de8b14"},{"U","#ffdc48"},
  {"V","#373450"},{"W","#808ab3"},{"X","#a1cbec"},
  {"Y","#710f31"},{"Z","#ec3543"},{"r","#ff9192"},
}}
local frame = 0
local function start(name)
  frame = frame + 1
  s:tag(name,frame,frame)
  return s:cel("seal",frame)
end

-- Repoussé rim. The right edge catches less light.
local half = {
  "............",
  "..........kk",
  ".kk.....kkyl",
  ".klykkkgyygo",
  ".kwyylygoocc",
  ".kyggooccccc",
  "..kgoccccbbb",
  "..klobbbbbbb",
  "..kyobbbbbbb",
  ".kgyobbbbbbb",
  ".klyobbbbbbb",
  "..kgobbbbbbb",
  "..kyobbbbbbb",
  "..kygabbbbbb",
  "...kgobbbbbb",
  "...kygoabbbb",
  "....kygoaaab",
  ".....kyggoaa",
  "......koyygo",
  "........kogy",
  "..........kg",
  "...........k",
}
local shade = {w="l",l="y",y="g",g="o",o="s"}
local steel = {w="f",l="X",y="W",g="V",o="k",s="k"}
local function crest(name,ramp,rows,muted)
  local c = start(name)
  local enamel = {a=ramp:sub(1,1),b=ramp:sub(2,2),c=ramp:sub(3)}
  for y,row in ipairs(half) do
    for i=1,12 do
      local p = row:sub(i,i)
      if p ~= "." then
        local right = shade[p] or p
        if p=="b" and y>=12-i//3 then right="a" end
        c:px(i-1,y-1,enamel[p] or (muted and steel[p]) or p)
        c:px(24-i,y-1,enamel[right] or (muted and steel[right]) or right)
      end
    end
  end
  for _,shadow in ipairs{true,false} do
    for j,row in ipairs(rows) do
      assert(#row==12,name)
      for i in row:gmatch("()#") do
        if shadow then
          c:px(5+i,6+j,"k")
          c:px(6+i,5+j,enamel.a)
        else
          c:px(5+i,5+j,j<5 and "w" or j<8 and "l" or "y")
        end
      end
    end
  end
end

crest("starling","ABC",{
  ".....##.....",
  ".....##.....",
  "..#.####.#..",
  "...######...",
  ".##########.",
  "####.##.####",
  "...######...",
  "..#.####.#..",
  ".....##.....",
  ".....##.....",
})
crest("oaklight","DEF",{
  ".....##.....",
  "....####....",
  "..########..",
  ".###.##.###.",
  "..########..",
  ".##########.",
  ".##..##..##.",
  ".....##.....",
  "....####....",
})
crest("copperfin","GHI",{
  ".....###....",
  "....###.....",
  "..#######..#",
  ".###########",
  "###..######.",
  ".###########",
  "..#######..#",
  "....###.....",
  ".....###....",
})
crest("hearth","JKL",{
  ".....#......",
  ".....##.....",
  "....####....",
  "..#.#####...",
  "..#######.#.",
  ".#####.####.",
  ".####..####.",
  "..##....##..",
  "...##..##...",
  "....####....",
})
crest("skyglass","MNO",{
  "...######...",
  "..##.##.##..",
  ".##..##..##.",
  "############",
  ".##..##..##.",
  "..##.##.##..",
  "...######...",
  "....####....",
  ".....##.....",
})
crest("evensong","PQR",{
  ".....#####..",
  "....######..",
  "....##..##..",
  "....##..##..",
  "....######..",
  "..####.###..",
  ".#####.##...",
  ".####.......",
  "..##........",
})
crest("canary","STU",{
  "#...........",
  "#####..###..",
  ".##########.",
  "..#####.####",
  ".########...",
  "...######...",
  "...#####....",
  "..####......",
  "..##........",
})
crest("greywake","VWX",{
  ".....##.....",
  "....###.....",
  "...####.##..",
  "..#####.###.",
  ".######.###.",
  ".....##.....",
  ".##########.",
  "..########..",
  "....####....",
})
crest("anonymous","VVV",{},true)
local bar = {
  "...######...",
  "..########..",
  ".##.....###.",
  ".##....####.",
  ".##..###.##.",
  ".##.###..##.",
  ".####....##.",
  "..########..",
  "...######...",
}
crest("blocked","YZr",bar,true)

-- Tab pins have their own silhouettes and a one-pixel ink keyline.
local function pin(name)
  local c=start(name)
  return function(x,y,rows)
    for _,edge in ipairs{true,false} do
      for j,row in ipairs(rows) do
        for i,p in row:gmatch("()([^.])") do
          local a,b=x+i-1,y+j-1
          if edge then
            c:px(a-1,b,"k")
            c:px(a+1,b,"k")
            c:px(a,b-1,"k")
            c:px(a,b+1,"k")
          else c:px(a,b,p) end
        end
      end
    end
  end
end
local draw=pin("friends")
draw(2,4,{
  "...yyyyy....yyyyy...",
  ".ylwwllly..ylwlllyg.",
  "ylIIIIIHgyygIIIIHHgo",
  "lwIwwIIHHggHIIIIHHHo",
  "lyIwIIHHHHHHIIHHHHGo",
  "lyIIIHHHHHHHHHHHHHGo",
  "ygIHHHHHHHHHHHHHHGGg",
  ".ygHHHHHHHHHHHHHGGg.",
  "..ygHHHHHHHHHHHGGg..",
  "...ygHHHHHHHHHGGg...",
  "....ygHHHHHHHGGg....",
  ".....ygHHHHHGGg.....",
  "......ygHHHGGg......",
  ".......ygGGGg.......",
  "........yggg........",
  ".........gg.........",
})
local bust={
  "..yllg..",".ylwwyg.",".yyyygg.",".gyyygo.","..gggo..",
  "...oo...","..yllg..",".lyyygg.","yyyygggo","ggggoooo",
}
draw=pin("party")
draw(2,6,bust)
draw(14,6,bust)
draw(7,3,{
  "...lwwy...","..ylllgg..",".ylwCCCBg.",".lfCCCBBo.",".yfCCCBBo.",
  ".ggBBBAAo.","..oggggo..","...oooo...","....yy....","..ylwwyg..",
  ".lCCyyCBg.","ylCCCgCBBo","yCCCBgBBBo","gBBBBgBAAo","gyyyylgggo","oooooooooo",
})
draw=pin("party-finder")
draw(2,2,{
  ".....ylllgy....","...ylwwlllygg..","..ywygggggyygo.",".ylgBCCCCCBBgo.",
  ".lyBwffCCCBBgo.","ylgCwfCCCBBBogo","lyBCfCCCBBBBogo","lyBCCCCBBBBBogo",
  "ygBCCCBBBBBAogo",".ygBCBBBBBAogo.",".gygBBBBBAoygo.","..gygoooogyggg.",
  "...ggyyyyggoyyg",".....ooooo..gyy",
})
draw(14,14,{"..yg....",".ylwg...","ylwygo..","gyyyggo.",".gggggoo","..oggggo","...oggo.","....oo.."})
draw=pin("guild")
draw(2,2,{
  ".........yy.........","........ywlg........",".........gg.........",
  "ylwwlllllyyyyyyyyyyg","ggggggggggggggggggoo","..yONNNNNNNNNNNMg...",
  "..yONNNNNNNNNNNMg...","..yONNNNlyNNNNNMg...","..yOlNNNyyNNNlyMg...",
  "..yOlyNyllyNyyNMg...","..yNyyyyyyyyygNMg...","..yNNygggggggNNMg...",
  "..yNNylllyyygNNMg...","..yNNNNNNNNNNNMMg...","..gyNNNNNNNNNMMgo...",
  "...gyNNNNNNNMMgo....","....ggyNNNMMggo.....","......ggyyggo.......",
  "........ggo.........",
})
draw=pin("blocked-tab")
draw(3,3,{
  "......IIIIII......","....IrrrZZZZZZ....","..IrrZZZZZZZZZZY..",
  "..rrZZYYYYYYZZZY..",".rZZZY......ZZZZY.",".rZZY......ZZZZZY.",
  "rZZY......ZZZZYZZY","rZZY.....ZZZZY.ZZY","rZZY....ZZZZY..ZZY",
  "rZZY...ZZZZY...ZZY","rZZY..ZZZZY....ZZY","rZZY.ZZZZY.....ZZY",
  ".ZZZZZZZY.....ZZY.",".ZZZZZZY.....ZZZY.","..ZZZZYYYYYYZZZY..",
  "..YZZZZZZZZZZZZY..","....YZZZZZZZZY....","......YYYYYY......",
})
return s

-- Blue Post. A sealed reply left in the lamplight.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"knot","#362835"}, {"root","#4e3940"}, {"oak","#76514a"},
  {"grain","#996950"}, {"sap","#c78f61"}, {"worn","#9b8580"},
  {"ash","#716372"}, {"shade","#4c4658"}, {"sky","#879ccc"},
  {"ice","#b8d2f3"}, {"frost","#e6f4ff"}, {"snow","#fffef8"},
  {"oxide","#81431f"}, {"amber","#da8134"}, {"honey","#ffb83e"},
  {"sun","#ffe388"}, {"whitehot","#ffffda"}, {"glaze","#ffefa9"},
  {"fold","#a67555"}, {"paper","#f5d5a4"}, {"cream","#fff2d6"},
  {"wine","#741630"}, {"ruby","#c62133"}, {"wax","#f14539"},
  {"spark","#ffaaa0"}
}) do palette[#palette+1]=colour end
local s = px.sprite{w=123,h=95,palette=palette}
local c = s:layer("Blue Post")
local function bar(x,y,u,col) c:line(x,y,u,y,col) end
local function rows(x,y,pattern)
  c:grid(x,y,pattern,{
    k="outline", d="knot", r="root", o="oak", a="oxide", b="amber", g="honey",
    h="sun", w="whitehot", l="glaze", i="ice", t="sky", f="frost", s="snow",
    v="wine", R="ruby", W="wax", S="spark"
  })
end
local function bolt(x,y)
  rows(x-1,y-1,{"dddk","dhbk","dbak",".kk."})
end

-- Frost-polished lengths of driftwood. Keep narrow openings between rails.
local function board(x,y,w,h)
  c:fill(x,y,w,h,"outline")
  c:fill(x+1,y+1,w-2,h-2,"oak")
  bar(x+1,y+1,x+w-2,"sap")
  bar(x+1,y+h-2,x+w-2,"root")
  for j=2,h-3 do
    local i=x+1
    while i<x+w-1 do
      local n=(y*i+j*17+i)%19
      local colour=({"grain","oak","ash","worn","oak","grain","root"})[n%7+1]
      bar(i,y+j,math.min(x+w-2,i+4+n),colour)
      i=i+n+5
    end
  end
end
local function foot(x,dir)
  for y=79,93 do
    local i=x+dir*math.floor((y-79)/6)
    c:fill(i,y,6,1,"outline")
    bar(i+1,y,i+4,"shade")
    if y>84 then c:px(i+1,y,"worn") end
  end
end
foot(18,-1)
foot(101,1)
board(24,36,93,12)
board(23,49,94,11)
board(23,61,94,10)
board(13,73,109,8)
c:line(44,40,58,42,"oak")
bar(70,40,89,"worn")
bar(81,41,108,"ash")
bar(92,43,105,"oak")
bar(65,44,85,"oak")
bar(70,45,91,"ash")
bar(35,42,44,"sap")
bar(40,43,55,"oak")
bar(60,42,66,"root")
bar(59,43,64,"worn")
c:line(67,42,80,40,"grain")
bar(43,54,49,"worn")
bar(50,53,60,"root")
c:line(60,53,70,55,"grain")
bar(36,67,61,"ash")
c:line(62,67,76,65,"worn")

-- Soft caps break into short blue overhangs.
local function drift(x,y,widths)
  for _,p in ipairs(widths) do
    local w,h=p[1],p[2]
    c:fill(x,y-h,w,h+1,"ice")
    bar(x,y,x+w-1,"sky")
    c:fill(x,y-h,w,math.max(1,h-1),"frost")
    if h>=3 then bar(x,y-h,x+w-1,"snow") end
    x=x+w
  end
end
drift(27,38,{{8,4},{3,3},{7,2},{5,3},{11,2},{12,2},{5,2},{4,3},{7,3},{5,4},{8,3},{4,2},{9,3}})
drift(49,62,{{6,1},{5,2},{3,2},{8,1}})
drift(13,75,{{2,2},{3,4},{6,5},{8,4},{5,3},{12,3},{6,2},{5,3},{13,2},{9,2},{3,2},{13,2},{5,3},{5,4},{10,3},{2,2}})
rows(13,74,{"ffffif","iififi","tiftit",".tt.t."})
rows(41,74,{"ffifffff","iifiitit",".ttt...."})
rows(94,74,{"ffifffff","itititii","......tt"})

local function upright(x,dir)
  for y=29,93 do
    local i=x+dir*math.floor((y-29)/21)
    bar(i-4,y,i+4,"outline")
    bar(i-3,y,i+3,"root")
    local edge=y<66 and "grain" or "worn"
    c:px(i-3,y,edge)
    bar(i-2,y,i+1,"oak")
    c:px(i+2,y,"ash")
    if y>37 and y<61 then c:px(i-2,y,"sap") end
    if y>49 and y<89 then c:px(i,y,"ash") end
    if y>62 and y<77 then c:px(i+1,y,"worn") end
  end
  rows(x-6,26,{
    "....sssss....","..ssssssfff..",".ssffffffifi.","fffffffifiii.",
    "ffiiffiiititt","iitifitittit.",".t.tit.t..t..","....t........"
  })
  bolt(x,41)
  bolt(x+dir,65)
  bolt(x+dir*2,77)
end
upright(29,1)
upright(114,-1)

-- Riveted bracket and turned neck.
rows(9,33,{
  "kkkkk.......","khbak.......","khbak.......","khbak.......","khbak.......",
  "khbak.......","khbak.......","khbak.......","khbak.......","khbakk......",
  "khgbaak.....","kkhgbbkkkkkk",".kkggggggghh","..kabbbaabbb","...kaaaaaaaa",
  "....kkkkkkkk"
})
rows(19,41,{"..kkk.","..dhbk",".kbgbk",".dbaak","kdgbrk","khgark","kbaadk",".dgbak",".khbak","..dbrk","..kkk."})
rows(7,31,{"kkkkkkkkk",".dghbbad.",".kaaaard.","..kgbak..",".dhggbad.",".kbaaard.","..kkkkk.."})
-- Snowy lantern cap and flared cage.
rows(1,1,{
  ".........sss.........",
  "........sfffi........",
  "........ithtt........",
  ".....ssssdgdfff......",
  "....sfffiitiiiifi....",
  "...iffittiagbatit....",
  "...tdahgbaaabgbad....",
  "...dagbarrdddaagd....",
  "..dgbahggggggbabgd...",
  ".dgbaghlllllhgbabgd.."
})
for y=11,28 do
  local r= y<25 and 8 or 8-math.floor((y-24)/2)
  bar(11-r,y,11+r,"knot")
  bar(12-r,y,10+r,"oxide")
  bar(13-r,y,9+r,"amber")
  bar(7,y,15,"honey")
  bar(9,y,13,"sun")
  if y>=13 and y<26 then
    bar(9,y,13,"glaze")
    bar(10,y,12,"whitehot")
    if y<16 then c:px(12,y,"sun") end
  end
  if y<14 or y>24 then
    c:px(7,y,"amber")
    c:px(15,y,"amber")
  end
  c:px(12-r,y,"sun")
  c:px(10+r,y,"honey")
  c:px(6,y,"glaze")
  c:px(16,y,"oxide")
end
local function rim(y,r)
  bar(11-r,y-1,11+r,"knot")
  bar(11-r,y,11+r,"oxide")
  bar(12-r,y,10+r,"amber")
  bar(13-r,y,17,"honey")
  bar(6,y,10,"glaze")
  bar(13-r,y+1,9+r,"oxide")
end
rim(11,10)
rim(20,10)
rim(28,9)
rows(4,29,{"kbggaaaaaaabgak",".kbghhgggbbadk.","..kdaaaarrrdk..","...kkkkkkkkk..."})

-- The reply rests against the third slat.
c:fill(74,46,25,17,"outline")
c:fill(75,47,23,15,"fold")
c:fill(75,47,22,14,"paper")
c:line(75,60,85,53,"fold")
c:line(97,60,87,53,"fold")
for j=0,9 do
  local d=math.floor(j*1.25)
  bar(75+d,47+j,97-d,"oak")
  if j<9 then bar(76+d,47+j,96-d,"cream") end
end
bar(76,47,96,"snow")
rows(82,52,{
  ".vvv.vvv.",
  "vWWWvWWRv",
  "vWSWWWRRv",
  "vWWWRRRRv",
  ".vWRRRvv.",
  "..vRRvv..",
  "...vvv...",
  "....v...."
})
return s

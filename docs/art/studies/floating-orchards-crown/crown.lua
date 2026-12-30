-- Floating orchards. Citrus fans on the outer forks. Screen coordinates.
local palette={table.unpack((require("palette")))}
local greens={"12282a","163625","215024","397024","60911c","91b61b",
              "bbd522","dfea34","f8f94c","fff77c","fffec3"}
for i,v in ipairs(greens) do palette[#palette+1]={"leaf"..i,"#"..v} end
local s=px.sprite{w=454,h=116,palette=palette}
local c=s:layer("crown")
local function tone(i) return "leaf"..math.min(11,math.max(1,i)) end
-- Leaf blades along a fork, foreshortened in the centre of each fan.
local blades={
 {"..hhh..",".hbbbb.","bbvssbb","sss.vsb",".....vs"},
 {"..hhb...",".hbbbb..","bvssbbb.",".ss.vbbb",".....vsb",".......s"},
 {".hhb.", "hbbbb","bvbbb","svsbb",".svsb","..ssb","...ss"},
 {".hh.","hbbb","bvbb","svsb",".ssb",".ss.","..s."},
 {"hhb.", "bbbh","ssbb","...s"},
 {"..hh.",".hbbb","bvssb","....s"}
}
local function blade(x,y,id,dir,t)
  for j,row in ipairs(blades[id]) do
    for i=1,#row do
      local v=({h=1,b=0,s=-1,v=-2})[row:sub(i,i)]
      if v then c:px(x-16+(i-1)*dir,y+j-1,tone(t+v)) end
    end
  end
end
local seed=301
local function roll(n)
  seed=seed*48271%2147483647
  return seed%n
end
local function fan(x,y,t)
  local d=roll(2)*2-1
  blade(x-2,y-2,5,-1,t-1)
  blade(x+1,y-2,6,1,t)
  blade(x-1,y,1+roll(2),-1,t-roll(2))
  blade(x+1,y,1+roll(2),1,t+roll(2))
  blade(x,y+1,3+roll(2),d,t-roll(2))
end
-- Each spray droops below its buds. The back row catches very little sun.
local function pad(buds)
  for _,p in ipairs(buds) do
    local x,y=p[1],p[2]
    fan(x+roll(5)-2,y+7+roll(3),2)
    fan(x-4,y+4,3)
    fan(x+4,y+3,3+roll(2))
  end
  for _,p in ipairs(buds) do
    local x,y,t=p[1],p[2],p[3]
    fan(x-3,y-3,t-1)
    fan(x+4,y-4,t)
    if p[4] then fan(x+4,y+4,p[4]) end
    fan(x,y,t)
  end
end
-- Two low forks on the shaded bank.
pad{{29,88,5},{44,83,6},{59,80,5},{72,79,5}}
pad{{55,70,6},{69,66,7},{83,64,6,5},{99,65,6},{113,68,5}}
-- Dome, upper left fork and the nearer curling rim.
pad{{151,28,5},{165,22,6},{178,19,8},{192,22,7},{207,19,7},
    {221,15,8},{236,17,9},{252,20,9},{264,25,8}}
pad{{93,49,5},{108,43,5},{120,39,7},{135,37,6},{149,40,7,5},{164,45,6}}
pad{{174,34,6},{190,32,6},{204,32,7},{219,30,7},{234,29,9},
    {248,33,8},{261,37,8},{275,36,7},{290,40,8}}
-- Three shelves descending toward the open water.
pad{{272,66,5},{285,61,6},{299,57,7},{314,55,8},{329,57,8,7},{344,60,8}}
pad{{325,84,5},{340,80,6},{355,74,7},{369,75,8},{385,78,8},{402,81,7}}
pad{{392,97,5},{407,95,6},{422,95,7},{436,98,7},{450,100,6}}
blade(454,105,1,1,5)
blade(459,106,5,1,6)
blade(463,108,5,1,5)
-- Isolated leaves hanging under the outer twigs and bright folded tips.
fan(87,87,2)
fan(115,79,3)
fan(158,51,4)
fan(238,49,3)
fan(278,71,4)
fan(367,88,3)
fan(433,105,4)
fan(146,41,7)
fan(216,32,8)
fan(259,39,9)
fan(306,60,8)
fan(390,84,8)
blade(234,20,2,-1,10)
blade(243,23,1,1,10)
blade(346,59,1,1,10)
return s

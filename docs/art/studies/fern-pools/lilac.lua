-- Fern Pools bank, 24 x 40. The three lupines root at (12,39).
local p={table.unpack((require("palette")))}
for key,hex in pairs({
  v="#513686", b="#8763cb", l="#c693ef", h="#ffcef5", w="#fffbe7",
  d="#093f46", g="#147554", f="#52ae46", m="#abdc38", y="#f5f771"
}) do p[#p+1]={"lupine_"..key,hex} end
local s=px.sprite{w=24,h=40,frames=1,palette=p}
local c=s:cel("Lupines",1)
local function ink(x,y,k) c:px(x,y,"lupine_"..k) end
local function stamp(x,y,rows)
  for j,row in ipairs(rows) do
    for i=1,#row do
      local k=row:sub(i,i)
      if k~="." then ink(x+i-1,y+j-1,k) end
    end
  end
end
local function stem(x,y,x2,y2)
  c:line(x+1,y,x2+1,y2,"lupine_d")
  c:line(x,y,x2,y2,"lupine_f")
end
stem(4,16,6,26)
stem(6,26,12,39)
stem(20,15,17,28)
stem(17,28,12,39)
stem(12,10,11,26)
stem(11,26,12,39)

-- The folded buds open lower down into pink-edged wings.
stamp(1,11,{
  "...h", "..wl", "...bl", "..hlv", ".lhb", "..blhl", ".whbvb",
  ".lbvh", "...lhb", "..hlvb", ".hlbvl", "..bvhlb", "...lvv", "....m"
})
stamp(16,6,{
  ".....h", "....wl", "....lb", "...hlh", "....blv", "...whb",
  "...lbhh", "..hlvlb", "..lbhl", "...bvb", ".whl.bl", ".lbhhl",
  "..vbvb", "...hl", ".hlblb", ".lbvv", "...m"
})
stamp(8,0,{
  "....h", "...wh", "....lb", "...hlv", "..whbl", "...bhlb",
  "...llv", "..whbhl", "..lbvlb", "...hlb", ".hhlvhh", ".lbvblb",
  "..vwhv", "..hlbl", "whbvbhl", "llb.hlb", ".vhhlv",
  "..lbv", ".hlb.hl", "whvblhb", "lb.hbv", "...lv", "..mgf"
})

-- Fans of pointed leaflets, with sunlight on the top fold.
local function fan(x,y,dir,shade)
  stem(x,y,12,y+5)
  local rows={
    "....y....m", "....mm..mf", "yym..mfmf", ".mym.fmfg",
    "..gfmfg..mm", "mmm.gmfmmfg", ".gfmgfgdg", "....dgmff", ".....d..gg"
  }
  local cool={y="m",m="f",f="g",g="d",d="d"}
  for j,row in ipairs(rows) do
    for i=1,#row do
      local k=row:sub(i,i)
      if k~="." then ink(x+(i-6)*dir,y+j-7,shade and cool[k] or k) end
    end
  end
end
fan(17,29,-1,true)
fan(5,32,1,false)
fan(18,34,-1,false)
stamp(5,30,{
  ".....m", ".....ym...m", "..ym..mf.mm", "...mm.mfmf", "....gffmg",
  ".mmm.gfgg.mmm", "..gfmfgdfffg", "...dgfdggd", "....dgdfg", "......dd"
})
return s

-- Fern pools, 41x35. A spray of coral blooms among waxy folded leaves.
local p={table.unpack((require("palette")))}
for key,hex in pairs({
  a="#102a39", b="#06463e", c="#006754", d="#0b9474",
  e="#47c493", f="#a1e68c", g="#9db933",
  v="#5d2440", r="#b63241", o="#f55635", t="#ff8956",
  h="#ffc18a", y="#ffd431", w="#fffdb1",
}) do p[#p+1]={"coral_"..key,hex} end
local s=px.sprite{w=41,h=35,palette=p,frames=1}
local c=s:cel("Flowers",1)
local function stamp(x,y,rows,dir)
  for j,row in ipairs(rows) do
    for i=1,#row do
      local ch=row:sub(i,i)
      if ch~="." then c:px(x+(i-1)*(dir or 1),y+j-1,"coral_"..ch) end
    end
  end
end
local function stalk(...)
  local pts={...}
  for i=3,#pts,2 do
    local x,y,u,v=table.unpack(pts,i-2,i+1)
    c:line(x+1,y,u+1,v,"coral_a")
    c:line(x,y,u,v,"coral_"..(y<18 and "g" or "d"))
  end
end
local blade={
  "....feedc",
  "..eedccb.",
  ".efdcbb..",
  "deccb....",
  "dba......",
  "b........",
}
local curl={
  "....feeedc..",
  "..eedccddec.",
  ".dfcccbb.bdc",
  "cfdbb.....bc",
  "eda........b",
  "ca..........",
  "a...........",
}
stamp(18,19,blade,-1)
stamp(22,11,blade,-1)
stamp(24,12,curl,1)
stamp(15,24,curl,-1)
stamp(27,22,curl,1)
stalk(6,19,12,23,20,34)
stalk(7,9,13,16,16,22)
stalk(16,12,16,23,19,34)
stalk(28,5,23,13,20,24,20,34)
stalk(19,3,22,10,22,16)
stalk(35,17,28,21,21,34)
stalk(24,21,21,30,20,34)
stalk(38,10,35,13,34,17)
stamp(17,26,blade,-1)
stamp(22,26,blade,1)
stamp(19,28,curl,-1)
stamp(21,28,curl,1)
stamp(21,25,blade,-1)
local bud={"hto","tor","orc",".b."}
local small={
  "...ht..",
  ".httoht",
  "htowytr",
  ".rororv",
  "..trto.",
  "..rv.r.",
}
local side={
  ".....ht..",
  "..ht.to..",
  ".htoootht",
  "..rohwtoo",
  "htoyyorrv",
  "torroto..",
  ".vv.roo..",
  ".....v...",
}
local open={
  "....hh....",
  "...htto...",
  "...htor.ht",
  "htt.oorhto",
  "htthwyootr",
  ".royyorrv.",
  "..toorto..",
  ".htorotto.",
  ".tor.roor.",
  "..v...rv..",
}
stamp(6,8,bud)
stamp(18,1,bud)
stamp(39,9,bud,-1)
stamp(31,1,side,-1)
stamp(11,7,open)
stamp(1,16,side)
stamp(31,14,small)
stamp(19,16,open)
stamp(10,25,bud)
return s

-- Snow Line. The centre of the reflection sits on the rim at (12,12).
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"a","#97dfff0c"},{"b","#9fe6ff1b"},{"c","#aeecff33"},
  {"d","#bdf2ff54"},{"e","#d6faff90"},{"f","#fff0a6bc"},
  {"g","#fff4b1"},{"h","#ffffe1"},{"i","#ffffff"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=25,h=25,palette=palette}
local c=s:cel("glint",1)

-- Centre outwards. A long vertical needle above and below the shorter flare.
local quarter={
  "iiihhggffedcb",
  "iihgfeedcbbaa",
  "ihgfeedccbba",
  "igfeedccbbba",
  "hfeedcccbbaa",
  "heddcccbbba",
  "geddccbbba",
  "gedccbbbaa",
  "fdccbbbaa",
  "fdbbbbaa",
  "ecbbaaa",
  "dbaaa",
  "caa"
}
for y=0,24 do
  local row=quarter[math.abs(y-12)+1]
  for x=0,24 do
    local i=math.abs(x-12)+1
    if i<=#row then c:px(x,y,row:sub(i,i)) end
  end
end
return s

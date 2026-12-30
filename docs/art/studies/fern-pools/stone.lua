-- Fern Pools, 34 x 12. Glasswater's split slate dome in the shallows.
-- The moss stops short of the warm west lip of the fracture.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"crevice","#191a34"},{"wet","#282743"},{"pool","#363456"},
  {"slate","#494464"},{"rim","#625c78"},{"face","#86748a"},
  {"chip","#c39c90"},{"gleam","#f4d296"},{"blue","#485681"},
  {"root","#263127"},{"tuft","#454f21"},{"leaf","#707e1a"},
  {"bud","#a4b71a"},{"lime","#d5de22"},{"sun","#f9f050"},
  {"glint","#fffba0"}
}) do p[#p+1]=pair end
local s=px.sprite{w=34,h=12,frames=1,palette=p}
local c=s:cel("Slate",1)

-- Exposed facets darken into the water. A broken blue reflection
-- sits just above the contact row at y=11.
c:grid(0,0,{
  "............FF.FSSLL..............",
  ".........FSLBLSLLBBLBBLL..........",
  ".......SLBBLTBLLBTLLLTTBL.........",
  ".....GLBTLLLTBLTTTRLLBTLTTr.......",
  "....GfLLTTTRLLTRgcRRTRTTTRfr......",
  "...GfrTRRRTTRRRg#ssppRRpsssw......",
  "..cfrsrrrssppfc#psspppwwwppsw.....",
  "..frssrpprrsc##ppppwwwppwwpwws....",
  ".crspprssspprc#ppwwwwppswppwwww...",
  "fsppprrppppss#wppppswpsswwwwpwww..",
  "sppvvvppwwww#wwppvvvwwwwwwvvvwpwww",
  "##################################",
},{
  ["#"]="crevice",w="wet",p="pool",s="slate",r="rim",f="face",
  c="chip",g="gleam",v="blue",R="root",T="tuft",L="leaf",
  B="bud",S="lime",F="sun",G="glint"
})
return s

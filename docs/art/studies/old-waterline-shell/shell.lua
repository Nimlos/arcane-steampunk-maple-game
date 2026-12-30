-- Old Waterline, 56 x 22. Broken oyster valves in the grass, lit from upper right.
local palette = {table.unpack((require("palette")))}
for _, p in ipairs({
    {"violet", "#827497"}, {"lake", "#a2add7"}, {"mist", "#cdd4f0"},
    {"rose", "#e4bcc1"}, {"peach", "#ffc699"}, {"milk", "#ffe4c5"},
    {"glint", "#fffbe5"},
}) do palette[#palette+1] = p end
local s = px.sprite{w=56, h=22, palette=palette}
local c = s:cel("strand", 1)
local ink = {
    k="outline", d="hair_d", b="leather", t="leather_l", a="skin",
    v="violet", l="lake", m="mist", r="rose", p="peach", w="milk", W="glint",
}
c:ellipse(25,19,21,1,"hair_d",true)
c:line(13,20,35,20,"outline")

-- A sliver turned towards the sun.
c:grid(39,11,{
    ".......tappww",
    "....btpwwWWWwp",
    "..dbawwrlvvtawa",
    ".dbpprlllrpatab",
    "dbtvllmpwwpbbd",
    "dbbpwwwatbdd",
    "ddbbtbbdd",
    ".ddddd",
},ink)

-- High left shoulder, rusty hinge below the blue reflected sky.
c:grid(16,1,{
    "....apwwwwpp",
    "..awWWWwaaapwww",
    ".awWpatttttapWWwwp",
    ".wWptaaavvvrrpapwWWp",
    "twptarvvvlllvvvrppwWwp",
    "awaarvllllllmllvvrpawWW",
    "twppllllmmmmmmmlllvrapWw",
    "bwwrllmmmmmrrrmmmlllvapWw",
    "bawmlmmmrrpppprrmmlllvapW",
    "dtwwmmrrppwwwppprrmmllvpWw",
    ".btWwmrpwWWWWwwpprrmmlvaWw",
    "..btwWrpWwwpppwwwprmmlraWp",
    "...btwWpwwppppppWwrmmrpWWt",
    "....dbpWWwwwwwppwmrrpwWWat",
    "......dbapwwWWWwwwWWwwatb",
    "........dbbtappppaatttbd",
    "..........ddbbtttbbbdd",
    ".............dddddd",
},ink)

-- Smaller cup, partially buried, and a narrow lip crossing both valves.
c:grid(2,7,{
    "...aappppp",
    ".taWWwwwwwpp",
    "bawpattvrrpwwwa",
    "bprvvlllllrrpWWw",
    "twvllmmmmmllvrpWw",
    "bwpmmmrrpprmllrpWp",
    "btwpprpwwwwprmmrWa",
    ".btwWwwwpppwwwWwpb",
    "..dbtapwWWwwwpatb",
    "....dbbtaaaattbd",
    "......ddbbbbdd",
    ".........ddd",
},ink)
c:grid(13,12,{
    "btpa",
    "dawwwp",
    "dbtpWWwwpa",
    ".dbtapwwWWwwp",
    "...dbtaapwwwwWwwp",
    ".....dbbttapppwwwWwa",
    ".......ddbbtttaaaatb",
    "..........ddbbbbbd",
},ink)
return s

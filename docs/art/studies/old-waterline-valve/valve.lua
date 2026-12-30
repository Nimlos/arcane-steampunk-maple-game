-- Old Waterline. A high right lip catches the last sunlight over the lake.
local palette = {table.unpack((require("palette")))}
for _, p in ipairs({
    {"violet", "#827497"}, {"lake", "#a2add7"}, {"mist", "#cdd4f0"},
    {"rose", "#e4bcc1"}, {"peach", "#ffc699"}, {"milk", "#ffe4c5"},
    {"glint", "#fffbe5"},
}) do palette[#palette+1] = p end
local s = px.sprite{w=56, h=22, palette=palette}
local c = s:cel("valves", 1)
local ink = {
    d="hair_d", b="leather", t="leather_l", a="skin",
    v="violet", l="lake", m="mist", r="rose", p="peach", w="milk", W="glint",
}
c:ellipse(18,19,16,1,"hair_d",true)
c:line(10,20,25,20,"outline")

-- Reflected sky in the deep end of the bowl, apricot near the hinge.
c:grid(10,2,{
    ".................appwwwwp",
    ".............apwwWWWWWWWWwp",
    "..........apwWWwpaaaattapWWw",
    "........apWWwpaarrvvvvrraawW",
    "......apWWpatvvvlllllllvvrawW",
    "....apwwpavvvllllmmmmlllvvawW",
    "...awWparvlllmmmmmmmmmmllrpWp",
    "..awWprvllmmmmrrrrrrmmmlmpWwa",
    ".awWprvllmrrpppppppprrmmwWWt",
    ".twprllmmrpwwwwwwwwwprmpWwat",
    "bwwrlmmmrpwWWwwppwwWwpwWwat",
    "twrllmrrpwwpppaaappwwWWpat",
    "bwmrmpwwwwppppwwwWWWWpatb",
    "bwWrppwwwWWWWWWwwwpaatb",
    "btpWWwwwwwppppaaattbbd",
    ".dbaapppaaatttbbddd",
    "...dbbtttbbddd",
    ".....ddddd",
},ink)

-- A smaller valve lies face down, its ridges converge at the right.
c:grid(1,10,{
    "....appwppawwp",
    "..apWwwrpwwawwWwp",
    ".awwrawprpwwapwwWwp",
    "twpraawwpapwwpapwwWwp",
    "bprwpaarwpaaawwpapwWwp",
    "btarwwpartwppaappwwwwwp",
    ".btarrwwpaatppppaaaaptb",
    "..dbttaarrppaaaatttbbd",
    "....dbbbttttttbbddd",
    ".......dddddddd",
},ink)

-- Detached, shallow half in the grass.
c:grid(40,11,{
    "..apwwwpp",
    ".awWppppWWWwp",
    "twpavvvvrrawWwp",
    "bprllllllmmpawWw",
    "twmmrrpprrmmlrpW",
    "bapwwwwwwwwwwwpt",
    ".dbaapppppaaatb",
    "...dbbttttbbbd",
    ".....dddddd",
},ink)
return s

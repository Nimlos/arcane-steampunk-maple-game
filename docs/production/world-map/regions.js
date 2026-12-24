// One proposal over terrain study 01. The numbers identify landscapes, not an order of travel.
// Each label anchor is a point in the unchanged 1536 × 1024 drawing.
const atlas = {
  "regions": {
    "N01": {
      "label": "Barrier islands", "anchor": [162, 421],
      "signature": "On one side of the trees, white surf. On the other, a perfect reflection.",
      "land": "Long wooded islands break the western swell into narrow sounds. Each ridge has an exposed back and a sheltered sandy shore.",
      "climate": "Mild, salt-laden winds. Storm spray passes over the low saddles and leaves pale streaks on the bark.",
      "life": "Kelp holds rafts of eggs just inside the surf. Diving birds carry fronds over the ridge to line their nests on the quiet side.",
      "sound": "A breaker hits the rock, then pebbles roll back in a long rattle. The ridge cuts the roar to a murmur.",
      "question": "Can the same low ridge tell you which side faces the ocean?"
    },
    "N02": {
      "label": "Reed delta", "anchor": [412, 515],
      "signature": "A whole field of reeds leans upstream as the tide turns.",
      "land": "Below the western cliffs, a river divides around low silt islands. Fresh water spreads into the shallows of the sheltered gulf.",
      "climate": "Humid mornings give way to a warm afternoon breeze. Spring floods leave bands of pale silt high on the stems.",
      "life": "Young fish shelter among submerged roots. Long-legged grazers open strips of water through the reeds where small waders feed.",
      "sound": "Water ticks against hollow stems. A wave of reed rustle travels across the flats before the wind reaches you.",
      "question": "How small could one sheltered inlet feel against the rest of the delta?"
    },
    "N03": {
      "label": "Glacial inlets", "anchor": [212, 193],
      "signature": "The last snow of winter hangs just above the tide line.",
      "land": "Narrow sea arms separate steep northwestern ridges. Deep coves sit beneath hanging valleys and short, cold waterfalls.",
      "climate": "Cold ocean rain at the water, wet snow on the shoulders. In a squall the opposite wall vanishes first.",
      "life": "Dark evergreens cling to ledges beyond the spray. Shoals gather where runoff meets the sea, drawing diving flocks into the coves.",
      "sound": "A cliff bird calls once. The bare walls answer at different distances over a low wash of water.",
      "question": "What gives away the height of the cliffs when fog hides their tops?"
    },
    "N04": {
      "label": "Ice basins", "anchor": [647, 137],
      "signature": "Blue water shines through a crack in a white valley floor.",
      "land": "Several northern ranges cradle long troughs of ice, perched lakes and broad passes. Meltwater gathers in pale gravel fans below the snow.",
      "climate": "Long freezes and brief, brilliant thaws. Sunny rock faces can be bare while snow still seals the basin beside them.",
      "life": "Cushion flowers track the retreating snow edge. Small grazers feed on this moving strip of colour, watched by gliding scavengers.",
      "sound": "Wind falls away in the hollows. A deep crack carries across the ice and gives way to fine trickling water.",
      "question": "Where would the first narrow strip of summer appear?"
    },
    "N05": {
      "label": "Storm headlands", "anchor": [1178, 102],
      "signature": "Every crown on the ridge points away from the same wind.",
      "land": "A long northeastern arm of snow ribs and broken capes curves around a deep bay. Low slopes look straight out to sea.",
      "climate": "Gales scour the crests and heap snow on the inland slopes. Brief clear intervals expose a huge horizon.",
      "life": "Low conifers grow sideways. Small burrowers feed on their fallen cones while cliff birds hold still on the updraft.",
      "sound": "Gusts whistle through stone clefts. A hollow rush passes overhead as a flock banks together.",
      "question": "Would the trees still show the prevailing wind on a calm day?"
    },
    "N06": {
      "label": "Ochre canyons", "anchor": [1167, 276],
      "signature": "A bright band of leaves marks the height of water that has already gone.",
      "land": "Flat-topped rock stands above a broad gold basin. Deep, branching cuts lead down to the head of the inland sea.",
      "climate": "Dry in the lee of the northern heights. Hot afternoons, sharp night cooling and occasional bursts of rain upstream.",
      "life": "Succulents shelter in cracks. Brief floods wake dormant seeds. Grazers return to the green bands before the grass dries to straw.",
      "sound": "Loose flakes of stone skitter down a wall. After distant rain, a low rush rises from an apparently dry channel.",
      "question": "What could warn of water arriving under a clear sky?"
    },
    "N07": {
      "label": "Suspended uplands", "anchor": [785, 375],
      "signature": "The only moving shade on the grass belongs to pieces of the hillside.",
      "land": "Broad, sunny shelves climb through the centre. Above a few of them, aether-rich splinters of rock hang clear of the turf.",
      "climate": "Cool nights, hard sun and long winds. The shelves rise above the low western cloud on many mornings.",
      "life": "Fine grass seeds collect in the eddies below hovering stone. Small grazers follow the shifting patches of soft growth.",
      "sound": "Grass hisses in long waves. A faint ringing rises under suspended rock, then disappears beyond its shadow.",
      "question": "How much open grass would make the first floating stone feel extraordinary?"
    },
    "N08": {
      "label": "Waterfall forest", "anchor": [560, 394],
      "signature": "Under the canopy it keeps raining long after the sky clears.",
      "land": "The steep western face of the terraces catches falling water on narrow forested ledges. Cascades vanish into cloud and emerge far below.",
      "climate": "Damp air from the gulf cools against the cliff. Fine spray hangs in the canopy even during sunny spells.",
      "life": "Moss stores water in deep mats. Climbing frogs leave their eggs in the tiny pools that form in cup-shaped leaves.",
      "sound": "A low continuous fall under separate drops on broad leaves. A sheltered pocket briefly takes the roar away.",
      "question": "Can you sense another waterfall above the canopy without seeing it?"
    },
    "N09": {
      "label": "Violet foothills", "anchor": [693, 614],
      "signature": "Dark beads climb a violet trunk and collect under the leaves.",
      "land": "Sheltered folds at the foot of the terraces hold purple groves, spring lines and exposed seams of mineral-rich stone.",
      "climate": "Still, humid air gathers in the hollows. Sun reaches the floor for a short interval between the shadows of two ridges.",
      "life": "Heavy drops of dark-purple mana creep up the bark of a few trees. Moths gather at the glints and carry pale pollen to the next hollow.",
      "sound": "Soft wingbeats crowd around the trunks. A clean glassy tick marks a bead drawing free of the bark.",
      "question": "What makes this healthy aether habitat recognisable even without its colour?"
    },
    "N10": {
      "label": "Inland sea", "anchor": [1060, 508],
      "signature": "A line of empty shells runs through the grass above the water.",
      "land": "A freshwater basin fills the space between the terraces and the eastern hills. Low islands and drowned points break up the shallows.",
      "climate": "Lake breezes soften the heat. Seasonal inflow raises and lowers the shore over months, leaving successive pale strandlines.",
      "life": "Beds of filter-feeding shells clear the shallows. Small fish follow the rising edge into new grass and birds follow the fish.",
      "sound": "Short waves knock loose shells together. Calls from the island colonies carry a long way across still water.",
      "question": "How would you distinguish this shore from the tidal delta in one glance?"
    },
    "N11": {
      "label": "Fog peninsulas", "anchor": [1349, 461],
      "signature": "Trees appear as dark teeth in the fog, then the whole hillside emerges.",
      "land": "Long green ridges project into the eastern ocean. The coastal forest drapes over the crests and thins towards the inland water.",
      "climate": "Cool sea fog rolls over the headlands. Afternoon sun breaks through first on the sheltered, lake-facing side.",
      "life": "Trailing lichens catch droplets on windward branches. Canopy gliders spread their membranes in sun pockets to dry.",
      "sound": "The distant surf is muffled under the trees. A brief wing snap and a shower of drops betray a landing high overhead.",
      "question": "Which details would show the ocean is close when the view is entirely green?"
    },
    "N12": {
      "label": "Southern riverwoods", "anchor": [875, 756],
      "signature": "A second forest hangs upside down in the dark water between roots.",
      "land": "Wide river bends wind through a low southern forest. Tall dry ridges separate flooded hollows from fern-covered banks.",
      "climate": "Warm and wet. Long rains lift the water into the roots. In the drier months dark stains remain on every trunk.",
      "life": "Trees drop buoyant fruit as the water rises. Fish carry the seeds into side pools where new stands take hold after the flood.",
      "sound": "Insects fill the upper canopy. A fruit hits the water, followed by quick, uneven splashes beneath the branches.",
      "question": "Which marks would let someone recognise a flooded forest during the dry season?"
    },
    "N13": {
      "label": "Windward cape", "anchor": [357, 777],
      "signature": "Ribbons of silver move through the grass from one hill to the next.",
      "land": "Low parallel spurs run out into the southwest. Grassy saddles, short streams and pockets of woodland end abruptly in sea cliffs.",
      "climate": "Ocean winds keep the ridges cool. Rain passes quickly, leaving bright pools in the sheltered valleys.",
      "life": "The pale undersides of long grass flash in gusts. Burrowing grazers crop tight lawns on the leeward side of each saddle.",
      "sound": "Wind sweeps the grass in pulses. In the lee of a ridge, small alarm chirps and running water come forward.",
      "question": "Where would the moving silver stop, even during a gale?"
    },
    "N14": {
      "label": "Basalt shore", "anchor": [1191, 810],
      "signature": "White breath rises from black stone each time a wave withdraws.",
      "land": "A dark volcanic ridge spills into the southeastern sea in broken fingers. Warm fissures separate bare flows from older, weathered rock.",
      "climate": "Dry heat close to the fissures gives way to heavy sea air. Sudden showers send steam along the cracks.",
      "life": "Pale crusts take hold on cooled stone. Small lizards cross between warm slabs and the first clumps of fern on older ground.",
      "sound": "A wave pulls back with a deep suction. Steam escapes in short hisses through holes of different sizes.",
      "question": "Can the plants alone show which flow is oldest?"
    },
    "N15": {
      "label": "Reef shallows", "anchor": [1327, 923],
      "signature": "A white line breaks far offshore while the water at your feet barely moves.",
      "land": "Pale curving reefs and low sand islands shelter turquoise lagoons beyond the black headland. Deep blue channels separate the shelves.",
      "climate": "Warm, bright and exposed. A squall darkens one pool at a time as it crosses the reef.",
      "life": "Branching reef colonies shelter translucent fry. At dusk small grazers leave the crevices and comb the beds of sea grass.",
      "sound": "A distant continuous breaker sits beneath the dry clicks of tiny shells in the pools. The near water stays quiet.",
      "question": "How far out should the surf appear to make the protected water feel immense?"
    }
  },
  "groups": {
    "Western waters": ["N01","N02","N03"],
    "Northern rim": ["N04","N05","N06"],
    "Central terraces": ["N07","N08","N09"],
    "Eastern waters": ["N10","N11"],
    "Southern coast": ["N12","N13","N14","N15"]
  },
  "edges": [
    ["N01", "N03", "14,320 37,314 53,287 84,271 111,277 140,289 177,308 202,321 224,323 260,314 283,318 315,329", "The last high walls give way to low, wave-washed islands."],
    ["N01", "N02", "315,329 336,349 335,361 310,379 319,402 339,412 330,435 293,456 283,474 252,481 206,489 184,502 170,521 162,557", "The long swell dies away. Silt settles in the quiet water behind the islands."],
    ["N01", "N13", "162,557 139,570 138,583 159,603 169,619 142,641", "Sheltered sounds open out to the wind around the cape."],
    ["N01", "", "142,641 93,626 47,606 14,552 10,454 12,349 14,320"],
    ["N02", "N03", "315,329 341,322 367,330 383,325 405,326", "Cold streams carry pale gravel down onto fine tidal mud."],
    ["N02", "N08", "405,326 406,342 433,363 449,385 446,411 468,428 484,450 504,465 531,470 550,483 545,500 522,514 530,539 516,554 525,575", "The last cascades spread into twisting channels below the trees."],
    ["N02", "N09", "525,575 540,589 547,606 568,616 561,632 581,647 590,660 582,678 557,685 547,699", "Purple pollen gathers in the backwaters below the grove."],
    ["N02", "N13", "162,557 185,551 209,558 216,570 250,566 277,576 302,598 323,609 346,617 367,637 401,655 431,663 465,657 493,668 516,685 547,699", "The reeds thin where the wet plain meets the first grassy spurs."],
    ["N03", "N04", "450,235 429,222 404,216 387,197 397,180 373,161 352,149 338,118 347,90 340,60 345,38 339,12", "A deep arm of salt water reaches into the troughs left by retreating ice."],
    ["N03", "N08", "405,326 424,308 448,304 464,284 449,272 451,254 450,235", "Cold, dark conifers give way to broad leaves on the wetter slopes."],
    ["N03", "", "339,12 218,9 133,16 54,28 20,86 12,171 14,320"],
    ["N04", "N05", "903,207 877,195 893,173 912,160 910,137 925,111 957,85 981,72 998,53 982,10", "The protected snow bowls end at a narrow inlet swept by ocean wind."],
    ["N04", "N06", "725,241 751,226 781,232 803,221 827,224 853,215 880,221 903,207", "Streams fed by snowmelt cut through dry shelves of ochre stone."],
    ["N04", "N07", "633,269 649,254 671,250 688,237 708,234 725,241", "Gravel fans below the snow merge into broad grass terraces."],
    ["N04", "N08", "450,235 482,250 505,246 527,251 550,249 578,256 595,268 618,261 633,269", "The high streams drop into a belt of cloud caught against the cliffs."],
    ["N04", "", "339,12 539,9 683,12 882,8 982,10"],
    ["N05", "N06", "903,207 936,193 961,190 978,182 1009,191 1049,180 1085,187 1111,181 1147,194 1187,199 1215,205 1273,190 1312,169 1360,153 1407,143 1440,146", "The ridge holds back the wet air. On its inner side the trees give way to dry grass."],
    ["N05", "", "982,10 1110,7 1252,20 1384,18 1486,54 1510,99 1493,132 1440,146"],
    ["N06", "N07", "725,241 742,257 779,265 813,273 837,288 847,309 878,315 914,319 943,335 975,343 985,362 977,377 1001,385 1013,397", "The grassy cap breaks along the rim, exposing layers of sun-baked stone."],
    ["N06", "N10", "1013,397 1040,405 1072,404 1098,393 1122,389 1160,387 1190,393 1218,397 1242,387 1281,384 1307,369 1330,348 1352,310", "Seasonal torrents spread into pale fans at the quiet head of the lake."],
    ["N06", "N11", "1352,310 1378,307 1407,294 1421,274 1434,266 1475,274 1502,283", "Fog condenses on the outer folds of the dry eastern ridge."],
    ["N06", "", "1440,146 1495,168 1513,213 1502,283"],
    ["N07", "N08", "633,269 620,286 631,308 615,320 581,331 574,350 589,366 578,386 599,400 622,416 632,440 651,451 675,458 694,477 681,500 658,514 649,531 635,541", "Water breaks over the open lip of the plateau and disappears into wet forest."],
    ["N07", "N09", "635,541 672,546 692,555 716,553 738,537 751,515 779,510 792,524 819,533 845,528 861,536 882,531 898,544 931,557", "Violet copses fill still hollows beneath the wind-swept grass."],
    ["N07", "N10", "931,557 950,542 938,524 932,509 918,490 930,475 956,464 975,440 998,430 1002,414 1013,397", "Grass steps down to the high-water marks of the freshwater basin."],
    ["N08", "N09", "635,541 618,560 602,582 584,585 564,574 545,571 525,575", "Mist thins in the sheltered folds, where droplets cling to violet bark."],
    ["N09", "N10", "931,557 940,574 962,583 966,596 993,614", "The lowest mineral springs seep through the stones along the lake margin."],
    ["N09", "N12", "993,614 976,633 956,641 925,630 904,624 888,638 857,650 838,668 818,672 786,690 758,684 731,676 708,682 682,697 660,710", "The sheltered groves end above broad, seasonally flooded woods."],
    ["N09", "N13", "660,710 638,708 620,695 597,698 575,706 547,699", "The first exposed saddles break the still air of the groves."],
    ["N10", "N11", "1352,310 1364,327 1342,355 1324,376 1302,388 1267,404 1243,424 1221,453 1190,468 1167,480 1184,491 1201,510 1193,537 1172,558 1148,571 1131,592 1140,612", "Lichens hang in the sea fog above a shore of freshwater shells."],
    ["N10", "N12", "993,614 1018,611 1041,622 1066,621 1089,609 1116,604 1140,612", "Grass at the lake edge gives way to trees with roots darkened by floods."],
    ["N11", "N12", "1140,612 1167,603 1190,607 1217,623 1201,642 1199,658 1220,677 1238,692 1222,718 1207,739", "Tangled roots replace the dripping canopy as the slopes flatten out."],
    ["N11", "", "1502,283 1529,325 1532,386 1509,424 1457,454 1406,479 1450,476 1512,459 1530,501 1529,554 1470,612 1409,636 1345,650 1301,668 1286,708 1261,727 1207,739"],
    ["N12", "N13", "660,710 643,725 605,730 582,748 591,763 613,782 627,795 628,817 614,837 602,857", "Short, windy valleys give way to long bends of dark water under trees."],
    ["N12", "N14", "1114,712 1096,737 1064,744 1040,762 1018,785 988,804 965,817 933,832 921,850 935,873", "Trees thin over young lava. Ferns follow the cracks in older rock."],
    ["N12", "", "1207,739 1186,737 1164,731 1145,722 1114,712"],
    ["N12", "", "935,873 892,898 803,943 796,998 723,993 648,963 615,924 602,857"],
    ["N13", "", "602,857 566,914 520,955 436,981 395,945 354,911 281,915 170,912 152,942 229,973 254,1000 193,1011 97,982 35,920 29,852 48,741 85,670 142,641"],
    ["N14", "N15", "935,873 967,856 986,856 1019,876 1052,883 1075,899 1110,878 1143,851 1179,852 1194,875 1171,911 1190,918 1224,904 1252,876 1299,851 1342,866 1364,849 1344,814 1311,804 1270,789 1226,774 1245,767 1276,763 1295,739", "Dark sand falls away into clear pools where reef colonies cling to the submerged rock."],
    ["N14", "", "1114,712 1127,734 1164,753 1200,763 1217,756 1248,739 1282,716 1295,739"],
    ["N15", "", "1295,739 1301,690 1372,655 1441,664 1496,704 1505,803 1479,875 1417,926 1295,976 1217,994 1037,984 903,950 881,910 899,895 935,873"]
  ]
};

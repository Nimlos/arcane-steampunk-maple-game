// One city distribution study. IDs belong to the approved regional atlas.
// Source positions are pixels on the north-up painting. N02 uses sites.B.city.
// The counts compare how many gathering places warrant a city of their own.
const cityStudy = {
  "workingCount": 8,
  "east": ["N06", "N10", "N11"],
  "plans": {
    "4": {
      "title": "Four major cities",
      "sites": ["N02", "N07", "N10", "N13"],
      "pitch": "Gather most travellers in four busy markets. A trip north can take you far from the last skyline.",
      "cost": "Small towns must do more for returning hunters. The north and the southern rivers have no major gathering place of their own."
    },
    "6": {
      "title": "Six major cities",
      "sites": ["N02", "N03", "N07", "N10", "N12", "N13"],
      "pitch": "Give the northern inlets and the southern rivers a city each. Keep the storm coast and the reefs far from a major skyline.",
      "cost": "The lake is the last big market in the east. A long expedition beyond it needs a useful smaller town to come home to."
    },
    "8": {
      "title": "Eight major cities",
      "sites": ["N02", "N03", "N06", "N07", "N10", "N11", "N12", "N13"],
      "pitch": "In the east, crews test pumps in the canyons, trade at the lake and follow the pilots’ signals home through fog.",
      "cost": "Three similar markets could split one crowd. Test whether friends can name a different reason to return to each city."
    }
  },
  "cities": {
    "N02": {
      "role": "Gateway city",
      "view": "Look back from the reeds and find the clock tower reflected in the inlet.",
      "land": "Caelbridge climbs the wooded northwest headland. Both ends of the Grand Aetherbridge are in the city. The train crosses above a passing koi.",
      "work": "Friends meet at the plaza, register with the Commission and leave from the quays. The short koi crossing ends at safe Glasswater Landing on the southeast bank.",
      "space": "Let the city grow uphill. Keep the opposite bank wild and leave the walk to the first hunt intact.",
      "test": "Can you still point home when the sounds of the quay have faded?"
    },
    "N03": {
      "point": [284, 280],
      "role": "Northern shipyards",
      "view": "From the snow line, the ships look as if they have been pulled up the cliff.",
      "land": "A narrow stone shelf lies between a sheltered cove and the steep ridge behind it. Dry docks could climb the slope in steps, each with a view into the next.",
      "work": "Crews could lift damaged hulls clear of the salt water for winter repairs. A returning explorer might find the same ship afloat that they saw hanging above the yard.",
      "space": "Keep the upper valleys open. A traveller on the ice should be able to lose sight of the harbour in a single fold of rock.",
      "test": "Is the sheltered shelf wide enough to support a city, or would a single winter yard work better?"
    },
    "N06": {
      "point": [1086, 301],
      "role": "Canyon cisterns",
      "view": "The highest windows in the wall are the mouths of empty water tanks.",
      "land": "A dry shelf flanks a meander below the ochre cliffs. Cut reservoirs into the high wall and keep homes above the bright band left by flash floods.",
      "work": "Expedition crews could bring worn pumps to the public workshops. Even in a dry spell, people gather to see how high a repaired pump can lift water up the cliff.",
      "space": "Leave the dry forks upstream unsurveyed. A city at the basin must leave room for a sudden change in the sound of the wash.",
      "test": "Could a friend spot the workshop from across the canyon by the height of its water jet?"
    },
    "N07": {
      "point": [740, 450],
      "role": "Terrace lifts",
      "view": "A whole freight platform rises until its deck is level with the market floor.",
      "land": "Set the market on the broad inside bank above a waterfall. The rim below it gives the lift a clear drop. Leave the floating stone on the distant skyline.",
      "work": "Lift crews could reweigh cargo as it changes height. A hunter recognises the load from below by the stamped brass weights now piled beside it.",
      "space": "Keep the far shelves free of machinery. A friend should be able to point out the last maintained platform before the high grass.",
      "test": "Could two friends far apart in height identify the same moving landmark without a map pin?"
    },
    "N10": {
      "point": [1088, 579],
      "role": "Lake exchange",
      "view": "A row of empty mooring posts runs straight through a meadow.",
      "land": "Build along the high shoulder of a low peninsula. Older waterlines cross the grass below it. A floating market could follow the changing edge of the freshwater lake.",
      "work": "Hunters could bring their haul to the scales above the floating stalls. Even when the water falls and the stalls move, friends from either shore can meet under the same weighhouse roof.",
      "space": "Keep the island channels and far shore open for small expeditions. The seasonal marks can tell the story without changing a shared path.",
      "test": "Can you distinguish this shore from Caelbridge by the first landmark you see?"
    },
    "N11": {
      "point": [1317, 495],
      "role": "Coastal pilots",
      "view": "A bright edge of sail shows above the mist long before the hull does.",
      "land": "Use the lee of the point inside the eastern bay. A lookout on the outer ridge can face open water while the lower lanes stay sheltered.",
      "work": "When a sail comes into view, pilots could pass a flash from ridge to ridge with folding reflectors. Friends waiting for a crew to return would gather at the last mirror above the harbour.",
      "space": "Reserve the neighbouring headlands for fog forest. A lookout should lose the outer ridges when the cloud closes in.",
      "test": "Could you tell a crew was coming home before you saw the ship, even with the sound off?"
    },
    "N12": {
      "point": [840, 802],
      "role": "River market",
      "view": "The stall roofs sit at eye level from the bank. Look down to see the streets float.",
      "land": "Use the high meadow inside the river bend before the channels turn south. The market can sit on anchored rafts while homes occupy the dry bank.",
      "work": "Growers could bring buoyant fruit down from the flooded woods. Sorting crews skim seed for planting and pack the rest into baskets in sight of the landing.",
      "space": "Keep the low forest behind the bend dark and continuous. Leave high-water marks visible without flooding an exit other players need.",
      "test": "Can a hunter find the dry meeting place from both the forest and the water?"
    },
    "N13": {
      "point": [375, 774],
      "role": "Cape sailmakers",
      "view": "A wall of dyed canvas folds away all at once and reveals a valley full of roofs.",
      "land": "Use the grassy saddle between two streams above the south coast. The ridges take the worst of the wind while the open shoulder gives crews a place to test sailcloth.",
      "work": "Makers could stitch long panels for wind-driven cargo lifts. Look for the same bright repair patch over a workshop and on a load high in the terraces.",
      "space": "Keep the long western spurs wild. A visitor can follow the changing wind beyond the last drying frame.",
      "test": "Can you find the sheltered gathering place by watching which cloth has stopped moving?"
    }
  }
};

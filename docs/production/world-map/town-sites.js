// A single placement study on continent-01.png. Coordinates run from the top left.
// Stable keys identify proposals, independently of names, travel order and town size.
const townSites = {
  "town-01": {
    "region": "N01",
    "point": [157, 462],
    "role": "Kelp gardens",
    "view": "A curtain of green rises out of the water with a little rain of its own.",
    "land": "The wooded island takes the full force of the sea on its west face. Families can tend kelp in the narrow sound behind it and dry the harvest on the ridge.",
    "work": "Meet under the empty drying frame. As workers hoist a wet crop, the harbour disappears for a moment, then reappears between the fronds.",
    "space": "Keep the exposed shore and the next two islands clear. Let the egg beds hide in the shallows.",
    "sound": "Bring a soft brass sound in as the ridge muffles the surf. Wet rope strains when the frame lifts. Try pebbles against planks and let the surf return on the far side.",
    "test": "Can friends on opposite sides of the ridge tell which side has the gardens?"
  },
  "town-02": {
    "region": "N02",
    "point": [414, 610],
    "role": "Reed weaving",
    "view": "A row of walls rolls up and the houses become one long porch.",
    "land": "Use the dry bend south of the delta. Floods can leave fresh reeds below the workshops while a grassy rise keeps the looms out of the water.",
    "work": "Families weave screens wide enough to shade several doorways. A traveller can wait at the open end of a shared porch and see the next screen take shape.",
    "space": "Keep the long bank north of this bend open. At Glasswater Landing, a player should still feel alone among the reeds.",
    "sound": "Let the reed rustle give way to a quiet current under the porch. A wooden beater taps once per pull. Reuse grass at the bank and test a hollow step on the boards.",
    "test": "Could the porch still be a meeting place with all the screens down?"
  },
  "town-03": {
    "region": "N03",
    "point": [156, 241],
    "role": "Fish curing",
    "view": "Under the hanging valley, every chimney leans its smoke the same way.",
    "land": "Set the smokehouses just above the head of the cove. Cold runoff draws shoals close to shore. The steep back wall leaves little space for a shipyard.",
    "work": "Small crews preserve the catch for long voyages. Warm your hands over the shared flue while someone in the loft turns a rack of silver fish.",
    "space": "Leave the hanging valley beyond the last flue to the diving flocks. Keep the heavy ship cradles in the larger inlet to the east.",
    "sound": "Leave gaps in the brass so a cliff echo survives the walk in. A rack clicks home over a low crackle. Try wet stone outside and timber within. Let the echo lead the way out.",
    "test": "Can someone pick out this small fishing cove from the shipyards across the inlet?"
  },
  "town-04": {
    "region": "N04",
    "point": [582, 114],
    "role": "Ice cutting",
    "view": "A roomful of blue daylight glows beneath a thick roof of straw.",
    "land": "The gravel lip on the eastern side of the high lake gives crews firm ground for insulated sheds. They can draw blocks straight up from the frozen margin.",
    "work": "Friends gather in the cool light of the ice store. A visitor can tell how much of winter is left by how far the light reaches up the wall.",
    "space": "Leave the high white troughs unoccupied. Keep the meeting floor on solid ground through every season.",
    "sound": "Let the high wind fall silent behind the straw. Keep music outside the store. A sled runner rasps on gravel and stops with a dull knock. Compare packed earth and ice.",
    "test": "Does the store still read as a landmark with only one row of blocks left?"
  },
  "town-05": {
    "region": "N04",
    "point": [774, 193],
    "role": "Thaw pastures",
    "view": "A white line moves across the slope. Then the first animal turns its head.",
    "land": "The green saddle below the second lake thaws before the surrounding heights. Graziers can keep sheltered winter pens here and follow new grass uphill.",
    "work": "The sorting circle is a good place to find a missing friend. Watch the painted gates turn as families separate the returning herds by their markings.",
    "space": "Leave the flower strip above the pens and the high ground between the two basins wild. Keep a clear view of the snow edge.",
    "sound": "Let a warm brass colour emerge below the wind. A gate lands with a timber thud only when the latch catches. Contrast the grass with the hard yard and fade the herd behind the rise.",
    "test": "Can an explorer see where the grass is returning without relying on colour?"
  },
  "town-06": {
    "region": "N05",
    "point": [1170, 156],
    "role": "Storm watch",
    "view": "The great brass bird folds its wings while the trees are still.",
    "land": "A low elbow of the river shelters homes below the northeastern ridge. The saddle above catches the gale before it reaches the roofs.",
    "work": "Watch keepers compare feather-shaped vanes against the living flocks. People gather under the counterweights to see how far the wind has turned the bird.",
    "space": "Keep the long outer horn free of towers. Past the saddle, the only wind signs should be in the trees and the birds.",
    "sound": "Thin the current at the exposed crest. The vane's ratchet ticks only when it moves. Keep the grass and brass contacts clear beneath the gusts. Restore the low wind on the way out.",
    "test": "Can the moving counterweight tell the same story as the vane when the summit is hidden?"
  },
  "town-07": {
    "region": "N06",
    "point": [1291, 267],
    "role": "Rain jars",
    "view": "A hundred open mouths face a cloudless sky.",
    "land": "Use the flat cap above a dry eastern cut. Potters can dry tall clay vessels in clear air and fire them in kilns heated by runestones.",
    "work": "At the testing court a potter pours one cup into each jar. A dark patch on the dust reveals a leak. Watch the ones that hold water join the row under the eaves.",
    "space": "Keep the cracked wash below the ledge open. Leave the cliff reservoirs and public pumps to the larger canyon city.",
    "sound": "Keep the court quiet between soft brass phrases. A cup tips, then water rings inside fired clay. Contrast hard earth and ceramic steps. Let dry wind replace the kiln on departure.",
    "test": "Could a party spot the jar court from the floor of the cut before they see a roof?"
  },
  "town-08": {
    "region": "N07",
    "point": [928, 385],
    "role": "Kite school",
    "view": "The shadow of a giant fin crosses the schoolyard before the wind arrives.",
    "land": "The bench below the eastern rim has a long clear field and a bluff at its back. Apprentices can study steering fins in the updraft before working on a sky ferry.",
    "work": "Gather by the reel house. Two pupils lean on opposite handles to turn a single canvas fin, then watch its shadow dart across the chalk marks.",
    "space": "Keep the floating stones to the west distant and rare. The open grass beyond the last reel should still look immense.",
    "sound": "Bring in a light current under the wind. The reel clicks as line pays out and stops under tension. Test the brass plate at the reel against grass. Leave space for the canvas to snap.",
    "test": "Can you tell which pupil is steering by looking at the shadow on the ground?"
  },
  "town-09": {
    "region": "N08",
    "point": [527, 300],
    "role": "Water clocks",
    "view": "The clock has no hands. Noon is a bucket tipping over a roof.",
    "land": "The river flattens above the first wooded drop. Clockmakers can divert a little water through a row of measuring bowls and return it before the falls.",
    "work": "Meet under the largest bowl while the small ones empty into it. Neighbours bring their household clocks to compare the motion of the floats.",
    "space": "Keep the rough drop and the spray forest below out of the machinery. Let the full river dwarf the measuring channel.",
    "sound": "Let the falls recede behind a low brass sound in the yard. A tipping bowl releases a brief wash, then silence. Try a brass grating beside firm earth. Avoid a constant clock tick.",
    "test": "Would a visitor recognise the meeting bowl at the quietest point in the cycle?"
  },
  "town-10": {
    "region": "N08",
    "point": [547, 504],
    "role": "Moss nurseries",
    "view": "Even in sunlight the garden sheds drip from the inside.",
    "land": "A shallow fan at the foot of the falls receives constant spray. Low stone beds hold damp moss while the workers live on the firmer edge.",
    "work": "Gardeners raise moss for packing delicate instruments. A low observation bench lets a returning hunter see how far the frogs in the nursery leaves have grown.",
    "space": "Keep the upper canopy unbroken. Preserve a quiet pocket beside the first beds where the waterfall briefly disappears behind rock.",
    "sound": "Use the sheltered pocket for a gentle current. Let individual drops hit broad leaves above soft grass steps. One frog answers a splash. Bring the falls back as the shelter ends.",
    "test": "Can a party find the silent bench by watching where the spray stops?"
  },
  "town-11": {
    "region": "N09",
    "point": [675, 670],
    "role": "Moth watching",
    "view": "The lamps go out for the evening and the violet trees light up.",
    "land": "The meadow just below the grove gives observers a clear view of the canopy. Keep homes downwind and leave the rising beads of mana on the bark.",
    "work": "Join the evening count behind the shutters. A keeper slides a pale board below a branch so that even a child can count the shadows crossing it.",
    "space": "Leave the heart of the grove dark. No pipes should tap the living trees. A daytime visitor can still find the pale counting boards.",
    "sound": "Withdraw the music as the shutters close. Hear soft wings and a single glassy tick as a bead comes free. Compare grass and the firm viewing ledge. Let the current return past the shutters.",
    "test": "Would the rising drops and passing shadows give this place away in a grey silhouette?"
  },
  "town-12": {
    "region": "N10",
    "point": [996, 505],
    "role": "Shell buttons",
    "view": "Each coat in the square carries a tiny piece of the lake.",
    "land": "The low point reaches into beds of freshwater shells. Workshops sit above the old waterlines and use only empty shells left in the grass.",
    "work": "Meet by the wheel where cutters polish fasteners. Hold a finished button against a pale mark on a post to see the water level at which its shell was found.",
    "space": "Keep the living filter beds underwater and the little islands free of piers. Leave the big scales and boat market across the lake.",
    "sound": "Let short waves and a light brass sound share the bank. A treadle turns a buffing wheel in short bursts. Try shell gravel against timber. Leave enough quiet to hear the waves return.",
    "test": "Can two friends find the same wheel when the water sits well below the sheds?"
  },
  "town-13": {
    "region": "N11",
    "point": [1361, 367],
    "role": "Glider care",
    "view": "A row of small blankets opens its eyes, stretches and sails away.",
    "land": "The inland side of the fog ridge dries first. Branches above the sheltered hollow catch gliders with damp wings and offer a short glide back to the canopy.",
    "work": "Families tend exhausted gliders in open drying lofts. Meet below the lowest perch and wait for the first wings to open over the yard.",
    "space": "Leave the fog forest on the ocean side continuous. Keep distant ships and the pilots’ mirrors out of this hollow.",
    "sound": "Bring a soft current into the lee and let it drop beneath a wing snap. Water shakes off the perch after a landing. Test timber and wet leaves. The muffled surf returns above the hollow.",
    "test": "Can you see where a glider would land again when fog hides the outer ridge?"
  },
  "town-14": {
    "region": "N12",
    "point": [999, 673],
    "role": "Floating orchards",
    "view": "A tree full of fruit drifts past the kitchen window.",
    "land": "The dry inside bank looks over a slow bend where buoyant seeds collect. Growers tie young trees to shallow rafts until the flooded ground can take their roots.",
    "work": "Meet under the grafting awning. Growers mend a split branch with coloured thread. On a later visit, look for the matching stitch on a tree across the water.",
    "space": "Reserve the deep flooded hollows for wildlife. Keep the fruit market in the river city and leave the foot of the awning dry.",
    "sound": "Let the low current mingle with the canopy. A fruit drops, then fish break the surface beneath it. Compare the raft's timber and grassy bank. Bring back the insects as the water recedes.",
    "test": "Can you recognise the grown tree from its repair without a quest marker?"
  },
  "town-15": {
    "region": "N13",
    "point": [220, 764],
    "role": "Rope making",
    "view": "Three lengths of silver grass vanish into one turning hook.",
    "land": "The long hollow between parallel spurs is sheltered enough to lay fibres straight. The wind over the exposed shoulder dries the harvested grass.",
    "work": "Join the crowd beside the twisting wheel. Small children run alongside the moving guide, trying to reach the far end before a new coil drops.",
    "space": "Keep the western spurs bare all the way to the sea. Save the tall walls of sailcloth for the larger cape settlement.",
    "sound": "Bring a soft brass sound into the hollow as wind fades. The wheel creaks under load and a finished coil slaps the boards. Reuse grass on the hill. Leave the far spurs to the wind.",
    "test": "Can you read the length of the working yard from the side without losing the open horizon?"
  },
  "town-16": {
    "region": "N14",
    "point": [1091, 821],
    "role": "Steam baths",
    "view": "Fern leaves uncurl above a row of steaming stone seats.",
    "land": "The first ferns mark an older flow above the black shore. Make the homes here on cool ground and bring warm water to the baths through short channels.",
    "work": "Friends returning from the coast can sit by the foot pools and compare the pale salt lines left on their boots. A cool overflow runs beneath the last bench.",
    "space": "Keep the young vents, outer black fingers and the reef shallows beyond them free of settlement markers. Leave the loose rock to the small lizards.",
    "sound": "Let the music thin at the pools. A sluice opens with a stone scrape and a brief hiss. Try basalt against a timber bench. Let the deeper pull of the shore return outside.",
    "test": "Could the line of ferns tell a newcomer where the cool ground begins with the sound off?"
  }
};

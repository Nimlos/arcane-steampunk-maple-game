// The position of each shore uses the source painting's 1536 × 1024 pixels.
// Keep one city and one safe pier per alternative. No connection is implied
// between alternatives. The three paintings share the same camera direction
// relative to the pier, looking back towards the city.
const sites = {
  "A": {
    "title": "Northern basin",
    "row": 0,
    "city": [403, 370],
    "pier": [409, 387],
    "view": "North",
    "experience": "The train comes out of the mist, level with a waterfall.",
    "cityNote": "Set the city on the north wall. The Grand Aetherbridge spans a stream that drops between two steep districts into the basin.",
    "pierNote": "Face north from the low southern shore. You can pick out the clock tower between the falls, with a thin fringe of reeds at your back.",
    "cost": "The cliffs make a dramatic entrance. They also leave the least room for a broad, open wetland behind the pier.",
    "sound": "A low wash of falling water follows the ferry. Shelter the pier behind a rock shoulder so the sound of reeds comes through.",
    "train": "The train crosses the high inlet with neighbourhoods stacked above and below the windows.",
    "outlook": "A bright clock face against dark rock. The falls can hide the arches when spray builds.",
    "growth": "Grow upward along ledges. Reserve the low southern strip for the first walk into the reeds.",
    "test": "Can you still read the bridge and an open stretch of marsh when the spray catches the sun?",
    "alt": "A terraced city, clock tower and arched bridge rise between waterfalls at the far end of a blue mountain basin. A tiny koi and a willow shelter the near pier."
  },
  "B": {
    "title": "Sheltered inlet",
    "row": 1,
    "city": [396, 470],
    "pier": [411, 485],
    "view": "Northwest",
    "experience": "The city falls quiet before it disappears from view.",
    "cityNote": "Build along the wooded headland. The bridge crosses a narrow cut inside the city, framing the open inlet beyond its arch.",
    "pierNote": "Look northwest from the reed bank. The tower reflects in still water. Turn inland and the first willow can hide the whole city.",
    "cost": "Keep the inner bank wild as the city grows. A second built-up waterfront here would spoil the first step into Glasswater.",
    "sound": "The quay fades over open water. A timber creak gives way to water ticking against stems on the quiet bank.",
    "train": "The main arch opens onto water and reeds. A koi can pass below the train against a clear horizon.",
    "outlook": "A clock tower and its reflection give friends a landmark for home as soon as they step off the ferry.",
    "growth": "Let the city climb the northern rise. Leave the opposite bank and the branching water behind it open for later expeditions.",
    "test": "Can a player point home from the landing, then feel beyond the city within a short walk?",
    "alt": "A broad city on low hills and an inhabited bridge reflect in still blue water. A timber pier sits in golden reeds beside a willow and floating islands on the near bank."
  },
  "C": {
    "title": "Southern fork",
    "row": 2,
    "city": [369, 565],
    "pier": [360, 553],
    "view": "Southeast",
    "experience": "The river divides until it is hard to tell which water is moving.",
    "cityNote": "Give the city the low southern ridge. A side channel runs beneath the inhabited bridge where the main river begins to divide.",
    "pierNote": "Look southeast from a sheltered northern bank. Slender islands break the tower’s reflection into strips, with more channels behind you.",
    "cost": "The fork offers the most directions to explore. It needs a clear strip of water so the landing looks back across a lake.",
    "sound": "The current breaks against long bars of silt. At the sheltered pier, individual laps against the posts replace the rush.",
    "train": "Across the span, the plain opens into a fan of waterways that hints at journeys in several directions.",
    "outlook": "The tower sits low above a succession of islands. A tall reed bed could hide the way home.",
    "growth": "Preserve a dry shoulder for the station. The northern flats can hold several distinct stretches of wetland.",
    "test": "Can a player pick out the return pier against the bright channels and moving reeds?",
    "alt": "Slender islands divide the sunlit water into many arms across a broad plain. A city fills the distant right ridge and a small koi floats near the foreground pier."
  }
};

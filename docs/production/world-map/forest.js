// Proposals on continent-01.png in source pixels. Each plan keeps all earlier sites.
const forestPlans = {
  a: {
    title: "Long stretches",
    pitch: "Take the bank above the falls or the pools below. A lone crossing divides the two, with a clearing on the far side.",
    cost: "The forest feels vast. A party on the nearest bank may leave a solo hunter with a long walk."
  },
  b: {
    title: "Room to roam",
    pitch: "Two familiar hunts near each town, with a fifth tucked into the deep woods. You can lose sight of both towns in the mist.",
    cost: "Each town gains a second kind of hunt. Four more places need landmarks players can recognise."
  },
  c: {
    title: "Deep canopy",
    pitch: "Hunt above the spray, below the roots or along the broken ledges. The busiest stretch of forest now has three ways to find trouble.",
    cost: "More groups can spread out. The middle woods may start to feel crowded with landmarks."
  }
};

const forestSites = {
  H1: {
    plan: "a", point: [475, 271], title: "An easy riverbank",
    view: "A row of cork floats drifts past the same bent alder again and again.",
    play: "Practise a wide sweep against small groups on flat ground. Keep the upper bank in sight for an easy retreat towards 09.",
    sound: "Soft grass steps and a hollow tap as two floats meet. Let the last brass resonance from town die away.",
    test: "Can a new hunter see where to turn back before starting a fight?"
  },
  H2: {
    plan: "a", point: [503, 428], title: "A sheltered clearing",
    view: "The spray breaks around a giant root. Beneath it the leaves are perfectly dry.",
    play: "Let someone who slipped past D1 discover small prey they can already handle. Leave a dry perch to watch the movement below.",
    sound: "Cut the roar behind the root. A few dry seed pods tick against one another above firm soil.",
    test: "Can a hunter tell the little prey are worth trying after the scare in the mist?"
  },
  H3: {
    plan: "a", point: [592, 481], title: "Pools in the ferns",
    view: "Three shallow pools empty in turn as their fern rims bend under the weight.",
    play: "Start a group hunt near 10. Let friends cover adjacent pools or sweep them together while keeping a dry strip to regroup.",
    sound: "Space the small splashes apart. Keep the sound of a landed hit distinct from water hitting the grass.",
    test: "Can two friends find one another again by calling out a pool?"
  },
  D1: {
    plan: "a", point: [531, 375], title: "A break in the mist",
    view: "An entire branch bows before a heavy shape parts the cloud.",
    play: "Watch a strong patrol from cover. Retreat, risk a dash during the gap or come back stronger. Beyond the danger, H2 offers an ordinary hunt.",
    sound: "Thin the current. A low wooden strain precedes the silhouette. Leave space for the attack cue.",
    test: "Can someone read the safe moment from the bending branch with sound off?"
  },
  S1: {
    plan: "a", point: [437, 334], title: "A hollow in the ridge",
    view: "Loose leaves vanish sideways into a seam in the rock.",
    play: "Reward a curious jump with a dry hollow and a view back towards the upper river. Keep the entrance out of the initial chart.",
    sound: "A leaf skitters into the seam. Inside, wind replaces the distant cascade. Keep repeat visits quiet.",
    test: "Can a player find the hollow from the leaves alone, then leave by the same opening?"
  },
  F1: {
    plan: "a", point: [646, 473], title: "The foot of a fall",
    view: "The curtain of water splits around a silhouette that was missing a moment ago.",
    play: "Reserve one optional hunting ground for a field boss. Let friends gather above the basin and back away before engaging. Keep the fight inside this ground.",
    sound: "The fall briefly breaks up as the silhouette appears. Let the music change only on engagement. Leave attack warnings clear and restore the forest on retreat.",
    test: "Can a first-time visitor watch safely while another party keeps hunting at H3?"
  },
  H4: {
    plan: "b", point: [586, 308], title: "A braided stream",
    view: "Bright water curls around narrow bars of gravel, each just wide enough to land on.",
    play: "Offer a patient alternative to the busy bank at H1. Pick out a single target, strike, then jump to the next bar.",
    sound: "Let a few stones roll into the stream on a hard landing. Leave the shallows quiet between jumps.",
    test: "Does a solo hunter choose the bars for the pace even when the bank is free?"
  },
  H5: {
    plan: "b", point: [571, 549], title: "Grass above the spray",
    view: "Every gust turns a stripe of pale grass silver from one end of the slope to the other.",
    play: "Give hunters leaving 10 a place to pursue one moving group along a gentle rise. Leave room to run beneath the highest shelf.",
    sound: "A slow swish moves up the grass. Keep the nearby steps clear above the low current.",
    test: "Would someone who likes a running fight choose this slope over H3?"
  },
  D2: {
    plan: "b", point: [595, 424], title: "An exposed ledge",
    view: "The sun reaches the cliff before it reaches the trees. An enormous shadow crosses the ledge.",
    play: "Show a powerful threat from above. Test a short climb with a sheltered step from which a hunter can drop back without fighting.",
    sound: "Loose stones strike the ledge before the threat descends. Pull back the falls under the warning.",
    test: "Does the shadow give a different reason to retreat than the patrol at D1?"
  },
  S2: {
    plan: "b", point: [615, 529], title: "Behind the spray",
    view: "One patch of stone stays dry in the middle of a waterfall.",
    play: "Let a hunter investigate from the sheltered side. A small recess frames the nursery far below. Leave its reward open.",
    sound: "A narrow pocket of silence interrupts the roar. A single droplet hits a broad leaf inside.",
    test: "Can the dry patch draw attention without a sign, an arrow or a quest?"
  },
  H6: {
    plan: "c", point: [488, 330], title: "Interlocking branches",
    view: "The trunk of one tree rises through a living arch formed by two others.",
    play: "Hunt along two overlapping lines of branches. Friends can divide the heights, then meet at the arch.",
    sound: "Try a resonant bark landing above a soft grass landing. Spare the midrange for nearby blows.",
    test: "Can both hunters see the arch from their own height?"
  },
  H7: {
    plan: "c", point: [549, 450], title: "Steps in the roots",
    view: "Rain runs down a staircase of roots into a bowl of blue leaves.",
    play: "Follow small prey down a series of short drops. Keep a gentle way to climb back beside the bowl.",
    sound: "Let a hollow root answer a landing. The last shallow splash marks the bottom.",
    test: "Is the descent enjoyable enough to repeat once the way back is familiar?"
  },
  D3: {
    plan: "c", point: [473, 379], title: "A split in the trees",
    view: "A deep scar in the canopy exposes a narrow strip of sky. Splinters fall from both sides.",
    play: "Two strong patrols take turns entering the gap. A hunter can wait in a hollow trunk and decide whether to risk it.",
    sound: "Alternate dry cracks from either side. Keep the actual warning separate from falling debris.",
    test: "Does reading two patrols add a choice worth a third stretch of danger?"
  },
  S3: {
    plan: "c", point: [572, 354], title: "A pool above the clouds",
    view: "Small frogs leap into what looks like empty sky and disappear.",
    play: "A cup of leaves holds a spring above the canopy. Offer a quiet chance to observe the same frogs found by the nursery.",
    sound: "A frog answers one splash. Let drops vary in the quiet that follows, even on a long visit.",
    test: "Can a returning visitor recognise the nursery connection without any dialogue?"
  }
};

// Only the studio walk shows links. Each chain is reversible.
const approaches={
 fork:[["T09","H1","D1","H2","T10"],["T09","H4","D2","H3","T10"]],
 mist:[["T09","H1","D1","H2","T10"],["T09","H4","D1","H3","T10"]]
};
// Keep the sketch inside the narrow shoulders of N08.
const bends={
 "H4-D2":" Q548,365 ",
 "H2-T10":" Q559,455 ",
 "H1-S1":" Q461,311 "
};
const forestSpurs=[["H1","S1"],["T10","H5","S2"],["H3","F1"]];

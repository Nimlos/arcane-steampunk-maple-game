// Recommended hunter levels for groups of ordinary grounds. A separate
// sheltered hunt and a stronger encounter stay fixed across the comparison.
// A null upper bound means that later tuning is open.
const hunts = {
 N02:{
  narrow:[0,10], wide:[0,12], threat:6, beyond:[0,3],
  home:"Reedbank Trail", shelter:"A backwater beyond the sluice",
  hunt:"Leave Caelbridge on the koi. Regroup on the quiet landing. Learn to strike one Dewclaw at a time on the bank, then gather a pair in the orchard.",
  risk:"Watch the river ram turn below the lit arch. Stay on the near step to watch, retreat to the orchard or slip by during the turn.",
  find:"Past the lookout, a row of bubbles turns into still water. Try a slower single-target hunt here. This would extend the current playtest."
 },
 N01:{
  narrow:[8,15], wide:[5,18], threat:24, beyond:[4,8],
  home:"Kelp beds", shelter:"Still side of the ridge",
  hunt:"Follow the receding foam from one frond to the next. Pick out a single moving target before the next wave.",
  risk:"A diving shadow sweeps the wet pebbles. Wait under the drying frame or go back to the pier.",
  find:"The ridge cuts the swell. Little wakes between the fronds mark a quieter hunt close to the return path."
 },
 N03:{
  narrow:[20,30], wide:[16,32], threat:38, beyond:[11,18],
  home:"Shelves above the shipyards", shelter:"A sheltered cove",
  hunt:"Follow the shoals across a row of short stone shelves. Break off at the dry dock to regroup.",
  risk:"A flock lifts all at once from a dark inlet. Watch the wake from a high shelf and cross behind it.",
  find:"A trickle of meltwater feeds a pocket of small prey. The ship cradles remain visible on the way out."
 },
 N04:{
  narrow:[48,60], wide:[42,70], threat:82, beyond:[32,45],
  home:"The moving snow line", shelter:"A strip of thawed turf",
  revisit:[110,null], returnName:"Above the blue seam",
  returnHunt:"From the meadow you can see enormous wing shadows slide across blue ice high above you. Come back by the upper ridge for a sustained hunt on the far shelf. Keep the low walk clear.",
  hunt:"Trace the edge of the snow. Several grazers turn together at each tongue of grass.",
  risk:"A glider folds its wings above the ice. Let it pass while the rock overhang still covers the approach.",
  find:"Cushion flowers trace a warm seam along the ice. Hunt the smaller grazers there and climb back by the same stones."
 },
 N05:{
  narrow:[105,122], wide:[94,null], threat:138, beyond:[85,98],
  home:"Storm-bent crowns", shelter:"The lee of the headland",
  hunt:"Move among wind-stunted trees, picking off the cliff birds that hold still over the ridge.",
  risk:"The small birds abandon one patch of sky. Retreat beneath the low branches before a heavier shape drops.",
  find:"On the sheltered slope, cones collect in neat rows. Small burrowers feed there between gusts."
 },
 N06:{
  narrow:[70,83], wide:[60,92], threat:108, beyond:[50,63],
  home:"The green flood line", shelter:"A dry side wash",
  hunt:"Run the length of the bright bank as grazing groups move from one break in the cliff to the next.",
  risk:"A line of dust spills down the wall above a narrow bend. Wait in a notch and let the patrol pass below.",
  find:"Seed heads shake in a channel the last flood missed. Step down for a smaller group or head back to the cisterns."
 },
 N07:{
  narrow:[34,47], wide:[27,52], threat:65, beyond:[21,29],
  home:"Grass under the floating stones", shelter:"A low shelf behind the falls",
  hunt:"Follow the moving shadows between grass terraces. Choose a long lower sweep or short jumps to isolated targets.",
  risk:"One shadow moves against the others. Watch from the last maintained deck before running under the shelf.",
  find:"Spray holds the grass short around a small herd. Look back through the water for the moving freight deck."
 },
 N08:{
  narrow:[11,22], wide:[8,24], threat:32, beyond:[6,12],
  home:"Riverbank and fern pools", shelter:"The dry root clearing",
  hunt:"Start with a sweep on the bank near 09 or regroup by the pools near 10. The two crossings work in either direction.",
  risk:"The branch bows before the mist patrol arrives. Wait under cover or turn back. On the independent cliff trail, a shadow warns you to duck under the lip.",
  find:"Slip past the mist patrol. Tiny tracks end where the spray stops under a giant root. Try the small prey here. The cliff remains a separate way between towns."
 },
 N09:{
  narrow:[28,36], wide:[22,42], threat:54, beyond:[16,25],
  home:"The violet grove", shelter:"A pale pollen hollow",
  hunt:"Follow the beads of mana up the bark. Small groups of moths gather where two branches touch.",
  risk:"A broad wing blanks out the rising drops. Stay below the branch until the beads reappear.",
  find:"Pollen drifts into a hollow below the viewing ledge. Short flights here favour a hunter learning to time a jump."
 },
 N10:{
  narrow:[56,70], wide:[48,82], threat:96, beyond:[39,50],
  home:"The old waterline", shelter:"A meadow of empty shells",
  hunt:"Sweep the shoals along the lake margin. Take the dry path back to the market scales.",
  risk:"A wide wake tips the old mooring posts in sequence. Wait above the highest shell line until it passes.",
  find:"A smaller pool survives in the meadow. Its shallow banks support a short hunt away from the busiest shore."
 },
 N11:{
  narrow:[90,108], wide:[78,115], threat:128, beyond:[66,82],
  home:"The drying canopy", shelter:"A sunlit fold in the fog",
  hunt:"Pick out gliders as they spread their wings between sunlit crowns. Recover under the branches.",
  risk:"Several crowns bend in succession. Watch from the hollow before passing below the ridge patrol.",
  find:"Lichen drips into a bright gap. Small gliders take shorter flights here, with a perch near each landing."
 },
 N12:{
  narrow:[44,55], wide:[35,64], threat:78, beyond:[28,37],
  home:"Floating orchards", shelter:"A shallow root pool",
  hunt:"Move along the firm bank. When a fruit drops, a group breaks the surface around it.",
  risk:"A trail of floating fruit parts against the current. Stay on the bank until the wake reaches the bend.",
  find:"Seeds gather in a sheltered pool. A low root lets you reach smaller prey without jumping between rafts."
 },
 N13:{
  narrow:[22,28], wide:[12,30], threat:36, beyond:[8,13],
  home:"The silver saddles", shelter:"A pocket behind the sailcloth",
  hunt:"Chase a grazing group up a grassy rise. Turn when the wind shows the pale underside of the next slope.",
  risk:"A furrow runs against the silver grass. Wait above the burrow or retreat to the rope yard.",
  find:"The drying frames stop the gusts. Short grass reveals small grazers with room to practise one deliberate strike."
 },
 N14:{
  narrow:[77,93], wide:[68,105], threat:118, beyond:[56,71],
  home:"The cooled flows", shelter:"A bench of old ferns",
  hunt:"Follow pairs of lizards between warm slabs. Break the hunt on the pale crust above the spray.",
  risk:"A ridge of black plates rises through the steam. Pull back to the ferns or pass after the plates sink.",
  find:"White roots spread over an older flow. The smaller lizards pause on each warm stone before crossing."
 },
 N15:{
  narrow:[115,null], wide:[104,null], threat:145, beyond:[92,106],
  home:"The outer reef", shelter:"A lagoon behind the breaker",
  hunt:"Cross the pale shelves to hunt among the reef grazers. Leave the shallows wild. Access from the basalt shore is still a proposal.",
  risk:"The white breaker opens around a moving fin. Wait on dry stone until the line closes again.",
  find:"A pool of translucent fry draws smaller grazers close to shore. Watch the fin from the same shelf on the way back."
 }
};
function includesLevel([lo,hi],level){
 return level>=lo && (hi===null || level<=hi);
}
function rangeText([lo,hi]){
 return hi===null ? lo+"+" : lo+"–"+hi;
}
function opportunities(id,pattern,level){
 const area=hunts[id];
 return {ordinary:includesLevel(area[pattern],level)||Boolean(area.revisit&&includesLevel(area.revisit,level)),
         sheltered:includesLevel(area.beyond,level)};
}
function mainRange(area,pattern,level){
 return area.revisit&&includesLevel(area.revisit,level)?area.revisit:area[pattern];
}
// Count mainland bases from the proposed foot network. The last walk to a hunt
// and the ability to get past a patrol still need a playable test.
const footLinks=links("b").filter(edge=>!edge.boat);
const mainland=new Set([...settlements].filter(([key])=>shortest(footLinks,"N02",key))
  .map(([,site])=>site.region));

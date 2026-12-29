// Recommended hunter levels for groups of ordinary grounds. A separate
// sheltered hunt and a stronger encounter stay fixed across the comparison.
// Both late-game proposals keep the same early hunts and fixed threats.
const hunts = {
 N02:{
  base:[0,12], threat:6, beyond:[0,3],
  home:"Reedbank Trail", shelter:"A backwater beyond the sluice",
  hunt:"Leave Caelbridge on the koi. Regroup on the quiet landing. Learn to strike one Dewclaw at a time on the bank, then gather a pair in the orchard.",
  risk:"Watch the river ram turn below the lit arch. Stay on the near step to watch, retreat to the orchard or slip by during the turn.",
  find:"Past the lookout, a row of bubbles turns into still water. Try a slower single-target hunt here. This would extend the current playtest."
 },
 N01:{
  base:[5,18], threat:24, beyond:[4,8],
  home:"Kelp beds", shelter:"Still side of the ridge",
  hunt:"Follow the receding foam from one frond to the next. Pick out a single moving target before the next wave.",
  risk:"A diving shadow sweeps the wet pebbles. Wait under the drying frame or go back to the pier.",
  find:"The ridge cuts the swell. Little wakes between the fronds mark a quieter hunt close to the return path."
 },
 N03:{
  base:[16,32], threat:38, beyond:[11,18],
  home:"Shelves above the shipyards", shelter:"A sheltered cove",
  hunt:"Follow the shoals across a row of short stone shelves. Break off at the dry dock to regroup.",
  risk:"A flock lifts all at once from a dark inlet. Watch the wake from a high shelf and cross behind it.",
  find:"A trickle of meltwater feeds a pocket of small prey. The ship cradles remain visible on the way out."
 },
 N04:{
  base:[42,70], threat:82, beyond:[32,45],
  home:"The moving snow line", shelter:"A strip of thawed turf",
  hunt:"Trace the edge of the snow. Several grazers turn together at each tongue of grass.",
  risk:"A glider folds its wings above the ice. Let it pass while the rock overhang still covers the approach.",
  find:"Cushion flowers trace a warm seam along the ice. Hunt the smaller grazers there and climb back by the same stones."
 },
 N05:{
  base:[94,140], threat:138, beyond:[85,98],
  home:"Storm-bent crowns", shelter:"The lee of the headland",
  hunt:"Move among wind-stunted trees, picking off the cliff birds that hold still over the ridge.",
  risk:"The small birds abandon one patch of sky. Retreat beneath the low branches before a heavier shape drops.",
  find:"On the sheltered slope, cones collect in neat rows. Small burrowers feed there between gusts."
 },
 N06:{
  base:[60,92], threat:108, beyond:[50,63],
  home:"The green flood line", shelter:"A dry side wash",
  hunt:"Run the length of the bright bank as grazing groups move from one break in the cliff to the next.",
  risk:"A line of dust spills down the wall above a narrow bend. Wait in a notch and let the patrol pass below.",
  find:"Seed heads shake in a channel the last flood missed. Step down for a smaller group or head back to the cisterns."
 },
 N07:{
  base:[27,52], threat:65, beyond:[21,29],
  home:"Grass under the floating stones", shelter:"A low shelf behind the falls",
  hunt:"Follow the moving shadows between grass terraces. Choose a long lower sweep or short jumps to isolated targets.",
  risk:"One shadow moves against the others. Watch from the last maintained deck before running under the shelf.",
  find:"Spray holds the grass short around a small herd. Look back through the water for the moving freight deck."
 },
 N08:{
  base:[8,24], threat:32, beyond:[6,12],
  home:"Riverbank and fern pools", shelter:"The dry root clearing",
  hunt:"Start with a sweep on the bank near 09 or regroup by the pools near 10. The two crossings work in either direction.",
  risk:"The branch bows before the mist patrol arrives. Wait under cover or turn back. On the independent cliff trail, a shadow warns you to duck under the lip.",
  find:"Slip past the mist patrol. Tiny tracks end where the spray stops under a giant root. Try the small prey here. The cliff remains a separate way between towns."
 },
 N09:{
  base:[22,42], threat:54, beyond:[16,25],
  home:"The violet grove", shelter:"A pale pollen hollow",
  hunt:"Follow the beads of mana up the bark. Small groups of moths gather where two branches touch.",
  risk:"A broad wing blanks out the rising drops. Stay below the branch until the beads reappear.",
  find:"Pollen drifts into a hollow below the viewing ledge. Short flights here favour a hunter learning to time a jump."
 },
 N10:{
  base:[48,82], threat:96, beyond:[39,50],
  home:"The old waterline", shelter:"A meadow of empty shells",
  hunt:"Sweep the shoals along the lake margin. Take the dry path back to the market scales.",
  risk:"A wide wake tips the old mooring posts in sequence. Wait above the highest shell line until it passes.",
  find:"A smaller pool survives in the meadow. Its shallow banks support a short hunt away from the busiest shore."
 },
 N11:{
  base:[78,115], threat:128, beyond:[66,82],
  home:"The drying canopy", shelter:"A sunlit fold in the fog",
  hunt:"Pick out gliders as they spread their wings between sunlit crowns. Recover under the branches.",
  risk:"Several crowns bend in succession. Watch from the hollow before passing below the ridge patrol.",
  find:"Lichen drips into a bright gap. Small gliders take shorter flights here, with a perch near each landing."
 },
 N12:{
  base:[35,64], threat:78, beyond:[28,37],
  home:"Floating orchards", shelter:"A shallow root pool",
  hunt:"Move along the firm bank. When a fruit drops, a group breaks the surface around it.",
  risk:"A trail of floating fruit parts against the current. Stay on the bank until the wake reaches the bend.",
  find:"Seeds gather in a sheltered pool. A low root lets you reach smaller prey without jumping between rafts."
 },
 N13:{
  base:[12,30], threat:36, beyond:[8,13],
  home:"The silver saddles", shelter:"A pocket behind the sailcloth",
  hunt:"Chase a grazing group up a grassy rise. Turn when the wind shows the pale underside of the next slope.",
  risk:"A furrow runs against the silver grass. Wait above the burrow or retreat to the rope yard.",
  find:"The drying frames stop the gusts. Short grass reveals small grazers with room to practise one deliberate strike."
 },
 N14:{
  base:[68,105], threat:118, beyond:[56,71],
  home:"The cooled flows", shelter:"A bench of old ferns",
  hunt:"Follow pairs of lizards between warm slabs. Break the hunt on the pale crust above the spray.",
  risk:"A ridge of black plates rises through the steam. Pull back to the ferns or pass after the plates sink.",
  find:"White roots spread over an older flow. The smaller lizards pause on each warm stone before crossing."
 },
 N15:{
  base:[104,155], threat:145, beyond:[92,106],
  home:"The outer reef", shelter:"A lagoon behind the breaker",
  hunt:"Cross the pale shelves to hunt among the reef grazers. Leave the shallows wild. Access from the basalt shore is still a proposal.",
  risk:"The white breaker opens around a moving fin. Wait on dry stone until the line closes again.",
  find:"A pool of translucent fry draws smaller grazers close to shore. Watch the fin from the same shelf on the way back."
 }
};
const cap=200;
const expeditions={
 N04:{
  range:[110,145], name:"Above the blue seam",
  text:"Look up from the meadow at 50. Enormous wings cast shadows on the blue ice. Return by the ridge to hunt on the far shelf while the low trail stays clear."
 },
 N07:{
  range:[121,158], name:"The drifting escarpment",
  text:"The stones that cast moving shade over the freight deck are whole hills up close. Follow their long shadows to hunt a herd across the upper grass."
 },
 N06:{
  range:[135,175], name:"The dry aqueduct",
  text:"Follow the empty cistern mouths above the workshops. Hunt along the trough or time a jump between spillways to reach a quieter group."
 },
 N14:{
  range:[150,190], name:"The black fingers",
  text:"Follow the older basalt out beyond the baths. Read the retreating foam and pursue small groups across the warm stone between plumes."
 },
 N11:{
  range:[160,200], name:"Above the pilots’ mirrors",
  text:"Spot a flash between the crowns. Follow the high path and pick off one glider at a time. At 200, hunt for rare gear between visits to the harbour."
 },
 N08:{
  range:[175,200], name:"The river overhead",
  text:"At 6 you shelter under a dry root. Much later, follow it into the canopy and hunt in groups along the river running over the branches. Leave both low crossings intact."
 },
 N10:{
  range:[185,200], name:"The drowned causeway",
  text:"Trace the old mooring posts beyond the scales. Friends can divide the parallel shelves and regroup at the end of the broken road. At 200, return for crafting materials."
 }
};
// Alternative: keep adding higher grounds within the last three landscapes.
const outer={
 N04:{range:[146,200],name:"The glacier crown",text:"Climb above the blue seam into wind-cut bowls. Follow the shadows of large solitary fliers along the crest."},
 N05:{range:[141,200],name:"The storm wall",text:"Follow the bent trees beyond the lookout. Chase flocks from ridge to ridge with room for a long running fight."},
 N15:{range:[156,200],name:"The far breaker",text:"Beyond the lagoon, two long reef shelves support a split party hunt. The first crossing to the reef still needs a route."}
};
function grounds(id,pattern){
 const area=hunts[id];
 const list=[{range:area.base,name:area.home,text:area.hunt}];
 if(expeditions[id] && (id==="N04" || pattern==="wide"))list.push(expeditions[id]);
 if(pattern==="outer" && outer[id])list.push(outer[id]);
 return list;
}
function includesLevel([lo,hi],level){return level>=lo && level<=hi}
function rangeText([lo,hi]){return lo+"–"+hi}
function opportunities(id,pattern,level){
 const ordinary=grounds(id,pattern).find(g=>includesLevel(g.range,level));
 return {ordinary:!!ordinary,sheltered:includesLevel(hunts[id].beyond,level)};
}
function mainRange(id,pattern,level){
 return grounds(id,pattern).find(g=>includesLevel(g.range,level))?.range || hunts[id].base;
}
const footLinks=links("b").filter(edge=>!edge.boat);
const mainland=new Set([...settlements].filter(([key])=>shortest(footLinks,"N02",key))
  .map(([,site])=>site.region));

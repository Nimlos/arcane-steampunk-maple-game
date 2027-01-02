// Cities use regional codes. Two-digit keys refer to the town study.
// Each link crosses a stretch of country. Intermediate play spaces stay open.
const settlements = new Map();
for (const id of cityStudy.plans[8].sites) {
  const city = cityStudy.cities[id];
  settlements.set(id, {...city, name:id==="N02"?"Caelbridge":city.role, point:city.point || sites.B.city, region:id});
}
for (const [key, town] of Object.entries(townSites))
  settlements.set(key.slice(-2), {...town, name:key.slice(-2)+" · "+town.role});

const trunk = [
  "03-N03", "N03-N02", "N03-09", "09-04", "04-05", "09-10", "N02-10", "N02-02",
  "02-N13", "N13-15", "10-N07", "N07-08", "08-N06", "N06-07", "07-06",
  "07-13", "13-N11", "N11-N10", "N10-14", "14-N12", "N12-16", "N07-12"
];
const boats = ["N02-01","12-N10"];
const plans = {
  a:{
    name:"The lift road",
    pitch:"Follow the freight platforms inland. Everyone heading east passes beneath the same brass weights.",
    trade:"Friends know where to meet. If the lifts are crowded, the whole eastern journey feels it.",
    links:["N07-11","N07-05","11-N12"]
  },
  b:{
    name:"Regional loops",
    pitch:"Go east over the terraces. Bring the expedition home through the orchards and violet woods.",
    trade:"A busy hunt can send you down another valley. Each fork needs a landmark you can recognise on the way back.",
    links:["N07-11","N07-05","11-N12","02-10","09-N07","02-11","08-12","12-14","14-16","06-N06"]
  },
  c:{
    name:"The outer circuit",
    pitch:"Climb from the shipyards past the ice stores and over the high passes. Return by the river market and the sailmakers’ cape.",
    trade:"Remote towns become stops on a long trip. The northern pass and southern road each need a reason to walk the full distance.",
    links:["N03-04","05-N06","06-N06","07-N11","12-14","14-16","11-N12","N13-11","02-15","10-11"]
  }
};

// Sketch curves only. No land junction exists unless a pin marks it.
const curves = {
  "03-N03":"Q211 191", "N03-N02":"C415 333 319 375", "N03-09":"Q417 228",
  "09-04":"Q488 219", "04-05":"Q664 175", "N02-10":"Q489 445", "N02-02":"Q353 543",
  "02-N13":"Q462 694", "N13-15":"Q299 714", "10-N07":"Q641 413", "N07-08":"Q847 461",
  "08-N06":"Q996 321", "N06-07":"Q1183 318", "07-06":"Q1246 199",
  "07-13":"Q1358 296", "13-N11":"Q1306 431","N11-N10":"Q1222 590",
  "N10-14":"Q1028 602","14-N12":"Q942 777","N12-16":"Q964 768","N07-12":"Q857 537",
  "N02-01":"Q274 400","12-N10":"Q1078 511","N07-11":"Q777 555","N07-05":"Q665 308",
  "11-N12":"Q745 763","02-10":"Q485 587","09-N07":"Q654 327","02-11":"Q569 610",
  "08-12":"Q921 456","12-14":"Q891 598","14-16":"Q1086 692","06-N06":"Q1083 235",
  "N03-04":"Q415 143","05-N06":"Q934 277","07-N11":"Q1164 373", "N13-11":"Q514 765",
  "02-15":"Q270 626","10-11":"Q639 559"
};
function links(plan) {
  return [...trunk,...plans[plan].links,...boats].map(key=>{
    const [a,b]=key.split("-");
    return {key,a,b,boat:boats.includes(key)};
  });
}
function neighbours(edges, id) {
  return edges.filter(e=>e.a===id || e.b===id).map(e=>e.a===id?e.b:e.a);
}
// Breadth first, counting settlement links. Revisit the search without each
// leg to find the shortest distinct sequence, including ties.
function shortest(edges, from, to) {
  const queue=[[from]], seen=new Set([from]);
  for (const path of queue) {
    const here=path.at(-1);
    if (here===to) return path;
    for (const next of neighbours(edges,here)) {
      if (seen.has(next)) continue;
      seen.add(next);
      queue.push([...path,next]);
    }
  }
  return null;
}
function legs(edges,path) {
  return path.slice(1).map((id,i)=>edges.find(e=>
    (e.a===path[i] && e.b===id) || (e.b===path[i] && e.a===id)));
}
function routes(edges,from,to) {
  // Resolve ties in a stable direction so reversing the trip retraces each leg.
  if(from>to) return routes(edges,to,from).map(path=>path.reverse());
  const first=shortest(edges,from,to);
  if (!first) return [];
  const original=legs(edges,first);
  const candidates=original.map(omit=>shortest(edges.filter(e=>e!==omit),from,to)).filter(Boolean);
  const shared=path=>legs(edges,path).filter(e=>original.includes(e)).length;
  candidates.sort((a,b)=>a.length-b.length || shared(a)-shared(b));
  return candidates.length?[first,candidates[0]]:[first];
}

const edgePaths={"09-10":["Q454 398","Q620 394"]};

// Working allocation per Plan B land link, including optional branches.
// Columns count distinct places once in both directions. Ferries have no row.
//                 Hunts, danger areas, hidden places, field boss grounds
const wildernessByLink = {
  "03-N03" : [5, 1, 0, 0],
  "N03-N02": [8, 2, 1, 1],
  "N03-09" : [7, 2, 0, 1],
  "09-04"  : [7, 3, 3, 0],
  "04-05"  : [6, 1, 0, 0],
  "09-10"  : [5, 2, 2, 1],
  "N02-10" : [6, 1, 1, 0],
  "N02-02" : [8, 1, 0, 0],
  "02-N13" : [7, 1, 3, 0],
  "N13-15" : [5, 0, 0, 1],
  "10-N07" : [8, 2, 1, 1],
  "N07-08" : [8, 2, 0, 0],
  "08-N06" : [7, 3, 2, 0],
  "N06-07" : [7, 1, 4, 1],
  "07-06"  : [5, 3, 0, 1],
  "07-13"  : [5, 1, 1, 0],
  "13-N11" : [6, 1, 0, 0],
  "N11-N10": [9, 3, 2, 1],
  "N10-14" : [5, 0, 1, 0],
  "14-N12" : [7, 2, 2, 1],
  "N12-16" : [7, 2, 0, 1],
  "N07-12" : [9, 2, 3, 0],
  "N07-11" : [6, 2, 0, 0],
  "N07-05" : [9, 3, 1, 1],
  "11-N12" : [7, 1, 3, 1],
  "02-10"  : [5, 1, 0, 0],
  "09-N07" : [7, 3, 1, 0],
  "02-11"  : [9, 1, 2, 0],
  "08-12"  : [5, 1, 0, 1],
  "12-14"  : [6, 0, 3, 0],
  "14-16"  : [7, 2, 0, 0],
  "06-N06" : [7, 3, 2, 1]
};

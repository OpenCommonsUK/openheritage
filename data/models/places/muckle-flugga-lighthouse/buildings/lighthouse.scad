use <openheritage-1.scad>

// Muckle Flugga Lighthouse and the station round its foot. Plans are the outlines on OpenStreetMap. Heights, windows and
// colours are read from photographs: the lantern's top is taken to be 20 m over the terrace, which is the tower's recorded
// height. Zero is the middle of the tower on the terrace, 49.5 m above the sea, and x runs east-north-east.

WHITE = "white-render";
OCHRE = "ochre-limewash";

PLATFORM = [[-11,-13.5],[-4,-9.8],[5,-11],[12,-9.8],[16.5,-9.2],[20,2],[19,7.5],[16.5,9.5],[5,9.5],[2.4,11],[-3.8,8],[-12,4.5],[-18,-6],[-27,-19],[-22,-25.5]];
FOOT = [[-11.0,-13.5,-5.0],[-7.5,-11.7,-5.0],[-4.0,-9.8,-5.0],[-1.0,-10.2,-5.0],[2.0,-10.6,-5.0],[5.0,-11.0,-5.0],[8.5,-10.4,-5.0],[12.0,-9.8,-5.0],[16.5,-9.2,-5.0],[17.7,-5.5,-5.0],[18.8,-1.7,-5.0],[20.0,2.0,-6.4],[19.0,7.5,-9.0],[16.5,9.5,-9.0],[12.7,9.5,-9.0],[8.8,9.5,-9.0],[5.0,9.5,-9.0],[2.4,11.0,-8.5],[-0.7,9.5,-9.0],[-3.8,8.0,-8.6],[-7.9,6.2,-9.0],[-12.0,4.5,-7.7],[-13.5,1.9,-6.6],[-15.0,-0.8,-6.5],[-16.5,-3.4,-5.0],[-18.0,-6.0,-5.0],[-19.8,-8.6,-5.0],[-21.6,-11.2,-7.6],[-23.4,-13.8,-8.8],[-25.2,-16.4,-8.1],[-27.0,-19.0,-5.5],[-24.5,-22.2,-5.0],[-22.0,-25.5,-5.0],[-19.8,-23.1,-5.0],[-17.6,-20.7,-5.0],[-15.4,-18.3,-5.0],[-13.2,-15.9,-5.0]];          // round the platform: where the rock is, under its wall
WALL = [[-15.8,-6.0,-1.0],[-18.3,-7.2,-1.3],[-37.7,-31.3,-6.0],[-43.7,-39.9,-8.0]];          // the white wall down to the south-west
STEPS = [[-36.7,-31.6,-8.5],[-38.7,-40.6,-12.84],[-38.9,-51.5,-18.0],[-33.5,-62.8,-23.91],[-39.0,-65.5,-26.79],[-35.8,-72.1,-30.23],[-34.6,-71.7,-30.23],[-31.2,-77.6,-33.45],[-33.5,-79.3,-33.45],[-29.1,-87.0,-37.65],[-30.5,-88.0,-37.65],[-27.9,-92.2,-40.0]];        // the steps from the foot of that wall to the landing
TRACK = [[-27.7,-37.9,-7.8],[-27.3,-41.4,-7.9],[-26.9,-44.9,-9.5],[-26.5,-48.5,-11.4],[-26.1,-52.0,-12.7],[-25.7,-55.5,-16.1],[-25.3,-59.0,-21.5],[-24.9,-62.5,-23.3],[-24.5,-66.0,-24.3],[-24.1,-69.6,-25.3],[-23.7,-73.1,-27.5],[-23.3,-76.6,-27.9],[-22.9,-80.1,-30.2]];        // the concrete track beside them
MAIN = [[-2.4,0.7],[-6.7,0.8],[-6.2,-2.4],[-3.4,-5.5],[-0.5,-6.4],[-0.8,-8.3],[2.0,-8.5],[2.0,-6.5],[4.4,-5.7],[5.9,-4.2],[7.5,-2.0],[7.5,-4.9],[6.7,-4.9],[6.9,-6.5],[14.2,-6.4],[14.2,3.6],[15.7,3.6],[15.7,4.9],[13.8,5.1],[13.7,7.0],[3.8,7.0],[3.8,0.8],[2.4,0.8],[2.5,0.2],[2.6,-0.5],[2.3,-1.2],[1.9,-1.8],[1.5,-2.1],[0.8,-2.4],[0.2,-2.6],[-0.4,-2.5],[-1.1,-2.4],[-1.7,-1.9],[-2.0,-1.5],[-2.4,-0.9],[-2.5,-0.2]];          // the flat-roofed rooms round the tower
WEST = [[-15.5,-8.3],[-25.2,-19.3],[-21.0,-23.1],[-11.2,-12.1]];          // the separate block to the south-west
SHED = [[-26.1,-26.7],[-24.2,-30.2],[-29.9,-33.3],[-31.8,-29.7]];
HUT = [[-11.6,-0.6],[-16.4,-0.6],[-16.3,-5.6],[-11.6,-5.5]];
E1 = [[9.8,-7.4],[11.8,-9.1],[10.4,-10.7],[8.4,-8.9]];
E2 = [[7.3,-10.0],[8.2,-13.2],[5.4,-13.9],[4.6,-10.7]];

module flat(outline, from, high, band = true) {
  material(WHITE) translate([0, 0, from]) linear_extrude(high - from) polygon(outline);
  if (band) material(OCHRE) translate([0, 0, high - 0.45]) linear_extrude(0.3) offset(delta = 0.12) polygon(outline);
  material(WHITE) translate([0, 0, high - 0.15]) linear_extrude(0.25) offset(delta = 0.18) polygon(outline);
}

// A small window in an ochre surround of long and short stones, facing -y
module window(wide = 0.55, high = 1.0) {
  material(OCHRE) { cube([wide + 0.5, 0.12, high + 0.2], center = true); for (z = [-high / 2, 0, high / 2]) translate([0, 0, z]) cube([wide + 1.0, 0.11, 0.25], center = true); }
  material("shadow") translate([0, -0.04, 0]) cube([wide * 0.55, 0.12, high * 0.85], center = true);
}

module rail(points, z, high = 1.0) material(WHITE) for (i = [0 : len(points) - 2]) {
  bar([points[i][0], points[i][1], z + high], [points[i + 1][0], points[i + 1][1], z + high], 0.09);
  bar([points[i][0], points[i][1], z + high * 0.55], [points[i + 1][0], points[i + 1][1], z + high * 0.55], 0.06);
  let (n = max(1, ceil(norm(points[i + 1] - points[i]) / 1.8)))
    for (k = [0 : n]) let (p = points[i] + (points[i + 1] - points[i]) * k / n) bar([p[0], p[1], z], [p[0], p[1], z + high], 0.08);
}

// The terrace and the stone wall that holds it up
material("concrete") translate([0, 0, -0.6]) linear_extrude(0.62) polygon(PLATFORM);
for (i = [0 : len(FOOT) - 1]) let (a = FOOT[i], b = FOOT[(i + 1) % len(FOOT)])
  material("dark-rubble") hull() for (p = [a, b]) {
    translate([p[0], p[1], p[2]]) cylinder(r = 1.1, h = 0.1, $fn = 6);
    translate([p[0], p[1], 0.15]) cylinder(r = 0.55, h = 0.1, $fn = 6);
  }
rail([[-11, -13.5], [-4, -9.8], [5, -11], [12, -9.8], [16.5, -9.2], [20, 2], [19, 7.5]], 0.25);

// The tower
material(WHITE) turned([[2.9, -0.5], [2.6, 11.6], [2.75, 11.9]], 32);
material(OCHRE) turned([[2.75, 11.9], [3.15, 12.1], [3.15, 12.35], [2.45, 12.45]], 32);  // the gallery
material(OCHRE) turned([[2.3, 12.4], [2.3, 13.75], [2.45, 13.9]], 24);                   // the drum under the lantern
material(WHITE) {
  for (a = [0 : 12 : 348]) rotate(a) translate([3.0, 0, 12.35]) cylinder(r = 0.04, h = 1.05, $fn = 4);
  translate([0, 0, 13.4]) difference() { cylinder(r = 3.07, h = 0.09, $fn = 32); translate([0, 0, -0.1]) cylinder(r = 2.94, h = 0.3, $fn = 32); }
}
material("window-glass") turned([[1.95, 13.9], [1.95, 16.3]], 16);
material("black-iron") {
  for (a = [0 : 22.5 : 337.5]) {
    bar([2 * cos(a), 2 * sin(a), 13.9], [2 * cos(a + 22.5), 2 * sin(a + 22.5), 15.1], 0.08);
    bar([2 * cos(a + 22.5), 2 * sin(a + 22.5), 13.9], [2 * cos(a), 2 * sin(a), 15.1], 0.08);
    bar([2 * cos(a), 2 * sin(a), 15.1], [2 * cos(a + 22.5), 2 * sin(a + 22.5), 16.3], 0.08);
    bar([2 * cos(a + 22.5), 2 * sin(a + 22.5), 15.1], [2 * cos(a), 2 * sin(a), 16.3], 0.08);
  }
  turned([[2.15, 16.25], [2.15, 16.55], [2.0, 17.2], [1.55, 17.95], [0.9, 18.5], [0.35, 18.8], [0.3, 19.15], [0.45, 19.3], [0.3, 19.55]], 24);
  translate([0, 0, 19.5]) cylinder(r = 0.05, h = 0.9, $fn = 5);
}
// Its two windows that show from the south
rotate(8) translate([0, -2.77, 5.6]) window();
rotate(-62) translate([0, -2.68, 9.0]) window();

// The rooms round the foot of the tower, one storey with flat roofs, a box on top beside the tower and a taller end room
flat(MAIN, -0.5, 4.1);
flat([[1.6, -2.4], [5.2, -2.4], [5.2, 2.2], [1.6, 2.2]], 4.0, 6.3, false);
flat([[8.6, -6.6], [14.3, -6.6], [14.3, 3.6], [8.6, 3.6]], -0.5, 4.7);
// the big window of the end room, and small windows and the door along the south side
translate([11.6, -6.68, 2.5]) { material(WHITE) cube([3.2, 0.14, 1.35], center = true); material("shadow") for (x = [-1.2, -0.6, 0, 0.6, 1.2]) translate([x, -0.04, 0]) cube([0.45, 0.12, 1.05], center = true); }
translate([0.6, -8.42, 2.0]) window(0.5, 0.9);
translate([4.2, -5.78, 2.0]) window(0.5, 0.9);
translate([-4.8, -4.0, 2.0]) rotate(-45) window(0.5, 0.9);
material(OCHRE) for (z = [0.3 : 0.55 : 3.4]) translate([2.0, -8.5, z]) cube([(floor(z * 2) % 2) ? 1.3 : 0.8, 0.16, 0.3], center = true);

// The south-western block, the small hut and the two little ones to the south-east
flat(WEST, -3.5, 4.3, false);
flat(HUT, -3.8 - 0.5, 3.0, false);
for (o = [E1, E2]) flat(o, -3.0, 2.4, false);

// The store below the terrace, with its black roof and green door
material(WHITE) translate([0, 0, -5.5 - 1.5]) linear_extrude(4.7) polygon(SHED);
material("dark-slate") translate([0, 0, -5.5 + 3.2]) linear_extrude(0.22) offset(delta = 0.2) polygon(SHED);
stand(SHED[1], SHED[2]) translate([2.0, -0.02, -5.5]) { material("green-paint") translate([-0.5, -0.06, 0]) cube([1.0, 0.1, 2.1]); material("shadow") translate([1.6, -0.06, 1.2]) cube([0.9, 0.1, 0.7]); }

// The green tank behind its stone wall. The rack of silver tanks in older photographs had gone by 2018
material("stone") box([-10.6, -9.3, 0], [-4.4, -6.4, 1.6]);
material("teal-paint") translate([-7.3, -7.8, 1.5]) { cylinder(r = 1.75, h = 0.9, $fn = 18); translate([0, 0, 0.9]) dome(1.75, 0.6, 18, 3); }

// Aerials: one on each side of the gallery, and one on the end room
material("grey-paint") {
  for (a = [-12, 168]) rotate(a) { bar([3.0, 0, 13.2], [4.6, 0, 13.2], 0.09); bar([4.6, 0, 12.4], [4.6, 0, 14.4], 0.08); bar([3.9, 0, 13.2], [3.9, 0, 14.0], 0.06); }
  bar([13.6, 2.8, 4.7], [13.6, 2.8, 7.4], 0.07);
}

// The white wall that steps down the rock to the south-west
material(WHITE) for (i = [0 : len(WALL) - 2]) hull() for (p = [WALL[i], WALL[i + 1]]) translate([p[0], p[1], p[2] - 1.5]) cylinder(r = 0.35, h = 3.0, $fn = 6);

// The aluminium steps down the rock to the landing, with rails on both sides and a concrete landing at each turn
module flight(a, b) let (d = b - a, long = norm([d[0], d[1]]), turn = atan2(d[1], d[0]), n = ceil(abs(d[2]) / 0.3)) {
  material("aluminium") translate(a) rotate(turn) {
    for (i = [0 : n - 1]) translate([long * (i + 0.5) / n, 0, d[2] * (i + 0.5) / n]) cube([0.3, 1.0, 0.06], center = true);
    for (y = [-0.52, 0.52]) {
      hull() for (e = [0, 1]) translate([long * e, y, d[2] * e]) cube([0.08, 0.06, 0.35], center = true);
      for (h = [0.55, 1.05]) bar([0, y, h], [long, y, d[2] + h], 0.07);
      for (k = [0 : max(1, round(long / 2.2))]) let (t = k / max(1, round(long / 2.2))) bar([long * t, y, d[2] * t - 0.9], [long * t, y, d[2] * t + 1.05], 0.07);
    }
  }
}
for (i = [0 : len(STEPS) - 2]) if (norm(STEPS[i + 1] - STEPS[i]) > 3) flight(STEPS[i], STEPS[i + 1]);
material("weathered-concrete") for (i = [0 : len(STEPS) - 1]) translate(STEPS[i] - [0, 0, 1.3]) rotate(20) translate([-1, -1, 0]) cube([2, 2, 1.25]);
material("weathered-concrete") for (i = [0 : len(TRACK) - 2]) hull() for (p = [TRACK[i], TRACK[i + 1]]) translate(p - [0, 0, 1.2]) cylinder(r = 0.55, h = 1.2, $fn = 6);

// The helipad on the north-east side, on its stone base
translate([18.6, 18.1, 0]) {
  material("concrete") translate([0, 0, -1.2]) cylinder(r = 5.3, h = 1.2, $fn = 20);
  material("dark-rubble") translate([0, 0, -9]) cylinder(r = 4.6, h = 8, $fn = 14);
  material("fresh-white-paint") { translate([-1.6, -2, 0]) box([0, 0, 0], [0.4, 4, 0.03]); translate([1.2, -2, 0]) box([0, 0, 0], [0.4, 4, 0.03]); translate([-1.6, -0.2, 0]) box([0, 0, 0], [3.2, 0.4, 0.03]); }
}

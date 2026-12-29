use <openheritage-1.scad>

// A riverside cottage of brick and half timber. The river is towards minus x. Plan, eaves, ridges and chimneys are from the laser survey.
// The south side, which is minus y, and the river end are from photographs. The other two sides are drawn to match, as a guess.
PAINT = "maroon-paint";
WHITE = "cream-paint";
TILES = "brown-clay-tile";
STOREY = 2.85;           // where the upper floor begins
JETTY = 0.35;            // how far it stands out

// A bar on a wall, drawn on stand(): from [along, height] to [along, height].
module timber(a, b, wide = 0.15, proud = 0.05) material(PAINT) let (d = b - a, long = norm(d)) translate([a[0], 0, a[1]]) rotate([0, -atan2(d[1], d[0]), 0]) box([-wide / 2, -proud, -wide / 2], [long + wide / 2, 0.06, wide / 2]);
module uprights(from, to, low, high, count) for (i = [0 : count]) timber([from + (to - from) * i / count, low], [from + (to - from) * i / count, high]);
// The deep painted boards that follow the edge of a gable. `wide` is the gable's width and `rise` its height.
module bargeboards(wide, eaves, rise, out = 0.4) material(PAINT) for (s = [-1, 1]) hull() { translate([s * (wide / 2 + 0.3), 0, eaves - 0.3 * rise / (wide / 2)]) box([-0.02, -out - 0.03, -0.2], [0.02, -out + 0.03, 0.06]); translate([0, 0, eaves + rise]) box([-0.02, -out - 0.03, -0.24], [0.02, -out + 0.03, 0.06]); }
module window(wide, high, sill, lights, frame = PAINT) translate([0, 0, sill]) {
  // Dark glass in small squares of lead.
  material("shadow") box([-wide / 2, -0.03, 0], [wide / 2, 0.05, high]);
  material("lead") { rows = round(high / 0.24); for (i = [1 : rows - 1]) box([-wide / 2, -0.04, i * high / rows - 0.012], [wide / 2, 0, i * high / rows + 0.012]); for (i = [0 : lights * 3 - 1]) if (i % 3 != 0) translate([-wide / 2 + i * wide / lights / 3, 0, 0]) box([-0.012, -0.04, 0], [0.012, 0, high]); }
  material(frame) { for (i = [0 : lights]) translate([-wide / 2 + i * wide / lights, 0, 0]) box([-0.05, -0.08, -0.05], [0.05, 0.05, high + 0.05]); for (z = [0, high]) box([-wide / 2 - 0.05, -0.09, z - 0.06], [wide / 2 + 0.05, 0.05, z + 0.06]); }
}

// The front range: brick below, with the upper floor standing out over it towards the river.
material("brick") box([-5.6, -3.2, -0.6], [4.6, 0.7, STOREY + 0.05]);
material("rock-faced-stone") box([-5.7, -3.3, -0.6], [4.65, 0.7, 0.45]);
house([-6, -3.3], [4.6, 0.7], 5.4, 8.1, WHITE, TILES, overhang = 0.4, base = STOREY);
stand([-6, -3.3], [4.6, -3.3]) {
  timber([0, STOREY + 0.08], [3.2, STOREY + 0.08], 0.24, 0.12);
  timber([0, 5.2], [10.6, 5.2], 0.16);
  uprights(0.08, 3.1, STOREY + 0.1, 5.2, 6);
  translate([1.6, 0.1, 0]) window(0.85, 1.35, 0.95, 2, "ashlar");
  translate([2.75, 0.1, 0]) window(0.6, 1.3, 1.05, 1, "ashlar");
  material("steetley-stone") hull() { box([0.4, -0.02, 1.9], [1.2, 0.15, STOREY]); box([0.4, 0.05, 1.6], [0.5, 0.15, 1.7]); }  // the stone bracket at the corner
}
stand([-6, 0.7], [-6, -3.3]) {
  timber([0, STOREY + 0.08], [4, STOREY + 0.08], 0.24, 0.12);
  timber([0.1, 5.35], [3.9, 5.35], 0.2);
  uprights(0.08, 3.92, STOREY + 0.1, 5.35, 5);
  timber([1.1, 6.75], [2.9, 6.75], 0.16);
  timber([2, 5.4], [2, 7.9], 0.14);
  // The window that stands out under the gable.
  translate([2, -0.42, 0]) { material(WHITE) box([-1.05, 0, STOREY + 0.35], [1.05, 0.5, 5.15]); window(2.1, 1.05, 4, 4); material(PAINT) box([-1.15, -0.1, 5.05], [1.15, 0.5, 5.22]); uprights(-1.05, 1.05, STOREY + 0.4, 3.95, 3); }
  translate([2, 0.4, 0]) window(1.6, 1.4, 0.9, 3, "ashlar");
  translate([2, 0, 0]) bargeboards(4, 5.4, 2.7);
}
// The back range, the low wing behind it, and the bay with a gable of its own towards the river.
house([-4, 0], [1.2, 9.6], 4.3, 7, "brick", TILES, along = "y", overhang = 0.3);
house([1.2, -3.2], [11.5, 2.6], 3.4, 4.6, "brick", TILES, overhang = 0.2);
house([-5.3, 5.5], [0, 8.4], 4.2, 6.3, WHITE, TILES, overhang = 0.35, base = 2.6);
material("brick") box([-5.2, 5.6, -0.6], [0, 8.3, 2.7]);
stand([-5.3, 8.4], [-5.3, 5.5]) { timber([0, 2.7], [2.9, 2.7], 0.2); uprights(0.08, 2.82, 2.7, 4.2, 4); timber([0, 4.2], [2.9, 4.2], 0.16); translate([1.45, 0.1, 0]) window(1.7, 1.5, 0.8, 4, "ashlar"); translate([1.45, 0, 0]) { window(1, 0.9, 3, 2); bargeboards(2.9, 4.2, 2.1, 0.35); } }
stand([-4, 5.5], [-4, 0.7]) translate([2.4, 0, 0]) { window(1.4, 1.3, 0.95, 3, "ashlar"); window(1.2, 0.95, 2.95, 2); }
stand([1.2, 2.6], [1.2, 9.6]) for (x = [1.5, 4.6]) translate([x, 0, 0]) window(1.1, 1.3, 0.95, 2, "ashlar");
stand([1.2, 9.6], [-4, 9.6]) { translate([2.6, 0, 0]) { window(1.6, 1.4, 0.95, 3, "ashlar"); window(1.2, 1.1, 3.4, 3); bargeboards(5.2, 4.3, 2.7, 0.3); } timber([0.2, 4.6], [5, 4.6], 0.16); }
// To the right of the chimney the wall is white above, with a gabled window.
house([0.6, -3.7], [3.2, 0], 5.4, 7.6, WHITE, TILES, along = "y", overhang = 0.35, base = STOREY);
stand([0.6, -3.7], [3.2, -3.7]) translate([1.3, 0, 0]) { window(1.35, 1.35, 3.85, 3); bargeboards(2.6, 5.4, 2.2, 0.35); timber([-1.2, 5.45], [1.2, 5.45], 0.14); }
// The porch, open above a low brick wall, with turned rails.
house([-1.1, -6.3], [1.7, -3], 2.75, 4.5, WHITE, TILES, along = "y", overhang = 0.35, base = 2.55);
material("brick") for (x = [-1.05, 1.55]) box([x, -6.2, -0.6], [x + 0.12, -3.2, 0.8]);
material("brick") box([-1.05, -6.25, -0.6], [-0.35, -6.1, 0.8]);
material("brick") box([0.95, -6.25, -0.6], [1.67, -6.1, 0.8]);
material(PAINT) {
  for (x = [-1.03, -0.35, 0.95, 1.63]) box([x - 0.08, -6.27, 0.8], [x + 0.08, -6.11, 2.7]);
  box([-1.1, -6.3, 2.4], [1.7, -6.1, 2.75]);
  for (x = [-1.03, 1.63]) { box([x - 0.06, -6.2, 0.78], [x + 0.06, -3.2, 0.9]); box([x - 0.06, -6.2, 2.1], [x + 0.06, -3.2, 2.2]); }
  for (x = [-1.03, 1.63], i = [0 : 11]) translate([x, -5.95 + i * 0.24, 0.89]) turned([[0.04, 0], [0.06, 0.3], [0.03, 0.6], [0.06, 0.9], [0.04, 1.22]], sides = 6);
}
stand([-1.1, -6.3], [1.7, -6.3]) translate([1.4, 0, 0]) bargeboards(2.8, 2.75, 1.75, 0.35);
material("shadow") box([-0.2, -3.27, 0], [0.8, -3.1, 2.1]);
// The great chimney on the south side: a broad brick base that narrows twice, and two tall stacks set cornerwise.
module stacks(top, base) for (s = [-0.55, 0.55]) translate([s, 0, base]) rotate(45) material("brick") { box([-0.3, -0.3, 0], [0.3, 0.3, top - base]); for (i = [0 : 2]) box([-0.36 - i * 0.05, -0.36 - i * 0.05, top - base - 0.65 + i * 0.13], [0.36 + i * 0.05, 0.36 + i * 0.05, top - base - 0.5 + i * 0.13]); box([-0.4, -0.4, top - base - 0.18], [0.4, 0.4, top - base]); }
translate([-1.95, 0, 0]) {
  material("brick") { box([-1.05, -4.5, -0.6], [1.15, -3, 3.2]); hull() { box([-1.05, -4.5, 3.19], [1.15, -3, 3.2]); box([-0.95, -4.35, 3.9], [0.95, -3, 3.95]); } box([-0.95, -4.35, 3.94], [0.95, -3, 6.7]); }
  material("weathered-stone") hull() { box([-1, -4.4, 6.65], [1, -3.1, 6.85]); box([-0.8, -4.2, 7.1], [0.8, -3.3, 7.15]); }
  translate([0, -3.75, 0]) stacks(10.4, 7);
}
translate([0.8, 6.3, 0]) { material("brick") box([-0.85, -0.45, -0.5], [0.85, 0.45, 7.8]); stacks(10.1, 7.75); }
translate([1.9, 0.9, 0]) { material("brick") { box([-0.75, -0.45, 3], [0.75, 0.45, 8.9]); box([-0.85, -0.55, 8.6], [0.85, 0.55, 8.8]); } for (x = [-0.3, 0.3]) translate([x, 0, 8.8]) material("clay-pot") cylinder(r = 0.15, h = 0.8, $fn = 10); }
// Clipped box and shrubs along the foot of the walls.
material("hedge") for (i = [0 : 15]) let (r = rands(0, 1, 3, i + 20)) translate([-6 + i * 0.85, -7.3 - 0.6 * r[0], 0.35]) scale([0.75, 0.7, 0.7 + 0.5 * r[1]]) sphere(r = 1, $fn = 8);

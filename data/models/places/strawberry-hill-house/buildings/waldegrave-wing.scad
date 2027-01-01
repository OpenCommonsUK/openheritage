use <openheritage-1.scad>

// The stone wing that Lady Waldegrave added. Zero is where its garden front begins in the north. x is out into the garden, y back towards the house.
// "L" is from the laser points, "OSM" from OpenStreetMap, and "P" from a photograph fitted to both.

WALL = "grinshill-stone";
TRIM = "pale-golden-stone";
STRING = 3.76;      // P, the band under the tall windows
HEAD = 8.42;        // P, the band over them
CROWN = 9.83;       // P, the band under the parapet
SOLE = 10.5;        // P
CREST = 11.0;       // L and P

// The garden front from north to south: OSM, checked with L.
F = [[0, 0], [0.3, -5.5], [2.9, -7.25], [2.95, -11.95], [0.4, -13.45], [0.1, -19.2]];
BACK = -10;         // OSM

// Lights with sashes under cusped heads, and two small ones over each: w wide, standing on the band.
module tall_window(w, lights) {
  h = 4.2; d = w / lights;
  if ($hole) material(TRIM) slab(0.3, 0.3) translate([-w / 2, 0]) square([w, h]);
  else {
    material("window-glass") translate([0, 0.3, 0]) slab(0.04, 0.02) translate([-w / 2, 0]) square([w, h]);
    material(TRIM) slab(0.28, -0.1) difference() {
      translate([-w / 2 - 0.02, -0.02]) square([w + 0.04, h + 0.04]);
      for (i = [0 : lights - 1]) translate([-w / 2 + d * (i + 0.5), 0]) {
        translate([0, -0.01]) arch("round", d - 0.13, 3.12, d / 2 - 0.065);
        for (k = [-1, 1]) translate([k * d / 4, 3.24]) arch("pointed", d / 2 - 0.1, 0.86, 0.2);
      }
    }
    material("white-paint") for (i = [0 : lights - 1]) translate([-w / 2 + d * (i + 0.5), 0, 0]) { for (k = [-1, 1]) box([k * (d / 2 - 0.1) - 0.035, 0.22, 0], [k * (d / 2 - 0.1) + 0.035, 0.3, 2.75]); box([-d / 2 + 0.07, 0.22, 0], [d / 2 - 0.07, 0.3, 0.12]); box([-d / 2 + 0.07, 0.22, 1.5], [d / 2 - 0.07, 0.3, 1.56]); }
  }
}
// Stones round a window, and the shields over it.
module surround(w, n) {
  material(TRIM) { for (k = [-1, 1]) { box([min(k * w / 2, k * (w / 2 + 0.2)), -0.03, STRING], [max(k * w / 2, k * (w / 2 + 0.2)), 0.1, HEAD]); for (z = [STRING + 0.2 : 0.95 : HEAD - 0.5]) box([min(k * w / 2, k * (w / 2 + 0.38)), -0.03, z], [max(k * w / 2, k * (w / 2 + 0.38)), 0.1, z + 0.45]); }
    box([-w / 2 - 0.2, -0.03, HEAD - 0.46], [w / 2 + 0.2, 0.1, HEAD]);
    for (i = [0 : n]) box([-n * 0.42 + i * 0.84 - 0.06, -0.05, HEAD + 0.1], [-n * 0.42 + i * 0.84 + 0.06, 0.1, CROWN]);
    box([-n * 0.42, -0.05, CROWN - 0.2], [n * 0.42, 0.1, CROWN]); }
  for (i = [0 : n - 1]) translate([-n * 0.42 + (i + 0.5) * 0.84, 0, HEAD + 0.75]) { material("carved-dark-stone") slab(0.02, 0.02) square([0.72, 0.9], center = true); material(TRIM) slab(0.01, 0.07) polygon([[-0.24, 0.3], [-0.24, -0.05], [0, -0.33], [0.24, -0.05], [0.24, 0.3]]); }
}
module ground_window(w) sash_window(w, 1.9, panes = [3, 1], sides = TRIM, frame = "white-paint", depth = 0.16, ring = TRIM, ring_width = 0.16, proud = 0.02, sill = TRIM);
module hood(w) material(TRIM) { box([-w / 2 - 0.3, -0.1, 0], [w / 2 + 0.3, 0.05, 0.1]); for (k = [-1, 1]) box([k * (w / 2 + 0.25) - 0.05, -0.1, -0.45], [k * (w / 2 + 0.25) + 0.05, 0.05, 0]); }
// A statue on a pedestal under a canopy.
module statue() {
  material(TRIM) { translate([0, 0, STRING + 0.1]) cylinder(r = 0.28, h = 0.25, $fn = 8); translate([0, 0, STRING + 0.3]) cylinder(r = 0.2, h = 0.75, $fn = 8); translate([0, 0, STRING + 1.0]) cylinder(r1 = 0.2, r2 = 0.3, h = 0.15, $fn = 8);
    for (k = [-1, 1]) box([k * 0.42 - 0.06, -0.05, STRING], [k * 0.42 + 0.06, 0.1, 7.2]);
    translate([0, 0, 6.75]) { difference() { intersection() { translate([0, 0, 0]) cylinder(r = 0.42, h = 0.6, $fn = 8); box([-1, -1, 0], [1, 0.1, 1]); } for (k = [-1, 0, 1]) rotate(k * 45) translate([0, -0.45, -0.1]) rotate([90, 0, 0]) linear_extrude(0.6, center = true) arch("pointed", 0.24, 0.42, 0.25); }
      translate([0, 0, 0.58]) cylinder(r1 = 0.44, r2 = 0.03, h = 0.75, $fn = 8); } }
  material("carved-dark-stone") translate([0, -0.05, STRING + 1.14]) { turned([[0, 0], [0.24, 0], [0.2, 0.4], [0.22, 0.85], [0.25, 1.15], [0.1, 1.38], [0.07, 1.43], [0.11, 1.52], [0.1, 1.64], [0, 1.7]], sides = 10); for (k = [-1, 1]) bar([k * 0.22, 0, 1.15], [k * 0.05, -0.2, 0.85], 0.1); }
}
module buttress_strip() {
  material(TRIM) { translate([0, 0, -1.2]) cylinder(r = 0.42, h = 1.5, $fn = 8); translate([0, 0, 0.3]) cylinder(r1 = 0.42, r2 = 0.27, h = 0.12, $fn = 8); translate([0, 0, -1]) cylinder(r = 0.25, h = CREST + 1.1, $fn = 8);
    for (z = [STRING, HEAD, CROWN]) translate([0, 0, z]) cylinder(r = 0.33, h = 0.16, $fn = 8);
    translate([0, 0, CREST]) pinnacle(0.34, 1.3); }
}

openings() {
  material(WALL) translate([0, 0, -1.2]) linear_extrude(11.1) polygon(concat(F, [[BACK, -19.2], [BACK, 0]]));
  // the two flat lengths: one tall window in each with a sash under it
  stand(F[1], F[0]) translate([2.7, 0, STRING + 0.1]) tall_window(1.3, 2);
  stand(F[1], F[0]) translate([2.65, 0, 0.3]) ground_window(1.2);
  stand(F[5], F[4]) translate([2.5, 0, STRING + 0.1]) tall_window(1.65, 2);
  stand(F[5], F[4]) translate([2.4, 0, 0.22]) ground_window(1.5);
  // the bay
  stand(F[4], F[3]) translate([1.7, 0, STRING + 0.1]) tall_window(1.4, 2);
  stand(F[4], F[3]) translate([1.7, 0, 0.22]) ground_window(1.38);
  stand(F[2], F[1]) translate([1.45, 0, STRING + 0.1]) tall_window(1.4, 2);
  stand(F[2], F[1]) translate([1.45, 0, 0.22]) ground_window(1.38);
  stand(F[3], F[2]) translate([2.35, 0, STRING + 0.1]) tall_window(2.8, 3);
  stand(F[3], F[2]) translate([2.2, 0, -0.6]) opening("four-centred", 1.0, 2.85, depth = 0.25, fill = "white-door", sides = TRIM, ring = TRIM, ring_width = 0.18);
}
stand(F[1], F[0]) { translate([2.7, 0, 0]) surround(1.3, 2); translate([2.65, 0, 2.42]) hood(1.3); for (x = [0.85, 4.55]) translate([x, 0, 0]) statue(); }
stand(F[5], F[4]) { translate([2.5, 0, 0]) surround(1.65, 2); translate([2.4, 0, 2.38]) hood(1.6); for (x = [0.65, 4.65]) translate([x, 0, 0]) statue(); }
stand(F[4], F[3]) { translate([1.7, 0, 0]) surround(1.4, 2); translate([1.7, 0, 2.38]) hood(1.45); }
stand(F[2], F[1]) { translate([1.45, 0, 0]) surround(1.4, 2); translate([1.45, 0, 2.38]) hood(1.45); }
stand(F[3], F[2]) { translate([2.35, 0, 0]) surround(2.8, 3); translate([2.2, 0, 2.5]) hood(1.2); material(TRIM) translate([2.2, 0, 2.95]) slab(0.01, 0.08) square([0.5, 0.75], center = true); }
for (i = [0 : 4]) let (long = norm(F[i + 1] - F[i])) stand(F[i + 1], F[i]) material(TRIM) for (z = [STRING, HEAD, CROWN]) box([0, -0.12, z], [long, 0.1, z + 0.14]);
for (i = [0 : 4]) let (long = norm(F[i + 1] - F[i])) stand(F[i + 1], F[i]) material(WALL) box([0, -0.1, -1.2], [long, 0.1, -0.1]);
for (i = [2, 3]) translate([F[i][0], F[i][1], 0]) buttress_strip();
material(TRIM) { for (i = [1, 4]) translate([F[i][0], F[i][1], -1.2]) cylinder(r = 0.14, h = CREST + 1, $fn = 8);
  translate([2.9, -9.6, CROWN]) { box([-0.35, -0.22, 0], [0.15, 0.22, 1.5]); translate([-0.1, 0, 1.5]) pinnacle(0.34, 0.9); } }
material(WALL) battlements([for (i = [5 : -1 : 0]) F[i]], 0.35, CROWN, SOLE, CREST, merlon = 0.72, gap = 0.5);
material(WALL) { battlements([[0, 0], [-8.5, 0]], 0.35, CROWN, SOLE, CREST, merlon = 0.72, gap = 0.5); battlements([[-2.3, -19.2], [0.1, -19.2]], 0.35, CROWN, SOLE, CREST, merlon = 0.72, gap = 0.5); }
// the roof: L
material("lead") translate([0, 0, 9.82]) linear_extrude(0.1) offset(delta = -0.2) polygon(concat(F, [[BACK + 1, -19.2], [BACK + 1, 0]]));
house([-9.3, -18.7], [-0.5, -0.9], 9.8, 12.15, walls = WALL, roof = "slate", along = "y", hip = 3, base = 9.5, overhang = 0.05);
// its chimneys, over the back and the ends
for (p = [[-6.2, -0.35, 13.6], [-8.9, -9.5, 13.7], [-2.1, -18.9, 13.7]]) translate([p[0], p[1], 9]) chimney_stack([1.1, 0.6], p[2] - 9.5, stone = TRIM, trim = TRIM, cap = "moulded", pots = 2, pot = "octagonal");

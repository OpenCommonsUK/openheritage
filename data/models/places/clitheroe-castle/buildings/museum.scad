// The Steward's House, which is Clitheroe Castle Museum, and its extension of 2009.
// Lengths are in metres. Zero is the south corner, at the height of the yard, 105.85 m above the sea.
// x runs north-east and y north-west, along the walls. On the south-east the ground is 4 to 5 m lower.
// Plans and heights are measured on figures 4, 7 and 8 of the survey of 2008, and agree with the laser points.

use <openheritage-1.scad>

FOOT = -6;
PARAPET = [8.05, 8.85, 9.35];     // where it begins, its low parts and its high parts
WING_PARAPET = [5.75, 6.25, 6.7]; // on the lower wing

WALLS = "brown-rubble";
LIMESTONE = "rubble";
DRESSED = "smooth-buff-stone";
FRAME = "smooth-buff-stone";

// The outside of the three-storey house, and of the two-storey part at its south-west end and south corner, whose lower
// roof the laser shows
HOUSE = [[12.9, 1.35], [22.3, 1.35], [22.3, 0], [28.45, 0], [28.45, 4.7], [27.1, 4.7], [27.1, 16.4], [20.1, 16.4], [20.1, 14.2], [5.7, 14.2], [5.7, 7], [12.9, 7]];
WING = [[0.2, 0], [6.4, 0], [6.4, 1.35], [12.95, 1.35], [12.95, 7.05], [5.75, 7.05], [5.75, 12.8], [0.2, 12.8]];

module lancet(w, h, kind = "pointed", panes = [1, 1])
  sash_window(w, h, panes = panes, kind = kind, rise = w * 0.62, ring = FRAME, ring_width = 0.16, sill = FRAME);
module wide(w, h, panes = [1, 1])     // two sashes side by side
  casement_window(w, h, lights = 2, panes = [1, 2], ring = FRAME, ring_width = 0.17, sill = FRAME);

module walls() {
  material(WALLS) translate([0, 0, FOOT]) linear_extrude(8.1 - FOOT) polygon(HOUSE);
  material(WALLS) translate([0, 0, FOOT]) linear_extrude(5.82 - FOOT) polygon(WING);
  // the south-west end of the house was added in limestone
  material(LIMESTONE) box([5.7, 14, FOOT], [12.9, 14.23, PARAPET[0]]);
  material(LIMESTONE) box([5.67, 7.2, 5.9], [6, 14.23, PARAPET[0]]);
  material(LIMESTONE) box([0.17, 0.2, FOOT], [0.4, 12.6, WING_PARAPET[0]]);
}

module north_west() stand([27.1, 14.2], [5.7, 14.2]) {      // distances from the north-east end
  for (x = [7.55, 10.15, 12.7]) {
    translate([x, 0, 6.45]) lancet(0.68, 1.25);
    translate([x, 0, 3.75]) lancet(0.7, 1.65);
  }
  for (x = [8.27, 12.5]) translate([x, 0, 0.8]) lancet(0.95, 1.55, "round");
  for (x = [16, 19]) {
    translate([x, 0, 6.5]) lancet(0.72, 1.3, panes = [3, 2]);
    translate([x, 0, 3.75]) sash_window(1.2, 1.7, panes = [5, 2], kind = "segmental", rise = 0.42, ring = FRAME, ring_width = 0.17, sill = FRAME);
  }
  translate([15.98, 0, 0]) opening("round", 1.1, 2.5, depth = 0.3, fill = "blue-green-paint", sides = FRAME, ring = FRAME, ring_width = 0.17);
  for (x = [18.2, 19.02, 19.84]) translate([x, 0, 0.85]) lancet(0.7, 1.7, panes = [3, 2]);
}
module wing_north_west() stand([5.7, 12.8], [0.2, 12.8]) translate([0.45, 0, 4.35]) lancet(0.5, 1.3, panes = [2, 2]);

module north_east() stand([27.1, 4.7], [27.1, 16.4]) {      // distances from the south-east end
  for (x = [6.1, 9.15]) {
    translate([x, 0, 0.75]) wide(1.25, 2);
    translate([x, 0, 3.6]) wide(1.25, 1.9);
    translate([x, 0, 6.3]) wide(1.25, 1.35);
  }
  for (x = [1.35, 3.15]) {
    translate([x, 0, 3.75]) lancet(0.55, 1.6);
    translate([x, 0, 6.35]) lancet(0.52, 1.15);
  }
}
module tower_north_east() stand([28.45, 0], [28.45, 4.7]) for (x = [1.5, 3.3]) {
  if (x < 2) translate([x, 0, 0.95]) lancet(0.52, 1.6);
  else translate([x, 0, 0.95]) opening("pointed", 0.52, 1.6, rise = 0.33, fill = WALLS, sides = FRAME, ring = FRAME, ring_width = 0.16);
  translate([x, 0, 3.75]) lancet(0.52, 1.35);
  translate([x, 0, 6.4]) lancet(0.52, 1.2);
}

module south_east() stand([6.4, 1.35], [22.3, 1.35]) {
  for (x = [1.5, 3.8, 13.15, 14.95]) {
    translate([x, 0, 0.75]) lancet(0.62, 1.6);
    translate([x, 0, 3.75]) lancet(0.62, 1.5);
    if (x > 7) translate([x, 0, 6.4]) lancet(0.62, 1.2);
  }
  for (x = [7.35, 10.95]) {
    translate([x, 0, 0.3]) sash_window(1.3, 2.4, panes = [2, 1], ring = FRAME, ring_width = 0.17, sill = FRAME);
    translate([x, 0, 3.75]) lancet(0.62, 1.5);
    translate([x, 0, 6.4]) lancet(0.62, 1.2);
  }
  translate([2.3, 0, -3.2]) opening("segmental", 1.4, 2.2, rise = 0.35, fill = "timber", sides = FRAME, depth = 0.3);
  translate([8.9, 0, -2.4]) opening("pointed", 0.6, 1.2, rise = 0.4, fill = "shadow", sides = FRAME, ring = FRAME, ring_width = 0.16);
}
module wing_south_east() stand([0.2, 0], [6.4, 0]) for (x = [1.8, 4.1], z = [0.75, 3.75]) translate([x, 0, z]) lancet(0.62, 1.5);
module wing_south_west() stand([0.2, 12.8], [0.2, 0]) {     // distances from the north-west end
  for (x = [3.2, 4.68]) translate([x, 0, 3.55]) lancet(0.6, 1.65);
  for (x = [1.85, 3.03]) translate([x, 0, 1.15]) sash_window(0.9, 1.5, panes = [3, 2], ring = FRAME, ring_width = 0.12, sill = FRAME);
  translate([4.98, 0, 0]) opening("flat", 0.95, 1.9, fill = "timber", sides = FRAME, ring = FRAME, ring_width = 0.16);
}
module above_wing() stand([5.67, 14.2], [5.67, 1.35]) for (x = [3.9, 6.1]) translate([x, 0, 7]) opening("pointed", 0.55, 0.95, rise = 0.35, fill = "window-glass", sides = FRAME, ring = FRAME, ring_width = 0.14);

module corners() {
  s = PARAPET[0] - 0.1;
  w = WING_PARAPET[0] - 0.1;
  // where each corner is, how it is turned, its height and how far down it goes
  for (c = [[22.3, 0, 0, s, -5.1], [28.45, 0, 90, s, -5.1], [28.45, 4.7, 180, s, 0], [27.1, 16.4, 180, s, 0], [20.1, 16.4, 270, s, 0],
            [5.7, 14.2, 270, s, 0], [0.2, 12.8, 270, w, 0], [0.2, 0, 0, w, -4.2], [6.4, 0, 90, w, -4.2]])
    translate([c[0], c[1], c[4]]) rotate(c[2]) corner_stones(c[3] - c[4], stone = DRESSED, long = 0.62, short = 0.36, course = 0.36);
}

module roofs() {
  material("lead") translate([0, 0, 8.1]) linear_extrude(0.15) polygon(HOUSE);
  material("lead") translate([0, 0, 5.8]) linear_extrude(0.15) polygon(WING);
  // two ridges side by side, with a valley between
  house([6.3, 7.6], [26.4, 13.6], 8.5, 9.65, walls = WALLS, roof = "slate", hip = 2.5, overhang = 0, base = 8);
  house([13.4, 1.9], [26.4, 8.4], 8.5, 9.65, walls = WALLS, roof = "slate", hip = 2.5, overhang = 0, base = 8);
  house([20.8, 9], [26.4, 15.8], 8.5, 9.5, walls = WALLS, roof = "slate", along = "y", hip = 2.5, overhang = 0, base = 8);
  house([0.9, 0.7], [5.8, 12.1], 5.9, 7.1, walls = WALLS, roof = "slate", along = "y", hip = 2.2, overhang = 0, base = 5.7);
  house([3, 1.95], [12.5, 6.7], 5.9, 7, walls = WALLS, roof = "slate", hip = 1.8, overhang = 0, base = 5.7);
  material(WALLS) {
    battlements(HOUSE, 0.4, PARAPET[0], PARAPET[1], PARAPET[2], merlon = 0.88, gap = 0.4, closed = true, cap = 0.12);
    battlements([[5.7, 12.8], [0.2, 12.8], [0.2, 0], [6.4, 0], [6.4, 1.35], [12.9, 1.35]], 0.4, WING_PARAPET[0], WING_PARAPET[1], WING_PARAPET[2], merlon = 0.88, gap = 0.36, cap = 0.12);
  }
}

// Square shafts set cornerwise on a stone block
module stack(at, shafts, foot_top, top, turned = 0) translate([at[0], at[1], 0]) rotate(turned) {
  wide = 0.82 * shafts;
  material("stained-grey-stone") {
    box([-wide / 2, -0.4, at[2]], [wide / 2, 0.4, foot_top]);
    for (i = [0 : shafts - 1]) translate([(i - (shafts - 1) / 2) * 0.84, 0, 0]) rotate(45) {
      box([-0.29, -0.29, foot_top - 0.2], [0.29, 0.29, top]);
      box([-0.34, -0.34, top - 0.12], [0.34, 0.34, top]);
    }
  }
}
module chimneys() {           // where the laser found them, with the heights of figure 8
  stack([18.6, 13.75, 8], 3, 10.4, 11.75);
  stack([12.5, 13.75, 8], 1, 10.5, 11.8);
  stack([23.8, 9.8, 8], 2, 10.8, 12.1);
  stack([23.8, 3.9, 8], 3, 10.4, 11.7);
  stack([17.8, 1.85, 8], 2, 10.3, 11.6);
  stack([26.9, 0.9, 8], 2, 10.3, 11.6);
  stack([4.1, 12.35, 5.8], 2, 8, 9.75);
  stack([2.3, 3.6, 5.8], 2, 7.5, 8, 90);
}

module porch_front() {
  openings() {
    material(FRAME) {
      box([27, 6.75, -0.5], [29.2, 9.05, 2.85]);
      for (y = [6.55, 8.75]) box([28.85, y, -0.5], [29.3, y + 0.5, 2.85]);
      box([27, 6.6, -0.5], [29.22, 9.2, 0.5]);
    }
    stand([29.2, 6.75], [29.2, 9.05]) translate([1.15, 0, 0]) opening("round", 1.25, 2.4, depth = 0.4, fill = "shadow", sides = FRAME, ring = FRAME, ring_width = 0.2, proud = 0.12);
    // blind niches in the sides
    stand([28.9, 9.05], [27.2, 9.05]) translate([0.9, 0, 0.75]) opening("round", 0.5, 1.45, depth = 0.08, fill = FRAME, sides = FRAME, ring = FRAME, ring_width = 0.08);
    stand([27.2, 6.75], [28.9, 6.75]) translate([0.8, 0, 0.75]) opening("round", 0.5, 1.45, depth = 0.08, fill = FRAME, sides = FRAME, ring = FRAME, ring_width = 0.08);
  }
  cornice([[27.1, 6.55], [29.35, 6.55], [29.35, 9.25], [27.1, 9.25]], 3.05, out = 0.2, high = 0.25, stone = FRAME, kind = "moulded");
  material("lead") box([27.05, 6.5, 2.8], [29.4, 9.3, 3.02]);
  material(FRAME) for (y = [6.75, 9.05]) translate([29.15, y, 3]) turned([[0.14, 0], [0.14, 0.12], [0.06, 0.2], [0.17, 0.33], [0.17, 0.42], [0, 0.55]], 12);
  material("worn-flags") box([29.2, 6.4, -0.5], [30, 9.4, 0.02]);
}

// The balcony on the garden side, and the great sloping buttresses under it
POSTS = [7.3, 9.6, 11.9, 14.2, 16.5, 18.8, 21.1];
module prop(from, to, out, high, low = FOOT, face = 0) material("warm-rubble") hull() {
  box([from, face - 0.05, low], [to, face + 0.4, high]);
  box([from, face - out, low], [to, face, high - out * 1.45]);
}
module garden_side() {
  material(FRAME) box([6.4, -0.1, -0.2], [22.3, 1.4, 0.05]);
  material("warm-rubble") for (x = [[10.9, 14.2], [17.7, 20.6]]) box([x[0], 0, FOOT], [x[1], 1.4, -0.2]);
  for (x = [[10.9, 14.2], [17.7, 20.6]]) prop(x[0], x[1], 1.3, -0.3);
  prop(0, 6.4, 2, 0.1);
  prop(22.3, 28.8, 2.4, -0.2);
  for (x = POSTS) material(FRAME) { box([x - 0.17, 0, 0], [x + 0.17, 0.34, 1]); box([x - 0.21, -0.04, 0.95], [x + 0.21, 0.38, 1.07]); }
  for (i = [0 : 5]) railings([[POSTS[i] + 0.17, 0.17], [POSTS[i + 1] - 0.17, 0.17]], height = 0.95, gap = 0.16, post = 3, heads = "none");
}

part("house") {
  openings() {
    walls();
    north_west(); wing_north_west(); north_east(); tower_north_east();
    south_east(); wing_south_east(); wing_south_west(); above_wing();
  }
  corners();
  roofs();
  chimneys();
  porch_front();
  garden_side();
}

// ---- The extension that opened in 2009. Its roof is measured by laser and its front is from one photograph
A = 29.1;                        // how far these axes are turned from the grid
ZERO = [37.15, -94.54];          // zero on the grid, from 374200, 441700
function here(p) = let (d = p - ZERO) [d[0] * cos(A) + d[1] * sin(A), -d[0] * sin(A) + d[1] * cos(A)];
ROOF = [for (p = [[23.9, -72.4], [28.3, -69.6], [32.6, -71.4], [36.3, -77.9], [34.6, -80.3], [31.7, -83.6], [35.9, -90.7], [28.7, -90.9], [27.7, -87], [23.6, -82.6]]) here(p)];
EDGE = 5.85;                     // 111.7 m above the sea
DECK = 2.45;                     // 108.3 m
TERRACE = [for (p = [[32.4, -71.6], [35.6, -68.6], [39.3, -69.6], [40.2, -73.2], [38.6, -76.6], [36.3, -77.9]]) here(p)];

part("extension") {
  material("lead") { translate([0, 0, EDGE - 0.55]) linear_extrude(0.55) polygon(ROOF); }
  material("weathered-lead") translate([0, 0, EDGE - 0.05]) linear_extrude(0.07) offset(-0.4) polygon(ROOF);
  difference() {
    material("larch-boards") translate([0, 0, -1]) linear_extrude(EDGE - 0.5 + 1) offset(-0.35) polygon(ROOF);
    // glass between timber posts, all along the front
    front() for (x = [0.35 : 1.18 : 6.6], z = [2.75, 0.15]) material("window-glass") translate([x, -0.5, z]) cube([1, 0.62, 2.2]);
  }
  front() for (x = [0.35 : 1.18 : 6.6]) material("larch-boards") {
    translate([x + 0.47, -0.02, 0.1]) cube([0.07, 0.12, 5]);
    translate([x, 0, 4.3]) cube([1, 0.1, 0.07]);
  }
  // the terrace above the entrance, with a glass rail and a blue board
  material("paving") translate([0, 0, DECK - 0.35]) linear_extrude(0.35) polygon(TERRACE);
  material("weathered-concrete") translate([0, 0, -1]) linear_extrude(DECK + 0.65) polygon([TERRACE[0], TERRACE[1], TERRACE[2], here([38.2, -70.4]), here([34.5, -73.4])]);
  for (i = [2 : 4]) let (a = TERRACE[i + 1], b = TERRACE[i], w = norm(b - a)) stand(a, b) {
    material("blue-glass") translate([0, 0.02, DECK]) cube([w, 0.03, 0.95]);
    material("aluminium") translate([0, 0, DECK + 0.95]) cube([w, 0.07, 0.06]);
    material("blue-paint") translate([0, -0.05, DECK - 0.62]) cube([w, 0.08, 0.6]);
  }
}
module front() stand(here([36.0, -77.5]), here([32.55, -71.55])) translate([0, 0.33, 0]) children();

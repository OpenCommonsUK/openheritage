// The Deanery, once the prior's house. Lengths are in metres, and zero is 35.0 m above the sea, between the hall and the porch.
// x and y run along and across the nave of the cathedral, as the porch and the gallery do. The hall is turned by 7 degrees from them.
// Ridges, eaves, walls and chimneys are fitted to the laser points of 2021. Windows, doors and arches are in proportion in photographs.

use <openheritage-1.scad>

FLINT = "buff-ragstone";                // the hall: flints, chalk and stones of every size
GREY = "stained-grey-stone";        // the front over the porch
TRIM = "ashlar";
BRICK = "old-red-brick";
DARK = "dark-brown-brick";       // the battlements
TILES = "dull-clay-tile";
PANES = "leaded-panes";

HALL = [5.75, -105.65, -82.3, 8.4, 15.2];   // half its width, its south and north ends, its eaves and ridge
RANGE = [[-11.9, 5], [9.5, 10], 7.9, 10.8];  // the range across the north end of the hall
FRONT = -10.6;                   // the face of the porch
STREET = -0.65;                  // the ground in front of the porch
PARAPET = [8.75, 9.25, 9.85];    // where the brick begins, the sills of the battlements, and their tops
PORCH = [-6.8, 11.8, 7.8];       // the ridge of the roof behind: y and height, and its eaves
GALLERY = [[9.3, 3.3], [33.1, 9.3], 3.15, 6.7, 9.4];  // corners, floor, eaves and ridge

module hall_frame() translate([10, 86]) rotate(-7) translate([-5.91, 0]) children();
module east() rotate(90) children();   // turns what faces -y to face x
module west() rotate(-90) children();
module north() rotate(180) children();

// A tiled gabled dormer with a white window, half sunk in the eaves. Zero is the foot of its front.
module little_dormer(slope, w = 1.1, h = 1.1) dormer(w, h, slope, walls = "white-paint", roof = TILES, rise = 0.75)
  translate([0, 0, 0.12]) casement_window(w - 0.2, h - 0.22, lights = 2, panes = [1, 1], sides = TRIM);

// A loose, rounded shrub: a heap of uneven clumps, `r` wide and `h` high.
module shrub(r, h, seed, plant = "hedge") let (o = rands(-1, 1, 60, seed + 20)) material(plant) for (i = [0 : 12])
  let (ring = i == 0 ? 0 : i < 6 ? 0.42 : 0.72, a = i * 64 + o[i] * 25, up = i == 0 ? 0.68 : i < 6 ? 0.55 : 0.3, size = (i == 0 ? 0.5 : 0.4) + 0.09 * o[i + 13])
    translate([r * ring * cos(a), 0.8 * r * ring * sin(a), h * (up + 0.1 * o[i + 26])]) rotate([o[i + 39] * 15, o[i + 20] * 15, a]) scale([r, r, h * 0.85]) sphere(r = size, $fn = 8);

// A row of round-headed lights under a square hood, in the front.
module lights(count, high) mullioned_window(count * 0.44 + 0.12, high, lights = count, head = "round", stone = TRIM, glass = PANES, depth = 0.2, bar = 0.13, hood = true, ring = TRIM, ring_width = 0.12, sill = TRIM);

// ---- The prior's hall, now two floors and an attic ----
hall_frame() {
  w = HALL[0];
  openings() {
    house([-w, HALL[1]], [w, HALL[2]], HALL[3], HALL[4], walls = FLINT, roof = TILES, along = "y", overhang = 0.12, base = -1.2);
    // South gable
    translate([0, HALL[1], 0]) {
      for (x = [-1.75, 2.1]) {
        translate([x, 0, 8.25]) sash_window(1.4, 2.35, panes = [3, 3], below = [3, 2], sides = TRIM, sill = TRIM, lintel = TRIM);
        translate([x, 0, 3.15]) sash_window(1.45, 3.1, panes = [3, 3], sides = TRIM, lintel = TRIM);
      }
      translate([0, 0, 12.35]) opening("circle", 0.6, 0.6, depth = 0.12, fill = FLINT, sides = TRIM, ring = TRIM, ring_width = 0.09);
    }
    // East wall, seen beside the porch: a tall blocked window with its tracery, and a door
    translate([w, -99.9, 3.4]) east() tracery_window(1.7, 4.3, lights = 2, style = "perpendicular", stone = TRIM, glass = FLINT, depth = 0.25, ring = TRIM, sides = TRIM);
    translate([w, -101.2, -0.4]) east() opening("flat", 0.95, 2.1, depth = 0.25, fill = "door", sides = TRIM);
  }
  // Smooth stones at the corners and down the sides of the windows
  for (s = [-1, 1]) translate([s * w, HALL[1], 0]) rotate(s > 0 ? 90 : 0) corner_stones(HALL[3] - 0.1, stone = TRIM, long = 0.55, short = 0.3, course = 0.42, proud = 0.02, base = -0.5);
  for (x = [-1.75, 2.1], v = [[8.25, 2.35, 0.7], [3.15, 3.1, 0.725]]) for (s = [-1, 1], i = [0 : floor(v[1] / 0.4)])
    material(TRIM) translate([x + s * v[2] + (s > 0 ? 0 : -(i % 2 == 0 ? 0.34 : 0.2)), HALL[1] - 0.015, v[0] + i * v[1] / (floor(v[1] / 0.4) + 1)]) cube([i % 2 == 0 ? 0.34 : 0.2, 0.1, v[1] / (floor(v[1] / 0.4) + 1) - 0.015]);
  // Low rounded shrubs along its foot
  for (b = [[-4.6, 1.1, 1.5, "box-hedge"], [-2.6, 1.15, 1.2, "yew-hedge"], [-0.6, 1.25, 1.4, "box-hedge"], [1.5, 1.2, 1.5, "hedge"], [3.1, 1.3, 2.1, "yew-hedge"], [5.5, 1.75, 1.9, "hedge"]])
    translate([b[0], HALL[1] - 1.4, 0.15]) shrub(b[1], b[2], b[0], b[3]);
  // Iron balconies below the tall windows
  for (x = [-1.75, 2.1]) translate([x, HALL[1], 0]) {
    material(TRIM) box([-0.95, -0.32, 2.95], [0.95, 0.05, 3.1]);
    railings([[-0.9, 0, 3.1], [-0.9, -0.28, 3.1], [0.9, -0.28, 3.1], [0.9, 0, 3.1]], height = 0.75, gap = 0.32, heads = "none");
  }
  slope = (HALL[4] - HALL[3]) / w;
  for (y = [-97.6, -94, -90.5]) translate([-w + 0.35, y, HALL[3] + 0.35 * slope]) west() little_dormer(slope);
  for (y = [-94.9, -91.2, -87.4]) translate([w - 1.3, y, HALL[3] + 1.3 * slope]) east() little_dormer(slope);
  // Two chimneys, one on the ridge and one where the north range begins
  translate([-1.1, -97.5, 11.5]) chimney_stack([2.6, 1.3], 6.5, stone = BRICK, pots = 0);
  translate([0, -83.3, 12]) chimney_stack([1.9, 1.3], 5.7, stone = BRICK, pots = 0);
}

// ---- The range across the north end, with its gable to the road ----
openings() {
  house(RANGE[0], RANGE[1], RANGE[2], RANGE[3], walls = FLINT, roof = TILES, overhang = 0.1, base = -1);
  translate([RANGE[0][0], 7.2, 4.9]) west() sash_window(1.1, 2.1, panes = [3, 2], sides = TRIM, sill = TRIM);
}
translate([-10.9, 7.9, 9]) chimney_stack([1.6, 1.8], 7.4, stone = "dark-red-brick", pots = 0);
translate([4.8, 8.2, 9]) chimney_stack([2, 2.1], 5.8, stone = BRICK, pots = 0);
for (x = [3.1, 7.6]) translate([x, 5.9, 8.9]) little_dormer(1.16);

// The gable stands up to carry its chimney.
material(FLINT) hull() { box([-12.02, 4.9, 7.6], [-11.35, 10.2, 7.7]); box([-12.02, 6.9, 12], [-11.35, 9.2, 12.1]); }

// Two low roofs side by side between that range and the porch
house([-2.9, -4], [1.9, 5.6], 8, 10.7, walls = FLINT, roof = TILES, along = "y", overhang = 0.05);
openings() {
  house([0.9, -3.6], [6.8, 5.6], 6.8, 9.1, walls = FLINT, roof = TILES, along = "y", overhang = 0.1);
  for (y = [-1.6, 1.6]) translate([6.8, y, 4]) east() casement_window(1, 1.5, lights = 2, panes = [1, 3], sill = TRIM, sides = TRIM);
  translate([6.8, 1.7, 0]) east() opening("pointed", 1.1, 2.3, depth = 0.25, fill = "white-door", sides = TRIM, ring = TRIM);
}
// The small rooms on the north side, round the court behind
house([-2.2, 9.5], [12, 14.1], 6.3, 8.1, walls = BRICK, roof = TILES, overhang = 0.1);
house([-0.3, 8], [3.3, 14.2], 7.6, 10, walls = BRICK, roof = TILES, along = "y", overhang = 0.1);

// ---- The porch, and the rooms over it ----
ARCHES = [0.45, 3.9, 7.35];      // the middles of the three arches
part_depth = 3.9;                // how far back the vestibule goes
difference() {
  union() {
    house([-3, FRONT + 0.05], [10, 2 * PORCH[0] - FRONT], PORCH[2], PORCH[1], walls = FLINT, roof = TILES, overhang = 0.02, base = -1.4);
    material(GREY) box([-1.95, FRONT, -1.4], [10, FRONT + 0.6, PARAPET[0]]);
  }
  // The vestibule is open to the front.
  material(TRIM) intersection() {
    box([-1.2, FRONT - 1, STREET], [9.1, FRONT + part_depth, 3.6]);
    union() {
      for (x = ARCHES) translate([x, FRONT + part_depth, STREET]) slab(0.01, proud = part_depth - 0.55) arch("pointed", 3.15, 4.1, 2.6);
      for (x = ARCHES) translate([x, FRONT, STREET]) for (o = [[0, 0.22, 2.95, 4.05], [0.2, 0.44, 2.6, 3.84], [0.42, 0.7, 2.25, 3.6]])
        translate([0, o[1], 0]) slab(0.001, proud = o[1] - o[0] + (o[0] == 0 ? 0.2 : 0)) arch("pointed", o[2], o[3], 2.55 * o[2] / 2.95);
    }
  }
  // Holes for the windows
  material(TRIM) for (v = WINDOWS) translate([v[0], FRONT, v[1]]) slab(0.22, proud = 0.1) arch("flat", v[2] * 0.44 + 0.1, v[3] - 0.02, 0);
  for (x = [2.17, 5.62]) material(GREY) translate([x, FRONT, 3.35]) slab(0.25, proud = 0.1) arch("round", 0.42, 0.95, 0.21);
  material("white-paint") for (v = SASHES) translate([v[0], FRONT, v[1]]) slab(0.12, proud = 0.1) arch("flat", 1, v[2] - 0.02, 0);
}
WINDOWS = [[-0.35, 7.05, 2, 1.45], [2.1, 7.05, 2, 1.45], [5.75, 7.05, 4, 1.45], [2.5, 4.5, 2, 1.35], [6.3, 4.5, 4, 1.35]];   // x, foot, lights, height
SASHES = [[0.35, 4.3, 1.75]];
for (v = WINDOWS) translate([v[0], FRONT + 0.16, v[1]]) lights_here(v[2], v[3]);
module lights_here(count, high) { translate([0, -0.16, 0]) lights(count, high); }
for (v = SASHES) translate([v[0], FRONT, v[1]]) sash_window(1.0, v[2], panes = [3, 2], sill = TRIM, sides = TRIM);
// Hoods over the arches
for (x = ARCHES) material(TRIM) translate([x, FRONT, STREET]) slab(0.05, proud = 0.1) difference() {
  intersection() { arch("pointed", 3.35, 4.4, 2.9); translate([-2, 1.75]) square([4, 4]); }
  arch("pointed", 3.05, 4.13, 2.65);
}
// Purbeck marble shafts beside each arch
for (x = ARCHES, s = [-1, 1]) for (o = [[1.36, 0.2], [1.19, 0.43]]) translate([x + s * o[0], FRONT + o[1], STREET]) {
  material("dark-stone") cylinder(r = 0.065, h = 1.65, $fn = 10);
  material(TRIM) { translate([0, 0, 1.65]) cylinder(r1 = 0.07, r2 = 0.14, h = 0.17, $fn = 10); cylinder(r1 = 0.13, r2 = 0.07, h = 0.16, $fn = 10); }
}
// The doorway into the house
translate([ARCHES[0], FRONT + part_depth, STREET]) opening_in_back();
module opening_in_back() { material("door") box([-0.6, -0.03, 0], [0.6, 0.05, 2.3]); material(TRIM) difference() { box([-0.75, -0.06, 0], [0.75, 0.04, 2.45]); box([-0.6, -1, -1], [0.6, 1, 2.3]); } }
cornice([[-1.95, FRONT], [10, FRONT]], PARAPET[0] + 0.02, out = 0.14, high = 0.22, stone = TRIM, kind = "plain");
material(DARK) battlements([[-1.95, FRONT], [10, FRONT]], 0.35, PARAPET[0], PARAPET[1], PARAPET[2], merlon = 1.15, gap = 0.75, cap = 0.1);
// The buttress at the corner, in steps
material(GREY) translate([9.45, FRONT, 0]) buttress(1.05, [[0.95, 3.9], [0.55, 6.1]], slope = 1.3, base = -1.4);
// The gable end, with its windows
for (v = [[-5.2, 6.1], [-5.6, 2.2]]) translate([10.01, v[0], v[1]]) east() casement_window(1.1, 1.5, lights = 2, panes = [2, 3], sill = TRIM, sides = TRIM);
translate([8.3, -3.9, 9]) chimney_stack([1.2, 1.2], 3.8, stone = BRICK, pots = 0);
// The white bay in the corner between the hall and the porch
translate([-1.55, FRONT, 0]) {
  material("white-paint") hull() { box([-0.5, -1.2, 2.6], [0.9, 0, 6]); }
  material("weathered-lead") hull() { box([-0.6, -1.3, 6], [1, 0, 6.06]); box([-0.1, -0.1, 7.2], [0.4, 0, 7.25]); }
  material(TRIM) hull() { box([-0.5, -1.2, 2.5], [0.9, 0, 2.62]); box([-0.3, -0.1, 1.5], [0.5, 0, 1.52]); }
  translate([0.2, -1.2, 3.5]) sash_window(1, 2, panes = [3, 2], sides = TRIM);
  translate([0.9, -0.6, 3.5]) east() sash_window(0.8, 2, panes = [2, 2], sides = TRIM);
}

// ---- The long gallery, on its open arcade ----
g0 = GALLERY[0]; g1 = GALLERY[1];
mid = 20.9;                      // the middle of the bay with the great window
openings() {
  union() {
    intersection() {
      house([g0[0] - 3.5, g0[1]], g1, GALLERY[3], GALLERY[4], walls = BRICK, roof = TILES, hip = 2.6, overhang = 0.2);
      material(BRICK) box([g0[0], g0[1] - 1, GALLERY[2]], [g1[0] + 1, g1[1] + 1, 12]);
    }
    material(BRICK) {
      box([g0[0], g1[1] - 0.4, -0.6], [g1[0], g1[1], GALLERY[2] + 0.1]);       // the wall at the back
      box([g0[0], g0[1], -0.6], [13.4, g1[1], GALLERY[2] + 0.1]);              // the closed end by the house
      box([mid - 1.9, g0[1], -0.6], [mid + 1.9, g0[1] + 0.45, GALLERY[2] + 0.1]);
    }
    material(BRICK) box([mid - 1.9, g0[1] - 0.12, 2.9], [mid + 1.9, g0[1] + 0.3, 7.1]);
  }
  for (x = [16.3, 18, 25, 28.3]) translate([x, g0[1], 4.25]) mullioned_window(1.3, 1.75, lights = 2, transoms = [1.1], stone = TRIM, glass = "diamond-leads", depth = 0.12, sill = TRIM, sides = TRIM);
  translate([mid, g0[1] - 0.12, 3.9]) tracery_window(2.4, 2.6, lights = 4, style = "intersecting", kind = "round", rise = 0.9, stone = TRIM, glass = "diamond-leads", depth = 0.2, ring = TRIM, sides = TRIM);
  for (x = [10.5, 12.4]) for (z = [0.5, 3.9]) translate([x, g0[1], z]) sash_window(1.15, 2.3, panes = [3, 2], sill = TRIM, lintel = TRIM, sides = TRIM);
  translate([mid, g0[1], -0.1]) opening("round", 1.9, 2.6, depth = 0.9, sides = BRICK, rise = 0.95);
  // The great white window of 1805, in the end
  translate([g1[0], (g0[1] + g1[1]) / 2, 3.95]) east() tracery_window(4.3, 2.45, lights = 6, style = "intersecting", kind = "segmental", rise = 0.4, stone = "white-paint", glass = "window-glass", bar = 0.1, depth = 0.1, sides = TRIM);
}
// Pale corner stones, the slate gable over the great window, and its stone edge
for (x = [mid - 1.9, mid + 1.6, 13.1, 32.9]) material(TRIM) box([x, g0[1] - (abs(x - mid) < 3 ? 0.16 : 0.05), 2.95], [x + 0.3, g0[1] + 0.2, abs(x - mid) < 3 ? 7.1 : 6.75]);
material("slate") hull() { box([mid - 2.15, g0[1] - 0.35, 7.05], [mid + 2.15, g0[1] - 0.3, 7.1]); box([mid - 0.03, g0[1] - 0.35, 8.05], [mid + 0.03, 5.9, 8.1]); box([mid - 2.15, g0[1] + 0.3, 7.05], [mid + 2.15, g0[1] + 0.35, 7.1]); }
material("white-paint") translate([mid, g0[1] - 0.36, 7.02]) slab(0.06, proud = 0.03) polygon([[-2.15, 0], [2.15, 0], [0, 1.0]]);
// Columns of stone, and brick piers at the end
for (x = [15.1, 17.2, 24.6, 26.7, 28.8]) translate([x, g0[1] + 0.25, -0.5]) column(GALLERY[2] + 0.5, 0.2, stone = "weathered-stone", sides = 10);
material(BRICK) for (y = [g0[1], g0[1] + 2.75, g1[1] - 0.5]) box([g1[0] - 0.5, y, -0.6], [g1[0], y + 0.5, GALLERY[2] + 0.05]);
material("white-paint") box([13.4, g0[1] - 0.04, GALLERY[2] - 0.12], [g1[0] + 0.1, g1[1] - 0.3, GALLERY[2] + 0.05]);

// ---- The north range along the road: flint outside, and brick towards the garden ----
N = [[-11.65, 8], [-5.9, 26.75], 7, 9.4];
openings() {
  union() {
    house(N[0], N[1], N[2], N[3], walls = FLINT, roof = TILES, along = "y", hip = 2.3, overhang = 0.2, base = -0.8);
    material(BRICK) box([N[1][0] - 0.2, 10, 2.6], [N[1][0] + 0.06, N[1][1] - 0.1, N[2] - 0.05]);
  }
  for (y = [15.4, 18.3, 21.2, 24.1]) translate([N[1][0] + 0.06, y, 4.6]) east() sash_window(1, 1.6, panes = [2, 2], sill = TRIM, sides = TRIM);
  translate([N[0][0], 24.6, -0.2]) west() opening("flat", 0.9, 2, depth = 0.3, fill = "door", sides = TRIM, ring = TRIM, ring_width = 0.12, proud = 0.03);
}
for (y = [13.5, 17.6, 22.7]) translate([N[1][0] - 0.9, y, N[2] + 0.75]) east() little_dormer(0.84, w = 1.3, h = 0.9);
openings() {
  union() { material(FLINT) box([-6, 15, -0.5], [-4.3, 20.2, 2.9]); material("weathered-lead") box([-6, 14.9, 2.85], [-4.2, 20.3, 3.05]); }
  translate([-4.3, 17.6, 0.9]) east() casement_window(1.4, 1.4, lights = 3, panes = [1, 2], sides = TRIM);
}

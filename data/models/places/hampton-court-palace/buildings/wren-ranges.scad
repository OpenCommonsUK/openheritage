use <openheritage-1.scad>

// Christopher Wren's ranges at Hampton Court Palace, begun in 1689 for William III and Mary II: the south front, the east
// front and Fountain Court between them.
//
// Metres. x runs east and y runs north. Zero is the lawn in the middle of Fountain Court.
// Plans, parapets, roofs and light wells are measured from the laser survey of 2017. The number of bays on the two long
// fronts is from the Royal Commission's description of 1937.

BRICK = "brick";
STONE = "ashlar";
CARVED = "carved-stone";
LEAD = "lead";
SASH = "sash-window";
CX = 79.3;
CY = -10.6;

W = 24.0; E = 121.0; LEAN = -1.1; S = -48.5; N = 41.5;      // the outer walls. The east front runs LEAN metres west on its way north
PROUD = 2.7;                                   // how far the ends of the south front stand forward
COURT = [[61.7, -27.0], [97.0, 5.6]];          // two corners of Fountain Court
ROOF = 16.2;                                   // the lead flats behind the parapet
TOP = 17.75;                                   // the top of the balustrade

// Heights of the windows: [sill, height]
GROUND = [0.9, 2.9];
FIRST = [5.3, 4.0];
ROUND = 11.2;                                  // the middle of the round windows
ATTIC = [13.0, 1.9];
WIDE = 1.35;

translate([-CX, -CY, 0]) {
  openings() {
    walls();
    // South front: four bays, seventeen, four
    row([W, S - PROUD], 17.1, 4);
    row([41.1, S], 61.9, 17);
    row([103, S - PROUD], 18, 4);
    // East front: eight bays, seven, eight
    east_wall() row([0, 0], EAST, 23);
    court_openings();
  }
  roofs();
  fronts();
  court_fronts();
}

// ---------------------------------------------------------------- The body

module walls() material(BRICK) difference() {
  union() {
    translate([0, 0, -0.5]) linear_extrude(ROOF + 0.5) polygon([[W, S - PROUD], [41.1, S - PROUD], [41.1, S], [103, S], [103, S - PROUD],
      [E, S - PROUD], [E + LEAN, N], [103.3, N], [103.3, 34], [93.8, 34], [93.8, 18.2], [38.8, 17.3], [38.8, -30.4], [27.5, -30.4], [27.5, -43], [W, -43]]);
  }
  box([COURT[0][0], COURT[0][1], -1], [COURT[1][0], COURT[1][1], 30]);
  // The two-storey range west of the court, and the yards behind it
  box([55.2, COURT[0][1], 9.2], [COURT[0][0] + 0.1, COURT[1][1] - 0.3, 30]);
  box([50.2, -23.6, 0.2], [55.3, 1.6, 30]);
  box([40.7, -9.5, 0.2], [50.3, -4.5, 30]);
  box([43, -27.9, 14.9], [50.3, -9.4, 30]);
  box([38, -21.8, 14.6], [43.1, -9.4, 30]);
  box([38, -4.6, 14.9], [50.3, 0.4, 30]);
  box([44.3, 0.3, 14.9], [50.3, 5.5, 30]);
  box([98.2, 7.4, 13.5], [105, 13.2, 30]);
  box([41.3, -35.6, 0.2], [49.2, -29.2, 30]);
  box([103.7, -35.6, 5], [111, -28.7, 30]);
  box([98.6, 26, 9], [109.6, 31.7, 30]);
}

// Stands things against the east front, from its south end
EAST = norm([LEAN, N - S + PROUD]);
module east_wall() stand([E, S - PROUD], [E + LEAN, N]) children();

// One stretch of a front, running along x from `at`
module row(at, long, bays) let (bay = long / bays) for (i = [0 : bays - 1]) {
  x = at[0] + (i + 0.5) * bay;
  translate([x, at[1], GROUND[0]]) opening("segmental", WIDE, GROUND[1], fill = SASH, ring = STONE, ring_width = 0.22, sill = STONE, rise = 0.18);
  translate([x, at[1], FIRST[0]]) opening("flat", WIDE, FIRST[1], fill = SASH, ring = STONE, ring_width = 0.24, proud = 0.1, sill = STONE);
  translate([x, at[1], ROUND]) round_window(0.62, 0.3);
  translate([x, at[1], ATTIC[0]]) opening("flat", WIDE, ATTIC[1], fill = SASH, ring = STONE, ring_width = 0.22, sill = STONE);
}

// A round window with a carved frame, for `openings()`
module round_window(r, frame, depth = 0.15) {
  if ($hole) material(CARVED) slab(depth, 0.3) circle(r, $fn = 16);
  else {
    material(SASH) slab(depth + 0.05, 0.01 - depth) circle(r + 0.02, $fn = 16);
    material(CARVED) slab(0.02, 0.1) difference() {
      circle(r + frame, $fn = 16);
      circle(r, $fn = 16);
    }
  }
}

// ---------------------------------------------------------------- The roofs

// A lead roof with four slopes and a flat top
module leads(from, to, high, run) material(LEAD) hull() {
  box([from[0], from[1], ROOF - 0.05], [to[0], to[1], ROOF + 1.2]);
  box([from[0] + run, from[1] + run, high - 0.1], [to[0] - run, to[1] - run, high]);
}

module roofs() {
  leads([24.6, -47.6], [112.3, -36.2], 19.0, 3.4);
  leads([24.6, -50.5], [40.4, -36.2], 19.05, 3.4);
  leads([50, -36.2], [102, -28.2], 18.8, 3.7);
  leads([103.6, -50.6], [120, -38], 18.85, 3);
  leads([111.6, -50.4], [119.0, 40.6], 18.95, 2.6);
  leads([98, -36], [104.4, 6.9], 18.9, 3);
  leads([98, 13.6], [113, 25], 18.95, 3);
  leads([105.6, -26], [113, 13.8], 18.95, 1.6);
  leads([39.4, 6.3], [98.4, 17.0], 18.95, 3.2);
  leads([104, 33.4], [119.8, 40.6], 18.9, 3);
  leads([28.6, -38], [40.4, -30.6], 18.6, 2.6);
  stacks();
}

// Chimneys, all of one height: [west x, south y, east x, north y]
STACKS = [[117, -46, 118.2, -45], [111, -46.1, 112.4, -43.4], [112.8, -45.8, 115.8, -44.9], [103.4, -44.9, 104.2, -43.6], [104.6, -42.8, 105.9, -41.9],
  [101.5, -42.6, 104.4, -41.8], [97.9, -42.6, 100.4, -41.7], [111.2, -41.1, 112.3, -38.4], [96.2, -41.4, 97.2, -40.6], [111.3, -37.6, 112.4, -34.8],
  [87.9, -39.6, 89.2, -38.8], [77.7, -39.6, 78.7, -38.4], [65, -39.5, 66, -38.3], [54.5, -40, 55.7, -37.8], [39.7, -44.9, 40.9, -42.6], [40.1, -41.2, 41, -40.5],
  [88.6, -37.4, 97.8, -36], [59.8, -37.4, 80.6, -36], [48.1, -37.5, 49.8, -36.1], [55, -35.5, 56.1, -34.2], [97, -33.1, 97.9, -31.4], [111.2, -34, 112.4, -30.3],
  [111.1, -29.9, 112.3, -27.7], [60.2, -33.2, 61.3, -31.9], [55.2, -33.4, 56, -32.7], [105.3, -27.4, 106.5, -21], [111, -24.4, 111.7, -22.7], [102, -21.9, 105.1, -20.8],
  [112.3, -19.5, 118, -18.8], [112.5, -11, 117.7, -10.1], [105.3, -11.2, 106.4, -7.9], [102.2, -9.7, 104.9, -8.7], [105.1, -7.1, 106.4, 1.7], [112.7, 0.6, 116.4, 1.7],
  [105.2, 4.4, 106.6, 6.3], [102.2, 6.3, 105, 7.2], [105.5, 8.1, 106.3, 8.8], [108.8, 13.1, 117.7, 14.2], [103.2, 13.7, 104.9, 14.4], [60, 8.2, 60.8, 9], [60.2, 13.3, 61, 14.6],
  [79, 12.6, 79.7, 13.9], [96.6, 15.9, 97.6, 17.6], [38.2, 8.1, 39.9, 14.8], [84.9, 17.2, 93.4, 18.9], [67.6, 17.1, 78.6, 18.4], [62.3, 17, 66.7, 18.3], [112.2, 24.3, 116, 25],
  [108.2, 24.2, 110.8, 25.5], [101.6, 23.6, 106.9, 24.8], [94.4, 24.1, 96.3, 25.5], [108.9, 32, 117.4, 32.9], [102.3, 34, 104, 40.3], [54, 0.4, 56.4, 1.8]];

module stacks() for (c = STACKS) material(BRICK) {
  box([c[0], c[1], 14], [c[2], c[3], 21.1]);
  box([c[0] - 0.1, c[1] - 0.1, 20.6], [c[2] + 0.1, c[3] + 0.1, 20.85]);
}

// ------------------------------------------------- Stone on the two fronts

module strings(from, to) stand(from, to) let (long = norm(to - from)) {
  material(STONE) {
    box([-0.05, -0.12, 4.25], [long + 0.05, 0.1, 4.6]);
    box([-0.05, -0.1, 12.35], [long + 0.05, 0.1, 12.65]);
    box([-0.05, -0.45, 15.75], [long + 0.05, 0.1, 16.2]);
    box([-0.05, -0.25, 15.45], [long + 0.05, 0.1, 15.8]);
    box([-0.05, -0.08, -0.4], [long + 0.05, 0.1, 0.55]);
    box([-0.05, -0.1, TOP - 0.18], [long + 0.05, 0.3, TOP]);
    n = max(1, round(long / 3.95));
    for (i = [0 : n]) box([i * long / n - 0.4, -0.08, ROOF - 0.05], [i * long / n + 0.4, 0.28, TOP - 0.02]);
  }
  material("balustrade") box([0, 0.02, ROOF - 0.05], [long, 0.16, TOP - 0.17]);
}

// Long and short stones at a corner
module quoins(at) material(STONE) for (i = [0 : 12]) let (r = i % 2 == 0 ? 0.62 : 0.45)
  translate([at[0], at[1], 0.55 + i * 1.18]) box([-r, -r, 0], [r, r, 1.1]);

module fronts() {
  strings([W, S - PROUD], [41.1, S - PROUD]);
  strings([41.1, S], [103, S]);
  strings([103, S - PROUD], [E, S - PROUD]);
  strings([E, S - PROUD], [E + LEAN, N]);
  strings([E + LEAN, N], [103.3, N]);
  for (c = [[W + 0.55, S - PROUD + 0.55], [40.55, S - PROUD + 0.55], [103.55, S - PROUD + 0.55], [E - 0.55, S - PROUD + 0.55], [E + LEAN - 0.55, N - 0.55]]) quoins(c);
  east_centre();
  south_centre();
}

module column(tall) material(STONE) {
  box([-0.62, -0.62, 0], [0.62, 0.62, 0.35]);
  turned([[0.58, 0.3], [0.5, 0.6], [0.5, 2.2], [0.43, tall - 1.05], [0.46, tall - 1], [0.5, tall - 0.6], [0.66, tall - 0.18]], 14);
  box([-0.6, -0.6, tall - 0.2], [0.6, 0.6, tall]);
}

module east_centre() let (bay = EAST / 23, long = 7 * bay) east_wall() translate([8 * bay, 0, 0]) {
  openings() {
    material(STONE) box([0, -0.35, -0.4], [long, 0.1, 15.5]);
    for (i = [0 : 6]) translate([(i + 0.5) * bay, -0.35, 0]) {
      translate([0, 0, i >= 2 && i <= 4 ? 0.1 : GROUND[0]]) opening(i >= 2 && i <= 4 ? "round" : "segmental", i >= 2 && i <= 4 ? 1.9 : WIDE, i >= 2 && i <= 4 ? 3.7 : GROUND[1],
        depth = 0.3, fill = i >= 2 && i <= 4 ? "iron" : SASH, sides = STONE, rise = i >= 2 && i <= 4 ? undef : 0.18);
      translate([0, 0, FIRST[0]]) opening("flat", WIDE + 0.1, FIRST[1], depth = 0.3, fill = SASH, ring = STONE, proud = 0.12);
      if (i < 2 || i > 4) {
        translate([0, 0, ROUND]) round_window(0.62, 0.3, 0.3);
        translate([0, 0, ATTIC[0]]) opening("flat", WIDE, ATTIC[1], depth = 0.3, fill = SASH, ring = STONE);
      } else translate([0, 0, ROUND - 1.3]) opening("flat", WIDE, 1.5, depth = 0.3, fill = SASH, ring = STONE);
    }
  }
  // Four columns carry the pediment, and pilasters stand either side
  for (i = [2 : 5]) translate([i * bay, -0.5, 4.6]) column(7.75);
  material(STONE) {
    for (i = [0, 1, 6, 7]) box([i * bay - 0.45, -0.55, 4.6], [i * bay + 0.45, -0.3, 12.35]);
    box([2 * bay - 0.8, -1.2, 4.2], [5 * bay + 0.8, -0.3, 4.62]);
    box([-0.4, -0.7, 12.3], [long + 0.4, -0.3, 12.9]);
    box([2 * bay - 0.8, -1.15, 12.3], [5 * bay + 0.8, -0.3, 13.2]);
    translate([3.5 * bay, 0, 13.15]) slab(0, 1.3) polygon([[-1.5 * bay - 1.1, 0], [1.5 * bay + 1.1, 0], [1.5 * bay + 1.1, 0.25], [0, 3.05], [-1.5 * bay - 1.1, 0.25]]);
  }
}

module south_centre() let (bay = 61.9 / 17, from = 41.1 + 7 * bay, long = 3 * bay) stand([from, S], [from + long, S]) {
  openings() {
    material(STONE) box([-0.5, -0.35, -0.4], [long + 0.5, 0.1, 15.5]);
    for (i = [0 : 2]) translate([(i + 0.5) * bay, -0.35, 0]) {
      translate([0, 0, i == 1 ? 0.1 : GROUND[0]]) opening("flat", i == 1 ? 1.7 : WIDE, i == 1 ? 3.6 : GROUND[1], depth = 0.3, fill = i == 1 ? "door" : SASH, ring = STONE);
      translate([0, 0, FIRST[0]]) opening("flat", WIDE + 0.1, FIRST[1], depth = 0.3, fill = SASH, ring = STONE, proud = 0.12);
      translate([0, 0, ROUND]) round_window(0.62, 0.3, 0.3);
      translate([0, 0, ATTIC[0]]) opening("flat", WIDE, ATTIC[1], depth = 0.3, fill = SASH, ring = STONE);
    }
  }
  for (i = [0 : 3]) translate([i * bay, -0.5, 4.6]) column(7.75);
  material(STONE) {
    box([-0.8, -1.2, 4.2], [long + 0.8, -0.3, 4.62]);
    box([-0.8, -1.15, 12.3], [long + 0.8, -0.3, 13.2]);
  }
}

// ------------------------------------------------------------ Fountain Court

SIDE_X = COURT[1][0] - COURT[0][0];
SIDE_Y = COURT[1][1] - COURT[0][1];
BAYS_X = 10;
BAYS_Y = 9;

// Stands things against each wall of the court in turn: 0 north, 1 east, 2 south, 3 west
module court_side(i) {
  c = [[COURT[0][0], COURT[1][1]], COURT[1], [COURT[1][0], COURT[0][1]], COURT[0]];
  stand(c[i], c[(i + 1) % 4]) children();
}

module court_openings() for (side = [0 : 3]) {
  bays = side % 2 == 0 ? BAYS_X : BAYS_Y;
  bay = (side % 2 == 0 ? SIDE_X : SIDE_Y) / bays;
  for (i = [0 : bays - 1]) court_side(side) translate([(i + 0.5) * bay, 0, 0]) {
    translate([0, 0, 0.1]) opening("round", 2.35, 3.75, depth = 1.2, fill = "shadow", sides = STONE);
    if (side < 3) {
      translate([0, 0, FIRST[0]]) opening("flat", WIDE, 3.7, fill = SASH, ring = STONE, ring_width = 0.24, proud = 0.1, sill = STONE);
      translate([0, 0, ROUND + 0.1]) round_window(0.7, 0.42);
      translate([0, 0, ATTIC[0]]) opening("flat", WIDE, ATTIC[1], fill = SASH, ring = STONE, sill = STONE);
    } else translate([0, 0, 5.2]) opening("flat", WIDE, 2.7, fill = SASH, ring = STONE, sill = STONE);
  }
}

module court_fronts() for (side = [0 : 3]) {
  long = side % 2 == 0 ? SIDE_X : SIDE_Y;
  bays = side % 2 == 0 ? BAYS_X : BAYS_Y;
  top = side < 3 ? TOP : 10.0;
  court_side(side) {
    material(STONE) {
      box([0, -0.12, 4.25], [long, 0.1, 4.6]);
      if (side < 3) {
        box([0, -0.4, 15.75], [long, 0.1, 16.2]);
        box([0, -0.1, 12.35], [long, 0.1, 12.6]);
      }
      if (side == 3) box([0, -0.3, 8.8], [long, 0.1, 9.15]);
      box([0, -0.08, top - 0.18], [long, 0.3, top]);
      for (i = [0 : bays]) box([max(0, i * long / bays - 0.35), -0.06, top - 1.6], [min(long, i * long / bays + 0.35), 0.28, top - 0.02]);
      if (side < 3) for (i = [0 : bays - 1]) translate([(i + 0.5) * long / bays, 0, FIRST[0] + 3.95]) slab(0, 0.3)
        polygon([[-1.1, 0], [1.1, 0], [1.1, 0.12], [0, 0.6], [-1.1, 0.12]]);
    }
    material("balustrade") box([0, 0.02, top - 1.55], [long, 0.16, top - 0.17]);
  }
}

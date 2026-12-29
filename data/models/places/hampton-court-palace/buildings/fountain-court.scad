use <openheritage-1.scad>

// The stonework of Fountain Court, Hampton Court Palace: the arcade, the cornices and the balustrades on its four sides,
// and the round pool. Its walls and windows are in wren-ranges.scad.
//
// Metres. x runs east and y runs north. Zero is the middle of the pool.
// The walls and the heights are measured from the laser survey of 2017, and the stonework is drawn from a photograph of
// the west side. The bays are counted there, and guessed on the other three. The roofs and chimneys that show over the west side
// are here too.

STONE = "ashlar";
BRICK = "brick";
SASH = "sash-window";
COURT = [[61.7, -27.0], [97.0, 5.6]];          // two corners of the court, from the palace's own zero
TOP = 17.75;                                   // the top of the balustrade
ROOF = 16.2;
FIRST = [5.3, 4.0];                            // the first-floor windows: sill, height
SIDE_X = COURT[1][0] - COURT[0][0];
SIDE_Y = COURT[1][1] - COURT[0][1];
BAYS_X = 12;
BAYS_Y = 12;
CX = 79.3;
CY = -10.6;

translate([-CX, -CY, 0]) {
  court_fronts();
  pool();
  lawn();
  west_of_court();
}

// The round pool in the lawn, with its jet
module pool() translate([79.3, -10.6, 0]) {
  material(STONE) difference() {
    translate([0, 0, -0.3]) cylinder(r = 6.2, h = 0.68, $fn = 40);
    translate([0, 0, -0.4]) cylinder(r = 5.85, h = 1, $fn = 40);
  }
  material("lead") translate([0, 0, -0.1]) cylinder(r = 5.9, h = 0.4, $fn = 40);
  // The jet breaks into drops as it rises
  material("white-water") {
    translate([0, 0, 0.2]) cylinder(r1 = 0.05, r2 = 0.03, h = 1.6, $fn = 5);
    for (i = [0 : 25]) translate([0.02 * i * sin(i * 137) / 3, 0.02 * i * cos(i * 137) / 3, 1.7 + i * 0.075]) scale([1, 1, 2]) sphere(0.045 + 0.02 * sin(i * 70), $fn = 5);
    for (i = [0 : 35]) translate([(0.15 + 0.3 * abs(sin(i * 57))) * cos(i * 97), (0.15 + 0.3 * abs(sin(i * 57))) * sin(i * 97), 0.4 + 2.4 * abs(sin(i * 41))]) scale([1, 1, 2.2]) sphere(0.03, $fn = 4);
  }
}

// The lawn, with a paved walk round it
module lawn() {
  material("paving") for (b = [[62, -26.7, 96.7, -25.2], [62, 3.8, 96.7, 5.3], [62, -25.2, 63.5, 3.8], [95.2, -25.2, 96.7, 3.8]]) box([b[0], b[1], -0.2], [b[2], b[3], 0.3]);
  material("short-grass") difference() {
    box([63.5, -25.2, -0.2], [95.2, 3.8, 0.32]);
    translate([79.3, -10.6, -1]) cylinder(r = 6.1, h = 3, $fn = 40);
  }
}

// Stands things against each wall of the court in turn: 0 north, 1 east, 2 south, 3 west
module court_side(i) {
  c = [[COURT[0][0], COURT[1][1]], COURT[1], [COURT[1][0], COURT[0][1]], COURT[0]];
  stand(c[i], c[(i + 1) % 4]) children();
}

module court_fronts() for (side = [0 : 3]) {
  long = side % 2 == 0 ? SIDE_X : SIDE_Y;
  bays = side % 2 == 0 ? BAYS_X : BAYS_Y;
  top = side < 3 ? TOP : 10.0;
  court_side(side) {
    // The arcade is all of stone, with a moulded arch and a carved keystone in every bay
    material(STONE) {
      slab(0.05, 0.1) difference() {
        square([long, 4.3]);
        for (i = [0 : bays - 1]) translate([(i + 0.5) * long / bays, 0]) translate([0, 0.1]) arch("round", 1.95, 3.7);
      }
      for (i = [0 : bays - 1]) translate([(i + 0.5) * long / bays, 0, 0]) {
        slab(0, 0.18) difference() {
          translate([0, 0.1]) arch("round", 2.35, 3.9);
          translate([0, 0.09]) arch("round", 1.95, 3.7);
          translate([-2, 0]) square([4, 2.75]);
        }
        translate([-0.13, -0.26, 3.6]) cube([0.26, 0.2, 0.7]);
      }
      for (i = [0 : bays]) box([max(0, i * long / bays - 0.52), -0.2, 2.6], [min(long, i * long / bays + 0.52), 0, 2.82]);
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
      if (side == 3) for (i = [0 : bays - 1]) translate([(i + 0.5) * long / bays, 0, 0]) slab(0.05, 0.05) difference() {
        translate([-1.0, 4.5]) square([2, 4.4]);
        translate([-0.7, 4.85]) square([1.4, 3.35]);
      }
      if (side == 3) for (i = [1 : 2 : bays - 1]) translate([i * long / bays, 0.1, top - 0.02]) turned([[0.26, 0], [0.12, 0.25], [0.32, 0.6], [0.36, 0.85], [0.18, 0.98], [0.22, 1.05], [0.03, 1.35]], 8);
    }
    material("balustrade") box([0, 0.02, top - 1.55], [long, 0.16, top - 0.17]);
  }
}

// What shows over the low west side of Fountain Court: tiled roofs, a battlemented tower with stone corners, and tall chimneys.
// All of it is measured from the laser survey, but for the top of the chimney on the right, which is judged from a photograph.
module west_of_court() {
  house([43.3, -28], [50.2, -17], 13.5, 14.7, "brown-brick", "brown-clay-tile", along = "y", overhang = 0, base = 13.3);
  house([38.8, -16.9], [50.2, -10.4], 13.5, 14.8, "brown-brick", "brown-clay-tile", overhang = 0, base = 13.3);
  house([38.8, -4.5], [50.2, 5.4], 14.1, 15.6, "brown-brick", "brown-clay-tile", overhang = 0, base = 13.9);
  material("brown-brick") {
    box([49.3, -28.2, 8], [56, -24.3, 16.6]);
    merlons([49.3, -24.7], [56, -24.3], 16.5);
    merlons([55.6, -28.2], [56, -24.3], 16.5);
    box([49.8, -4.6, 13.8], [50.25, 1.7, 15.2]);
    merlons([49.8, -4.6], [50.25, 1.7], 15.1);
  }
  material(STONE) {
    for (i = [0 : 20]) let (w = i % 2 == 0 ? 0.75 : 0.45) box([56.05 - w, -24.25 - w, 9 + i * 0.36], [56.06, -24.24, 9.34 + i * 0.36]);
    box([49.3, -28.2, 15.3], [56.08, -24.22, 15.45]);
  }
  stand([56, -24.3], [49.3, -24.3]) translate([3, 0, 11.6]) {
    material(STONE) slab(0, 0.06) translate([-0.8, -0.2]) square([1.6, 2.7]);
    material(SASH) slab(0, 0.09) translate([-0.55, 0]) square([1.1, 2.3]);
  }
  // The great chimney against the back wall, with sloping shoulders, and a thin one further north
  material(BRICK) {
    box([54.6, -12.1, 0], [55.7, -9.4, 10.9]);
    hull() {
      box([54.6, -12.1, 10.8], [55.7, -9.4, 10.9]);
      box([54.7, -11.4, 12.4], [55.7, -10.2, 12.5]);
    }
    box([54.7, -11.4, 12.4], [55.7, -10.2, 18.2]);
    box([54.6, -11.5, 17.7], [55.8, -10.1, 17.95]);
    translate([49.9, -4.1, 13]) rotate(22.5) cylinder(r = 0.5, h = 6.2, $fn = 8);
    translate([49.9, -4.1, 18.6]) rotate(22.5) cylinder(r = 0.62, h = 0.4, $fn = 8);
    // Tudor shafts, twisted, in two rows of four
    for (i = [0 : 3]) {
      shaft([43.1, -22.8 + i * 0.85], 13.4, 17.9);
      shaft([44.1 + i * 0.75, -17.6], 13.4, 19.3);
    }
  }
}
module shaft(at, foot, top) translate([at[0], at[1], foot]) {
  translate([-0.42, -0.42, 0]) cube([0.84, 0.84, 1.3]);
  linear_extrude(top - foot - 0.6, twist = 160, slices = 6) polygon([for (k = [0 : 9]) 0.34 * (k % 2 == 0 ? 1 : 0.8) * [cos(k * 36), sin(k * 36)]]);
  translate([0, 0, top - foot - 0.65]) rotate(22.5) cylinder(r1 = 0.32, r2 = 0.45, h = 0.65, $fn = 8);
}
// Battlements along a wall top, from one corner of its plan to the other
module merlons(from, to, foot) let (across = to[0] - from[0] > to[1] - from[1], long = across ? to[0] - from[0] : to[1] - from[1], n = round((long - 0.8) / 1.5), step = (long - 0.8) / n)
  for (i = [0 : n]) if (across) box([from[0] + i * step, from[1], foot], [from[0] + i * step + 0.8, to[1], foot + 0.8]);
    else box([from[0], from[1] + i * step, foot], [to[0], from[1] + i * step + 0.8, foot + 0.8]);

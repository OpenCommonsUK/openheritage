use <openheritage-1.scad>

// The stonework of Fountain Court, Hampton Court Palace: the arcade, the cornices and the balustrades on its four sides,
// and the round pool. Its walls and windows are in wren-ranges.scad.
//
// Metres. x runs east and y runs north. Zero is the middle of the pool.
// The walls and the heights are measured from the laser survey of 2017, and the stonework is drawn from a photograph of
// the west side. The bays are counted there, and guessed on the other three.

STONE = "ashlar";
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
}

// The round pool in the lawn, with its jet
module pool() translate([79.3, -10.6, 0]) {
  material(STONE) difference() {
    translate([0, 0, -0.3]) cylinder(r = 6.2, h = 0.52, $fn = 40);
    translate([0, 0, -0.4]) cylinder(r = 5.85, h = 1, $fn = 40);
  }
  material("shadow") translate([0, 0, -0.1]) cylinder(r = 5.9, h = 0.26, $fn = 40);
  material("white-water") translate([0, 0, 0]) turned([[0.05, 0], [0.03, 2.4], [0.07, 3.1], [0.01, 3.4]], 6);
}

// The lawn, with a paved walk round it
module lawn() {
  material("paving") for (b = [[62, -26.7, 96.7, -25.2], [62, 3.8, 96.7, 5.3], [62, -25.2, 63.5, 3.8], [95.2, -25.2, 96.7, 3.8]]) box([b[0], b[1], -0.2], [b[2], b[3], 0.17]);
  material("short-grass") difference() {
    box([63.5, -25.2, -0.2], [95.2, 3.8, 0.19]);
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

// Attingham Hall. Lengths are in metres. x runs along the entrance front, from the west to the east, and y runs back towards
// the courtyard. Zero is in the middle of the house, 18 m behind the front, at the height of the lawn. The lawn is 50.6 m
// above the sea, and the courtyard behind is two metres lower. Every wall, parapet, roof and chimney here is from the laser
// survey, unless a line says something else.

use <openheritage-1.scad>

// The main house, which is a U with its open side to the courtyard.
WALL_X = 20.15;
FRONT = -18.0;
BACK = 12.8;
COURT_X = 7.9;           // inside the U
COURT_Y = 2.0;           // back of the picture gallery
CORNICE = 15.5;
PARAPET = 16.2;
RIDGE = 17.5;            // a ring, half way over each side of the U
// The portico.
PORTICO_X = 6.35;
PORTICO_Y = -22.3;
FLOOR = 1.5;             // of the portico
PORTICO_RIDGE = 18.1;
// The picture gallery and the round staircase behind it.
GALLERY = [[-10.4, -8.4], [9.2, COURT_Y]];
GALLERY_WALL = 11.0;
GALLERY_GLASS = 13.0;
STAIR_R = 4.0;
// The low wings, and the pavilions at their ends.
WING_FRONT = 23.2;       // the line of the colonnade
WING_WALL = 27.2;        // the wall behind the colonnade
WING_BACK = 32.6;
WING_TOP = 6.55;
WING_EAVES = 6.3;
WING_RIDGE = 7.55;
PAVILION = [41.8, 55.3]; // from the middle of the house, the same on both sides
PAVILION_Y = [22.9, 41.0];
PAVILION_CORNICE = 9.0;
PAVILION_TOP = 9.85;
PAVILION_RIDGE = 10.55;
COURT_GROUND = -2.0;
STONE = "ashlar";

module mirrored() for (side = [0, 1]) mirror([side, 0, 0]) children();

// A stone cornice and the plain parapet over it, round a block.
module crown(from, to, cornice, parapet, out = 0.5) material(STONE) {
  box([from[0] - out * 0.5, from[1] - out * 0.5, cornice - 0.45], [to[0] + out * 0.5, to[1] + out * 0.5, cornice - 0.2]);
  box([from[0] - out, from[1] - out, cornice - 0.21], [to[0] + out, to[1] + out, cornice]);
  difference() {
    box([from[0], from[1], cornice - 0.1], [to[0], to[1], parapet]);
    box([from[0] + 0.45, from[1] + 0.45, cornice], [to[0] - 0.45, to[1] - 0.45, parapet + 1]);
  }
}

// A slate roof that is highest along a ring, with a lead valley inside it.
module ring_roof(from, to, low, high, half) difference() {
  material("slate") hull() {
    box([from[0], from[1], low - 0.3], [to[0], to[1], low]);
    box([from[0] + half, from[1] + half, low], [to[0] - half, to[1] - half, high]);
  }
  material("slate") hull() {
    box([from[0] + half + 0.1, from[1] + half + 0.1, high], [to[0] - half - 0.1, to[1] - half - 0.1, high + 0.5]);
    inner = min(to[0] - from[0], to[1] - from[1]) / 2 - 0.3;
    box([from[0] + inner, from[1] + inner, low], [to[0] - inner, to[1] - inner, high + 0.5]);
  }
}

// One slim Ionic column, standing on 0.
module column(height, r) material(STONE) {
  box([-r * 1.4, -r * 1.4, 0], [r * 1.4, r * 1.4, r * 0.45]);
  turned([[r * 1.35, r * 0.44], [r * 1.35, r * 0.75], [r * 1.1, r * 0.95], [r, r * 1.1], [r, height * 0.35], [r * 0.84, height - r * 1.2],
    [r * 1.05, height - r * 1.1], [r * 1.1, height - r * 0.7]], sides = 20);
  // The two scrolls on each face of the capital.
  for (side = [-1, 1]) translate([side * r * 1.05, 0, height - r * 0.85]) rotate([90, 0, 0])
    cylinder(r = r * 0.45, h = r * 2.3, center = true, $fn = 12);
  box([-r * 1.35, -r * 1.2, height - r * 0.5], [r * 1.35, r * 1.2, height]);
}

module house_plan() difference() {
  translate([-WALL_X, FRONT]) square([2 * WALL_X, BACK - FRONT]);
  translate([-COURT_X, COURT_Y - 0.1]) square([2 * COURT_X, BACK]);
  translate([GALLERY[0][0], GALLERY[0][1]]) square([GALLERY[1][0] - GALLERY[0][0], GALLERY[1][1] - GALLERY[0][1]]);
}
// A band round the plan of the house, standing out from it.
module band(low, high, out) translate([0, 0, low]) linear_extrude(high - low) offset(delta = out) house_plan();

module slope(from, to, along, hip_from, hip_to) material("slate") {
  low = CORNICE - 0.2;
  half = (along == "x" ? to[1] - from[1] : to[0] - from[0]) / 2;
  hull() {
    box([from[0], from[1], low - 0.3], [to[0], to[1], low + 0.35]);
    if (along == "x") box([from[0] + hip_from, from[1] + half - 0.15, RIDGE - 0.1], [to[0] - hip_to, from[1] + half + 0.15, RIDGE]);
    else box([from[0] + half - 0.15, from[1] + hip_from, RIDGE - 0.1], [from[0] + half + 0.15, to[1] - hip_to, RIDGE]);
  }
}

module main_walls() {
  material(STONE) translate([0, 0, -2.6]) linear_extrude(CORNICE + 2.6) house_plan();
  material(STONE) {
    band(FLOOR - 0.25, FLOOR, 0.1);
    band(CORNICE - 0.5, CORNICE - 0.22, 0.25);
    band(CORNICE - 0.23, CORNICE, 0.5);
    difference() {
      band(CORNICE - 0.1, PARAPET, 0);
      translate([0, 0, CORNICE - 0.2]) linear_extrude(3) offset(delta = -0.45) house_plan();
    }
  }
}
module main_roof() {
  slope([-WALL_X + 0.9, FRONT + 0.9], [WALL_X - 0.9, FRONT + 8.9], "x", 4, 4);
  mirrored() slope([-WALL_X + 0.9, FRONT + 0.9], [-COURT_X - 3.4, BACK - 0.7], "y", 4, 4);
  material("lead") translate([0, 0, CORNICE - 0.4]) linear_extrude(0.25) offset(delta = -0.4) house_plan();
  // Chimneys, where the laser found them.
  for (c = [[-14.6, -8.4, 2.6, 1], [14.6, -8.4, 2.6, 1], [-14.4, 1.3, 2.8, 1.2], [14.6, 1.3, 2.8, 1.2], [-14.4, 5, 2.8, 1.2], [14.6, 5.2, 2.8, 1.2],
      [-5, -12.6, 1, 2.8], [5, -12.6, 1, 2.8]])
    translate([c[0], c[1], PARAPET - 0.8]) chimney([c[2], c[3]], 3.6, stone = STONE, pots = 0);
}

module portico() {
  // A floor on a plain base, with steps up to it from the front.
  material(STONE) {
    box([-PORTICO_X - 0.35, PORTICO_Y, -0.6], [PORTICO_X + 0.35, FRONT + 0.1, FLOOR]);
    for (i = [0 : 7]) box([-PORTICO_X + 0.9, PORTICO_Y - 0.36 * (8 - i), -0.5], [PORTICO_X - 0.9, PORTICO_Y + 0.1, FLOOR * (i + 1) / 9]);
  }
  top = CORNICE - 2.1;
  for (x = [-5.7, -1.95, 1.95, 5.7]) translate([x, PORTICO_Y + 0.75, FLOOR]) column(top - FLOOR, 0.47);
  // Flat pillars on the wall behind the end columns.
  material(STONE) for (x = [-5.7, 5.7]) box([x - 0.45, FRONT - 0.18, FLOOR], [x + 0.45, FRONT + 0.1, top]);
  material(STONE) {
    box([-PORTICO_X, PORTICO_Y + 0.25, top], [PORTICO_X, FRONT + 0.2, top + 0.6]);
    box([-PORTICO_X + 0.06, PORTICO_Y + 0.31, top + 0.55], [PORTICO_X - 0.06, FRONT + 0.2, top + 1.65]);
    box([-PORTICO_X - 0.25, PORTICO_Y, top + 1.6], [PORTICO_X + 0.25, FRONT + 0.2, top + 1.85]);
    box([-PORTICO_X - 0.5, PORTICO_Y - 0.25, top + 1.84], [PORTICO_X + 0.5, FRONT + 0.2, CORNICE]);
  }
  // The pediment, whose roof runs back over the front range.
  half = PORTICO_X + 0.5;
  material(STONE) translate([0, PORTICO_Y + 0.3, 0]) slab(0.4) polygon([[-half, CORNICE - 0.05], [half, CORNICE - 0.05], [0, PORTICO_RIDGE - 0.3]]);
  material(STONE) translate([0, PORTICO_Y - 0.25, 0]) slab(0.8) difference() {
    polygon([[-half, CORNICE - 0.05], [half, CORNICE - 0.05], [half, CORNICE + 0.1], [0, PORTICO_RIDGE], [-half, CORNICE + 0.1]]);
    polygon([[-half + 1.6, CORNICE - 0.1], [half - 1.6, CORNICE - 0.1], [0, PORTICO_RIDGE - 0.62]]);
  }
  material("slate") translate([0, PORTICO_Y + 0.2, 0]) slab(8.6) polygon([[-half + 0.2, CORNICE - 0.05], [half - 0.2, CORNICE - 0.05],
    [half - 0.2, CORNICE + 0.05], [0, PORTICO_RIDGE - 0.04], [-half + 0.2, CORNICE + 0.05]]);
}

// The gallery's walls are hidden by the house. The new glass roof over it is higher, and stands on them.
module gallery() {
  material("lead") box([GALLERY[0][0] - 0.1, GALLERY[0][1] - 0.1, -2.5], [GALLERY[1][0] + 0.1, GALLERY[1][1], GALLERY_WALL]);
  for (y = [GALLERY[0][1] + 0.3 : 3.3 : -1.5]) let (to = min(y + 3.1, COURT_Y - 0.4))
    material("glass") hull() {
      box([GALLERY[0][0] + 0.6, y, GALLERY_WALL - 0.1], [GALLERY[1][0] - 0.6, to, GALLERY_WALL + 1.0]);
      box([GALLERY[0][0] + 0.6, (y + to) / 2 - 0.1, GALLERY_GLASS - 0.1], [GALLERY[1][0] - 0.6, (y + to) / 2 + 0.1, GALLERY_GLASS]);
    }
  // The staircase, half round, with its lantern, and a lower room round its foot.
  translate([-0.2, COURT_Y, 0]) {
    material("brick") translate([0, 0, -2.6]) cylinder(r = STAIR_R, h = GALLERY_WALL + 2.4, $fn = 32);
    material(STONE) translate([0, 0, GALLERY_WALL - 0.35]) cylinder(r = STAIR_R + 0.15, h = 0.4, $fn = 32);
    material("glass") translate([0, 0.6, GALLERY_WALL]) dome(2.4, 1.6, sides = 20, rings = 4);
    material("brick") translate([0, 0, -2.6]) cylinder(r = 6.1, h = 7, $fn = 32);
    material("lead") translate([0, 0, 4.35]) cylinder(r = 6.2, h = 0.15, $fn = 32);
  }
}

module wings() mirrored() {
  far = -PAVILION[0] - 0.1;
  near = -19;
  // The colonnade: a flat roof on columns, in front of a wall.
  material(STONE) {
    box([far, WING_WALL, -0.8], [near + 5, WING_WALL + 0.5, WING_TOP - 0.3]);
    box([far, WING_FRONT, -0.5], [near - 4, WING_WALL + 0.1, 0.25]);
    box([far, WING_FRONT, WING_TOP - 1.35], [near - 3, WING_FRONT + 0.7, WING_TOP - 0.35]);
    box([far, WING_FRONT - 0.3, WING_TOP - 0.4], [near - 3, WING_FRONT + 0.8, WING_TOP - 0.15]);
    box([far, WING_FRONT, WING_TOP - 0.2], [near - 3, WING_FRONT + 0.5, WING_TOP + 0.05]);
  }
  material("lead") box([far, WING_FRONT + 0.4, WING_TOP - 0.4], [near + 5, WING_WALL + 0.2, WING_EAVES]);
  // The range behind it.
  translate([0, 0, 0]) house([far, WING_WALL + 0.3], [0.1, WING_BACK], WING_EAVES, WING_RIDGE, walls = "brick", roof = "slate", overhang = 0.1, base = -2.6);
  // The curved end of the colonnade, next to the house.
  curve = [for (i = [0 : 8]) let (a = 90 * i / 8) [-23 + 5.4 * sin(a), 13.2 + 10 * cos(a)]];
  material(STONE) translate([0, 0, WING_TOP - 1.35]) linear_extrude(1.4) polygon(concat(curve, [[-8, 13.2], [-8, WING_WALL], [-23, WING_WALL]]));
  material(STONE) translate([0, 0, -0.8]) linear_extrude(1.05) polygon(concat(curve, [[-8, 13.2], [-8, WING_WALL], [-23, WING_WALL]]));
  // The link from the house to the range, seen from the courtyard, with a higher wall along it.
  material("brick") box([-14.1, 12.5, -2.6], [-COURT_X, WING_WALL + 1, 4.5]);
  material("brick") box([-15.6, 12.5, -2.6], [-14, WING_BACK, 8.4]);
}

module pavilion() {
  from = [PAVILION[0], PAVILION_Y[0]];
  to = [PAVILION[1], PAVILION_Y[1]];
  material(STONE) box([from[0], from[1], -2.6], [to[0], to[1], PAVILION_CORNICE - 0.1]);
  crown(from, to, PAVILION_CORNICE, PAVILION_TOP, 0.4);
  ring_roof([from[0] + 0.8, from[1] + 0.8], [to[0] - 0.8, to[1] - 0.8], PAVILION_CORNICE - 0.2, PAVILION_RIDGE, 3.7);
  for (y = [28.8, 34.5]) translate([48.5, y, PAVILION_CORNICE - 0.6]) chimney([2.9, 1.1], 3.8, stone = STONE, pots = 0);
}

part("house") {
  main_walls();
  main_roof();
}
part("portico") portico();
part("gallery") gallery();
part("wings") {
  wings();
  material("brick") box([-14.1, 12.5, -2.6], [-COURT_X, WING_WALL + 1, 5.6]);  // higher on the west
}
part("pavilions") mirrored() pavilion();

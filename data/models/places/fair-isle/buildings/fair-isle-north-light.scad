use <openheritage-1.scad>

// The North Light at Skroo: the flat station with the short tower behind it, the keeper's hut, the rows of solar panels
// where the keepers' house stood until 1984, and the whitewashed wall round them all. Zero is the middle of the station on
// OpenStreetMap, and y runs north-north-west along it. The tower's 14 m is from the official list.

WALLS = "white-render";
TRIM = "ochre-limewash";
TOWER = [3.1, 0.2];

module sash(wide = 0.8, high = 1.7) opening("flat", wide, high, depth = 0.15, fill = "sash-window", sides = TRIM);
module flat(a, b, high) {
  material(WALLS) box([a[0], a[1], -1], [b[0], b[1], high]);
  material(TRIM) {
    difference() {
      box([a[0] - 0.08, a[1] - 0.08, high], [b[0] + 0.08, b[1] + 0.08, high + 0.18]);
      box([a[0] + 0.3, a[1] + 0.3, high - 0.1], [b[0] - 0.3, b[1] - 0.3, high + 0.4]);
    }
    difference() {
      box([a[0] - 0.05, a[1] - 0.05, -1], [b[0] + 0.05, b[1] + 0.05, 0.4]);
      box([a[0] + 0.02, a[1] + 0.02, -1.5], [b[0] - 0.02, b[1] - 0.02, 0.6]);
    }
    for (x = [a[0], b[0]], y = [a[1], b[1]]) translate([x, y, 0]) box([-0.16, -0.16, 0.3], [0.16, 0.16, high]);
  }
}

openings() {
  union() { flat([-6.1, -8.8], [3.1, 8.7], 4.0); flat([-6.1, -12.7], [-0.4, -8.75], 3.6); flat([-6.1, 8.65], [-0.4, 12.7], 3.6); }
  // The door with the badge over it, and windows close together each side of it
  stand([-6.1, 8.7], [-6.1, -8.8]) translate([8.75, 0, 0]) opening("segmental", 1.2, 2.6, depth = 0.2, fill = "teal-paint", sides = TRIM);
  for (y = [-7.4, -5.7, -3.8, -2.1, 2.1, 3.8, 5.7, 7.4]) stand([-6.1, 8.7], [-6.1, -8.8]) translate([8.7 - y, 0, 1.0]) sash();
  for (y = [-6.6, -4.4, 4.4, 6.6]) stand([3.1, -8.8], [3.1, 8.7]) translate([y + 8.8, 0, 1.0]) sash();
}
material(WALLS) box([-6.1, -1.3, 4.0], [-5.7, 1.3, 4.9]);
material(TRIM) { box([-6.16, -1.36, 4.9], [-5.64, 1.36, 5.06]); translate([-6.1, 0, 3.7]) rotate([0, -90, 0]) scale([1.3, 1, 1]) cylinder(r = 0.35, h = 0.08, $fn = 16); }

translate([TOWER[0], TOWER[1], 0]) {
  openings() {
    material(WALLS) turned([[2.95, -1], [2.45, 8.0], [2.7, 8.6]], 32);
    material(WALLS) translate([2.65, 0, 6.2]) cube([0.6, 0.6, 1.2], center = true);
  }
  material("louvres") translate([2.42, 0, 6.2]) cube([0.1, 0.6, 1.2], center = true);
  material(TRIM) translate([2.66, 0, 6.2]) {
    for (y = [-0.42, 0.42]) translate([0, y, 0]) cube([0.2, 0.22, 1.5], center = true);
    for (z = [-0.7, 0.7], y = [0]) translate([0, y, z]) cube([0.2, 1.1, 0.22], center = true);
    cube([0.18, 1.45, 0.3], center = true);
  }
  // The gallery and the ochre drum under the lantern
  material(TRIM) turned([[2.7, 8.55], [2.95, 8.8], [2.95, 9.0]], 32);
  material(TRIM) turned([[2.05, 9.0], [2.05, 10.4], [2.2, 10.55]], 24);
  material("black-iron") {
    for (a = [0 : 18 : 342]) rotate(a) translate([2.85, 0, 9.0]) cylinder(r = 0.035, h = 0.9, $fn = 5);
    translate([0, 0, 9.85]) difference() { cylinder(r = 2.9, h = 0.08, $fn = 32); translate([0, 0, -0.1]) cylinder(r = 2.8, h = 0.3, $fn = 32); }
    for (a = [0 : 30 : 330]) rotate(a) translate([1.75, 0, 10.5]) cylinder(r = 0.05, h = 1.75, $fn = 4);
    turned([[1.95, 12.2], [1.85, 12.5], [1.4, 13.0], [0.7, 13.35], [0.22, 13.45], [0.22, 13.75]], 24);
    translate([0, 0, 13.65]) cylinder(r = 0.04, h = 0.8, $fn = 5);
  }
  material("blue-glass") turned([[1.75, 10.55], [1.75, 12.2]], 16);
}

// The keeper's hut, a flat box
openings() {
  flat([-22.2, 13.5], [-17.0, 17.3], 2.8);
  stand([-22.2, 13.5], [-17.0, 13.5]) translate([1.6, 0, 0.9]) sash(1.0, 1.2);
  stand([-22.2, 13.5], [-17.0, 13.5]) translate([3.8, 0, 0]) opening("flat", 0.9, 2.1, depth = 0.15, fill = "teal-paint", sides = TRIM);
}

// Solar panels in a long row on the old house's floor, facing south-south-east
material("white-render") box([-34.5, -10.5, -1.2], [-26.5, 10.5, 0.7]);
for (y = [-10 : 2.0 : 8]) {
  material("dark-slate") translate([-30.5, y + 0.9, 1.7]) rotate([35, 0, 0]) cube([6.5, 1.6, 0.08], center = true);
  material("black-iron") for (x = [-33, -28]) translate([x, y + 0.9, 0.6]) cylinder(r = 0.05, h = 1.1, $fn = 4);
}

// The wall round the station, whitewashed, with its gate at the north corner
module run(points, high = 1.3, thick = 0.65) material(WALLS) for (i = [0 : len(points) - 2])
  hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], -1.2]) cylinder(r = thick / 2, h = high + 1.2, $fn = 6);
run([[7.2, 18.1], [7.2, -15.4], [-14.4, -14.9], [-38.1, -15.2], [-38.0, 18.3], [2.0, 18.1]]);
for (at = [[2.0, 18.1], [4.6, 18.1], [-6.6, -15.0], [-9.4, -15.0]]) translate([at[0], at[1], 0]) {
  material("stone") box([-0.35, -0.35, -0.6], [0.35, 0.35, 1.9]);
  material("stone") hull() { box([-0.42, -0.42, 1.9], [0.42, 0.42, 2.0]); box([-0.05, -0.05, 2.3], [0.05, 0.05, 2.35]); }
}

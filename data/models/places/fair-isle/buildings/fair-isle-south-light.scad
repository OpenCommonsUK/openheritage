use <openheritage-1.scad>

// The South Light at Skaddan: the tower, the flat station round its foot, the keepers' two-storey house, the outbuildings,
// the fog signal's drum and the white walls round them. Zero is the middle of the station on OpenStreetMap, and y runs
// north-north-west along it. The tower's 26 m is from the official list. Everything else up is judged from photographs.

WALLS = "white-render";
TRIM = "ochre-limewash";
TOWER = [-3.1, 0];   // the middle of the tower, from its curved side on OpenStreetMap

module sash(wide = 1.0, high = 1.5) opening("flat", wide, high, depth = 0.15, fill = "sash-window", sides = WALLS);
module door(wide = 1.1, high = 2.3, paint = "teal-paint") opening("flat", wide, high, depth = 0.15, fill = paint, sides = WALLS);
// A flat roof behind a low parapet with a painted edge
module flat(a, b, high) {
  material(WALLS) box([a[0], a[1], -1], [b[0], b[1], high]);
  material(TRIM) difference() {
    box([a[0] - 0.06, a[1] - 0.06, high], [b[0] + 0.06, b[1] + 0.06, high + 0.14]);
    box([a[0] + 0.3, a[1] + 0.3, high - 0.1], [b[0] - 0.3, b[1] - 0.3, high + 0.3]);
  }
}

// The station: one tall storey with a flat roof, and a lower piece at its south end
openings() {
  union() { flat([-3.1, -8.8], [6.1, 8.7], 4.3); flat([0.1, -13.0], [6.1, -8.75], 3.2); flat([0.1, 8.65], [6.1, 13.0], 3.6); }
  for (y = [-7.4, -5.7, -3.8, -2.1, 2.1, 3.8, 5.7, 7.4]) stand([6.1, -8.8], [6.1, 8.7]) translate([y + 8.8, 0, 1.2]) sash();
  stand([6.1, -8.8], [6.1, 8.7]) translate([8.8, 0, 0]) opening("segmental", 1.3, 2.6, depth = 0.2, fill = "teal-paint", sides = WALLS);
  for (x = [1.6, 4.4]) stand([0.1, -13.0], [6.1, -13.0]) translate([x - 0.1, 0, 0.9]) sash(0.9, 1.3);
  for (y = [-6.8, 6.0]) stand([-3.1, 8.7], [-3.1, -8.8]) translate([8.7 - y, 0, 1.2]) sash();
}

// The raised wall over the door, with the badge in it
material(WALLS) box([5.7, -1.3, 4.3], [6.1, 1.3, 5.1]);
material(TRIM) { box([5.64, -1.36, 5.1], [6.16, 1.36, 5.26]); translate([6.1, 0, 4.0]) rotate([0, 90, 0]) scale([1.3, 1, 1]) cylinder(r = 0.35, h = 0.08, $fn = 16); }

// The tower, the gallery with its ochre edge, the watch room, the glazed lantern and its black dome
translate([TOWER[0], TOWER[1], 0]) {
  openings() {
    material(WALLS) turned([[3.1, -1], [2.55, 19.6], [2.6, 20.0], [3.0, 20.5]], 32);
    material(WALLS) for (at = [[8.0, 270], [13.0, 180], [17.0, 270]]) rotate(at[1] - 270) translate([0, -3.1 + at[0] * 0.028, at[0]])
      rotate([90, 0, 0]) translate([0, 0, -0.4]) linear_extrude(0.6) square([0.6, 1.1], center = true);
  }
  material(WALLS) for (z = [6.0, 11.0, 15.5]) translate([0, 0, z]) cylinder(r1 = 3.12 - z * 0.028, r2 = 3.11 - z * 0.028, h = 0.18, $fn = 32);
  // Ochre stone round the windows, and the badge high on the south side
  material(TRIM) for (at = [[8.0, 270], [13.0, 180], [17.0, 270]]) rotate(at[1] - 270) translate([0, -3.1 + at[0] * 0.028, at[0]]) {
    for (x = [-0.42, 0.42]) translate([x, 0, 0]) cube([0.22, 0.22, 1.5], center = true);
    for (z = [-0.66, 0.66]) translate([0, 0, z]) cube([1.1, 0.22, 0.22], center = true);
  }
  material("louvres") for (at = [[8.0, 270], [13.0, 180], [17.0, 270]]) rotate(at[1] - 270) translate([0, -2.75 + at[0] * 0.028, at[0]])
    cube([0.7, 0.1, 1.2], center = true);
  material(TRIM) turned([[3.05, 20.5], [3.15, 20.75], [3.15, 21.0]], 32);
  material("black-iron") {
    for (a = [0 : 15 : 345]) rotate(a) translate([3.0, 0, 21.0]) cylinder(r = 0.04, h = 1.0, $fn = 5);
    translate([0, 0, 21.95]) difference() { cylinder(r = 3.05, h = 0.09, $fn = 32); translate([0, 0, -0.1]) cylinder(r = 2.95, h = 0.3, $fn = 32); }
  }
  material(TRIM) turned([[2.2, 21.0], [2.2, 22.4], [2.35, 22.55]], 24);
  material("blue-glass") turned([[1.85, 22.55], [1.85, 24.4]], 16);
  material("black-iron") {
    for (a = [0 : 22.5 : 337.5]) rotate(a) translate([1.85, 0, 22.5]) cylinder(r = 0.05, h = 2.0, $fn = 4);
    turned([[2.05, 24.4], [1.95, 24.7], [1.5, 25.3], [0.8, 25.65], [0.25, 25.75], [0.25, 26.0]], 24);
    translate([0, 0, 25.9]) cylinder(r = 0.04, h = 0.9, $fn = 5);
  }
}

// The keepers' house: two storeys under a pale green roof, its south gable with a porch and an outside stair
openings() {
  house([15.7, -10.0], [26.4, 11.1], 6.2, 8.4, walls = WALLS, roof = "green-lead", along = "y", overhang = 0.2);
  for (y = [-6.6 : 3.4 : 7.0], z = [1.0, 3.9]) {
    stand([15.7, 11.1], [15.7, -10.0]) translate([11.1 - y, 0, z]) sash();
    stand([26.4, -10.0], [26.4, 11.1]) translate([y + 10.0, 0, z]) sash();
  }
  stand([15.7, -10.0], [26.4, -10.0]) translate([2.6, 0, 3.9]) sash();
  stand([15.7, -10.0], [26.4, -10.0]) translate([8.6, 0, 3.9]) sash();
  stand([15.7, -10.0], [26.4, -10.0]) translate([8.9, 0, 0]) door(0.9, 2.2);
}
// A porch on the courtyard side, and a two-storey porch with an outside stair on each gable
openings() {
  flat([14.2, -0.9], [15.75, 2.0], 2.7);
  stand([14.2, 2.0], [14.2, -0.9]) translate([1.45, 0, 0]) door(1.6, 2.3);
}
openings() {
  flat([19.3, 11.0], [22.7, 12.5], 5.2);
  stand([22.7, 12.5], [19.3, 12.5]) translate([1.7, 0, 3.5]) sash(0.9, 1.3);
  stand([22.7, 12.5], [19.3, 12.5]) translate([1.7, 0, 0]) door(0.9, 2.1);
}
openings() {
  union() { flat([19.3, -11.4], [22.7, -9.9], 5.2); flat([15.9, -11.2], [17.6, -9.9], 2.4); }
  stand([19.3, -11.4], [22.7, -11.4]) translate([0.95, 0, 0]) door(0.8, 2.1);
  stand([19.3, -11.4], [22.7, -11.4]) translate([2.45, 0, 0]) door(0.8, 2.1);
  stand([19.3, -11.4], [22.7, -11.4]) translate([1.7, 0, 3.5]) sash(0.9, 1.3);
}
material(WALLS) translate([17.4, -10.6, 0]) rotate([90, 0, 0]) linear_extrude(0.7, center = true)
  polygon([[0, -1], [0, 0.4], [2.0, 2.9], [2.1, -1]]);

// The long outbuilding at the north end, with its teal doors, and the small shed beside it
openings() {
  flat([4.1, 16.7], [20.4, 21.7], 3.4);
  stand([4.1, 16.7], [20.4, 16.7]) translate([4.0, 0, 0]) door(2.8, 2.5);
  stand([4.1, 16.7], [20.4, 16.7]) translate([1.2, 0, 0]) door(0.9, 2.2);
  stand([4.1, 16.7], [20.4, 16.7]) translate([9.6, 0, 0]) door(0.9, 2.2);
  stand([4.1, 16.7], [20.4, 16.7]) translate([7.4, 0, 1.0]) sash(0.8, 1.1);
}
openings() {
  flat([21.4, 16.8], [27.9, 19.0], 2.6);
  stand([21.4, 16.8], [27.9, 16.8]) translate([4.6, 0, 0]) door(1.0, 2.1);
}

// The fog signal: a white drum that widens at the top, with the iron frame on it
translate([-11.6, 0, 0]) {
  material(WALLS) {
    turned([[1.9, -1], [1.9, 3.0]], 6);
    hull() { translate([0, 0, 2.9]) cylinder(r = 1.9, h = 0.1, $fn = 6); translate([0, 0, 4.4]) cylinder(r = 2.4, h = 0.1, $fn = 24); }
    turned([[2.4, 4.45], [2.4, 6.2], [2.5, 6.35]], 24);
  }
  material("black-iron") {
    for (x = [-0.9, 0.9], y = [-0.9, 0.9]) translate([x, y, 6.3]) cylinder(r = 0.09, h = 3.0, $fn = 5);
    for (z = [7.6, 9.2], s = [-0.9, 0.9]) { box([-1.0, s - 0.07, z], [1.0, s + 0.07, z + 0.12]); box([s - 0.07, -1.0, z], [s + 0.07, 1.0, z + 0.12]); }
  }
}

// The whitewashed walls round the two yards, as OpenStreetMap maps them
module run(points, high, thick = 0.65) material(WALLS) for (i = [0 : len(points) - 2])
  hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], -1.2]) cylinder(r = thick / 2, h = high + 1.2, $fn = 6);
run([[6.7, -15.6], [6.2, -16.9], [-8.0, -17.1], [-8.4, -4.0], [-12.7, -3.6], [-14.9, -2.3], [-15.2, 2.1], [-12.0, 3.8], [-8.2, 3.5], [-8.5, 16.4], [4.1, 16.6]], 1.7);
run([[28.0, 16.9], [37.6, 17.1], [37.7, -16.8], [12.8, -17.1], [12.2, -16.6], [12.0, -15.6]], 2.5);

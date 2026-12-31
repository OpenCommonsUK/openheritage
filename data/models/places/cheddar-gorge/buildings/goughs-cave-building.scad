// The buildings at the entrance to Gough's Cave. x runs up the road, y points across it, and the cliff is behind, at -y.
// Lengths are in metres, and zero is the pavement where the terrace meets the tall end.
// Heights and outlines are from the laser survey, measured every metre. Windows are from photographs taken from the north-east
// and the south-west. No open photograph shows the tall end from straight across the road.

use <openheritage-1.scad>

ROOF = 9.4;        // laser survey, for all the upper roofs
FRONT_ROOF = 7.5;  // the glass front of the restaurant, one step lower
TERRACE = 3.9;
UPPER = 5.6;       // the underside of the storey that stands on posts, from its proportions beside the terrace
CREAM = "warm-cream-paint";
CONCRETE = "weathered-concrete";
FRAME = "grey-paint";

// a glazed wall between two points on the ground: `sills` are the heights of its rails, and bays are about `bay` wide
module glazed(from, to, sills, bay = 1.6, frame = FRAME) {
  long = norm(to - from);
  n = max(1, round(long / bay));
  low = sills[0]; high = sills[len(sills) - 1];
  stand(from, to) {
    material("window-glass") translate([0, -0.02, low]) cube([long, 0.06, high - low]);
    material(frame) {
      for (k = [0:n]) translate([k * (long - 0.09) / n, -0.1, low]) cube([0.09, 0.12, high - low]);
      for (z = sills) translate([0, -0.09, min(z, high - 0.08)]) cube([long, 0.11, 0.08]);
    }
  }
}

// a wall-to-wall storey of concrete with glass all along, from `low` to `high`
module storey(from, to, low, high, bay) {
  long = norm(to - from);
  stand(from, to) material(CONCRETE) {
    translate([0, -0.2, high - 0.7]) cube([long, 0.25, 0.62]);
    translate([0, -0.25, low - 0.3]) cube([long, 0.3, 0.4]);
  }
  glazed(from, to, [low + 0.1, low + 1, high - 1.3, high - 0.7], bay);
}

// the tall end, down the road
TALL = [[-22.2, -10.6], [-19.5, -14.4], [-14.5, -14.6], [-12.5, -17], [-4.9, -17], [-4.9, -1.6], [-19.9, -1.2]];
openings() {
  material(CREAM) translate([0, 0, -1]) linear_extrude(ROOF - 0.9) polygon(TALL);
  stand(TALL[6], TALL[0]) translate([4.4, 0, 5]) opening("flat", 3.2, 2.2, fill = "window-glass", sides = CREAM);
  // the road front: its lower half is behind the older shops, so only the upper windows are likely to be there
  stand(TALL[5], TALL[6]) for (x = [3, 7.5, 12]) translate([x, 0, 5]) opening("flat", 2.4, 1.6, fill = "window-glass", sides = CREAM);
}
material("black-boards") for (k = [[5, 6], [6, 0]]) stand(TALL[k[0]], TALL[k[1]]) {
  long = norm(TALL[k[1]] - TALL[k[0]]);
  translate([0, -0.12, ROOF - 1.75]) cube([long, 0.15, 1.75]);
}
material("dark-green-paint") stand([-4.9, -17], [-4.9, -1.6]) translate([0, -0.06, FRONT_ROOF]) cube([15.4, 0.1, ROOF - FRONT_ROOF]);
material("weathered-lead") translate([0, 0, ROOF - 0.05]) linear_extrude(0.12) offset(0.35) polygon(TALL);

// the restaurant's glass front, one step lower, on to the terrace
material("weathered-lead") box([-4.9, -11.4, FRONT_ROOF - 0.15], [-0.7, -1.3, FRONT_ROOF]);
material(CREAM) box([-4.9, -11.2, -1], [-1.1, -1.5, TERRACE]);
material("buff-sandstone") box([-4.9, -11.4, FRONT_ROOF - 0.65], [-0.7, -1.3, FRONT_ROOF - 0.15]);
glazed([-1.1, -11.2], [-1.1, -1.5], [TERRACE, TERRACE + 2.1, FRONT_ROOF - 0.65], 1.3, "white-paint");
glazed([-1.1, -1.5], [-4.9, -1.5], [TERRACE, TERRACE + 2.1, FRONT_ROOF - 0.65], 1.3, "white-paint");

// the cream shops below the terrace
SHOPS = [[-1.2, -11.4], [16.2, -11.4], [16.4, -4.5], [16.1, -0.9], [2.6, -0.9], [-1.2, -1.2]];
openings() {
  material(CREAM) translate([0, 0, -1]) linear_extrude(TERRACE + 1) polygon(SHOPS);
  stand([16.1, -0.9], [2.6, -0.9]) {
    for (x = [2.6, 5, 9.4, 11.8]) translate([x, 0, 1]) casement_window(2.1, 1.35, lights = 3, panes = [1, 1], frame = "white-paint", sides = CREAM);
    translate([7.2, 0, 0.45]) opening("flat", 1.5, 2.1, fill = "glass-wall", sides = CREAM);
  }
  stand([16.4, -4.5], [16.1, -0.9]) translate([1.8, 0, 0.9]) opening("flat", 1.9, 2.15, depth = 0.6, fill = "shadow", sides = "dark-timber");
}
material("dark-green-paint") {
  translate([0, 0, 3.1]) linear_extrude(0.1) polygon([[3, -1], [3, 0.15], [16.5, 0.15], [17.2, -0.9], [17.4, -4.4], [16, -4.4], [16, -1]]);
  stand([16.4, -8], [16.4, -4.5]) translate([0.4, -0.04, 1.3]) cube([1.8, 0.1, 1.5]);  // the map board's frame
}
material("fresh-white-paint") stand([16.4, -8], [16.4, -4.5]) translate([0.5, -0.06, 1.4]) cube([1.6, 0.1, 1.3]);
// the terrace, with flower boxes and a thin rail round it
material("paving") translate([0, 0, TERRACE]) linear_extrude(0.04) polygon(SHOPS);
EDGE = [[16.2, -8.6], [16.3, -4.5], [16, -1.05], [2.6, -1.05], [-0.9, -1.35]];
for (k = [0:3]) stand(EDGE[k + 1], EDGE[k]) {
  long = norm(EDGE[k + 1] - EDGE[k]);
  material("dark-timber") translate([0, -0.05, TERRACE]) cube([long, 0.35, 0.25]);
  material("box-hedge") translate([0.05, 0.02, TERRACE + 0.2]) cube([long - 0.1, 0.22, 0.17]);
}
railings([for (p = EDGE) [p[0], p[1], TERRACE]], 1.1, FRAME, gap = 0.6, post = 1.8, heads = "none");

// the parasols
for (p = [[1.8, -3.2], [4.8, -3.4], [7.8, -3.1], [10.8, -3.4], [13.6, -3.2], [3.2, -6.4], [6.3, -6.2], [9.4, -6.5]]) translate([p[0], p[1], TERRACE]) {
  material(FRAME) cylinder(r = 0.03, h = 2.3, $fn = 6);
  material("maroon-paint") translate([0, 0, 2]) cylinder(r1 = 1.35, r2 = 0.05, h = 0.5, $fn = 8);
}

// the long storey against the cliff, over a dark way through below it
module slabs(from, to) {
  material(CONCRETE) {
    box([from[0], from[1], UPPER - 0.35], [to[0], to[1], UPPER]);
    box([from[0], from[1], ROOF - 0.5], [to[0], to[1], ROOF - 0.05]);
  }
  material("weathered-lead") box([from[0] - 0.05, from[1], ROOF - 0.05], [to[0] + 0.05, to[1] + 0.25, ROOF + 0.05]);
  material("shadow") box([from[0] + 0.2, from[1] + 0.1, UPPER], [to[0] - 0.2, to[1] - 0.5, ROOF - 0.4]);
}
slabs([-4.8, -17], [20.2, -11.5]);
storey([20.2, -11.5], [-0.9, -11.5], UPPER, ROOF, 1.7);
storey([20.2, -17], [20.2, -11.5], UPPER, ROOF, 1.7);
material(CREAM) box([-1, -17, 0], [20, -13.6, UPPER - 0.3]);
stand([20, -13.6], [-1, -13.6]) for (x = [2.5 : 4.4 : 19]) translate([x, 0, TERRACE]) material("window-glass") translate([-1.2, -0.05, 0.3]) cube([2.4, 0.1, 1]);
material(CONCRETE) for (x = [0.5 : 4.8 : 20]) box([x, -12.2, 0], [x + 0.4, -11.7, UPPER]);
material(CONCRETE) box([10.2, -16.4, ROOF], [17.4, -12.6, 10.75]);  // on the roof, with the lift or the tanks

// the ticket office on posts, over the way in to the cave
slabs([21.4, -13.5], [32.7, -8.2]);
storey([32.7, -8.2], [21.4, -8.2], UPPER, ROOF, 1.45);
storey([21.4, -8.2], [21.4, -13.5], UPPER, ROOF, 2.4);
storey([32.7, -13.5], [32.7, -8.2], UPPER, ROOF, 1.8);
material("dark-green-paint") stand([32.7, -8.2], [21.4, -8.2]) translate([10, -0.3, UPPER + 0.1]) cube([1.25, 0.12, ROOF - UPPER - 0.4]);  // the sign
material(CREAM) box([21.8, -13.6, 1], [32.4, -11.4, UPPER - 0.3]);
material(CONCRETE) for (x = [21.9, 25.5, 29.1, 32.1]) box([x, -8.9, 0], [x + 0.35, -8.5, UPPER]);
// the lower roof that joins the two
material(CONCRETE) box([20.2, -16.8, UPPER - 0.3], [21.4, -11.6, 8.6]);

// the winding stair at the end of the ticket office
translate([34, -7.6, 0]) material(CONCRETE) {
  cylinder(r = 0.16, h = UPPER + 1, $fn = 10);
  for (i = [0:11]) rotate(160 - i * 20) translate([0, -0.2, 3.1 + (i + 1) * (UPPER - 3.1) / 12 - 0.1]) cube([1.25, 0.42, 0.1]);
}

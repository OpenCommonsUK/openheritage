use <openheritage-1.scad>

// The bird observatory as it was being rebuilt in 2023, after a fire in 2019: white modules under flat dark roofs, with one
// block of two storeys at the west end. Zero is the middle of the old building's outline on OpenStreetMap, which the new
// one is taken to stand on, and x runs east-south-east. All of its sizes are judged from photographs.

WALLS = "white-render";

module window(wide = 1.0, high = 1.1) opening("flat", wide, high, depth = 0.12, fill = "sash-window", sides = WALLS);
module flat(a, b, high) {
  material(WALLS) box([a[0], a[1], -1.5], [b[0], b[1], high]);
  material("lead") box([a[0] - 0.12, a[1] - 0.12, high], [b[0] + 0.12, b[1] + 0.12, high + 0.25]);
}

openings() {
  flat([-19.6, 4.9], [-8.0, 18.3], 6.0);
  for (x = [-17.6 : 2.4 : -10], z = [1.0, 3.8]) stand([-19.6, 4.9], [-8.0, 4.9]) translate([x + 19.6, 0, z]) window();
}
openings() {
  union() { flat([-8.05, 4.9], [8.65, 18.3], 3.2); flat([8.6, -1.9], [19.7, 21.5], 3.3); }
  for (x = [-6 : 2.6 : 7]) stand([-8, 4.9], [8.6, 4.9]) translate([x + 8, 0, 1.0]) window();
  for (y = [0 : 2.8 : 19]) stand([19.7, -1.9], [19.7, 21.5]) translate([y + 1.9, 0, 1.0]) window();
}
openings() {
  flat([-3.6, -21.5], [11.4, -9.0], 3.4);
  for (x = [-1.5 : 3 : 9]) stand([-3.6, -21.5], [11.4, -21.5]) translate([x + 3.6, 0, 0.9]) window(1.4, 1.4);
}
flat([5.0, -9.05], [11.4, -1.85], 3.2);

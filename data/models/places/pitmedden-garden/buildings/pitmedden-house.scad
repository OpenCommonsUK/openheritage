use <openheritage-1.scad>

// Pitmedden house. Zero is u -108 on the garden's axis, x to the east and y to the north. The outline is OpenStreetMap's, and
// the eaves and ridges are those of the first plain model. Windows, gables and chimneys are by eye
// (commons-133931594, 134292556, 168540037).

EAVES = 4.8;
FOOT = -2.5;            // below the lower ground towards the garden

module window(w = 1.0, h = 1.5) opening("flat", w, h, 0.15, fill = "sash-window", sides = "ashlar", ring = "ashlar", ring_width = 0.14);
// a window on the wall that runs from a to b
module on(a, b, d, z, w = 1.0, h = 1.5) stand(a, b) translate([d, 0, z]) window(w, h);
// the small gable over an upper window, on a wall that faces south
module gablet(x, y) translate([x, y, EAVES - 0.1]) {
  material("ashlar") rotate([90, 0, 0]) translate([0, 0, -0.3]) linear_extrude(0.36) polygon([[-0.8, 0], [0.8, 0], [0.8, 0.2], [0, 0.95], [-0.8, 0.2]]);
}
// stepped edges up both slopes of a gable that faces east
module crow_steps(x, y0, y1, eaves, ridge, n = 7) material("ashlar")
  for (i = [0 : n - 1], s = [0, 1]) let (half = (y1 - y0) / 2, d = half / n, z = eaves + (ridge - eaves) * i / n,
      y = s == 0 ? y0 + d * i : y1 - d * (i + 1))
    box([x - 0.4, y, z - 0.1], [x + 0.06, y + d, z + (ridge - eaves) / n + 0.25]);

// the south range: granite to the west, harled towards the garden
openings() {
  house([-9.5, -14], [0.5, -1], EAVES, 7.8, walls = "granite-rubble", roof = "slate", along = "x", base = FOOT);
  for (d = [2, 5, 8]) on([-9.5, -14], [0.5, -14], d, 3.1);
  on([-9.5, -14], [0.5, -14], 8, 0.5, 0.9, 1.2);
}
openings() {
  house([0.5, -10], [9, -3.6], EAVES, 7.8, walls = "old-plaster", roof = "slate", along = "x", base = FOOT);
  for (d = [1.6, 4.4, 7]) on([0.5, -10], [9, -10], d, 3.1);
  for (d = [4.4, 7]) on([0.5, -10], [9, -10], d, 0.5, 0.9, 1.2);
  on([9, -10], [9, -3.6], 3.2, 0.7, 1.9, 1.7);
}
material("ashlar") translate([9, -6.8, 2.6]) rotate([90, 0, 90]) linear_extrude(0.12) polygon([[-1.2, 0], [1.2, 0], [0, 0.55]]);
openings() {
  house([0.5, -3.6], [8.8, -1], 5.8, 6.7, walls = "old-plaster", roof = "slate", along = "x", base = FOOT);
  for (z = [0.7, 3.5]) on([8.8, -3.6], [8.8, -1], 1.3, z, 1.0, 1.6);
}
for (x = [-7.5, -4.5, -1.5, 2.1, 4.9]) gablet(x, x < 0.5 ? -14 : -10);
gablet(7.5, -10);
crow_steps(9, -10, -3.6, EAVES, 7.8);

// the main range, with ivy towards the garden
openings() {
  house([-9.5, -1], [0.4, 20.5], EAVES, 7.8, walls = "granite-rubble", roof = "slate", along = "y", base = FOOT);
  stand([0.4, -1], [0.4, 10.5]) translate([2, 0, 0]) opening("round", 1.8, 2.3, 0.3, fill = "shadow", ring = "ashlar");
  for (d = [4.5, 9]) on([0.4, -1], [0.4, 10.5], d, 3.0, 1.0, 1.4);
  on([0.4, -1], [0.4, 10.5], 9.5, 0.6, 0.9, 1.3);
}
material("climbing-leaves") difference() {
  box([0.4, 2.8, -0.5], [0.52, 10.5, 3.9]);
  box([0, 7.4, 2.9], [1, 8.8, 4.5]);
  box([0, 7.9, 0.5], [1, 9.1, 2]);
}
// the north wing and the lower end beyond it
openings() {
  house([-9.5, 10.5], [7.9, 20.5], 4.7, 7.1, walls = "granite", roof = "slate", along = "x", base = FOOT);
  for (z = [0.7, 3.0]) on([7.9, 10.5], [7.9, 20.5], 5, z, 1.0, 1.4);
}
material("climbing-leaves") box([3, 10.38, 0], [7.9, 10.5, 3.4]);
openings() {
  house([-9.6, 20.4], [-4.1, 34], EAVES, 6.5, walls = "granite-rubble", roof = "slate", along = "y", base = FOOT);
  for (d = [3, 7, 11]) on([-4.1, 20.4], [-4.1, 34], d, 1.0, 0.9, 1.3);
}

// chimneys
module stack(x, y, z, size) translate([x, y, z]) chimney(size, 1.5 + 0.5, "granite-rubble", 2);
stack(8.55, -6.8, 7.2, [0.6, 1.1]);
stack(-9.0, -7.5, 7.2, [0.6, 1.2]);
stack(0.5, -7.3, 7.3, [0.7, 1.2]);
stack(-4.55, 20, 7.3, [1.3, 0.7]);
stack(7.45, 15.5, 6.5, [0.6, 1.2]);

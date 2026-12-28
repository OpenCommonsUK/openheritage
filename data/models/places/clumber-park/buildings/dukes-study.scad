use <openheritage-1.scad>

// The stone bow at the end of the café. Position and height are from the laser survey. The bow faces minus y.
RADIUS = 2.9;
TOP = 4.7;                 // of the wall
FACES = 5;                 // three with tall windows, and a plain one at each end
CORNERS = [for (i = [0 : FACES]) RADIUS * [cos(-176.4 + 172.8 * i / FACES), sin(-176.4 + 172.8 * i / FACES)]];
FACE = norm(CORNERS[1] - CORNERS[0]);

// Bands of stone that go round the bow: how far each stands out, where it starts and where it ends.
BANDS = [[0.38, -0.8, 0.16], [0.32, 3.5, 3.75], [0.24, 3.74, 4.36], [0.36, 4.35, 4.45], [0.5, 4.44, 4.62], [0.2, 4.61, 5.36], [0.3, 5.35, 5.5]];

openings() {
  material("ashlar") translate([0, 0, -0.8]) linear_extrude(TOP + 0.8) polygon(CORNERS);
  for (i = [1 : 3]) stand(CORNERS[i], CORNERS[i + 1]) translate([FACE / 2, 0, 0.25])
    opening("flat", 1.02, 2.75, depth = 0.28, fill = "sash-window", ring = "cream-paint", ring_width = 0.13, proud = 0.04);
  for (i = [0, 4]) stand(CORNERS[i], CORNERS[i + 1]) translate([FACE / 2, 0, 1.1])
    opening("round", 0.7, 1.65, depth = 0.25, fill = "steetley-stone", sill = "ashlar");
}
material("ashlar") {
  for (band = BANDS) translate([0, 0, band[1]]) cylinder(r = RADIUS + band[0], h = band[2] - band[1], $fn = 48);
  for (corner = CORNERS) translate(corner * (1 + 0.17 / RADIUS))
    turned([[0.24, -0.5], [0.24, 0.35], [0.19, 0.4], [0.15, 3.3], [0.24, 3.52]], sides = 16);
  // Bosses of the carved garland, simplified.
  for (i = [0 : 8]) rotate(-162 + 18 * i) translate([RADIUS + 0.24, 0, 3.98]) dome(0.17, 0.16, sides = 10, rings = 3);
}

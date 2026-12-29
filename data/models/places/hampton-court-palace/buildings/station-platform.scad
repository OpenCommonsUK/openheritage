use <openheritage-1.scad>

// The platform and the tracks of Hampton Court station, and the bridge that carries them over the river.
//
// Metres. x runs east and y runs north along the platform, as in hampton-court-station.scad. The platform's edges, the height of
// everything and the ends of the bridge are measured from the laser survey of 2017. The tracks are from OpenStreetMap. The
// bridge's girders and piers are a guess.

RAILS = -0.42;        // the top of the stones between the platforms
FLOOR = 0.65;         // the top of the platform
STREAM = -4.2;        // the bed that the bridge stands on

// The tracks each side of the platform: [x, y], from the buffers to the south
WEST = [[6.75, -20], [6.85, -30], [8.6, -117.5], [9.6, -157.3], [11.2, -222]];
EAST = [[18, -20], [18, -28], [18.1, -117], [18.4, -157], [20.1, -222]];

// The platform, which narrows to the south, with a white line along its edges
material("concrete") hull() {
  box([9.4, -28.2, -0.8], [16.7, -27.7, FLOOR - 0.02]);
  box([13.6, -222, -0.8], [18, -221.6, FLOOR - 0.02]);
}
material("tarmac") hull() {
  box([9.3, -28.2, FLOOR - 0.1], [16.8, -27.7, FLOOR]);
  box([13.5, -222, FLOOR - 0.1], [18.1, -221.6, FLOOR]);
}
// Along both edges, pale slabs, and then a strip of yellow studs to warn people who can't see
module along_edges(from, to, up) for (s = [-1, 1]) let (n = s < 0 ? 9.3 : 16.8, f = s < 0 ? 13.5 : 18.1) {
  hull() for (e = [[n, -28.2], [f, -222]]) box([min(e[0] - s * from, e[0] - s * to), e[1], FLOOR - 0.05], [max(e[0] - s * from, e[0] - s * to), e[1] + 0.3, FLOOR + up]);
  box([min(n - s * from, n - s * to), -28.2, FLOOR - 0.05], [max(n - s * from, n - s * to), 24, FLOOR + up]);
}
material("paving") along_edges(0, 0.85, 0.01);
material("golden-stone") along_edges(0.85, 1.3, 0.02);
// The part under the roof, where the platform meets the booking hall
material("concrete") box([9.4, -28.2, -0.8], [16.7, 24, FLOOR - 0.02]);
material("tarmac") box([9.3, -28.2, FLOOR - 0.1], [16.8, 24, FLOOR]);
// The old platform on the other side of the western track, with a low shelter on it
material("tarmac") box([-2.6, -96, -0.5], [3.4, -5.8, 0.5]);
material("old-brick") box([3.4, -96, -1], [3.75, -28, 0.42]);
material("paving") box([3, -96, 0.3], [3.8, -28, 0.53]);
material("lead") box([-1.6, -58, 2.5], [1.4, -36, 2.62]);
material("cream-paint") for (y = [-57.5 : 4.2 : -36], x = [-1.4, 1.2]) box([x - 0.05, y, 0.4], [x + 0.05, y + 0.1, 2.5]);
// Lamps
material("cladding") for (p = [[11.6, -44], [12.4, -66], [13.2, -88], [-1.9, -70], [-1.9, -90]]) translate([p[0], p[1], 0.4]) {
  cylinder(r1 = 0.07, r2 = 0.045, h = 5, $fn = 6);
  box([-0.75, -0.06, 4.95], [0.75, 0.06, 5.05]);
}
material("white-paint") for (x = [9.65, 16.45]) box([x - 0.05, -28.1, FLOOR - 0.05], [x + 0.05, -20.4, FLOOR + 0.015]);
material("white-paint") for (line = [[9.65, 13.85], [16.45, 17.75]]) hull() {
  box([line[0] - 0.05, -28.1, FLOOR - 0.05], [line[0] + 0.05, -27.8, FLOOR + 0.015]);
  box([line[1] - 0.05, -221.9, FLOOR - 0.05], [line[1] + 0.05, -221.7, FLOOR + 0.015]);
}

for (line = [WEST, EAST]) for (i = [0 : len(line) - 2]) track(line[i], line[i + 1]);
module track(from, to) stand(from, to) let (long = norm(to - from)) {
  material("dark-rubble") box([0, -1.5, RAILS - 0.5], [long, 1.5, RAILS]);
  material("dark-timber") for (x = [0.6 : 1.3 : long]) box([x, -1.25, RAILS - 0.1], [x + 0.25, 1.25, RAILS + 0.05]);
  material("iron") for (y = [-0.75, 0.75]) box([0, y - 0.04, RAILS], [long, y + 0.04, RAILS + 0.17]);
}

// A buffer at the end of each track
for (x = [WEST[0][0], EAST[0][0]]) {
  material("dark-timber") box([x - 1.3, -19.9, RAILS + 0.7], [x + 1.3, -19.6, RAILS + 1.15]);
  material("iron") for (s = [-0.8, 0.8]) box([x + s - 0.08, -19.7, RAILS - 0.3], [x + s + 0.08, -19.5, RAILS + 1.2]);
}

// The bridge
material("concrete") {
  box([5.3, -152.5, -1.5], [21.6, -119.5, RAILS - 0.12]);
  for (y = [-153.5, -120.5]) box([5.3, y, STREAM], [21.6, y + 1.6, -0.6]);
  for (y = [-141.5, -131.5]) box([5.8, y, STREAM], [21.1, y + 1, -1]);
}
material("cladding") for (x = [5.2, 21.4]) box([x, -152.6, -1.9], [x + 0.25, -119.4, 0.35]);

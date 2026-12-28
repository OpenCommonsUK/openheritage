use <openheritage-1.scad>

// The stone bow at the end of the café. Its plan and the height of its top are from the laser survey, every half metre.
// The rest is drawn from a photograph. The bow faces minus y, and the wall it stands out from is at y = 0.
RADIUS = 4.17;             // of the curve, which is much more than how far it stands out
HALF_WIDTH = 3.5;
TOP = 6.35;                // of the cornice
ROOF = 5.72;               // the flat roof behind it
FACES = 5;                 // each has a window, and an arched panel above it
MIDDLE = sqrt(RADIUS * RADIUS - HALF_WIDTH * HALF_WIDTH);  // of the circle, which is inside the building
HALF_TURN = asin(HALF_WIDTH / RADIUS);
TURNS = [for (i = [0 : FACES]) -90 - HALF_TURN + 2 * HALF_TURN * i / FACES];
CORNERS = [for (turn = TURNS) [RADIUS * cos(turn), MIDDLE + RADIUS * sin(turn)]];
FACE = norm(CORNERS[1] - CORNERS[0]);
WINDOW = [1, 0.3, 3.1];    // width, sill, and height
PANEL = [1.2, 4.05];       // width, and where it starts

// Bands of stone that go round the bow: how far each stands out, where it starts and where it ends.
BANDS = [[0.12, -0.8, 0.14], [0.1, 3.68, 3.8], [0.16, 3.79, 3.92], [0.08, 5.3, 5.4], [0.14, 6.02, 6.12], [0.3, 6.11, 6.26], [0.36, 6.25, TOP]];

module round_the_bow(low, high, out = 0, thick = 0.35) translate([0, 0, low]) linear_extrude(high - low) intersection() {
  translate([0, MIDDLE]) difference() {
    circle(RADIUS + out, $fn = 96);
    circle(RADIUS - thick, $fn = 96);
  }
  translate([-HALF_WIDTH - 0.3, -3]) square([2 * HALF_WIDTH + 0.6, 3.1]);
}
module each_face(faces = [0 : FACES - 1]) for (i = faces) stand(CORNERS[i], CORNERS[i + 1]) translate([FACE / 2, 0, 0]) children();

openings() {
  material("weathered-stone") {
    translate([0, 0, -0.8]) linear_extrude(ROOF + 0.8) polygon(concat(CORNERS, [[HALF_WIDTH, 0.4], [-HALF_WIDTH, 0.4]]));
    round_the_bow(ROOF - 0.01, TOP - 0.05);
  }
  // The brown is blinds, which are down in the photograph.
  each_face() translate([0, 0, WINDOW[1]]) opening("flat", WINDOW[0], WINDOW[2], depth = 0.2, fill = "dark-timber", ring = "white-paint", ring_width = 0.09, proud = 0.02);
  each_face() translate([0, 0, PANEL[1]]) opening("round", PANEL[0], PANEL[0] / 2 + 0.14, depth = 0.12, fill = "weathered-stone", ring = "ashlar", ring_width = 0.17, proud = 0.06, $fn = 32);
}
material("lead") translate([0, 0, ROOF - 0.01]) linear_extrude(0.04) polygon(concat(CORNERS * 0.97, [[HALF_WIDTH, 0.4], [-HALF_WIDTH, 0.4]]));
material("white-paint") {
  each_face() box([-WINDOW[0] / 2, 0.08, 2.05], [WINDOW[0] / 2, 0.22, 2.15]);
  each_face([1]) box([-0.06, 0.08, WINDOW[1]], [0.06, 0.22, 2.1]);  // this one is a pair of glass doors
}
material("ashlar") {
  for (band = BANDS) round_the_bow(band[1], band[2], band[0]);
  each_face() box([-0.09, -0.12, 4.72], [0.09, 0.02, 5.02]);  // keystones
  // Flat pillars at the corners, with a taller base and a moulded top.
  for (i = [0 : FACES]) translate(CORNERS[i]) rotate(TURNS[i] + 90) for (piece = [[0.27, 0.13, -0.6, 1], [0.24, 0.08, 0.99, 3.7], [0.27, 0.13, 3.1, 3.22], [0.28, 0.14, 3.58, 3.7]])
    box([-piece[0], -piece[1], piece[2]], [piece[0], 0.2, piece[3]]);
  // Small blocks under the cornice.
  for (turn = [-HALF_TURN : 2.4 : HALF_TURN]) translate([0, MIDDLE, 0]) rotate(turn) translate([0, -RADIUS, 0]) box([-0.05, -0.23, 6], [0.05, 0, 6.12]);
}

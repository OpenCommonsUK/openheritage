use <openheritage-1.scad>

// The quay at Canna Pier: a concrete deck with two square dolphins, where the ferry lies. x runs east and y north. Zero is 3.6 m
// above the zero of the maps, which is the level of the deck, a little over the survey so that no ground comes through. Its edges are read from the laser survey.

DECK = [[-38, 7], [-25, -2], [-12, -14], [-7, -30.5], [15, -60], [20, -66.5], [28, -66.5], [31, -60], [31, -56], [29, -44], [22, -36], [17, -30], [8, -18.5], [1, -18], [-3, -8], [-12, -1], [-24, 4], [-36, 10]];
NEAR = [[-19, -19.5], [-15, -26], [-9, -21.5], [-12, -14]];     // the dolphin nearer the sheds
FAR = [[-31.5, -8], [-27, -13], [-20.5, -8], [-25, -2]];
FACES = [[DECK[3], DECK[4], 11], [DECK[4], DECK[5], 3], [DECK[5], DECK[6], 3], [NEAR[0], NEAR[1], 2], [NEAR[1], NEAR[2], 2], [FAR[0], FAR[1], 2], [FAR[1], FAR[2], 2]];

material("concrete") {
  translate([0, 0, -1.8]) linear_extrude(1.8) polygon(DECK);
  for (each_one = [NEAR, FAR]) translate([0, 0, -1.8]) linear_extrude(2.02) polygon(each_one);
}
// Weed grows as high as the tide reaches
material("wet-rock") {
  translate([0, 0, -5.6]) linear_extrude(3.8) polygon(DECK);
  for (each_one = [NEAR, FAR]) translate([0, 0, -5.6]) linear_extrude(3.8) polygon(each_one);
}
// Dark fenders along the faces that boats lie against, a little higher than the deck, with white rails between them
for (face = FACES) {
  a = face[0]; b = face[1]; n = face[2]; long = norm(b - a);
  translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) {
    material("black-iron") for (i = [0 : n - 1]) translate([0.5 + i * (long - 1) / (n - 1), 0, 0]) { box([-0.25, -0.55, -4.8], [0.25, 0, 0.75]); for (z = [-0.5, -2.6]) box([-0.4, -0.35, z - 0.35], [0.4, 0.02, z + 0.35]); }
  }
}
for (face = [[NEAR[0], NEAR[1]], [NEAR[1], NEAR[2]], [FAR[0], FAR[1]], [FAR[1], FAR[2]], [DECK[1], DECK[2]], [DECK[6], DECK[7]], [DECK[7], DECK[8]], [DECK[8], DECK[9]]]) {
  a = face[0]; b = face[1]; n = ceil(norm(b - a) / 1.8);
  material("white-paint") {
    for (z = [0.55, 1.05]) bar([a[0], a[1], z], [b[0], b[1], z], 0.05);
    for (i = [0 : n]) let (p = a + (b - a) * i / n) box([p[0] - 0.03, p[1] - 0.03, 0], [p[0] + 0.03, p[1] + 0.03, 1.08]);
  }
}
// The slipway beside it, 17 m wide, whose corners and slope are from the survey, and the big stones between the two
SLIP = [[-56, -3, -0.38], [-42.7, 7.3, -0.42], [-31, -6.2, -2.68], [-43, -16, -2.72], [-28.1, -9.5, -3.3], [-40.1, -19.3, -3.3]];
material("concrete") for (ends = [[0, 1, 2, 3], [3, 2, 4, 5]]) hull() for (i = ends) translate(SLIP[i]) translate([0, 0, -1.2]) cylinder(d = 0.05, h = 1.2, $fn = 4);
for (i = [0 : 24], k = [0 : 4]) let (n = i * 5 + k, r = rands(0, 1, 6, n + 7))
  material(r[5] < 0.45 ? "dark-rock" : r[5] < 0.8 ? "bare-rock" : "brown-sandstone") translate([-43 + i * 0.5 + k * 0.5 + r[0] - 0.5, 5.6 - i * 0.57 + k * 0.45 + r[1] * 0.5, -1.4 - i * 0.07 + k * 0.32]) rotate(r[2] * 360) rotate([r[3] * 70 - 35, 20, 0])
    rough_stone([0.7 + r[4] * 1.0, 0.6 + r[1] * 0.7, 0.45 + r[2] * 0.5], n + 1, taper = 0.25 + r[0] * 0.3, sunk = 0.25);

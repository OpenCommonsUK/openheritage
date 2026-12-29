use <openheritage-1.scad>
// The walls that are left of a house round three sides of a small court. x is roughly south-east, towards the street, and y
// north-east. Heights are above 50 m. The walls and the heights they reach are from the laser survey, and the openings along
// the street from commons-156911493.

// A broken wall between two points: its thickness, how deep it starts, and the heights of its top along the way
module ruin(from, to, thick, base, tops) {
  long = norm(to - from);
  n = len(tops) - 1;
  stand(from, to) slab(thick) polygon(concat([[0, base]], [for (i = [0 : n]) [i * long / n, tops[i]]], [[long, base]]));
}
// Each opening is its place along the wall, sill, width, height and depth. The shallow ones are blocked up.
HIGH = [[3.6, 5.3, 1.1, 1.5, 2], [6.1, 5.2, 0.6, 1.1, 2], [3.1, 2.6, 1.2, 1.6, 0.2], [5.4, 1.5, 0.85, 1.7, 2], [3.2, -0.7, 1.2, 0.9, 2], [5.8, -1.5, 1.4, 2.2, 2]];
STAIR = [[1.8, 5.1, 0.75, 1.5], [1.8, 1.6, 0.75, 1.4]];
LOW = [[3.4, 2.4, 0.6, 1.3, 2], [5.2, 2.5, 0.5, 1.2, 2], [3.6, -0.9, 0.8, 1.7, 0.15], [6.4, -0.9, 1.2, 1.7, 0.15]];
module street(y) stand([8.6, y], [8.6, y + 1]) children();
module frames(list) for (o = list) translate([o[0], 0, o[1]]) slab(0.2, 0.04) difference() {
  translate([0, -0.22]) arch("flat", o[2] + 0.44, o[3] + 0.44);
  arch("flat", o[2], o[3]);
}
material("mixed-stone") {
  street(-12) frames(HIGH);
  street(-2) frames(LOW);
  stand([11.3, -5.3], [11.3, -1.9]) {
    frames(STAIR);
    for (s = [0, 1]) for (i = [0 : 19]) translate([s * 3.4, 0, -2.4 + i * 0.49]) box([s == 0 ? -0.05 : -0.3 - (i % 2) * 0.2, -0.05, 0], [s == 0 ? 0.3 + (i % 2) * 0.2 : 0.05, 0.4, 0.45]);
    box([-0.1, -0.12, 7.4], [3.5, 0.4, 7.6]);
  }
}
// Pale blocks fill the windows that were closed up
material("darkened-stone") {
  street(-12) translate([HIGH[2][0], 0.12, HIGH[2][1]]) slab(0.12) arch("flat", HIGH[2][2], HIGH[2][3]);
  street(-2) for (o = [LOW[2], LOW[3]]) translate([o[0], 0.09, o[1]]) slab(0.12) arch("flat", o[2], o[3]);
  stand([11.3, -5.3], [11.3, -1.9]) for (o = STAIR) translate([o[0], 0.07, o[1]]) slab(0.12) arch("flat", o[2], o[3]);
}
// The paved way in front, as high as in the laser survey
module way(a, b, za, zb, out) hull() {
  box([8.5, a, -4.4], [8.6 + out, a + 0.05, za]);
  box([8.5, b - 0.05, -4.4], [8.6 + out, b, zb]);
}
material("paving") {
  way(-13.5, -11.95, -1, -1.1, 7.5);
  way(-11.95, -9.6, -1.1, -1.15, 7.5);
  way(-9.6, -5.3, -1.15, -1.55, 4.6);
  way(-5.3, -1.9, -1.55, -2.1, 4.6);
  way(-1.9, 8, -2.1, -3.1, 4.6);
}
material("black-iron") street(-12) for (o = [HIGH[4], HIGH[5]]) for (i = [1 : floor(o[2] / 0.15) - 1]) box([o[0] - o[2] / 2 + i * 0.15 - 0.012, 0.3, o[1]], [o[0] - o[2] / 2 + i * 0.15 + 0.012, 0.33, o[1] + o[3]]);
material("brown-rubble") {
  // Along the back, against higher ground
  ruin([-5, 8.5], [-5, -5.6], 0.8, -4.4, [4.7, 6.2, 5.2, 6, 3.8, 3.5, 2.8, 3.9, 2.9, 3.6, 2.8, 3.6, 4.1, 3.1]);
  // The north-east side
  ruin([8.2, 7.9], [-5, 7.9], 0.8, -4.4, [4.4, 4.5, 4.2, 4.6, 3.4, 5.5, 5.7, 5.5, 5.4, 5.3, 6.3]);
  // Along the street: a high part, a square stair tower, and a lower part with a corbelled corner
  difference() {
    ruin([8.6, -12], [8.6, -4], 0.8, -4.4, [6.9, 7.3, 7.1, 7.4, 7.2, 7.4, 7.3, 7.4]);
    street(-12) for (o = HIGH) translate([o[0], 0, o[1]]) slab(o[4], 1) arch("flat", o[2], o[3]);
  }
  difference() {
    ruin([8.6, -2], [8.6, 7.9], 0.8, -4.4, [4.7, 4.5, 4.6, 4.5, 4.4, 4.4, 4.3, 4.4]);
    street(-2) for (o = LOW) translate([o[0], 0, o[1]]) slab(o[4], 1) arch("flat", o[2], o[3]);
  }
  translate([8.5, 7.7, 0]) turned([[0.2, 3.3], [0.6, 3.9], [0.6, 4.6], [0, 4.7]], 16);
  difference() {
    box([7.8, -5.3, -4.4], [11.3, -1.9, 7.5]);
    box([8.6, -4.6, 5], [10.6, -2.6, 9]);
    stand([11.3, -5.3], [11.3, -1.9]) for (o = STAIR) translate([o[0], 0, o[1]]) slab(0.12, 1) arch("flat", o[2], o[3]);
  }
  // Across the court, and the south-west side
  ruin([3.4, -6.4], [3.4, 6.4], 0.8, -4.4, [7.7, 5.4, 7, 4.4, 2.1, 2.4, 1.2, 1.4, 1.5, 1.4, 2, 1.6, 1.9]);
  ruin([-4.2, 1.2], [2.6, 1.2], 0.7, -4.4, [2.8, 1.6, 1.4, 1.5, 1.7, 1.8]);
  ruin([-0.6, -6], [3.4, -6], 0.8, -4.4, [0.8, 5.5, 7.1, 6.8, 7.7]);
  ruin([0.4, -3], [0.4, -6], 0.7, -4.4, [0.7, 3, 3.7, 0.8]);
  ruin([3.4, -7], [8.2, -7], 0.8, -4.4, [4, 1.9, 2, 1.9, 1.9, 7.3]);
}
// The ground of the court behind the wall along the street, which is higher than the way in front
material("rough-turf") {
  box([3.5, -11.9, -4.4], [7.7, -9.8, 1.4]);
  box([3.5, -9.8, -4.4], [7.7, -7.6, -0.1]);
  box([3.5, -7.6, -4.4], [7.7, -4.1, -0.8]);
}

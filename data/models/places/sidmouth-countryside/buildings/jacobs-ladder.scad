use <openheritage-1.scad>

// Jacob's Ladder, Sidmouth.
//
// Metres. x is east, y is north and z is up. Zero is the top of the cliff beside the clock tower.
// The landings are where the laser survey of 2022 has them. Everything finer is from photographs.

TOP = [-3.2, -0.3, -0.5];
HIGH_LANDING = [-9.6, -2.0, -4.4];
LOW_LANDING = [-12.6, 4.4, -8.9];
FOOT = [-17.0, 3.4, -11.7];
WIDTH = 1.3;        // guess, from people on the stairs
RAIL = 1.05;        // height of the handrail
STEPS = [18, 22, 13];  // 53 in all, shared out by height
POST = 0.16;

function across(a, b) = let (d = [b.x - a.x, b.y - a.y, 0]) [-d.y, d.x, 0] / norm(d);

// One flight from its top to its bottom, with a step at each tread, a board at each side and two rails above it.
module flight(a, b, steps) {
  side = across(a, b) * WIDTH / 2;
  turn = atan2(b.y - a.y, b.x - a.x);
  run = norm([b.x - a.x, b.y - a.y]);
  for (i = [1 : steps]) translate(a + (b - a) * (i - 0.5) / steps) rotate(turn)
    box([-run / steps / 2 - 0.02, -WIDTH / 2, -0.05], [run / steps / 2 + 0.02, WIDTH / 2, 0]);
  for (s = [-1, 1]) {
    for (h = [-0.12, 0.02]) bar(a + s * side + [0, 0, h], b + s * side + [0, 0, h], 0.14);
    for (h = [0.55, RAIL]) bar(a + s * side + [0, 0, h], b + s * side + [0, 0, h], 0.09);
    n = ceil(run / 1.4);
    for (i = [0 : n]) let (q = a + (b - a) * i / n + s * side) bar(q - [0, 0, 0.15], q + [0, 0, RAIL], 0.1);
  }
}

// A square landing with its rails. `open` are the sides without one: 0 is east, 1 north, 2 west and 3 south.
module landing(at, half, open) translate(at) {
  box([-half, -half, -0.12], [half, half, 0]);
  corners = [[half, -half], [half, half], [-half, half], [-half, -half]];
  for (i = [0 : 3]) if (len(search(i, open)) == 0) for (h = [0.55, RAIL]) {
    a = corners[i];
    b = corners[(i + 1) % 4];
    bar([a.x, a.y, h], [b.x, b.y, h], 0.09);
  }
}

// Legs from the ground to above the landing, with crossed braces between them in two storeys.
module frame(at, half, foot, storeys) {
  corners = [[half, -half], [half, half], [-half, half], [-half, -half]];
  for (c = corners) box([at.x + c.x - POST / 2, at.y + c.y - POST / 2, foot - 0.6], [at.x + c.x + POST / 2, at.y + c.y + POST / 2, at.z + RAIL + 0.1]);
  tall = (at.z - 0.2 - foot) / storeys;
  for (i = [0 : 3], k = [0 : storeys - 1]) {
    a = [at.x + corners[i].x, at.y + corners[i].y, foot + 0.3 + k * tall];
    b = [at.x + corners[(i + 1) % 4].x, at.y + corners[(i + 1) % 4].y, foot + 0.3 + k * tall];
    up = [0, 0, tall - 0.3];
    bar(a, b + up, 0.1);
    bar(b, a + up, 0.1);
    bar(a + up, b + up, 0.12);
  }
}

material("white-paint") {
  flight(TOP, HIGH_LANDING + [0.8, 0.3, 0], STEPS[0]);
  flight(HIGH_LANDING + [-0.3, 0.8, 0], LOW_LANDING + [0.3, -0.7, 0], STEPS[1]);
  flight(LOW_LANDING + [-0.7, -0.1, 0], FOOT, STEPS[2]);
  landing(HIGH_LANDING, 0.9, [0, 1]);
  landing(LOW_LANDING, 0.75, [2, 3]);
  frame(HIGH_LANDING, 0.9, -11.8, 2);
  frame(LOW_LANDING, 0.75, -11.8, 1);
}

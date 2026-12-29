// The Hive. Lengths are in metres, and zero is 6.6 m above sea level, the floor under it.
// The laser surveys of 2018 and 2021 give the outside, 14.4 m wide and 17 m high. The layers and the round room inside are
// drawn from photographs.

use <openheritage-1.scad>

SEA = 6.6;
HALF = 7.2;
BOTTOM = 3.2;
TOP = 23.6 - SEA;
LAYERS = 24;
SPACE = 1.6;       // between one rod and the next
ROD = 0.07;
ROOM = 4.9;        // radius of the round room
ROOM_AT = 7.6;     // height of its middle

// A rod from one side to the other, with a gap where it would cross the room
module rod(across, z) {
  r2 = ROOM * ROOM - pow((z - ROOM_AT) * 0.8, 2) - across * across;
  gap = r2 > 0 ? sqrt(r2) : 0;
  if (gap == 0) box([-HALF, across - ROD, z - ROD], [HALF, across + ROD, z + ROD]);
  else for (s = [0, 180]) rotate(s) translate([0, s == 0 ? across : -across, 0]) box([gap, -ROD, z - ROD], [HALF, ROD, z + ROD]);
}
step = (TOP - BOTTOM) / LAYERS;
material("cladding") {
  for (i = [0 : LAYERS]) let (z = BOTTOM + i * step, shift = (i % 4 < 2) ? 0 : SPACE / 2) rotate(i % 2 * 90)
    for (across = [-HALF + shift : SPACE : HALF]) rod(across, z);
  // Upright pieces that join the layers
  for (x = [-HALF : SPACE : HALF], y = [-HALF : SPACE : HALF]) if (max(abs(x), abs(y)) > HALF - 0.1)
    box([x - ROD, y - ROD, BOTTOM], [x + ROD, y + ROD, TOP]);
  for (i = [0 : 17]) rotate(i * 20) translate([5.3, 0, -0.4]) cylinder(d = 0.16, h = BOTTOM + 0.5, $fn = 8);
}

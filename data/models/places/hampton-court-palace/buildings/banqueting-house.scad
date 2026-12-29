use <openheritage-1.scad>

// William III's Banqueting House, beside the Thames at Hampton Court Palace.
//
// Metres. y runs away from the river, towards the Pond Garden, and x runs along the river, downstream. Zero is the terrace on the
// river side; the garden behind is almost two metres higher. The plan, parapet and roof are measured from the laser survey of
// 2017. The windows, doorway, cornice and chimneys follow photographs. The side facing downstream is taken to match the other.

BRICK = "old-brick";
DRESSING = "brick";     // the redder brick round the windows and up the corners
STONE = "cream-paint";
WEST = -4.5; EAST = 6.8; RIVER = -5.6; GARDEN = 9.6;
ROOF = 7.6;
PARAPET = 8.75;
CORNICE = 6.65;

corners = [[WEST, RIVER], [EAST, RIVER], [EAST, GARDEN], [WEST, GARDEN]];

openings() {
  union() {
    material(BRICK) box([WEST, RIVER, -0.5], [EAST, GARDEN, ROOF]);
    material(DRESSING) for (c = corners) translate([c[0], c[1], -0.5]) for (z = [0 : 13]) let (r = z % 2 == 0 ? 0.62 : 0.4)
      intersection() {
        box([-r, -r, z * 0.51], [r, r, z * 0.51 + 0.511]);
        translate(-[c[0], c[1], 0]) box([WEST - 0.015, RIVER - 0.015, 0], [EAST + 0.015, GARDEN + 0.015, 9]);
      }
  }
  // Above, tall sashes. Three face the river and four each side, in pairs.
  stand([WEST, RIVER], [EAST, RIVER]) for (x = [2.1, 5.65, 9.2]) translate([x, 0, 2.95]) tall();
  stand([WEST, GARDEN], [WEST, RIVER]) sides_of_four();
  stand([EAST, RIVER], [EAST, GARDEN]) sides_of_four();
  // Below, on the river side, three small square windows and a door
  stand([WEST, RIVER], [EAST, RIVER]) for (x = [2.1, 4.9, 7.7]) translate([x, 0, 1.05])
    opening("segmental", 0.85, 1.05, 0.08, "sash-window", DRESSING, DRESSING, 0.25, 0.01, rise = 0.1);
  stand([WEST, RIVER], [EAST, RIVER]) translate([9.9, 0, 0]) opening("segmental", 1.05, 2.15, 0.12, "door", "white-paint", "white-paint", 0.12, 0.03, rise = 0.12);
  // The garden front: a tall window each side of the doorway
  stand([EAST, GARDEN], [WEST, GARDEN]) {
    for (x = [2.1, 9.2]) translate([x, 0, 2.95]) tall();
    translate([5.65, 0, 1.95]) opening("flat", 1.35, 2.75, 0.2, "dark-timber", "ashlar");
  }
}
module sides_of_four() for (y = [2, 5.6, 9.6, 13.2]) translate([y, 0, 2.95]) tall();
module tall() opening("flat", 1.35, 3, 0.07, "sash-window", "white-paint", DRESSING, 0.32, 0.01);

// The doorway to the garden, with a broken pediment round a bust
stand([EAST, GARDEN], [WEST, GARDEN]) translate([5.65, 0, 1.95]) {
  material("ashlar") {
    slab(0.1, 0.2) difference() {
      translate([-1.05, 0]) square([2.1, 3.15]);
      translate([-0.68, -0.1]) square([1.36, 2.86]);
    }
    box([-1.3, -0.42, 3.15], [1.3, 0.05, 3.35]);
    for (s = [-1, 1]) slab(0.05, 0.4) polygon([[s * 1.3, 3.34], [s * 1.3, 3.5], [s * 0.4, 4.05], [s * 0.4, 3.85]]);
  }
  material("dark-timber") translate([0, -0.15, 3.35]) turned([[0.16, 0], [0.09, 0.12], [0.24, 0.28], [0.1, 0.42], [0.15, 0.58], [0.02, 0.75]], 8);
}

for (i = [0 : 3]) stand(corners[i], corners[(i + 1) % 4]) material(STONE) let (long = norm(corners[(i + 1) % 4] - corners[i])) {
  box([-0.12, -0.12, CORNICE - 0.2], [long + 0.12, 0.05, CORNICE - 0.04]);
  box([-0.2, -0.2, CORNICE - 0.05], [long + 0.2, 0.05, CORNICE + 0.12]);
}
for (i = [0 : 3]) merlons(corners[i], corners[(i + 1) % 4]);
module merlons(from, to) {
  long = norm(to - from);
  n = round((long - 1.15) / 1.95);
  step = (long - 1.15) / n;
  stand(from, to) {
    material(BRICK) slab(0.4) polygon([[0, ROOF - 0.2], [long, ROOF - 0.2], each [for (i = [n : -1 : 0]) let (a = i * step) each concat(
      [[a + 1.15, PARAPET]], [[a, PARAPET]], i > 0 ? [[a, PARAPET - 0.75], [a - step + 1.15, PARAPET - 0.75]] : [])]]);
    material("weathered-stone") for (i = [0 : n]) box([i * step - 0.05, -0.06, PARAPET - 0.03], [i * step + 1.2, 0.46, PARAPET + 0.09]);
  }
}
// Lead pipes, each with a square head under the cornice
material("lead") for (x = [WEST - 0.1, EAST + 0.1]) for (y = [2.2, -1.8]) translate([x, y, 0]) {
  translate([0, 0, 0]) cylinder(r = 0.07, h = 6.1, $fn = 8);
  translate([0, 0, 5.9]) box([-0.16, -0.2, 0], [0.16, 0.2, 0.5]);
}

house([WEST + 1.3, -4.4], [EAST - 1.2, 1], 7.6, 8.85, "lead", "lead", hip = 2.7);
house([WEST + 1.3, 3.6], [EAST - 1.2, 8.6], 7.6, 8.85, "lead", "lead", hip = 2.5);
material("lead") box([WEST + 0.3, RIVER + 0.3, ROOF - 0.1], [EAST - 0.3, GARDEN - 0.3, ROOF + 0.06]);
material(DRESSING) for (x = [0.1, 2.1]) {      // two tall chimneys, side by side
  box([x - 0.45, 1.3, 7], [x + 0.45, 2.4, 11.9]);
  for (k = [0 : 2]) box([x - 0.45 - 0.05 * (k + 1), 1.3 - 0.07 * (k + 1), 11.35 + k * 0.17], [x + 0.45 + 0.05 * (k + 1), 2.4 + 0.07 * (k + 1), 11.53 + k * 0.17]);
}
material("lead") box([2.3, 3.3, 7.5], [4.75, 6.2, 9.4]);      // a lead box over the stairs
material("white-paint") translate([1, -1.5, 8]) cylinder(r1 = 0.06, r2 = 0.03, h = 6.5, $fn = 6);      // a flagpole
material(BRICK) {
  box([EAST - 0.2, 4.5, -0.5], [14.5, 9.3, 3.3]);            // the low wing downstream
  box([-10.4, -3.8, -0.5], [WEST + 0.2, -0.5, 2.7]);         // the low wing upstream
}
// The door in the garden wall, the ivy on it, and the door of the upstream wing
stand([-18, -2.93], [-10.4, -3.42]) {
  material("hedge") slab(0.1, 0.14) polygon([[3.1, 0], [7.5, 0], [7.6, 2.4], [6, 2.75], [4.4, 2.55], [3.2, 2.7]]);
  garden_door(1.9, 1.05);
  material("hedge") slab(0.1, 0.12) polygon([[-3, 0], [1.1, 0], [1.2, 2.3], [0.2, 2.5], [-1.2, 2.2], [-2.6, 2.4]]);
}
stand([-10.4, -3.8], [WEST, -3.8]) garden_door(5.1, 0.85);
module garden_door(x, wide) {
  material("white-paint") slab(0.02, 0.05) translate([x - wide / 2 - 0.09, 0]) square([wide + 0.18, 2.2]);
  material("green-paint") slab(0.02, 0.07) translate([x - wide / 2, 0]) square([wide, 2.1]);
}
material("lead") {
  box([EAST, 4.4, 3.25], [14.6, 9.4, 3.45]);
  box([-10.5, -3.9, 2.65], [WEST, -0.4, 2.85]);
}

use <openheritage-1.scad>

// The Lower Orangery at Hampton Court Palace, built for Queen Anne: one long, low storey of tall windows facing south.
//
// Metres. x runs east and y north. Zero is the terrace in front. The plan and the roof are measured from the laser survey of
// 2017. The number of openings is from the Royal Commission's account of 1937. The windows, set back between brick piers, follow a
// photograph, and which of them are doors is an estimate.

BRICK = "brick";
STONE = "ashlar";
HALF = [27.75, 3.9];    // half the length and half the depth
EAVES = 6.2;
RIDGE = 8.3;
OPENINGS = 21;
DOORS = [3, 10, 17];    // which of them are doors, counted from 0 in the west
PIER = 1.05;
SET_BACK = 0.38;

step = 2 * HALF[0] / OPENINGS;
openings() {
  house([-HALF[0], -HALF[1] + SET_BACK], HALF, EAVES, RIDGE, BRICK, "slate", hip = 3.9, overhang = 0.45);
  stand([-HALF[0], -HALF[1] + SET_BACK], [HALF[0], -HALF[1] + SET_BACK]) for (i = [0 : OPENINGS - 1]) let (door = len(search(i, DOORS)) > 0)
    translate([(i + 0.5) * step, 0, door ? 0.1 : 0.55]) opening("flat", 1.36, door ? 5.15 : 4.7, 0.05, "sash-window", "white-paint", sill = STONE);
}
material(BRICK) {
  for (i = [0 : OPENINGS]) let (x = -HALF[0] + i * step)
    box([max(-HALF[0], x - PIER / 2), -HALF[1], -0.5], [min(HALF[0], x + PIER / 2), -HALF[1] + SET_BACK + 0.05, EAVES - 0.3]);
  box([-HALF[0], -HALF[1], EAVES - 0.45], [HALF[0], -HALF[1] + SET_BACK + 0.05, EAVES - 0.1]);
  box([-14.2, 3.6, -0.5], [14.8, 6, 8.2]);                 // the taller block against the back wall
}
material("cream-paint") {
  box([-HALF[0] - 0.2, -HALF[1] - 0.2, EAVES - 0.5], [HALF[0] + 0.2, -HALF[1] + 0.1, EAVES - 0.32]);
  box([-HALF[0] - 0.42, -HALF[1] - 0.42, EAVES - 0.33], [HALF[0] + 0.42, -HALF[1] + 0.1, EAVES - 0.06]);
}
// The terrace wall in front, with a rounded stone top, the paved walk above it, and shrubs and small yews along its foot
material("brown-brick") box([-27.2, -18.4, -0.4], [27.2, -18.02, 1.05]);
material("weathered-stone") translate([-27.3, -18.21, 1.02]) rotate([0, 90, 0]) scale([0.75, 1, 1]) rotate(22.5) cylinder(r = 0.29, h = 54.6, $fn = 8);
material("paving") hull() {
  box([-29, -20.7, 0.3], [-28.9, -18.35, 0.76]);
  box([27.9, -20.7, 0.1], [28, -18.35, 0.5]);
}
for (i = [0 : 38]) let (x = -26.2 + i * 1.38, s = 0.62 + 0.2 * sin(i * 131)) if (i % 5 == 2)
  material("hedge") translate([x, -17.1, 0]) turned([[0.5, 0], [0.52, 0.3], [0.3, 1.2], [0.05, 1.9]], 8);
  else for (k = [0 : 2]) material((i + k) % 3 == 0 ? "hedge" : "rough-turf") translate([x + 0.35 * cos(k * 120 + i * 40), -17 + 0.3 * sin(k * 120 + i * 40), 0.45 + 0.15 * k]) rotate(i * 37) scale([s, s, s * 0.85]) sphere(1, $fn = 7);
// Climbers cover the walls at the west end
material("hedge") for (i = [0 : 8]) translate([-30.6 + 0.2 * sin(i * 90), -20 + i * 2.1, 0]) scale([0.9, 1.5, 1]) turned([[0.9, -0.3], [1, 1.2], [0.85, 3 + 0.5 * sin(i * 77)], [0.3, 3.9 + 0.5 * sin(i * 77)]], 8);
material("lead") {
  box([-14.1, 3.7, 8.1], [14.7, 5.9, 8.3]);
  for (i = [2 : 4 : 18]) translate([-HALF[0] + i * step + 0.2, -HALF[1] - 0.08, 0]) cylinder(r = 0.06, h = EAVES - 0.4, $fn = 6);
}

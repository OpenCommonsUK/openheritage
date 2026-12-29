use <openheritage-1.scad>

// What is left of the medieval church of Ticknall: a corner of its tower and the wall round its east window. Where they
// stand and how high they are is from the laser survey, and the rest is from photographs. Zero is the ground at the tower.
TOWER = 7.3;               // height of the corner of the tower
EAST_AT = [23.3, 8.15];    // the south end of the east wall
EAST_FOOT = -1.5;
EAST_LENGTH = 3.4;
EAST_THICK = 0.85;
WINDOW = [1.6, 1.55, 2.55];  // width, sill and height
STONE = "pink-rubble";

// The corner of the tower: two broken walls that meet, with a buttress outside each.
material(STONE) {
  ruined_wall([-0.15, -1.6], [-0.15, 1.95], 1, [[0, 5.6], [0.35, 6.2], [0.6, 7.1], [1.1, TOWER], [2.2, TOWER - 0.05], [2.5, 6.6], [2.8, 6.2], [3.1, 4.9], [3.3, 4.4], [3.55, 3.2]]);
  ruined_wall([-1.1, -0.85], [1.55, -0.85], 1.2, [[0, 7.2], [0.7, TOWER], [2.1, 7.2], [2.35, 6.9], [2.5, 5.6], [2.65, 5]]);
  box([-1.45, -0.6, -0.6], [-1, 0.4, 5.9]);
  box([-1.6, -0.6, -0.6], [-1, 0.4, 2.4]);
  translate([0.1, -0.8, 0]) buttress(0.8, [[0.75, 2.6], [0.45, 5.4]]);
}
translate([EAST_AT[0], EAST_AT[1], EAST_FOOT]) {
  material(STONE) ruined_wall([0, 0], [0, EAST_LENGTH], EAST_THICK, [[0, 3.9], [0.12, 4.5], [0.35, 4.6], [0.45, 5], [0.9, 5.1], [1.1, 5.35], [1.7, 5.45], [2.2, 5.3], [2.4, 5.35], [2.75, 4.95], [2.95, 5], [3.2, 4.4], [EAST_LENGTH, 3.7]])
    translate([EAST_LENGTH * 0.5, WINDOW[1]]) arch("pointed", WINDOW[0], WINDOW[2]);
  // Three lights, with their bars crossing at the top
  material("darkened-stone") rotate(90) translate([EAST_LENGTH * 0.5, -0.42, WINDOW[1]]) for (side = [-1, 1]) {
    box([side * WINDOW[0] / 6 - 0.06, -0.12, -0.05], [side * WINDOW[0] / 6 + 0.06, 0.12, 1.4]);
    bar([side * WINDOW[0] / 6, 0, 1.35], [-side * 0.1, 0, 2.05], 0.14);
    bar([side * WINDOW[0] / 6, 0, 1.35], [side * WINDOW[0] / 3, 0, 1.75], 0.13);
    bar([-side * 0.1, 0, 2.05], [-side * 0.25, 0, 2.25], 0.12);
  }
}
// The broken inner faces and edges, where the core of the walls shows as rough red and brown stones
material("brown-rubble") for (i = [0 : 89]) let (r = rands(0, 1, 5, i + 300), up = 0.2 + 6.6 * r[0], in = i % 2 == 0)
  translate(in ? [0.36, -0.2 + 2 * r[1] * (1 - up / 9), up] : [0.4 + 1 * r[1], -0.24, up]) rotate([in ? 0 : -80, in ? 80 : 0, 0]) rough_stone([0.32 + 0.3 * r[2], 0.3 + 0.2 * r[3], 0.16 + 0.16 * r[4]], i, sunk = 0.06);
material("dark-rubble") for (i = [0 : 17]) let (r = rands(0, 1, 4, i + 500), t = r[0] * r[0])
  translate([-0.15 + 0.4 * (r[1] - 0.5), 1.9 - 1.3 * t, 3.2 + 3.6 * t]) rough_stone([0.45, 0.4, 0.3 + 0.2 * r[2]], i + 9, sunk = 0.15);
// Rubble and old stones at the foot of the tower
material("pink-rubble") for (i = [0 : 9]) let (r = rands(0, 1, 3, i + 12)) translate([-1.6 + 3.6 * r[0], i % 2 == 0 ? -2.2 - 0.3 * r[1] : 1.2 + 0.7 * r[1], 0]) rough_stone([0.6 + 0.4 * r[2], 0.45, 0.3 + 0.3 * r[1]], i + 5, sunk = 0.3);

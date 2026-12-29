use <openheritage-1.scad>

// The shop next door, 74: a panelled front in dark blue under a deep cornice, and white painted brick over it. Its outline,
// eaves and ridge are from the laser survey. The front is from the edge of three photographs, so what is more than a metre
// from the gateway is a guess. The long wall beside the passage has no windows.
BLUE = "dark-blue-paint";
DEEP = 18.8;
HALF = 1.38;     // as in the gateway, which this shares its zero and its direction with
FRONT = -0.275;
module next_door() translate([-HALF - 0.12, FRONT + 0.02, 0]) mirror([1, 0, 0]) {
  long = 5.1;
  openings() {
    material("white-paint") box([0, -0.02, 3.3], [long, 0.3, 4.95]);
    for (x = [1.5, 3.7]) translate([x, -0.02, 3.65]) {
      opening("flat", 0.9, 1.15, depth = 0.12, fill = "sash-window", sides = "white-paint", sill = "white-paint");
    }
  }
  // The brick starts behind the glass of the windows, or it would fill them
  material("old-red-brick") translate([0, 0.25, 0]) rotate([90, 0, 0]) translate([0, 0, -DEEP + 0.2]) linear_extrude(DEEP - 0.2) polygon([[0, -0.6], [long, -0.6], [long, 5], [long / 2, 7.1], [0, 5]]);
  material("white-paint") rotate([90, 0, 0]) linear_extrude(0.02) polygon([[0, 4.9], [long, 4.9], [long, 5], [long / 2, 7.1], [0, 5]]);
  material("clay-tile") rotate([90, 0, 0]) translate([0, 0, -DEEP - 0.1]) linear_extrude(DEEP + 0.2) polygon([[-0.2, 4.87], [long / 2, 7.13], [long + 0.2, 4.87], [long + 0.2, 5], [long / 2, 7.27], [-0.2, 5]]);
  material("black-iron") box([-0.28, 0, 4.8], [-0.18, DEEP, 4.9]);
  material(BLUE) {
    box([0, -0.12, -0.6], [0.42, 0.2, 2.95]);
    box([long - 0.42, -0.12, -0.6], [long, 0.2, 2.95]);
    box([0, -0.16, 2.6], [long, 0.2, 3.1]);
    box([-0.04, -0.3, 3.1], [long + 0.04, 0.2, 3.2]);
    box([-0.08, -0.38, 3.2], [long + 0.08, 0.2, 3.3]);
    box([0.4, -0.08, -0.6], [long - 0.4, 0.2, 0.55]);
    for (x = [1.45, 2.4, 3.3]) box([x, -0.08, 0.5], [x + 0.08, 0.1, 2.65]);
    // raised edges round the panel of the pilaster
    for (x = [0.05, 0.33]) box([x, -0.15, 0.75], [x + 0.04, -0.1, 2.4]);
    for (z = [0.75, 2.36]) box([0.05, -0.15, z], [0.37, -0.1, z + 0.04]);
  }
  material("window-glass") for (x = [[0.42, 1.45], [1.53, 2.4], [2.48, 3.3], [3.38, long - 0.42]]) box([x[0], -0.02, 0.55], [x[1], 0.1, 2.6]);
}
next_door();

use <openheritage-1.scad>

// The next house across Lord Chancellor Walk. Its plan and height are from the laser survey, and its white upper floor
// over red brick from photographs of the street. Where its windows are is a guess.
FLOOR = 2.9;
TOP = 6.1;       // the lower half, and
HIGH = 7.5;      // the higher half beside it
SIDES = [[[0, 14], [0, 0]], [[0, 0], [7.75, 0]]];

openings() {
  union() {
    material("brick") box([0, 0, -0.8], [7.75, 14, FLOOR]);
    material("white-render") { box([-0.12, -0.12, FLOOR], [3.9, 14.12, HIGH]); box([3.8, -0.12, FLOOR], [7.87, 14.12, TOP]); }
    material("lead") { box([0, 0, TOP - 0.1], [3.8, 14, HIGH + 0.1]); box([3.95, 0, TOP - 0.1], [7.75, 14, TOP + 0.1]); }
    material("brick") box([5, 11.75, -0.7], [11, 17.75, 2.87]);
    material("lead") box([5, 11.75, 2.8], [11, 17.75, 2.97]);
  }
  stand(SIDES[0][0], SIDES[0][1]) for (x = [2.5, 7, 11.5]) { translate([x, -0.12, FLOOR + 1.2]) casement_window(2.2, 1.1, lights = 3, panes = [1, 1], sides = "white-render"); translate([x, 0, 0.9]) casement_window(2, 1.2, lights = 3, panes = [1, 1], sides = "white-render"); }
  stand(SIDES[1][0], SIDES[1][1]) for (x = [2.2, 5.6]) translate([x, -0.12, FLOOR + 1.2]) casement_window(2, 1.1, lights = 3, panes = [1, 1], sides = "white-render");
}

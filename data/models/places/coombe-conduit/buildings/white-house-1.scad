use <openheritage-1.scad>

// A house across Lord Chancellor Walk. Its plan, its heights and the low wing at one corner are from the laser survey,
// and its white upper floor over red brick from photographs of the street. Where its windows are is a guess. x runs
// towards the street, and the ground falls 1.8 m along it as y grows.
LOW = [[7.9, 0], [10.895, 0], [10.895, 5.2], [7.9, 5.2]];
TALL = [[0, 0], [7.9, 0], [7.9, 5.2], [10.895, 5.2], [10.895, 19.55], [1.144, 19.55], [1.144, 15.31], [-0.497, 15.31], [-0.497, 5.885], [0, 5.885]];
FLOOR = 2.6;
TOP = 6.35;
LOW_TOP = 3.1;
FRONT = [[10.895, 5.2], [10.895, 19.55]];
END = [[10.895, 19.55], [1.144, 19.55]];

openings() {
  union() {
    material("brick") translate([0, 0, -2.4]) linear_extrude(FLOOR + 2.4) polygon(TALL);
    material("white-render") translate([0, 0, FLOOR]) linear_extrude(TOP - FLOOR) offset(delta = 0.35) polygon(TALL);
    material("lead") translate([0, 0, TOP]) linear_extrude(0.1) polygon(TALL);
    material("brick") translate([0, 0, -2.4]) linear_extrude(LOW_TOP + 2.4) polygon(LOW);
    material("lead") translate([0, 0, LOW_TOP]) linear_extrude(0.1) polygon(LOW);
  }
  stand(FRONT[0], FRONT[1]) {
    for (x = [2.5, 7, 11.6]) translate([x, -0.35, FLOOR + 1.3]) casement_window(2.2, 1.1, lights = 3, panes = [1, 1], sides = "white-render");
    for (x = [2.5, 6.2]) translate([x, 0, 0]) casement_window(2, 1.2, lights = 3, panes = [1, 1], sides = "brick");
    translate([11, 0, -1.75]) opening("flat", 4.6, 2.3, fill = "timber", sides = "brick", depth = 0.3);
  }
  stand(END[0], END[1]) for (x = [2.6, 7.2]) translate([x, -0.35, FLOOR + 1.3]) casement_window(2.2, 1.1, lights = 3, panes = [1, 1], sides = "white-render");
}

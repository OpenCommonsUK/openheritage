use <openheritage-1.scad>
// x runs along the south front, towards the east, and y towards the north. Heights are above 99 m, and the courtyard is
// at 0.4. The ground falls away to the south, so walls go down to -5.5.

// The outside corners, and the courtyard called the Lion's Den.
SW = [-20.8, -16.2];
SE = [18.6, -16.2];
NE = [15.6, 17.9];
NW = [-19.4, 17.9];
YARD = [[-13.9, -4.4], [2.9, 3.9]];
WALK = 12;

module stack(from, to, base, top) {
  box([from[0], from[1], base], [to[0], to[1], top]);
  box([from[0] - 0.1, from[1] - 0.1, top - 0.5], [to[0] + 0.1, to[1] + 0.1, top - 0.25]);
}

// A roof along a range, drawn as [across, height] and pulled along x or y.
module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module along_y(from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) children();

// The walls.
material("ashlar") difference() {
  union() {
    translate([0, 0, -5.5]) linear_extrude(WALK + 5.5) polygon([SW, SE, NE, NW]);
    // Parapet
    translate([0, 0, WALK - 0.1]) linear_extrude(1.2) difference() {
      polygon([SW, SE, NE, NW]);
      offset(delta = -0.5) polygon([SW, SE, NE, NW]);
    }
  }
  box([YARD[0][0], YARD[0][1], 0.4], [YARD[1][0], YARD[1][1], 30]);
}

material("slate") difference() {
  union() {
    along_x(-19.9, 17.6) polygon([[-14.9, 11.9], [-14.9, 12.2], [-9.6, 16.8], [-4.6, 12.3], [-4.6, 11.9]]);
    along_x(-18.8, 15) polygon([[4.2, 11.9], [4.2, 9.9 + 0.1], [4.2, 12.1], [5, 10.9 + 0.1], [12, 16.6], [16.9, 11.9]]);
    along_y(-10, 12) polygon([[-20, 11.9], [-20, 17.1], [-19.3, 16.8], [-13.9, 11.6]]);
    along_y(-9, 12) polygon([[8, 11.9], [8, 12.5], [11.8, 16.1], [16.1, 11.9]]);
  }
  box([YARD[0][0], YARD[0][1], 0.4], [YARD[1][0], YARD[1][1], 30]);
}

// Gables at the ends of the ranges, and the high west wall, which was left when the front of that range fell.
material("ashlar") {
  along_x(-20.8, -19.9) polygon([[-15.8, 11.9], [-15.8, 12.8], [-10.5, 17.8], [-8.9, 17.8], [-6, 17], [10, 16.8], [11.2, 18.2],
    [12.8, 18.2], [17.4, 13.2], [17.4, 11.9]]);
  along_x(17.4, 18.2) polygon([[-15.8, 11.9], [-15.8, 12.8], [-10.4, 17.8], [-10.4, 18.9], [-9, 18.9], [-8.9, 17.8], [-4.4, 13.2],
    [-4.4, 11.9]]);
  along_x(15, 15.7) polygon([[7, 11.9], [7, 12.6], [11.4, 17.4], [12.6, 17.4], [17.4, 13], [17.4, 11.9]]);
}

// What rises above the roofs: stairs, attics and chimneys, from the laser survey.
material("ashlar") {
  box([-12.2, 5.6, 11.8], [-2.2, 10.1, 17]);
  box([3.3, -4, 11.8], [10.4, 4.1, 17]);
  box([4, -3.9, 16.9], [7, 3.9, 19.4]);
  box([-1.6, 5.7, 11.8], [9.6, 7, 15.1]);
  stack([-10.8, -15.8], [-6, -14], 11.8, 18.3);
  stack([-6.2, -11.8], [-3.4, -7.9], 15, 19.6);
  stack([-14.2, 10.9], [-13.2, 13], 15, 19.4);
  stack([1.2, 8.9], [2.4, 12], 14, 19.7);
  stack([8.4, 6.9], [11, 8.7], 13, 20);
  stack([3.2, -6.8], [6.8, -5.2], 12, 19.8);
  stack([9.6, -5.4], [12.8, -4.3], 12, 19);
  stack([8, -1.4], [9.3, 2.6], 16.9, 19);
  stack([-7.2, 5.4], [-5.6, 7], 16.9, 19.4);
  stack([-4.4, 6.4], [-3.4, 9], 16.9, 19.5);
  stack([-11, 6.6], [-9, 7.4], 16.9, 19.9);
}

// Prince's Tower, at the corner of the older wall.
material("weathered-stone") {
  box([-11.4, -24.2, -5.5], [-1.4, -16, 12]);
  difference() {
    box([-11.5, -24.3, 11.9], [-1.3, -16, 12.6]);
    box([-11, -23.8, 11], [-1.8, -15, 14]);
  }
}
material("slate") along_y(-23, -15.9) polygon([[-10.9, 11.9], [-10.9, 12.1], [-6.8, 15.2], [-6, 15.2], [-1.9, 12.1], [-1.9, 11.9]]);
material("weathered-stone") {
  along_y(-23.6, -22.6) polygon([[-10.9, 11.9], [-10.9, 12.3], [-7.4, 15.9], [-7.4, 17.4], [-5.6, 17.4], [-5.6, 15.9], [-1.9, 12.3],
    [-1.9, 11.9]]);
}

use <openheritage-1.scad>

// x positions: laser survey, checked against photo 175151372 (about 57 px/m at the walls)
BASE = -0.6;
THICK = 0.225;         // one brick: English bond (photo 174162331)
LEFT = [4.3, 10.0];    // survey says from about 5; three photos show a wall nearly as long as the right one
RIGHT = [13.05, 19.25];
LEFT_Y = -6.1;  LEFT_TOP = 0.95;   // survey
RIGHT_Y = -6.2; RIGHT_TOP = 1.1;   // survey
EDGE = 0.12;     // course of bricks on edge: 1.6 courses high in photo 174162331
PITCH = 0.0765;   // one brick on edge and its joint
COURSE = 0.075;  // one course and its joint
HEADER = 0.1125; // one header and its joint
JOINT = 0.012;
BRICK = "dark-brown-brick";
PALE_BRICK = "dark-sandstone";   // the lowest courses are lighter (photos 175151372, 175151464)
MORTAR = "smooth-buff-stone";

// a pale joint on a face: a sliver with only four sides, a full rectangle from the front
module joint(x, z, h, w = JOINT, d = 0.002)
  translate([x, 0, z]) polyhedron(
    [[-w/2, -d, 0], [w/2, -d, h], [w/2, 0, 0], [-w/2, 0, h]],
    [[0, 1, 2], [0, 3, 1], [0, 2, 3], [1, 3, 2]]);

// the pavement's height, a little low so that nothing is missed
function pavement(x) = -0.3 + 0.03*x;

// the sign hides the joints behind it
function behind_sign(x, z) = x > 13.37 && x < 14.27 && z > 0.37 && z < 0.89;

// a garden wall in English bond with bricks on edge on top. `foot` is the pavement's lowest height
// here, and `pale` the number of dark courses above the lighter ones
module wall(x, y, top, foot, pale) {
  len = x[1] - x[0];
  n = round(len / PITCH);
  p = len / n;
  m = round(len / HEADER);
  q = len / m;
  bed = top - EDGE;          // top of the coursed brickwork
  split = bed - pale*COURSE;
  f = y - THICK/2;
  rows = ceil((bed - foot) / COURSE);
  material(PALE_BRICK) box([x[0], f, BASE], [x[1], f + 0.011, split - 0.0005]);
  material(BRICK) {
    box([x[0], f, split], [x[1], y + THICK/2, top]);
    box([x[0], f + 0.012, BASE], [x[1], y + THICK/2, split + 0.01]);
  }
  // Joints between headers run the whole height, and the stretcher courses cover them.
  // Every layer is a millimetre clear of the next, which saves tens of thousands of triangles
  material(MORTAR) for (i = [1 : m - 1]) translate([x[0] + i*q, f - 0.001, 0]) joint(0, foot, bed - foot);
  for (r = [1 : 2 : rows - 1]) {
    z = bed - (r + 1)*COURSE;
    material(r < pale ? BRICK : PALE_BRICK) box([x[0], f - 0.007, z], [x[1], f - 0.004, z + COURSE - 0.0005]);
    material(MORTAR) for (i = [1.5 : 2 : m - 0.6]) if (z + COURSE > pavement(x[0] + i*q) && !behind_sign(x[0] + i*q, z)) translate([x[0] + i*q, f - 0.008, 0]) joint(0, z, COURSE - 0.0005);
  }
  material(MORTAR) for (r = [0 : rows - 1])
    translate([0, f - 0.011, 0]) joint((x[0] + x[1])/2, bed - r*COURSE - JOINT/2, JOINT, len);
  // bricks on edge: joints on the face and over the top
  material(MORTAR) for (i = [1 : n - 1]) translate([x[0] + i*p, 0, 0]) {
    translate([0, f - 0.001, 0]) joint(0, bed, EDGE);
    translate([0, f, top + 0.001]) rotate([-90, 0, 0]) joint_top();
  }
}
module joint_top() polyhedron(
  [[-JOINT/2, -0.002, 0], [JOINT/2, -0.002, THICK], [JOINT/2, 0, 0], [-JOINT/2, 0, THICK]],
  [[0, 1, 2], [0, 3, 1], [0, 2, 3], [1, 3, 2]]);
wall(LEFT, LEFT_Y, LEFT_TOP, -0.15, 7);
wall(RIGHT, RIGHT_Y, RIGHT_TOP, 0.1, 7);

// the end of the low, browner wall in front of the left hedge (photo 175151464)
material("worn-brick") box([-0.2, -6.7, BASE], [1.3, -6.47, 0.75]);

// a clipped, slightly uneven bush in a block of space.
SHAPE = [[0.92, 0], [1, 0.55], [0.97, 0.82], [0.8, 0.95], [0.45, 1]];  // [width, height]
function square_ish(a) = 1 / pow(pow(abs(cos(a)), 3.5) + pow(abs(sin(a)), 3.5), 1/3.5);
module bush(from, to, n = 14, seed = 0, rough = 0.05) {
  c = (from + to)/2; s = (to - from)/2; k = len(SHAPE);
  pts = [for (j = [0 : k - 1]) for (i = [0 : n - 1])
    let (a = (i + (j % 2)/2)*360/n, u = 1 + rough*sin(i*137 + j*211 + seed*71),
         r = SHAPE[j][0]*square_ish(a)*u)
    [c[0] + s[0]*r*cos(a), c[1] + s[1]*r*sin(a),
     from[2] + (to[2] - from[2])*SHAPE[j][1]*(1 + (j > 1 ? rough*0.7*sin(i*101 + j*53 + seed*31) : 0))]];
  top = [c[0], c[1], to[2]];
  polyhedron(concat(pts, [top]), concat(
    [[for (i = [0 : n - 1]) i]],
    [for (j = [0 : k - 2]) for (i = [0 : n - 1]) let (a = j*n + i, b = j*n + (i + 1) % n)
      each (j % 2 == 0 ? [[a, a + n, b], [b, a + n, b + n]] : [[a, b + n, b], [a, a + n, b + n]])],
    [for (i = [0 : n - 1]) [(k - 1)*n + i, k*n, (k - 1)*n + (i + 1) % n]]));
}
// left hedge: photos show it over twice as high as the walls, and going on behind the low wall
material("hedge") {
  bush([0, -6.4, BASE], [3.1, -3, 2.15], 14, 1);
  bush([1.35, -6.95, BASE], [2.95, -5, 2.0], 10, 4);
}
// right hedge
material("hedge") bush([20.3, -5.5, BASE], [21.5, -3, 1.9], 12, 2);

// low planting behind the walls, about 0.3 above them, with a ragged row of shoots
module plants(from, to, y, top, seed) {
  material("climbing-leaves") bush([from, y + 0.2, BASE], [to, y + 0.75, top + 0.17], 8, seed, 0.07);
  n = round((to - from)/0.19);
  d = (to - from)/n;
  material("climbing-leaves") translate([0, y + 0.125, 0]) slab(0.01) polygon(concat(
    [[to, top - 0.1], [from, top - 0.1]],
    [for (i = [0 : n]) [from + i*d, top + (i % 2)*0.1 + 0.13 + 0.05*sin(i*67 + seed*40) - (i == 0 || i == n ? 0.12 : 0)]]));
}
// left: two clumps with a gap between (photo 175151372)
plants(4.45, 5.65, LEFT_Y, LEFT_TOP, 1);
plants(6.8, 8.2, LEFT_Y, LEFT_TOP, 2);
// right: nearly continuous
plants(13.5, 16.3, RIGHT_Y, RIGHT_TOP, 3);
plants(16.34, 18.8, RIGHT_Y, RIGHT_TOP + 0.02, 5);

// metal barriers: tube frame with rounded corners, filled with a mesh of thin wires
module barrier(w, h) {
  r = 0.12; t = 0.035; low = 0.1;
  module shape(in) hull() for (u = [r, w - r], z = [low + r, h - r]) translate([u, z]) circle(r = r - in, $fn = 12);  // 12 sides: rounded enough at 0.12 m
  module wire(l) linear_extrude(l) polygon([[-0.005, 0.004], [0, -0.005], [0.005, 0.004]]);
  material("black-iron") {
    slab(0.018, 0.018) difference() { shape(0); shape(t); }
    for (i = [1 : 13]) translate([i*w/14, 0, low + t + 0.001]) wire(h - low - 2*t - 0.002);
    for (i = [1 : 5]) translate([t + 0.001, 0.011, low + i*(h - low)/6]) rotate([0, 90, 0]) wire(w - 2*t - 0.002);
    box([w - t, -0.017, BASE], [w - 0.002, 0.017, low + r]);
  }
}
// closed leaf, beside the left wall
stand([10.04, -6.15], [11.7, -6.15]) barrier(1.66, 0.8);
// other leaf, swung in from the right wall
translate([0, 0, 0.05]) stand([12.95, -6.15], [12.45, -4.75]) barrier(1.48, 0.8);

// National Trust sign on the right wall (photos 146777322, 175151372)
FACE = RIGHT_Y - THICK/2;
material("black-iron") box([13.35, FACE - 0.035, 0.36], [14.29, FACE - 0.015, 0.97]);
module line(x, z, w, h) box([x, FACE - 0.038, z], [x + w, FACE - 0.036, z + h]);
material("white-paint") {
  // emblem and its two lines, small heading, title in three words, two columns of small print
  translate([13.46, FACE - 0.036, 0.87]) for (a = [-30, 30]) rotate([90, a, 0]) scale([0.02, 0.058, 1]) cylinder(r = 1, h = 0.002, $fn = 4);
  line(13.41, 0.785, 0.1, 0.01);
  line(13.58, 0.905, 0.17, 0.012);
  line(13.58, 0.82, 0.03, 0.05); line(13.64, 0.82, 0.28, 0.05); line(13.95, 0.82, 0.2, 0.05);
  for (u = [13.41, 13.69]) {
    line(u, 0.695, 0.17, 0.014);
    for (z = [0.65, 0.61]) line(u, z, 0.23, 0.007);
  }
  line(13.41, 0.535, 0.19, 0.01);
}

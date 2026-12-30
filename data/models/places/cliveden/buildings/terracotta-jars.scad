use <openheritage-1.scad>

// Two great round jars on stone pedestals, one at each side of the Parterre. Their places and height are from the laser survey.
// The shape is from photographs of the jars at Cliveden. Zero is the ground at the middle.
AT = [[-26.35, 35.95, -0.05], [35.25, 35.95, 0.12]];
module jar() {
  material("carved-stone") {
    box([-0.56, -0.56, -0.3], [0.56, 0.56, 0.28]);
    hull() { box([-0.52, -0.52, 0.28], [0.52, 0.52, 0.3]); box([-0.43, -0.43, 0.42], [0.43, 0.43, 0.43]); }
    box([-0.42, -0.42, 0.4], [0.42, 0.42, 1.45]);
    box([-0.36, -0.36, 1.44], [0.36, 0.36, 1.62]);
    box([-0.3, -0.3, 1.6], [0.3, 0.3, 1.75]);
    translate([0, 0, 1.74]) turned([[0.27, 0], [0.24, 0.07], [0.13, 0.16], [0.13, 0.25], [0.2, 0.32], [0.2, 0.36]], sides = 18);
  }
  material("clay-pot") translate([0, 0, 2.06]) turned(concat([[0.2, 0]], [for (a = [-68 : 8 : 60]) [0.75 * cos(a), 0.68 + 0.7 * sin(a)]], [[0.34, 1.3], [0.31, 1.33], [0.37, 1.35], [0.38, 1.41], [0.3, 1.42], [0.28, 1.3]]), sides = 48);
}
for (at = AT) translate(at) jar();

use <openheritage-1.scad>

// The Punishment Stone: a thin slab of red sandstone that is wider at the top. x runs along its broad side, and the side with the hole
// looks along minus y, to the south-east. Its height is from
// the laser survey, and its outline from two photographs.

material("dark-rock") mirror([1, 0, 0]) rotate([90, 0, 0]) difference() {
  translate([0, 0, -0.11]) linear_extrude(0.22) difference() {
    polygon([[-0.12, -0.5], [0.12, -0.5], [0.115, 0], [0.135, 0.65], [0.165, 1.88], [0.14, 1.95], [-0.14, 1.98], [-0.175, 1.93], [-0.165, 1.6], [-0.13, 0.7], [-0.12, 0]]);
    translate([-0.09, 1.8]) circle(0.025, $fn = 10);
  }
  // The crack across it, on both faces
  for (z = [-0.13, 0.07]) translate([0, 0, z]) linear_extrude(0.06) polygon([[-0.17, 0.785], [0.0, 0.74], [0.18, 0.66], [0.18, 0.68], [0.0, 0.76]]);
}
// Two low stones at its foot
material("bare-rock") { translate([-0.27, 0.06, -0.14]) rough_stone([0.45, 0.35, 0.2], 3); translate([0.42, -0.42, -0.13]) rough_stone([0.36, 0.3, 0.2], 8); }

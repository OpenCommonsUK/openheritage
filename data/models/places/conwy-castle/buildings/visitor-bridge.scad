use <openheritage-1.scad>
// The footbridge from the visitor centre's yard over Rose Hill Street to the castle. x is east and y north, in metres from
// 278310, 377468 on the National Grid, and zero is the deck, 17.4 m above sea level. The line is from OpenStreetMap and the
// height from the laser survey of 2021. The beams and the railing are from a photograph.

LINE = [[8.3, 6.5], [-4.2, 1.6], [-3.7, -5.8]];

module length_(a, b) translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) {
  far = norm(b - a);
  material("concrete") {
    box([-0.9, -1, -0.25], [far + 0.9, 1, 0]);
    for (s = [-1, 1]) box([-0.9, s * 0.85 - 0.15, -0.85], [far + 0.9, s * 0.85 + 0.15, -0.2]);
  }
  material("dark-timber") for (s = [-1, 1]) {
    for (z = [0.35, 0.7, 1.1]) bar([0.9, s * 0.95, z], [far - 0.9, s * 0.95, z], 0.04);
    for (i = [0 : 5]) bar([0.9 + i * (far - 1.8) / 5, s * 0.95, 0], [0.9 + i * (far - 1.8) / 5, s * 0.95, 1.15], 0.05);
  }
}
length_(LINE[0], LINE[1]);
length_(LINE[1], LINE[2]);

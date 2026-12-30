use <openheritage-1.scad>

// The shrine beside the bridge: a thick whitewashed hump that is wider at the bottom, with a deep niche closed at the back by
// coloured glass in lead. x runs along it. Its height is from the laser survey, and its shape from a photograph of the front.

module arch(wide, high, foot = 1.3) polygon(concat([[-wide / 2 * foot, 0], [wide / 2 * foot, 0]], [for (a = [0 : 10 : 180]) [wide / 2 * cos(a), high - wide * 0.52 + wide * 0.52 * sin(a)]]));
module niche() translate([0, 0.45]) arch(0.74, 1.12, 1.12);
// Rounded towards its front and back, and never quite even
material("fresh-white-paint") rotate([90, 0, 0]) difference() {
  translate([0, -0.5, 0]) for (k = [[0.42, 1.38, 2.32], [0.36, 1.5, 2.39], [0.28, 1.56, 2.42]]) translate([0, 0, -k[0]]) linear_extrude(k[0] * 2) arch(k[1], k[2]);
  translate([0, 0, -0.5]) linear_extrude(1.2) niche();
}
module glass(name, points) material(name) for (p = points) translate([p[0], 0.2, p[1]]) rotate([90, 0, 0]) linear_extrude(0.03) scale([1, 1.25]) rotate(p[0] * 300) circle(p[2], $fn = 6);
material("lead") slab(0.26, -0.21) niche();
glass("deep-blue-paint", [[-0.22, 0.85, 0.09], [0.2, 0.8, 0.09], [0, 0.9, 0.09], [-0.1, 1.1, 0.07], [0.22, 1.05, 0.07]]);
glass("red-paint", [[-0.18, 1.28, 0.07], [0.02, 1.4, 0.07], [0.09, 1.1, 0.06], [-0.24, 1.08, 0.05]]);
glass("turquoise-paint", [[-0.05, 1.26, 0.06], [0.2, 1.23, 0.07], [0.1, 0.72, 0.06], [-0.13, 0.74, 0.06]]);
glass("gold-paint", [[0.13, 1.36, 0.05], [-0.13, 1.4, 0.05], [0.1, 0.92, 0.04]]);
material("pebbles") box([-0.4, -0.3, 0.4], [0.4, 0.2, 0.48]);
material("bare-rock") for (i = [0 : 13]) let (r = rands(0, 1, 4, 60 + i)) translate([-0.28 + r[0] * 0.56, -0.3 + r[1] * 0.42, 0.48]) rotate(r[2] * 360) rough_stone([0.11, 0.08, 0.07 + r[3] * 0.06], 20 + i, 0.4, 0, 0.02);

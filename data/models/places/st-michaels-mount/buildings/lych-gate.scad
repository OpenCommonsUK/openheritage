// The covered gateway of the graveyard. x runs along its front and y towards the harbour; heights are metres above the sea.
use <openheritage-1.scad>
W = "granite-rubble"; D = "pale-granite";
translate([0, 0, -4.6]) {
  difference() {
    union() {
      house([-2.5, -2.9], [2.5, 1.2], 7.1, 9.5, walls = W, roof = "stone-slate", along = "y", overhang = 0.05, base = 3.8);
      for (f = [[[2.5, 1.2], [-2.5, 1.2]], [[-2.5, -2.9], [2.5, -2.9]]]) stand(f[0], f[1]) translate([2.5, 0, 0]) gable(5, 7.1, 9.5, W, coping = D, foot = 3.8, up = 0.2, thick = 0.45);
    }
    material("sooty-stone") stand([2.5, 1.2], [-2.5, 1.2]) translate([2.5, 0, 4.6]) slab(6, 1) arch("pointed", 2.3, 3.2);
  }
  for (f = [[[2.5, 1.2], [-2.5, 1.2]], [[-2.5, -2.9], [2.5, -2.9]]]) stand(f[0], f[1]) translate([2.5, 0, 4.6]) {
    material(D) difference() { slab(0.1, 0.07) arch("pointed", 2.9, 3.6); translate([0, 0, -0.01]) slab(1, 1) arch("pointed", 2.3, 3.2); }
    material("black-iron") for (x = [-1 : 0.2 : 1]) translate([x, 1.2, 0]) box([-0.02, 0, 0.1], [0.02, 0.04, 1.6]);
    material("black-iron") for (z = [0.2, 1.4]) box([-1.14, 1.2, z], [1.14, 1.25, z + 0.06]);
  }
  stand([2.5, 1.2], [-2.5, 1.2]) translate([2.5, 0, 8.3]) material("shadow") slab(0.02, 0.03) arch("round", 0.35, 0.8);
  material(W) for (s = [-1, 1], y = [0.75, -2.45]) translate([s * 2.5, y, 0]) rotate(s * 90) buttress(0.7, [[0.65, 6]], base = 3.8);
  material(D) translate([0, 1, 9.7]) { box([-0.08, -0.08, 0], [0.08, 0.08, 1]); translate([0, 0, 0.95]) rotate([90, 0, 0]) cylinder(r = 0.27, h = 0.14, center = true, $fn = 10); }
}

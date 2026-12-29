use <openheritage-1.scad>

// The gravestones that photographs show, each by itself. x and y are those of the church, and zero is the same point,
// but at the height of the grass. Places and sizes are worked out from where they stand in the photographs.
STONE = "gravestone";

// A flat stone with a shaped top. `face` is which way it looks, and `lean` how far it tips to its side.
module stone(at, wide, high, face = 0, lean = 0, top = "shoulders") translate([at[0], at[1], 0]) rotate(face) rotate([0, lean, 0])
  material(STONE) translate([0, 0, -0.3]) slab(0.09) {
    if (top == "shoulders") {
      // a round head between two scooped shoulders
      difference() {
        translate([-wide / 2, 0]) square([wide, high + 0.12]);
        for (s = [-1, 1]) translate([s * wide * 0.44, high + 0.16]) circle(wide * 0.17, $fn = 24);
      }
      translate([0, high + 0.02]) circle(d = wide * 0.62, $fn = 32);
    } else arch(top, wide, high + 0.3, wide * 0.2);
  }

stone([-5.2, -25.3], 0.88, 1.3, face = -25, lean = 6);
stone([-2.4, -16.4], 0.62, 1.4, face = -20, lean = 17, top = "segmental");
// beside the south-east chapel
stone([7.7, -10.9], 0.75, 0.75, face = 10, top = "segmental");
stone([9.1, -10.1], 0.7, 0.8, face = 5);
// along the north wall
stone([2.2, 8.6], 0.65, 1.3, face = 180);
stone([1.2, 8.4], 0.45, 1.15, face = 175);
stone([-1.2, 7.9], 0.6, 1.05, face = 190, lean = -14);
stone([-6.5, 7.6], 0.75, 1.2, face = 180, top = "segmental");

// A low tomb with a flat top, by the path from the gateway
translate([-10.6, -22.4, 0]) rotate(80) material(STONE) {
  box([-0.8, -0.35, -0.3], [0.8, 0.35, 0.55]);
  box([-0.95, -0.48, 0.55], [0.95, 0.48, 0.7]);
}

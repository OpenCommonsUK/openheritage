use <openheritage-1.scad>

// The gravestones that photographs show, each by itself. x and y are those of the church, and zero is the same point,
// but at the height of the grass. Places and sizes are worked out from where they stand in the photographs.
STONE = "weathered-stone";

// A flat stone with a shaped top. `face` is which way it looks, and `lean` how far it tips to its side.
module stone(at, wide, high, face = 0, lean = 0, top = "shoulders") translate([at[0], at[1], 0]) rotate(face) rotate([0, lean, 0])
  material(STONE) translate([0, 0, -0.3]) slab(0.09) {
    if (top == "shoulders") {
      polygon([[-wide / 2, 0], [wide / 2, 0], [wide / 2, high - 0.06], [wide * 0.42, high], [wide * 0.31, high + 0.1],
        [-wide * 0.31, high + 0.1], [-wide * 0.42, high], [-wide / 2, high - 0.06]]);
      translate([0, high]) circle(d = wide * 0.66, $fn = 24);
    } else arch(top, wide, high + 0.3, wide * 0.2);
  }

stone([-6.15, -27.8], 0.9, 1.25, face = -30);
stone([-2.9, -17.9], 0.62, 1.4, face = -20, lean = 13, top = "segmental");

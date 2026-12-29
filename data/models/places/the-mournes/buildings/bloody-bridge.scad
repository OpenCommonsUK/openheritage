use <openheritage-1.scad>

// The old Bloody Bridge: one stone arch over the river, with a low wall along each side. `x` runs along the bridge, towards
// the north end. Its length and width are from OpenStreetMap. Everything else is judged from one photograph.

long = 16.3;    // the outline on OpenStreetMap
wide = 4.2;     // its narrow end there. The photograph shows a track for one cart
deck = 2.4;     // the track above the middle of the river
span = 5.5;     // the arch, about a third of the length in the photograph
crown = 1.9;    // the top of the arch, with half a metre of stone over it
wall = [0.45, 0.8];  // each side wall: how thick and how high
ramp = 6;       // how far the banks of stone run on at each end, down to the ground

module arch_wall() material("granite") {
  box([-long / 2, -wide / 2, -1.5], [long / 2, wide / 2, deck]);
  for (end = [-1, 1]) hull() {
    translate([end * long / 2, 0, 0]) box([-0.01, -wide / 2, -1.5], [0.01, wide / 2, deck]);
    translate([end * (long / 2 + ramp), 0, 0]) box([-0.01, -wide / 2, -1.5], [0.01, wide / 2, 0.05]);
  }
  for (side = [-1, 1]) translate([0, side * (wide / 2 - wall[0] / 2), 0])
    box([-long / 2, -wall[0] / 2, deck - 0.01], [long / 2, wall[0] / 2, deck + wall[1]]);
}

openings() {
  arch_wall();
  translate([0, -wide / 2, -0.3]) opening("segmental", span, crown + 0.3, depth = wide + 0.3, sides = "granite", rise = 1.4);
}

// the grass track over it
material("grass") {
  box([-long / 2, -wide / 2 + wall[0], deck - 0.02], [long / 2, wide / 2 - wall[0], deck + 0.04]);
  for (end = [-1, 1]) hull() {
    translate([end * long / 2, 0, 0]) box([-0.01, -wide / 2 + 0.2, deck], [0.01, wide / 2 - 0.2, deck + 0.04]);
    translate([end * (long / 2 + ramp), 0, 0]) box([-0.01, -wide / 2 + 0.2, 0.05], [0.01, wide / 2 - 0.2, 0.09]);
  }
}

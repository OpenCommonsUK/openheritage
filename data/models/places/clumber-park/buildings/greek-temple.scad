use <openheritage-1.scad>

// Width, depth and roof height are from the laser survey. The rest is drawn from photographs. The front faces minus y.
WIDE = 6.7;
DEEP = 3;
STEP = 0.32;            // the floor
BEAM = 2.53;            // the top of the columns
EAVES = 3.33;
RIDGE = 4.45;
COLUMN = 0.2;           // radius at the foot
FRONT = [-3.1, -2.24, -0.86, 0.86, 2.24, 3.1];  // the middle gap is wider
FRIEZE = [2.81, 3.09];

module across(out, low, high, back = undef)
  box([-WIDE / 2 - out, -DEEP / 2 - out, low], [WIDE / 2 + out, DEEP / 2 + (is_undef(back) ? out : back), high]);

// A Greek Doric column: no base, 20 shallow flutes, a slight taper, then a cushion and a square slab.
module column() {
  flutes = 20;
  star = [for (i = [0 : 2 * flutes - 1]) COLUMN * (i % 2 == 0 ? 1 : 0.9) * [cos(180 * i / flutes), sin(180 * i / flutes)]];
  translate([0, 0, STEP - 0.02]) linear_extrude(BEAM - 0.24 - STEP, scale = 0.76) polygon(star);
  turned([[COLUMN * 0.76, BEAM - 0.27], [COLUMN * 1.18, BEAM - 0.13]], sides = 20);
  box([-COLUMN * 1.28, -COLUMN * 1.28, BEAM - 0.14], [COLUMN * 1.28, COLUMN * 1.28, BEAM + 0.01]);
}

material("ashlar") {
  across(0.45, -1, 0.14, back = 0.15);
  across(0.2, 0.1, STEP, back = 0.08);
}
material("steetley-stone") {
  difference() {  // the back wall and the short side walls
    across(0, STEP - 0.05, BEAM + 0.01);
    box([-WIDE / 2 + 0.35, -DEEP, STEP], [WIDE / 2 - 0.35, DEEP / 2 - 0.35, BEAM]);
    box([-WIDE, -DEEP, STEP], [WIDE, -DEEP / 2 + 1.15, BEAM]);
  }
  across(0, BEAM, 2.77);
  across(0.03, 2.76, FRIEZE[0]);
  across(-0.01, FRIEZE[0] - 0.01, FRIEZE[1]);
  across(0.1, FRIEZE[1] - 0.01, 3.17);
  across(0.34, 3.16, EAVES, back = 0.2);
  // The wall inside the pediment, set back behind its frame.
  translate([0, -DEEP / 2 - 0.06, 0]) slab(DEEP + 0.2) polygon([[-3.4, EAVES - 0.01], [3.4, EAVES - 0.01], [0, RIDGE - 0.17]]);
}
material("cream-paint") {
  for (x = FRONT) translate([x, -DEEP / 2 + 0.24, 0]) column();
  for (side = [-1, 1]) translate([side * (WIDE / 2 - 0.24), -DEEP / 2 + 0.92, 0]) column();
  // Blocks along the frieze, and under the edge of the roof above them.
  for (i = [0 : 13]) translate([(WIDE - 0.24) * (i / 13 - 0.5), -DEEP / 2, 0]) {
    box([-0.1, -0.035, FRIEZE[0]], [0.1, 0.02, FRIEZE[1]]);
    box([-0.12, -0.3, 3.13], [0.12, -0.08, 3.17]);
  }
  for (side = [-1, 1], i = [0 : 6]) translate([side * WIDE / 2, (DEEP - 0.24) * (i / 6 - 0.5), 0])
    box([-0.035, -0.1, FRIEZE[0]], [0.035, 0.1, FRIEZE[1]]);
}
// The sloping stones of the pediment, and the lead roof behind them.
module slopes(thick) for (side = [-1, 1])
  polygon([[0, RIDGE - 0.19], [0, RIDGE - 0.19 + thick], [side * 3.69, EAVES + thick], [side * 3.69, EAVES]]);
material("ashlar") translate([0, -DEEP / 2 - 0.34, 0]) slab(0.3) slopes(0.17);
material("lead") translate([0, -DEEP / 2 - 0.36, 0]) slab(DEEP + 0.56) translate([0, 0.15]) slopes(0.04);
material("steetley-stone") translate([0, DEEP / 2 - 0.3, 0]) slab(0.5) slopes(0.16);

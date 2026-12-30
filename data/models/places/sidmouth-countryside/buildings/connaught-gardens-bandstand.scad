use <openheritage-1.scad>

// The bandstand at Connaught Gardens, Sidmouth, with the terrace behind it.
//
// Metres. x runs along the front, y runs back from it (nearly east) and z is up. Zero is the middle of the line between the
// two front corners, on the path. The plan is OpenStreetMap's and the heights of the canopy are from the laser survey of
// 2022, which trees hide at both ends. Everything finer is from photographs.
HALF = 6.05; DEEP = 4.4;
STAGE = 0.92;
FRONT = 5.0; BACK = 4.0;       // the top of the canopy
BRICK = "old-red-brick";
CANOPY = "dark-timber";

function curve(half, ends, bulge) = [for (i = [0 : 16]) let (x = -half + 2 * half * i / 16) [x, ends - (bulge - ends * -1) * (1 - pow(x / half, 2))]];
STAGE_EDGE = curve(4.6, 0, 1.7);
ROOF_EDGE = curve(5.1, -0.9, 2.7);
function roof_at(y) = BACK + (FRONT - BACK) * (DEEP - y) / (DEEP + 2.7);

// The stage: a curved wall of brick, a stone edge, and red paving
material(BRICK) translate([0, 0, -0.4]) linear_extrude(0.4 + STAGE - 0.1) polygon(concat(STAGE_EDGE, [[4.6, DEEP], [-4.6, DEEP]]));
material("lichened-coping") translate([0, 0, STAGE - 0.1]) linear_extrude(0.1) offset(delta = 0.06) polygon(concat(STAGE_EDGE, [[4.6, 0.4], [-4.6, 0.4]]));
material("red-brown-clay-tile") translate([0, 0, STAGE - 0.05]) linear_extrude(0.06) offset(delta = -0.25) polygon(concat(STAGE_EDGE, [[4.6, DEEP + 0.2], [-4.6, DEEP + 0.2]]));

// The canopy, which rises to the front, on ribs that fan out from the back
module canopy(top, thick, grow = 0) for (i = [0 : 15]) hull() for (p = [ROOF_EDGE[i], ROOF_EDGE[i + 1]]) {
  for (q = [[p.x, p.y - grow], [p.x * 0.72, DEEP + 0.1]]) translate([q.x, q.y, roof_at(q.y) + top - thick]) cylinder(r = 0.01, h = thick, $fn = 4);
}
material("dark-timber") canopy(0, 0.12);
material("lead") canopy(0.02, 0.03);
material("dark-brown-brick") for (i = [0 : 15]) let (a = ROOF_EDGE[i], b = ROOF_EDGE[i + 1])   // the deep board along its front
  hull() for (p = [a, b]) translate([p.x, p.y, roof_at(p.y) - 0.36]) cylinder(r = 0.04, h = 0.44, $fn = 6);
material("dark-timber") for (s = [-1, 1]) hull() for (q = [[s * 5.1, -0.9], [s * 5.1 * 0.72, DEEP + 0.1]]) translate([q.x, q.y, roof_at(q.y) - 0.36]) cylinder(r = 0.04, h = 0.42, $fn = 6);
material("timber") for (k = [-3 : 3]) bar([k * 0.55, DEEP - 0.2, roof_at(DEEP) - 0.2], [k * 1.35, -0.9 - 1.6 * (1 - pow(k / 3.7, 2)), roof_at(-1.8) - 0.2], 0.09);
material("black-iron") for (x = [-4.3, -2.7, -1, 1, 2.7, 4.3]) let (y = -1.42 * (1 - pow(x / 4.6, 2)) - 0.02) box([x - 0.07, y - 0.0, STAGE - 0.1], [x + 0.07, y + 0.14, roof_at(y) - 0.1]);
// Baskets of flowers hang along the front
for (x = [-3.4, -1.7, 0, 1.7, 3.4]) let (y = -0.9 - 1.8 * (1 - pow(x / 5.1, 2)) + 0.12) {
  material("black-iron") bar([x, y, roof_at(y) - 1.1], [x, y, roof_at(y) - 0.3], 0.03);
  material("climbing-leaves") translate([x, y, roof_at(y) - 1.2]) scale([1, 1, 1.15]) sphere(r = 0.27, $fn = 8);
  for (i = [0 : 9]) let (a = i * 137.5) material(i % 3 == 0 ? "white-paint" : "red-paint") translate([x + 0.24 * cos(a), y + 0.24 * sin(a), roof_at(y) - 1.35 + 0.045 * i]) sphere(r = 0.07, $fn = 5);
}

// A small brick pavilion at each end, with a tiled roof
for (s = [-1, 1]) {
  from = s < 0 ? -HALF : 3.5; to = s < 0 ? -3.5 : HALF;
  openings() {
    house([from, 0.05], [to, DEEP], 3.35, 4.5, walls = BRICK, roof = "mossy-clay-tile", along = "y", hip = 1.3, overhang = 0.3);
    stand([from, 0.05], [to, 0.05]) translate([1.45 - s * 0.1, 0, 2]) opening("flat", 0.85, 1.05, fill = "casement-window", sides = "white-paint", sill = "stone");
    stand(s < 0 ? [from, DEEP] : [to, 0.05], s < 0 ? [from, 0.05] : [to, DEEP]) translate([2.1, 0, 2]) opening("flat", 1.0, 1.05, fill = "casement-window", sides = "white-paint", sill = "stone");
    stand(s < 0 ? [to, 0.05] : [from, DEEP], s < 0 ? [to, DEEP] : [from, 0.05]) translate([2, 0, STAGE]) opening("flat", 0.85, 2.05, fill = "black-boards", sides = BRICK);
  }
  for (x = [from, to], z = [0 : 4]) material(BRICK) box([x - 0.05 - (x == to ? 0.3 : 0), 0, 0.2 + z * 0.62], [x + 0.05 + (x == to ? 0 : 0.3), 0.1, 0.55 + z * 0.62]);
  material("black-iron") translate([s * 5.55, -0.22, 2.55]) { box([-0.1, -0.1, 0], [0.1, 0.1, 0.32]); translate([0, 0, 0.32]) cylinder(r1 = 0.17, r2 = 0.03, h = 0.16, $fn = 6); }
}
// The white wall across the back, with a gap under the canopy
material("white-render") box([-3.55, DEEP - 0.3, STAGE - 0.4], [3.55, DEEP, 3.35]);
material("dark-timber") box([-3.55, DEEP - 0.32, 3.35], [3.55, DEEP + 0.02, 3.5]);

// Behind it, a terrace over the olive garden: brick, with a pierced stone balustrade, and steps down at its south end
T = 0.9; REAR = 7;
material(BRICK) { box([-3.6, DEEP, -0.5], [3.4, REAR, T - 0.03]); }
material("worn-flags") box([-3.6, DEEP, T - 0.04], [3.4, REAR, T]);
material("dark-stone") {
  box([-3.6, REAR - 0.26, T], [3.4, REAR + 0.02, T + 0.14]);
  box([-3.65, REAR - 0.3, T + 0.72], [3.45, REAR + 0.06, T + 0.86]);
  for (i = [0 : 4]) let (x = -3.6 + i * 1.7) box([x, REAR - 0.27, T], [x + 0.24, REAR + 0.03, T + 0.8]);
}
material("stone") for (i = [0 : 3], k = [0 : 2]) translate([-3.02 + i * 1.7 + k * 0.42, REAR - 0.17, T + 0.43]) rotate([90, 0, 0]) difference() { cylinder(r = 0.24, h = 0.1, center = true, $fn = 12); cylinder(r = 0.13, h = 1, center = true, $fn = 8); }
for (i = [0 : 4]) material("york-stone") box([3.4 + 0.33 * i, DEEP + 0.7, -0.4], [3.75 + 0.33 * i, REAR - 0.6, T - 0.18 * (i + 1) + 0.02]);
material("white-paint") box([-0.35, DEEP, 2.1], [0.35, DEEP + 0.03, 2.55]);   // Betjeman's verse
// Steps to the stage at its north end, beside the path
for (i = [0 : 3]) material("york-stone") box([-7.4 + 0.33 * i, 0.4, -0.4], [-HALF, 1.7, 0.18 * (i + 1)]);
material(BRICK) { box([-7.6, 0.02, -0.4], [-HALF, 0.38, 0.95]); box([-7.75, -0.05, -0.4], [-7.35, 0.45, 1.05]); }

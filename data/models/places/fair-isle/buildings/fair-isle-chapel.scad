use <openheritage-1.scad>

// The Methodist Chapel of 1886: grey rubble with pale stone round its pointed windows, a gabled porch on the east end and a
// bellcote over it. Zero is the middle of the outline on OpenStreetMap, and x runs along the chapel towards the
// east-south-east. Heights are judged from photographs.

WALLS = "stained-grey-stone";
TRIM = "buff-sandstone";
HALF = 3.65;
EAVES = 3.9;
RIDGE = 7.1;

module lancet(wide = 0.75, high = 2.3) opening("pointed", wide, high, depth = 0.2, fill = "leaded-panes", ring = TRIM, ring_width = 0.18);

openings() {
  union() {
    house([-6.1, -HALF], [4.1, HALF], EAVES, RIDGE, walls = WALLS, roof = "slate");
    house([4.0, -1.7], [6.2, 1.7], 2.8, 4.6, walls = WALLS, roof = "slate", overhang = 0.12);
  }
  for (x = [-3.4, 0.9]) {
    stand([-6.1, -HALF], [4.1, -HALF]) translate([x + 6.1, 0, 1.1]) lancet();
    stand([4.1, HALF], [-6.1, HALF]) translate([4.1 - x, 0, 1.1]) lancet();
  }
  stand([6.2, -1.7], [6.2, 1.7]) translate([1.7, 0, 0]) opening("pointed", 1.2, 2.6, depth = 0.3, fill = "red-door", ring = TRIM, ring_width = 0.2);
  stand([4.1, -HALF], [4.1, HALF]) translate([HALF, 0, 5.1]) opening("flat", 0.3, 0.8, fill = "louvres", ring = TRIM, ring_width = 0.15);
}

// The bellcote on the east gable, with its bell
translate([3.8, 0, RIDGE - 0.35]) {
  material(TRIM) {
    box([-0.35, -0.55, 0], [0.35, 0.55, 0.7]);
    for (y = [-0.45, 0.27]) box([-0.25, y, 0.65], [0.25, y + 0.18, 1.6]);
    box([-0.28, -0.48, 1.55], [0.28, 0.48, 1.75]);
    hull() { box([-0.28, -0.5, 1.73], [0.28, 0.5, 1.8]); box([-0.28, -0.02, 2.25], [0.28, 0.02, 2.3]); }
  }
  material("black-iron") translate([0, 0, 0.95]) turned([[0.2, 0], [0.16, 0.08], [0.1, 0.3], [0.03, 0.36]], 12);
}

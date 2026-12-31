// The lodge and the gateway beside it. x runs east-south-east and y towards the harbour; heights are metres above the sea.
// Plan, eaves and ridges are from the laser survey, and windows, porch and gateway from photographs.
use <openheritage-1.scad>
WALL = "granite-rubble"; DRESS = "pale-granite"; F = 6;       // F is the ground in front

module front() translate([7, 6, 0]) rotate(-90) children();   // x along the east front from its harbour end, -y outwards
module lights(w, h, n, transoms = []) mullioned_window(w, h, lights = n, transoms = transoms, stone = DRESS, sides = DRESS, sill = DRESS, hood = false);
module stack(x, y, foot, top, size) {
  material(WALL) box([x - size[0] / 2, y - size[1] / 2, foot], [x + size[0] / 2, y + size[1] / 2, top - 0.5]);
  material(DRESS) box([x - size[0] / 2 - 0.12, y - size[1] / 2 - 0.12, top - 0.6], [x + size[0] / 2 + 0.12, y + size[1] / 2 + 0.12, top - 0.3]);
}
module pots(x, y, top, n, gap, along = "x") material("buff-sandstone") for (i = [0 : n - 1]) let (d = (i - (n - 1) / 2) * gap)
  translate([x + (along == "x" ? d : 0), y + (along == "y" ? d : 0), top - 0.55]) cylinder(r1 = 0.2, r2 = 0.15, h = 0.95, $fn = 8);

translate([0, 0, -6]) {
  // the range along the drive, with its gable and oriel
  openings() {
    union() {
      house([0.9, -7.5], [7, 6], 11.1, 13.9, walls = WALL, roof = "slate", along = "y", overhang = 0.12, base = 5);
      house([3.9, 0], [7.55, 4.1], 11.4, 14.1, walls = WALL, roof = "slate", overhang = 0, base = 5);
      stand([7.55, 0], [7.55, 4.1]) translate([2.05, 0, 0]) gable(4.1, 11.4, 14.1, WALL, coping = DRESS, foot = 5, thick = 0.4, up = 0.25, finial = true);
      stand([7, 6], [0.9, 6]) translate([3.05, 0, 0]) gable(6.1, 11.1, 13.9, WALL, coping = DRESS, foot = 5, thick = 0.4, up = 0.25);
      stand([0.9, -7.5], [7, -7.5]) translate([3.05, 0, 0]) gable(6.1, 11.1, 13.9, WALL, coping = DRESS, foot = 5, thick = 0.4, up = 0.25);
    }
    stand([7.55, 0], [7.55, 4.1]) translate([2.05, 0, 6.95]) lights(2.3, 1.45, 4);
    stand([0.9, -7.5], [7, -7.5]) translate([3, 0, 7]) lights(1.5, 1.4, 3);
    stand([0.9, -7.5], [7, -7.5]) translate([3, 0, 10]) lights(1.1, 1.3, 2);
  }
  stand([7.55, 0], [7.55, 4.1]) translate([2.05, 0, 0]) {
    bay(2.0, 0.55, 11.55, DRESS, roof = DRESS, rise = 0.25, foot = 9.3) translate([0, 0, 9.75]) mullioned_window($wide - 0.16, 1.4, lights = $wide > 1 ? 2 : 1, stone = DRESS);
    material(DRESS) for (i = [0 : 1]) box([-0.75 - 0.15 * i, -0.2 - 0.2 * i, 8.9 + 0.2 * i], [0.75 + 0.15 * i, 0.05, 9.15 + 0.2 * i]);
  }
  // the great chimney on the harbour end, with a date stone
  material(WALL) stand([7, 6], [0.9, 6]) translate([3.05, 0, 0]) buttress(1.9, [[0.75, 10.2], [0.45, 13]], slope = 1.6, base = 5);
  stack(3.95, 6, 12, 17.3, [1.35, 0.85]); pots(3.95, 6, 17.3, 2, 0.6);
  material(DRESS) stand([7, 6], [0.9, 6]) translate([3.05, -0.78, 8.7]) box([-0.4, -0.06, 0], [0.4, 0.1, 0.8]);
  material("dark-green-paint") for (y = [4.35]) translate([7.1, y, 0]) box([0, 0, 6], [0.12, 0.12, 11.2]);
  // the range behind
  openings() {
    union() {
      house([-4.2, -7.2], [3.5, 0.3], 10.9, 13.9, walls = WALL, roof = "slate", overhang = 0.12, base = 5);
      stand([-4.2, 0.3], [-4.2, -7.2]) translate([3.75, 0, 0]) gable(7.5, 10.9, 13.9, WALL, coping = DRESS, foot = 5, thick = 0.4, up = 0.25);
    }
    stand([0.9, 0.3], [-4.2, 0.3]) translate([3, 0, 7]) lights(1.3, 1.3, 2);
    stand([-4.2, 0.3], [-4.2, -7.2]) translate([3.6, 0, 10]) lights(1.1, 1.3, 2);
  }
  stack(0.6, -3.1, 12.5, 16.8, [1.7, 0.8]); pots(0.6, -3.1, 16.8, 3, 0.5);
  house([-9.2, -7.9], [-4, -4.4], 9, 10.2, walls = WALL, roof = "slate", overhang = 0.1, base = 5);
  material(WALL) box([-12, -1.1, 5], [-4, -0.6, 8.6]);
  // the porch in the corner
  openings() {
    lean_to([6.9, -3], [8.7, 0], 8.3, 9.8, walls = WALL, roof = "stone-slate", up = "-x", base = 5);
    stand([8.7, -3], [8.7, 0]) translate([2, 0, 6.9]) lights(1.1, 1.1, 2);
    stand([8.7, -3], [8.7, 0]) translate([0.7, 0, 6]) opening("flat", 0.95, 2.1, depth = 0.4, fill = "black-boards", sides = DRESS);
  }

  // the gateway, stepped up over its arch, with a small door between it and the lodge
  stand([16.4, -3.9], [6.8, -3.9]) {
    openings() {
      material(WALL) slab(0.9) polygon([[0, 5], [9.6, 5], [9.6, 9.3], [6.3, 9.3], [6.3, 10.2], [5.4, 10.2], [5.4, 11.2], [2.7, 11.2], [2.7, 10.2], [1.8, 10.2], [1.8, 9.3], [0, 9.3]]);
      translate([4.05, 0, 6]) opening("four-centred", 2.8, 3.3, depth = 0.5, fill = "navy-door", sides = DRESS, ring = DRESS, ring_width = 0.32);
      translate([7.55, 0, 6]) opening("four-centred", 1.05, 2.2, depth = 0.5, fill = "navy-door", sides = DRESS, ring = DRESS);
    }
    material(DRESS) for (s = [[0, 1.8, 9.3], [1.8, 2.7, 10.2], [2.7, 5.4, 11.2], [5.4, 6.3, 10.2], [6.3, 9.6, 9.3]]) box([s[0] - 0.06, -0.12, s[2]], [s[1] + 0.06, 1.02, s[2] + 0.2]);
    material(WALL) for (x = [2.05, 6.05]) translate([x, 0, 0]) buttress(0.6, [[0.75, 7.4], [0.4, 9]], base = 5);
  }
}

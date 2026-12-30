use <openheritage-1.scad>

// The barn beside Change House: two floors in front and one behind, with a low store at its west end. x runs along it to the
// north-east, and the white front faces -y, to the sea. Sizes are from the laser survey, and openings from photographs and the
// official list.

WHITE = "fresh-white-paint";
STONE = "basalt-rubble";
END = 7.1;
FRONT = -3.15;
openings() {
  union() {
    house([-END, FRONT], [END, 3.15], 5.05, 7.25, STONE, "slate", overhang = 0.05);
    material(WHITE) box([-END + 0.05, FRONT - 0.03, -0.5], [END + 0.02, FRONT + 0.1, 5.0]);
  }
  for (x = [3.4, 10.6]) stand([-END, FRONT - 0.03], [END, FRONT - 0.03]) translate([x, 0, 0.05]) opening("flat", 1.1, 2.0, depth = 0.4, fill = "grey-boards", sides = WHITE);
  for (x = [6.6, 7.6, 12.2, 13.2]) stand([-END, FRONT - 0.03], [END, FRONT - 0.03]) translate([x, 0, 2.9]) opening("flat", 0.18, 1.1, depth = 0.5, fill = "shadow", sides = WHITE);
  stand([-END, FRONT - 0.03], [END, FRONT - 0.03]) translate([2.6, 0, 2.7]) opening("flat", 0.85, 1.7, depth = 0.3, fill = "grey-boards", sides = WHITE);
  stand([END, 3.15], [-END, 3.15]) translate([5.8, 0, 2.7]) opening("flat", 1.4, 1.9, depth = 0.4, fill = "grey-boards", sides = STONE);
}
openings() {
  house([-15.6, -2.75], [-END + 0.1, 2.75], 2.3, 5.1, WHITE, "slate", hip = 2.7, overhang = 0.12);
  stand([-15.6, -2.75], [-END, -2.75]) translate([5.2, 0, 0]) opening("flat", 1.5, 1.95, depth = 0.6, fill = "shadow", sides = WHITE);
}

use <openheritage-1.scad>

// The Lower Orangery at Hampton Court Palace, built for Queen Anne: one long, low storey of tall windows facing south.
//
// Metres. x runs east and y north. Zero is the terrace in front. The plan and the roof are measured from the laser survey of
// 2017. The number of openings is from the Royal Commission's account of 1937, and their sizes are estimates.

BRICK = "brick";
STONE = "ashlar";
HALF = [27.75, 3.9];    // half the length and half the depth
EAVES = 6.2;
RIDGE = 8.3;
OPENINGS = 21;
DOORS = [3, 10, 17];    // which of them are doors, counted from 0 in the west

openings() {
  house(-HALF, HALF, EAVES, RIDGE, BRICK, "slate", hip = 3.9, overhang = 0.45);
  stand([-HALF[0], -HALF[1]], [HALF[0], -HALF[1]]) for (i = [0 : OPENINGS - 1]) let (step = 2 * HALF[0] / OPENINGS, door = len(search(i, DOORS)) > 0)
    translate([(i + 0.5) * step, 0, door ? 0.15 : 0.9]) opening("flat", 1.45, door ? 4.75 : 4, 0.15, "sash-window", sill = STONE);
}
material("white-paint") box([-HALF[0] - 0.35, -HALF[1] - 0.35, EAVES - 0.45], [HALF[0] + 0.35, -HALF[1] + 0.1, EAVES - 0.2]);
material(BRICK) box([-14.2, 3.6, -0.5], [14.8, 6, 8.2]);    // the taller block against the back wall
material("lead") box([-14.1, 3.7, 8.1], [14.7, 5.9, 8.3]);

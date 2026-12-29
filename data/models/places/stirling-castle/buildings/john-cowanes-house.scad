use <openheritage-1.scad>
// The walls that are left of a house round three sides of a small court. x is roughly south-east, towards the street, and y
// north-east. Heights are above 50 m. The walls and the heights they reach are from the laser survey.

// A broken wall between two points: its thickness, how deep it starts, and the heights of its top along the way
module ruin(from, to, thick, base, tops) {
  long = norm(to - from);
  n = len(tops) - 1;
  stand(from, to) slab(thick) polygon(concat([[0, base]], [for (i = [0 : n]) [i * long / n, tops[i]]], [[long, base]]));
}
material("weathered-stone") {
  // Along the back, against higher ground
  ruin([-5, 8.5], [-5, -5.6], 0.8, -1.6, [4.7, 6.2, 5.2, 6, 3.8, 3.5, 2.8, 3.9, 2.9, 3.6, 2.8, 3.6, 4.1, 3.1]);
  // The north-east side
  ruin([8.2, 7.9], [-5, 7.9], 0.8, -2.3, [4.4, 4.5, 4.2, 4.6, 3.4, 5.5, 5.7, 5.5, 5.4, 5.3, 6.3]);
  // Along the street
  ruin([8.2, -6.6], [8.2, 7.9], 0.8, -2.8, [7.3, 6.6, 7.2, 5.2, 7.6, 6.5, 4.5, 4.2, 4.5, 4.4, 4.4, 4.4, 4.3, 4.4]);
  // Across the court, and the south-west side
  ruin([3.4, -6.4], [3.4, 6.4], 0.8, -2, [7.7, 5.4, 7, 4.4, 2.1, 2.4, 1.2, 1.4, 1.5, 1.4, 2, 1.6, 1.9]);
  ruin([-4.2, 1.2], [2.6, 1.2], 0.7, -1.6, [2.8, 1.6, 1.4, 1.5, 1.7, 1.8]);
  ruin([-0.6, -6], [3.4, -6], 0.8, -1.6, [0.8, 5.5, 7.1, 6.8, 7.7]);
  ruin([0.4, -3], [0.4, -6], 0.7, -1.6, [0.7, 3, 3.7, 0.8]);
  ruin([3.4, -7], [8.2, -7], 0.8, -2.2, [4, 1.9, 2, 1.9, 1.9, 7.3]);
}

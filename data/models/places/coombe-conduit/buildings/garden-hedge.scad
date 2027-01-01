use <openheritage-1.scad>

// The hedge round two sides of the garden. Zero is its north-west corner, x is east and y is north. Each point is
// [x, y, height of the ground], along the line on OpenStreetMap. Its height and width are guesses.
LINE = [[52.13, 21.74, 4.64], [45.62, 19.02, 4.57], [39.1, 16.3, 4.1], [32.58, 13.59, 3.85],
  [26.07, 10.87, 3.36], [19.55, 8.15, 2.12], [13.03, 5.44, 1.27], [6.52, 2.72, 0.75],
  [0.0, 0.0, 0.1], [3.17, -8.59, 0.05], [6.34, -17.17, 0.0], [10.64, -15.58, -0.08],
  [12.54, -20.65, -0.39], [14.44, -25.71, -0.91], [16.33, -30.78, -0.91]];

hedge(LINE, width = 1.1, height = 1.5, narrow = 0.08, round = 0.1, plant = "box-hedge");
hedge(LINE, width = 1.02, height = 1.53, narrow = 0.1, round = 0.1, plant = "clipped-top", base = 1.42);

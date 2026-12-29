use <openheritage-1.scad>

// The green iron taps along the streets of Ticknall. Each place is from the National Heritage List, and the ground there
// from the laser survey. They are all drawn like the one by the Methodist chapel, which is in a photograph. Which way
// each one faces is a guess.
TAPS = [
  [-263.7, -190.8, 9.50], [281.5, 322.9, -1.99], [-312.2, -281.0, 11.98], [-183.8, 40.3, 5.72],
  [76.9, 310.1, -2.34], [-324.0, -386.0, 14.62], [-189.6, -2.1, 6.71], [136.2, 325.8, -2.72],
  [188.0, 348.6, -3.28], [330.3, 391.6, -4.19]
];
material("verdigris") for (at = TAPS) translate(at) {
  turned([[0.18, -0.3], [0.18, 0.1], [0.13, 0.14], [0.13, 0.9], [0.2, 0.96], [0.2, 1.04], [0.17, 1.12], [0.1, 1.2], [0.05, 1.23], [0.03, 1.32], [0, 1.33]], sides = 14);
  bar([0, 0, 0.8], [0, -0.28, 0.8], 0.07);
}

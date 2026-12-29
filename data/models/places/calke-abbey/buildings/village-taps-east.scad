use <openheritage-1.scad>

// The green iron taps at the east end of Ticknall. Each place is from the National Heritage List, and the ground there
// from the laser survey. They are all drawn like the one by the Methodist chapel, which is in a photograph. Which way
// each one faces is a guess.
TAPS = [
  [294.7, 171.3, -4.98], [-136.2, 100.1, -5.22], [5.1, 106.9, -5.98]
];
material("verdigris") for (at = TAPS) translate(at) {
  turned([[0.18, -0.3], [0.18, 0.1], [0.13, 0.14], [0.13, 0.9], [0.2, 0.96], [0.2, 1.04], [0.17, 1.12], [0.1, 1.2], [0.05, 1.23], [0.03, 1.32], [0, 1.33]], sides = 14);
  bar([0, 0, 0.8], [0, -0.28, 0.8], 0.07);
}

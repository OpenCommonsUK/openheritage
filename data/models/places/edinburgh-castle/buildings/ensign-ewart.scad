// Ensign Ewart’s tomb. Lengths are in metres, and zero is 107.4 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
material("granite") { box([-1.5, -0.8, -0.5], [1.5, 0.8, 0.3]); box([-1.35, -0.68, 0.29], [1.35, 0.68, 1.55]); }

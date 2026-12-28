// The suspension footbridge over the River Tern. Lengths are in metres. x runs along the bridge, from the north-west to the
// south-east. Zero is in the middle, at the height of the walkway, 46.8 m above the sea. The walkway is where the laser survey found it.

use <openheritage-1.scad>

ENDS = [-13, 9];
HALF_WIDTH = 0.8;

material("timber") box([ENDS[0], -HALF_WIDTH, -0.15], [ENDS[1], HALF_WIDTH, 0]);

use <openheritage-1.scad>
// A powder magazine inside its blast wall. x is across it and y along it, towards the north. Heights are above 104.8 m.
house([-4.6, -11.6], [5.1, 9], 2.9, 6.2, "weathered-stone", "slate", along = "y");
material("weathered-stone") for (w = [[[-8, -9], [-6.2, 13.4]], [[-6.8, 12], [2, 13.4]], [[-7.4, -14], [1, -12.6]]])
  box([w[0][0], w[0][1], -3], [w[1][0], w[1][1], 3.6]);

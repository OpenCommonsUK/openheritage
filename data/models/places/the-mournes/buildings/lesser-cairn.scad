use <openheritage-1.scad>

// The Lesser Cairn: a heap of loose granite. Its size is from Wikipedia, about 4.5 m high and 17 m across. The ground falls
// away steeply here, so the heap goes well below zero to meet it on the downhill side.

across = 17;
high = 4.5;

material("bare-rock") translate([0, 0, -5]) turned([[across / 2 + 3, 0], [across / 2, 5], [across * 0.36, 5 + high * 0.45],
  [across * 0.2, 5 + high * 0.8], [across * 0.07, 5 + high]], sides = 14);

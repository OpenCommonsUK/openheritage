use <openheritage-1.scad>

// OSM walls, with the ridge and eaves read from the 2012 laser surface.
// North gable and flanking towers from NHLE 1226284. The western
// offices are lower than the hall windows in Commons 175371966.
HALF = 12;
EAVES = 10.9;
RIDGE = 26.6;
NORTH = 37.5;
STONE = "buff-sandstone";
TRIM = "pale-golden-stone";

module light(w,h) {
  material(TRIM) slab(0.3,0.2) arch("pointed",w+0.7,h+0.5,w*0.52);
  material("tracery-window") slab(0.2,0.25) arch("pointed",w,h,w*0.52);
}

house([-HALF,-40],[HALF,NORTH],EAVES,RIDGE,STONE,"dark-slate",along="y",base=-3);
for (s=[-1,1]) {
  translate([s*11.1,NORTH,0]) {
    material(STONE) box([-3.65,-4.5,-1],[3.65,3.8,20.2]);
    for (z=[1,8,14,19]) material(TRIM) box([-3.9,-4.7,z],[3.9,4,z+0.4]);
    material(STONE) battlements([[-3.65,-4.5],[3.65,-4.5],[3.65,3.8],[-3.65,3.8]],0.56,20,20.6,21.5,closed=true);
    for (a=[90,180,270]) rotate(a) translate([0,a==180 ? -3.8 : -3.65,0])
      for (z=[3,10,15]) translate([0,0,z]) light(1.05,2.7);
  }
  for (i=[0:11]) translate([s*HALF,-36+i*6.28,0]) rotate(s*90) {
    translate([0,0,7.6]) light(2.85,3.05);
    material(TRIM) translate([2.6,-1.1,-0.6]) cube([1,1.3,13.2]);
    material(TRIM) translate([3.1,-0.59,12.6]) cylinder(h=1.8,r1=0.65,r2=0.1,$fn=4);
  }
}
translate([0,NORTH,0]) rotate(180) {
  translate([0,0,8.6]) light(12,13.8);
  for (x=[-4.5:1.5:4.5]) material(TRIM)
    translate([x-0.1,-0.46,8.6]) cube([0.2,0.3,13-abs(x)*0.81]);
  material(TRIM) translate([-6.6,-0.48,12.4]) cube([13.2,0.4,0.25]);
  material("dark-stone") slab(0.2,0.43) arch("pointed",7.8,8,3.1);
  material("door") slab(0.2,0.48) arch("pointed",6.4,7.3,3);
  material(TRIM) translate([0,0,RIDGE-0.5]) cylinder(h=3.1,r1=0.74,r2=0.08,$fn=8);
}
// The range against the long west wall.
house([-18,-37],[-12,31],6.1,7.6,TRIM,"slate",along="y",base=-3);
for (i=[0:4]) translate([-18,-26+11.5*i,0]) rotate(-90) {
  house([-1.2,-4],[1.2,1],7.7,9.3,STONE,"slate",along="y",base=-3);
  translate([0,-4,3]) light(1.4,3.5);
  for (x=[2.5,5.5,8.5]) translate([x,0,2.2]) light(1.95,3.5);
}
house([-34,23],[-14,37],6,9,TRIM,"slate",base=-1.1);
for (i=[0:4]) translate([-31+i*3.5,37,1]) rotate(180) light(2.35,4.4);

use <openheritage-1.scad>

// OSM footprint including corner shafts. Published dial and overall height
// (Big Ben, Wikipedia). Intermediate levels scaled from Commons 3668596.
SIDE = 12;
DIAL = 6.9;
CENTRE = 55;
TOP = 96;
STONE = "pale-golden-stone";
TRIM = "smooth-buff-stone";
BLUE = "deep-blue-paint";
GOLD = "gold-leaf";

module stage(w, z, h, m) {
  material(m) translate([-w/2,-w/2,z]) cube([w,w,h]);
}

module taper(w, end, z, h) {
  material("dark-slate") translate([0,0,z])
    linear_extrude(height=h,scale=end/w) square(w,center=true);
}

module disc(r, depth, m) {
  material(m) rotate([90,0,0]) cylinder(r=r,h=depth,$fn=48);
}

module stroke(x, z, w, h, angle=0) {
  material(BLUE) translate([x,-0.23,z]) rotate([0,angle,0])
    translate([-w/2,0,-h/2]) cube([w,0.06,h]);
}

module clock() {
  disc(DIAL/2+0.33,0.06,GOLD);
  disc(DIAL/2+0.14,0.09,BLUE);
  disc(DIAL/2,0.12,"white-paint");
  disc(2.57,0.14,BLUE);
  disc(2.48,0.16,"white-paint");
  for (i=[0:59]) rotate([0,i*6,0])
    stroke(0,3.37,0.036,i%5==0 ? 0.21 : 0.11);
  // Roman hours, upright at noon and radial round the dial.
  for (i=[1:12]) rotate([0,i*30,0]) {
    n = [0,1,2,3,-1,0,1,2,3,-1,0,1,2][i];
    offset = i<4 ? 0 : -n*0.082;
    if (i>=4) for (s=[-1,1])
      stroke(offset+(i<9 ? s*0.105 : 0),2.95,0.071,0.61,s*20);
    if (n!=0) for (k=[1:abs(n)])
      stroke(i<4 ? (k-(n+1)/2)*0.16 : offset+sign(n)*(0.18+k*0.15),2.95,0.072,0.58);
  }
  for (hand=[[305,1.96,0.19],[60,2.95,0.12]])
    rotate([0,hand[0],0]) material(BLUE)
      translate([-hand[2]/2,-0.31,-0.44]) cube([hand[2],0.1,hand[1]+0.44]);
  disc(0.23,0.35,GOLD);
}

stage(SIDE,-0.8,65.8,STONE);
for (z=[1,10,19,28,37,46,49,60,64]) stage(12.55,z,0.42,TRIM);
for (z=[48.5,50,59.7,64.5]) stage(12.7,z,0.18,GOLD);
for (a=[0:90:270]) rotate(a) {
  translate([0,-6,CENTRE]) clock();
  for (x=[-4:1.6:4]) {
    material("golden-stone") translate([x-0.44,-6.04,1.4]) cube([0.88,0.09,44.5]);
    material(TRIM) translate([x-0.14,-6.25,1.4]) cube([0.28,0.29,44.5]);
  }
  for (x=[-4:1:4], z=[46.6,61])
    material("dark-stone") translate([x,-6,z]) slab(0.1,0.1) arch("pointed",0.63,2.3,0.55);
  for (x=[-4.9,4.9]) material(GOLD) translate([x-0.11,-6.26,50]) cube([0.22,0.3,9.7]);
  translate([5.8,-5.8,0]) {
    material(TRIM) cylinder(r=0.87,h=65.5,$fn=8);
    material("slate") translate([0,0,65.4]) cylinder(r1=0.84,r2=0.1,h=3.6,$fn=8);
    material(GOLD) translate([0,0,69]) cylinder(r=0.1,h=1.5,$fn=6);
  }
}
taper(11.9,5.12,64.65,7.85);
stage(5.18,72.5,6.1,"black-iron");
for (z=[72.5,73.2,78.2]) stage(5.6,z,0.34,GOLD);
for (a=[0:90:270]) rotate(a) {
  for (x=[-2.56:0.64:2.56]) material(GOLD) translate([x-0.09,-2.75,73.1]) cube([0.18,0.19,5.2]);
  for (z=[67,70],x=[-2.5,0,2.5]) material("black-iron")
    translate([x-0.31,-6.65+(z-65)*0.37,z]) cube([0.62,1,0.95]);
}
taper(5.35,0.37,78.6,13.9);
material(GOLD) translate([0,0,92.4]) cylinder(r=0.16,h=TOP-92.4,$fn=8);
for (z=[92.5,94.3,95.6]) material(GOLD) translate([0,0,z]) sphere(r=0.37,$fn=8);

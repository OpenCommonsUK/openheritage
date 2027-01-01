// Victoria Memorial, viewed across the forecourt in Commons 6488843.
// EA laser profile, rounded to the main changes in slope. The last
// returns at the top miss the wing tips. Figures are simple silhouettes.
use <openheritage-1.scad>

marble = "portland-stone";
gold = "gold-leaf";
module figure(h,m) scale([h,h,h]) material(m) {
  turned([[0.22,0],[0.2,0.12],[0.15,0.5],[0.17,0.71],[0.06,0.8],[0.06,0.85]],12);
  translate([0,0,0.9]) sphere(r=0.105,$fn=12);
}
material(marble) {
  turned([[7,-1.7],[7,0.1],[6.7,0.1],[6.7,0.32],[6.35,0.32],[6.35,0.54],
          [5.45,0.54],[5.45,0.84],[4.9,1.1],[4.6,3.8],[4.93,4.1],[4.93,4.45],
          [3.6,4.45],[3.6,5.1],[2.65,5.6],[2.2,12.4],[2.65,12.7],[2.65,13.2],
          [2.4,13.2],[1.75,14.4],[0.7,14.8]],32);
  for(a=[0:90:270]) rotate([0,0,a]) {
    translate([0,-3.6,4.4]) cylinder(r=1.38,h=0.75,$fn=16);
    translate([0,-2.14,8.5]) scale([1,0.45,1.5]) sphere(r=1.45,$fn=16);
    translate([0,-3.5,5.15]) figure(3.9,marble);
  }
}
for(s=[-1,1]) translate([s*0.94,0,14]) rotate([0,s*13,0]) figure(2.4,gold);
material(gold) translate([0,0,15.95]) sphere(r=0.88,$fn=14);
translate([0,0,16.65]) {
  figure(3.9,gold);
  for(s=[1,-1]) scale([s,1,1]) material(gold) {
    translate([0,0.52,0]) slab(0.25) polygon([[0.22,2.3],[1.15,2.8],[2.58,4.7],[2.37,3.34],[1.95,2.4],[1.17,1.92],[0.43,1.8]]);
    translate([0.38,0,2.64]) rotate([0,52,-26]) cylinder(r1=0.21,r2=0.11,h=1.66,$fn=10);
  }
}

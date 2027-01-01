// Victoria Memorial, local -y looks down The Mall. Dimensions in metres.
// The lower courses follow the Environment Agency laser profile. The groups
// are silhouettes based on Commons 131529568 (front) and 6488843 (side).
use <openheritage-1.scad>

stone = "marble";
gold = "gold-leaf";
dais = 5.15;
globe = 15.95;
victory = globe+0.7;

// A tapered limb between two points, with rounded ends.
module stroke(a,b,r,t) hull() {
  translate(a) sphere(r=r,$fn=8);
  translate(b) sphere(r=t,$fn=8);
}

module seated(h,crown=false) scale([h,h,h]) {
  // Drapery falls from the knees to the projecting foot of the plinth.
  hull() {
    translate([0,-0.16,0]) scale([1,0.82,1]) cylinder(r=0.28,h=0.06,$fn=12);
    translate([0,-0.13,0.38]) scale([1,1.22,1]) sphere(r=0.21,$fn=12);
    translate([0,0.04,0.55]) sphere(r=0.16,$fn=10);
  }
  stroke([0,0.04,0.47],[0,0,0.71],0.16,0.19);
  stroke([0,0,0.79],[0,-0.04,0.91],0.075,0.105);
  if(crown) translate([0,-0.04,0.965]) cylinder(h=0.078,r1=0.085,r2=0.11,$fn=10);
  for(s=[-1,1]) {
    stroke([s*0.15,0,0.72],[s*0.21,-0.08,0.5],0.085,0.065);
    stroke([s*0.21,-0.08,0.5],[s*0.13,-0.26,0.46],0.067,0.05);
    for(f=[1,2]) stroke([s*f*0.064,-0.32,0.39],[s*f*0.09,-0.35,0.045],0.033,0.052);
  }
}

// The stepped base is about 13.2 m across in the survey. Fit the horizontal
// profile to that diameter, keeping the measured heights of the courses.
diameter = 13.16;
scale([diameter/14,diameter/14,1]) {
  material(stone) {
    turned([[7,-1.7],[7,0.1],[6.7,0.1],[6.7,0.32],[6.35,0.32],[6.35,0.54],
            [5.45,0.54],[5.45,0.84],[4.9,1.1],[4.6,3.8],[4.93,4.1],[4.93,4.45],
            [3.6,4.45],[3.6,5.1],[2.65,5.6]],40);
    // Four flat faces with a moulded cap and a stepped transition to the globe.
    rotate([0,0,45]) turned([[3.19,5],[3.02,12.21],[3.47,12.46],[3.47,12.69],
                             [3.25,12.7],[3.25,13.07],[3.55,13.08],[3.55,13.3],
                             [2.78,13.54],[2.23,14.4],[1.1,14.86]],4);
    for(a=[0:90:270]) rotate([0,0,a]) {
      translate([0,-3.6,4.38]) turned([[1.48,0],[1.35,0.26],[1.35,0.61],[1.45,0.67],[1.45,0.77]],20);
      translate([0,-2.11,5.2]) slab(0.18,0.34) arch("round",3.42,5.53);
      translate([0,-2.37,5.3]) slab(0.15,0.23) arch("round",3,5.14);
      for(s=[-1,1]) translate([s*1.94,-2.09,5.15]) cylinder(h=7.1,r=0.22,$fn=10);
      translate([0,-3.22,dais-0.03]) seated(a==0?4.44:3.85,a==0);
      for(s=[-1,1]) translate([s*1.37,-2.64,4.45]) rotate([0,0,22*s]) seated(2.42);
      translate([0,-4.75,2.52]) rotate([90,0,0]) cylinder(r=0.78,h=0.19,$fn=18);
    }
  }

  material(gold) {
    for(s=[-1,1]) translate([s*1.12,-0.23,13.48]) rotate([0,0,s*50]) seated(2.77);
    translate([0,0,14.4]) cylinder(r1=1.12,r2=0.62,h=1.1,$fn=18);
    translate([0,0,globe]) sphere(r=0.88,$fn=18);
    translate([0,0,victory]) {
      // Winged Victory. Folds of the skirt sweep out behind one foot.
      stroke([0,0,0.06],[0,-0.09,1.54],0.22,0.36);
      translate([0,0,0.53]) turned([[0.7,0],[0.83,0.16],[0.68,0.61],[0.4,1.44],
                                  [0.52,2.12],[0.37,2.4],[0.16,2.55],[0.15,2.76]],16);
      translate([0,-0.05,3.5]) scale([0.89,1,1.14]) sphere(r=0.35,$fn=12);
      for(s=[-1,1]) scale([s,1,1]) {
        stroke([0.41,0,2.77],[0.88,-0.48,2.35+s*0.52],0.18,0.12);
        stroke([0.88,-0.48,2.35+s*0.52],[1.12,-0.72,2.54+s*0.91],0.125,0.1);
        translate([0,0.33,0]) rotate([0,0,17]) {
          slab(0.23,0.06) polygon([[0.21,2.29],[1.15,2.87],[2.58,4.7],[2.28,3.26],[1.73,2.52],[1.24,2.1],[0.38,1.86]]);
          for(i=[0:5]) stroke([0.46,0,2.18+i*0.098],[1.44+i*0.217,0,2.21+i*0.465],0.113,0.036);
        }
      }
    }
  }
}

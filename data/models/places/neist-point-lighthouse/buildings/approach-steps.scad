use <openheritage-1.scad>

// Each run rises from a to b. The width and the side chosen for the ramp are estimates.
width = 1.65;
module flight(a,b,count,rail) {
  d=b-a;
  run=norm([d.x,d.y]);
  step=run/count;
  translate(a+[0,0,0.16]) rotate(atan2(d.y,d.x)) {
    rise=d.z/count;
    pitch=atan2(d.z,run);
    // Recessed joints, darker risers and separate worn nosings. Concrete except way 334724372.
    for (j=[0:count-1]) let(top=(j+1)*rise+0.19) {
      material("weathered-concrete")
        translate([j*step,-width/2,top-1.42]) cube([step,width,1.35]);
      material(count==28 ? "worn-flagstone" : "concrete")
        translate([j*step-0.017,-width/2-0.014,top-0.075]) cube([step-0.009,width+0.028,0.075]);
    }
    if (rail) {
      // A sloping strip alongside the steps. The side and the spacing of the posts are estimates.
      material("weathered-concrete") translate([0,-0.66,0.23]) rotate([0,-pitch,0])
        translate([0,-0.23,-0.24]) cube([norm(d),0.46,0.24]);
      material("concrete") bar([0,-0.87,0.26],[run,-0.87,d.z+0.26],0.085);
      posts=ceil(run/1.85);
      material("iron") {
        bar([0,0.75,1.28],[run,0.75,d.z+1.28],0.066);
        for (j=[0:posts]) let(t=j/posts)
          bar([run*t,0.75,d.z*t],[run*t,0.75,d.z*t+1.28],0.06);
      }
      material("black-iron") for (j=[0:posts]) let(t=j/posts)
        translate([run*t,0.75,d.z*t+1.24]) cylinder(h=0.075,r=0.055,$fn=8);
    }
  }
}

// OpenStreetMap way 35259499, 10 treads
flight([17.77, 36.94, 15.73], [26.57, 39.48, 17.37], 10, false);
// OpenStreetMap way 334724372, 28 treads
flight([36.31, -5.99, 8.55], [22.51, 27.39, 14.52], 28, false);
// OpenStreetMap way 334724367, 46 treads
flight([0.0, 0.0, 0.0], [3.29, -2.23, 0.61], 7, true);
flight([3.29, -2.23, 0.61], [11.72, -6.46, 1.81], 17, true);
flight([11.72, -6.46, 1.81], [15.89, -9.09, 1.9], 9, true);
flight([15.89, -9.09, 1.9], [21.52, -13.37, 2.29], 13, true);
// OpenStreetMap way 334724374, 39 treads
flight([-62.14, 22.61, -14.07], [-49.78, 21.83, -9.96], 15, true);
flight([-49.78, 21.83, -9.96], [-38.15, 19.89, -6.39], 15, true);
flight([-38.15, 19.89, -6.39], [-30.96, 18.09, -3.27], 9, true);

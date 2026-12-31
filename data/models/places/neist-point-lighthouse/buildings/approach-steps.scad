use <openheritage-1.scad>

// Each run rises from a to b. The width and the side chosen for the ramp are estimates.
width = 1.65;
module flight(a,b,count,rail) {
  d=b-a;
  run=norm([d.x,d.y]);
  step=run/count;
  translate(a+[0,0,0.16]) rotate(atan2(d.y,d.x)) {
    material("weathered-concrete") for (j=[0:count-1])
      translate([j*step,-width/2,(j+1)*d.z/count-1.09]) cube([step+0.04,width,1.28]);
    if (rail) {
      material("concrete") bar([0,-0.62,0.09],[run,-0.62,d.z+0.09],0.48);
      material("iron") {
        bar([0,0.75,1.19],[run,0.75,d.z+1.19],0.08);
        for (j=[0:ceil(run/2)]) let(t=j/ceil(run/2))
          bar([run*t,0.75,d.z*t],[run*t,0.75,d.z*t+1.19],0.075);
      }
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

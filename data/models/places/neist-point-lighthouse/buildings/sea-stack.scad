use <openheritage-1.scad>

// Waterline relative to the centre of OpenStreetMap way 334725371.
// Estimated 11 m crown against the cliff in commons-82742235.
shore = [[10.68, -1.98], [7.78, 11.78], [-2.62, 15.74], [-8.91, 2.33], [-10.29, -5.98], [-10.4, -12.1], [-6.24, -12.72], [6.12, -11.66]];
material("wet-rock") translate([0,0,-3]) linear_extrude(height=4.2,scale=0.94) polygon(shore);

// Angular shafts, each with a separate dark tidal band and a chipped sloping top.
module shaft(x,y,w,d,h,turn,lean) {
  wet=min(1.48+0.29*sin(33*x+71*y),0.77*h);
  shape=[[-0.52,-0.23],[-0.12,-0.53],[0.48,-0.31],[0.54,0.22],[0.16,0.51],[-0.41,0.39]];
  translate([x,y,0]) rotate(turn) scale([w,d,1]) {
    material("wet-rock") translate([0,0,-3]) linear_extrude(height=wet+3,scale=0.94) polygon(shape);
    material(lean>0 ? "crag" : "dark-rock")
      translate([0,0,wet-0.03]) linear_extrude(height=h-wet,scale=0.89) polygon(shape);
    material(h>7 ? "bare-rock" : "crag")
      translate([0,0,h-min(0.1*h,0.56)]) multmatrix([[1,0,0,0],[0,1,0,0],[lean*min(8,h),0.13*sin(x*17)*min(6,h),1,0],[0,0,0,1]])
        linear_extrude(height=min(0.19*h,1.08),scale=0.68) scale(0.89) polygon(shape);
    // Short, narrower ribs break up the seaward faces.
    if (h>3) for (a=[117,161,205,256]) rotate(a) translate([0.46,0,0]) {
      material("wet-rock") translate([0,0,-1.7]) cylinder(r1=0.19,r2=0.145,h=wet+1.68,$fn=6);
      material("crag") translate([0,0,wet-0.04]) rotate([0,0,x*19])
        multmatrix([[1,0,0,0],[0,1,0,0],[2.5,-1,1,0],[0,0,0,1]])
          cylinder(r1=0.156,r2=0.11,h=(h-wet)*(0.69+0.22*cos(a*y)),$fn=5);
    }
  }
}
// Interlocking columns with a lower shelf towards the open sea.
for (row=[
  [-4,6,6,7,6.8,18,0.12], [0,9,6.8,9,8.9,37,-0.11], [4,8,7,7,7.8,9,0.09],
  [6,4,5.8,6,9.3,32,0.13], [2,3,7,9,10.8,6,-0.12], [-2,3,5,8,10.1,17,0.09],
  [-6,1,4,8,7.5,4,-0.13], [-3,-3,7,7,9.3,26,0.12], [2,-4,6,8,9.8,32,-0.09],
  [6,-3,5,7,7.4,8,0.09], [-7,-5,6,7,5.4,19,0.12], [-6,-9,6,5,3.8,32,-0.13],
  [0,-9,7,6,5.7,5,0.09], [4,-8,5,6,4.2,23,-0.13], [-9,-1,4,6,4.8,11,-0.08],
  [-10,-8,4,6,1.9,55,0.1], [-9,6,3,4,2.4,24,-0.07], [-4,11,4,5,3.2,71,0.12],
  [-13,2,3,5,1.1,37,0.04], [-15,-5,2,3,0.7,25,-0.04], [2,-16,4,5,1.6,62,-0.08],
  [5,-17,2,4,0.9,20,0.06], [9,-15,3.7,3,1.2,78,-0.07], [19,-9,5,7,2.5,21,0.11],
  [24,-7,7,5,3.7,18,-0.13], [27,-10,5,4,1.2,41,0.06], [32,-11,6,5,2.7,51,-0.1]
]) shaft(row.x,row.y,row.z,row[3],row[4],row[5],row[6]);

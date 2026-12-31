use <openheritage-1.scad>

// Irregular piles below the northern cliff, relative to the bend in the mapped coastline.
// Half a metre above datum is the water surface. The block sizes are estimates.
module pile(x,y,span,depth,h,n) {
  for(i=[0:n-1]) let(
    a=137.5*i+13*x, u=sqrt(i/n), w=span*(0.19+0.07*sin(63*i)), z=h*(1-0.79*u)*(1+0.29*cos(91*i)),
    wet=min(z*0.86,0.82+0.24*sin(a))
  ) translate([x+span*u*cos(a),y+depth*u*sin(a),0]) rotate(a)
    scale([w*1.6,w,1]) {
      material("wet-rock") translate([0,0,-2.5]) cylinder(h=wet+2.5,r1=1.1,r2=0.9,$fn=6);
      material(i%4==0 ? "dark-rock" : "crag")
        translate([0,0,wet-0.12])
          multmatrix([[1,0,0,0],[0,1,0,0],[0.13*z*sin(a),0.17*z*cos(a),1,0],[0,0,0,1]])
            cylinder(h=z-wet+0.12,r1=0.91,r2=0.55+0.2*sin(43*i),$fn=5+i%3);
    }
}
pile(-40,-13,8,4,4.1,22);
pile(-29,-4,10,5,5.3,29);
pile(-18,1,8,4,3.6,20);
pile(-6,0,7,6,4.5,24);
pile(7,-1,10,5,3,31);
pile(22,-2,7,5,5.8,24);
pile(33,-5,9,5,4.3,26);
pile(12,9,3,2,1.5,8);

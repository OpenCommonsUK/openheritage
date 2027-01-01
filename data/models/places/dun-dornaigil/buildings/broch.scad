// Dun Dornaigil. Metres from the mapped ring centre, entrance towards local -y.
// The catalogue gives about 7 m. The low circuit and batter are estimated
// from commons-135256222 and 149910877, the front from 131182201 and 7327902.
// Diameter, depth of rubble, wall thickness and course sizes are guesses.
use <openheritage-1.scad>

R = 7.3;
RI = 3.65;
FOOT = -0.65;
BATTER = .135;
DOOR = 1.12;
HEAD = .88;
// Approximate course boundaries by the doorway. Upper stones are thinner.
// Each row in BREAK gives height, left and right limits in degrees from
// the lintel. The shoulder on the right breaks back sharply below the top.
BEDS = [0,.28,.44,.69,HEAD,1.08,1.35,1.49,1.78,1.98,2.18];
BREAK = [[2.18,-43,32],[2.46,-40,30],[2.72,-37,28],[3.1,-34,24],
         [3.4,-32,23],[3.9,-29,20],[4.4,-26,20],[4.65,-25,17],
         [5.24,-24,19],[5.49,-22,16],[5.93,-20,18],
         [6.16,-16,7],[6.41,-14,6],[6.74,-9,3],[6.91,-7,1],[7,-5,-1]];
function noise(n) = let(v=sin(17.23*n+8)*4358.1) v-floor(v);
function radius(z) = R-BATTER*z;
function polar(a,r,z) = [r*sin(a),-r*cos(a),z];
// The two end sections of a stone run from the inner foot outwards,
// then up the exposed face and back to the inner top.
module between(left,right) {
    n=len(left);
    faces=concat([[for(i=[0:n-1]) i],[for(i=[n-1:-1:0]) i+n]],
        [for(i=[0:n-1]) each let(j=(i+1)%n) [[i,i+n,j+n],[i,j+n,j]]]);
    polyhedron(concat(left,right),[for(f=faces) [for(i=[len(f)-1:-1:0]) f[i]]],convexity=4);
}

// Beds wander around the circumference. Use the same curve along the
// adjoining faces, flattening out where the lintel rests on both jambs.
function bed(a,z) = z + min(1,abs(sin(a/2))*8) *
    (.042*sin(8*a+240*z)+.023*sin(29*a-130*z)+.024*sin(15*a+224*z)+.049*sin(4*a+64*z));

function end_face(a,b,t,r,hand,seed) =
    let(h=t-b, cut=noise(seed), chip=noise(seed+2),
        foot=a+hand*.78*cut, top=a+hand*.82*chip,
        inner=radius(b)-.29) [
    polar(a,inner,b), polar(foot,r-.024,b),
    polar(a,r,b+h*(.045+.23*cut)),
    polar(a+hand*.16,r-.038*chip,t-h*(.065+.24*chip)),
    polar(top,r-.019-.017*cut,t), polar(a,inner,t)];

// Richard Webb's view shows a pale foot to the left of the opening,
// an olive crust higher up and a darker strip down the broken right edge.
// Library finishes describe appearance only. The stone type is unknown.
function stone(a,z,s) =
    let(x=atan2(sin(a),cos(a)), patch=.1*sin(a*22+z*104)+.13*sin(9*a-82*z),
        shoulder=x>8+4*sin(120*z) && x<52,
        crust=clamp01(.12+.15*(z-1)-.012*x+patch))
    z<1.6 && x<12 && x> -60 && s<.58 ? (s<.13 ? "pale-granite" : "granite-rubble") :
    shoulder && s<.65+patch ? (s<.33 ? "lichened-sarsen" : "darkened-stone") :
    z>1.3 && abs(x)<55 && s<crust ? (s<crust*.48 ? "lichened-stone" : s<crust*.75 ? "lichened-sarsen" : "gravestone") :
    s<.21 ? "lichened-stone" : s<.44 ? "granite-rubble" :
    s<.67 ? "lichened-sarsen" : s<.83 ? "bare-rock" : "stained-grey-stone";
function clamp01(x) = min(1,max(0,x));

// Vary each end independently. A thin packing slab sometimes takes
// the place of the lower part of a larger stone.
module block(a,c,b1,b2,t1,t2,r,seed) {
    material(stone((a+c)/2,b1,noise(seed+53))) between(
        end_face(a,b1,t1,r,1,seed),
        end_face(c,b2,t2,r+.063*(noise(seed+29)-.5),-1,seed+21));
}

module course(lo,hi,b,t,k) {
    r=radius(b);
    span=hi-lo;
    count=max(1,round(span*PI/180*r/(b<2.18 ? .637+.18*noise(k) : .37+.16*noise(k))));
    function edge(i) = lo+span/count*(i+(i==0 || i==count ? 0 : .85*(noise(i+137*k)-.5)));
    for(i=[0:count-1]) {
        a=edge(i)+.036;
        c=edge(i+1)-.036;
        seed=137*k+i;
        depth=.076*(noise(seed+3)-.57);
        // Keep the broken ends rough, but avoid long unsupported slabs.
        lip=b>2 && (i==0 || i==count-1) ? .065*noise(seed) : 0;
        rr=r+depth+lip;
        b1=bed(a,b)+.006;
        b2=bed(c,b)+.006;
        t1=bed(a,t)-.006;
        t2=bed(c,t)-.006;
        // Some large stones at the foot span two courses. Where two
        // smaller stones fit instead, their joint can run obliquely.
        if(b<2.18 && noise(seed+88)>.22) {
            h1=b1+(.33+.32*noise(seed+38))*(t1-b1);
            h2=b2+(.33+.32*noise(seed+75))*(t2-b2);
            m=(a+c)/2;
            if(c-a>7 && noise(seed+63)<.68) {
                block(a,m-.04,b1,(b1+b2)/2,h1-.006,(h1+h2)/2-.006,rr,seed+57);
                block(m+.04,c,(b1+b2)/2,b2,(h1+h2)/2-.006,h2-.006,rr-.023,seed+91);
            } else block(a,c,b1,b2,h1-.006,h2-.006,rr,seed+91);
            block(a,c,h1+.006,h2+.006,t1,t2,rr-.02,seed);
        } else if(b>=2.18 && min(t1-b1,t2-b2)>.195 && c-a>3.7 && noise(seed+44)<.39) {
            h1=b1+.38*(t1-b1);
            h2=b2+.53*(t2-b2);
            block(a,c,b1,b2,h1-.006,h2-.006,rr-.038,seed+91);
            block(a,c,h1+.006,h2+.006,t1,t2,rr,seed);
        } else block(a,c,b1,b2,t1,t2,rr,seed);
    }
}

// Continuous backing visible in the joints. The wall narrows to a
// single skin high above the broad rubble-filled base.
module backing(lo,hi,b,t,inside) {
    material("stained-grey-stone") rotate([0,0,lo-90])
        rotate_extrude(angle=hi-lo,$fn=96)
            polygon([[inside,b],[radius(b)-.195,b],[radius(t)-.195,t],[inside,t]]);
}

function joint(j,lo,hi,pieces,key) = lo+(hi-lo)*(j+(j==0 || j==pieces ? 0 : .68*(noise(key+j)-.5)))/pieces;

function inner_end(a,z,h,r,d,side,seed) =
    let(x=a+side*.12, base=z+.019*sin(11*a+z*48), top=base+h-.012,
        face=r-d+.06*(noise(seed)-.5)) [
    polar(x,r+.14,base), polar(x,face,base),
    polar(x+.12*side,face+.025,top-.12*h),
    polar(x+.18*side,face+.06,top), polar(x,r+.14,top)];

gap=asin(DOOR/2/(R-.4));
backing(gap,360-gap,FOOT,HEAD+.02,RI);
backing(0,360,HEAD,2.15,RI);
for(k=[0:2:len(BEDS)-2]) {
    g=BEDS[k]<HEAD ? gap : 0;
    start=g>0 ? g : 5*noise(k);
    course(start,360-g+(g>0 ? 0 : start),BEDS[k],BEDS[k+2],k+1);
}
for(i=[0:len(BREAK)-2]) {
    b=BREAK[i][0];
    t=BREAK[i+1][0];
    lo=BREAK[i][1];
    hi=BREAK[i][2];
    backing(lo+.24,hi-.24,b-(i==0 ? .19 : .018),t-.008,radius(b)-(2.3-.235*b-.22*max(0,b-5.8)));
    // Broken courses on the inward slope, after commons-7327922.
    // The backs run into the core. Exposed ends vary in depth and tilt.
    inner=radius(b)-(2.3-.235*b-.22*max(0,b-5.8));
    rows=max(1,round((t-b)/.22));
    for(row=[0:rows-1]) {
        z=b+row*(t-b)/rows;
        h=(t-b)/rows;
        key=i*193+row*31;
        pieces=max(1,round((hi-lo)*PI/180*inner/(.51+.24*noise(key))));
        for(j=[0:pieces-1]) {
            seed=key+j;
            a=joint(j,lo,hi,pieces,key);
            c=joint(j+1,lo,hi,pieces,key);
            depth=.052+.114*noise(seed+47);
            shade=noise(seed+24);
            material(shade<.28 ? "darkened-stone" : shade<.57 ? "bare-rock" :
                shade<.78 ? "stained-grey-stone" : "lichened-stone")
                between(inner_end(c,z,h,inner,depth,-1,seed+7),inner_end(a,z,h,inner,depth,1,seed));
        }
    }
    n=ceil((t-b)/.245);
    for(j=[0:n-1]) {
        k=30+4*i+j;
        course(lo+.9*noise(k),hi-.9*noise(k+8),b+j*(t-b)/n,b+(j+1)*(t-b)/n,k);
    }
}

// The photographs show a low threshold and a dark recess. Its depth
// and the blocking behind it are guesses, with no passage reconstructed.
material("shadow") {
    box([-.84,-5.64,FOOT],[.84,-5.23,HEAD+.06]);
    box([-.59,-7.32,-.07],[.59,-5.58,.025]);
    for(side=[-1,1]) translate([side*.72,-6.27,0])
        box([-.15,-.78,FOOT],[.15,.7,HEAD+.03]);
}
for(side=[-1,1],i=[0:3]) {
    z=BEDS[i];
    material(i==1 ? "bare-rock" : "granite-rubble")
        translate([side*(.66+.03*sin(i*83)), -6.94, z])
        rotate([0,side*(3-i),side*5]) hull() {
            box([-.135,-.23,0],[.135,.3,BEDS[i+1]-z-.008]);
            translate([side*.025,-.28-.06*noise(13*i+side),.4*(BEDS[i+1]-z)])
                scale([.16,.045,.47*(BEDS[i+1]-z)]) sphere(1,$fn=6);
        }
}
for(i=[-1:1]) material(i==0 ? "bare-rock" : "granite-rubble")
    translate([i*.34,-7.2+.18*cos(i*170),.02]) rotate([0,9,i*28])
        scale([.21,.16,.058]) sphere(1,$fn=6);

// Off-centre peak and a chipped underside on the single lintel.
LINTEL = [[-.75,-.03],[-.2,.015],[.21,-.01],[.74,0],[.79,.075],
          [.61,.31],[.05,.95],[-.14,.99],[-.57,.58],[-.75,.29]];
material("bare-sarsen") translate([0,-6.69,HEAD]) rotate([90,0,0]) hull() {
    linear_extrude(.51) polygon(LINTEL);
    for(i=[0:len(LINTEL)-1]) {
        v=LINTEL[i];
        translate([.92*v.x,.93*v.y+.025,.59+.065*noise(i)])
            sphere(.027,$fn=5);
    }
    translate([-.13,.31,.65]) sphere(.035,$fn=6);
}

// Thin, uneven turf on the broad low crest seen from the river.
// The central rubble surface is conjectural. No rooms are reconstructed.
function cap(a) = let(z=2.21+.115*sin(5*a)+.045*cos(13*a)) [
    polar(a,RI-.08,1.58),polar(a,6.65,1.58),polar(a,6.65,z-.12),
    polar(a,5.48,z+.08),polar(a,RI-.08,z)];
material("short-grass")
    for(a=[0:5:355]) between(cap(a-.025),cap(a+5.025));
material("stained-grey-stone") translate([0,0,FOOT]) cylinder(r=RI+.12,h=1.46-FOOT,$fn=48);

// Loose rubble at the foot of the inner face. Individual stones are symbolic.
for(i=[0:30]) {
    a=i*137.5;
    r=2.2+1.24*noise(i);
    material(i%3==0 ? "lichened-stone" : "darkened-stone")
        translate(polar(a,r,1.43)) rotate([0,8,a])
            scale([.19+.23*noise(i+9),.29,.1+.16*noise(i+16)]) sphere(1,$fn=6);
}

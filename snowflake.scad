// Name snowflake: type a name and get a unique flat snowflake ornament.
// The name is hashed to a seed, and the seed decides every branch, plate and tip,
// so the same name always gives the same snowflake and different names give different ones.
// Prints flat, no supports.

/* [Your snowflake] */
// Any text: a name, a date, a word. Upper and lower case give different snowflakes.
name="Snowflake";
// Set above 0 to use this number instead of the name
seed_override=0; // [0:1:999999]
// Ignore the name and pick a random snowflake on every render. The console shows its seed:
// put that number into seed_override to keep it (the next render picks a new one).
random_seed=false;

/* [Size] */
// Tip-to-tip diameter of the snowflake (without the hanging loop)
diameter=80; // [40:1:200]
thickness=3; // [1.2:0.2:8]
// Width of the six main arms at the centre (they get thinner towards the tips)
arm_width=3.2; // [1.6:0.1:8]
// Narrowest line anywhere (keep it at least 3-4 nozzle widths)
min_width=1.6; // [0.8:0.1:4]
// Smallest feature: lines that would stick out less than this past the line they grow from
// are left out, bumps are made at least this big, and holes smaller than this are filled
min_segment=1.5; // [0:0.1:6]

/* [Chamfer] */
// 45 degree chamfer along every top edge, holes included (0 = sharp)
chamfer_top=0.5; // [0:0.1:1.5]
// Bottom edges: keep it small so thin lines still grip the bed (also hides elephant's foot)
chamfer_bottom=0.2; // [0:0.1:1]

/* [Hanging] */
hanger="loop"; // [loop, hole, none]
loop_outer_radius=4.5; // [2.5:0.5:10]
loop_hole_radius=1.8; // [0.8:0.1:5]

/* [Name on the snowflake] */
// Engrave the name into the centre plate (only if the plate is big enough)
engrave_name=false;
engrave_depth=0.6; // [0.2:0.1:2]

/* [Name tag] */
// A rounded tag with the name below the snowflake, on the arm opposite the loop
name_tag=false;
// Text on the tag (empty = the name above)
tag_text="";
// Letter size in mm; shrinks automatically if the text is wider than tag_max_width
tag_text_size=7; // [3:0.5:15]
// Widest the tag may get, in mm
tag_max_width=70; // [20:1:200]
// Space around the text
tag_padding=2.5; // [1:0.5:6]
tag_corner_radius=3; // [0.5:0.5:8]
// Gap between the arm tip and the tag, bridged by a short neck
tag_neck=4; // [0:0.5:8]
// Radius of the rounded joint between snowflake and tag
tag_fillet=1.5; // [0:0.5:6]
// engraved: cut into the top; raised: stands up from the top (pause for a colour change)
tag_text_style="engraved"; // [engraved, raised]
tag_text_depth=0.6; // [0.2:0.1:2]

/* [Output] */
// 2d gives a flat outline for laser cutting (export as SVG or DXF)
dimension="3d"; // [3d, 2d]
flake_color="#dff3ff"; // color

/* [Hidden] */
$fn=24;
R=diameter/2;

// ---------- Hash: name -> seed ----------
// Multiplicative hash modulo the prime 2^31-1. Every step stays below 2^53, so
// OpenSCAD's doubles compute it exactly and the result is the same on every machine.
P=2147483647;
function hash_step(h,c)=(h*48271+c*7919+1) % P;
function hash_str(s,i=0,h=20261222)=i>=len(s)?h:hash_str(s,i+1,hash_step(h,ord(s[i])));
// Two extra rounds so names that differ in the last letter still differ everywhere
function mix(h)=hash_step(hash_step(h,len(name)),97);
SEED=seed_override>0?seed_override:random_seed?floor(rands(1,1000000,1)[0]):mix(hash_str(name));
function digits(n)=n<10?str(n):str(digits(floor(n/10)),n%10);
if(seed_override==0 && random_seed) echo(str("Random snowflake: seed ",digits(SEED),". To keep it, set seed_override=",digits(SEED)));
else echo(str("Snowflake for \"",name,"\": seed ",digits(SEED)));

RN=rands(0,1,200,SEED);
function rr(i,a,b)=a+(b-a)*RN[i];
function pick(i,n)=min(n-1,floor(RN[i]*n));

// ---------- Choices made from the seed ----------
center_style=pick(0,4);       // 0 hexagon plate, 1 hexagon ring, 2 star, 3 small hub + ring
center_r=R*rr(1,0.10,0.24);
branch_count=2+pick(2,3);     // side branches per side of each arm: 2..4
branch_pattern=pick(3,3);     // 0 longest in the middle, 1 shrinking outward, 2 alternating long/short
tip_style=pick(4,4);          // arm tip: 0 plain, 1 diamond, 2 hexagon ring, 3 fork
branch_tip=pick(5,3);         // side branch tips: 0 plain, 1 diamond, 2 small fork
twig_count=pick(6,3);         // short twigs on each side branch: 0..2
plate_on_arm=RN[7]<0.35;      // a hexagonal "plate" around the arm between the centre and the first branch
outer_ring=RN[8]<0.25;        // a thin hexagon ring connecting the arms
branch_reach=rr(9,0.55,0.95); // how close the branches come to the neighbouring arm (1 = touching)
tip_w=max(min_width,arm_width*rr(10,0.45,0.7));

// Arm width at distance x from the centre
function aw(x)=arm_width+(tip_w-arm_width)*x/R;
// Longest branch at 60 degrees from position p that stays inside radius rmax
function lmax(p,rmax)=(-p+sqrt(max(0,4*rmax*rmax-3*p*p)))/2;

// Branch positions along the arm, evenly spaced with jitter
p0=max(center_r+arm_width*1.5,R*rr(11,0.22,0.34));
p1=R*rr(12,0.72,0.82);
function bpos(i)=branch_count==1?p0:p0+(p1-p0)*(i+rr(20+i,-0.25,0.25)*(i>0&&i<branch_count-1?1:0))/(branch_count-1);
function bshape(i)=let(t=branch_count==1?0.5:i/(branch_count-1))
  branch_pattern==0?1-1.6*(t-0.5)*(t-0.5)*2:
  branch_pattern==1?1-0.55*t:
  (i%2==0?1:0.55);
function blen(i)=let(p=bpos(i),room=min(p*branch_reach,lmax(p,R-tip_w)))
  max(arm_width*1.5,room*bshape(i)*rr(30+i,0.8,1));
function bw(i)=max(min_width,aw(bpos(i))*0.8);

// ---------- 2D building blocks ----------
// Line from a to b, width w. pw is the width of the line it grows from: the line is only
// drawn if it sticks out at least min_segment past that line's edge.
module seg(a,b,w,pw=0) { if(norm(b-a)-pw/2>=min_segment) hull() { translate(a) circle(d=w); translate(b) circle(d=w); } }
module hexagon(r) { circle(r=r,$fn=6); }
// Hexagon ring; if its hole would be narrower than min_segment it is filled
module hex_ring(r,w) { difference() { hexagon(r+w/2); if(2*(r-w/2)*cos(30)>=min_segment) hexagon(r-w/2); } }
// Diamond width, enlarged so it bulges at least min_segment past a line of width w on each side
function dwid(wid,w)=max(wid,w+2*min_segment);
module diamond(at,dir,len,wid) {
  translate(at) rotate(dir) polygon([[0,0],[len/2,wid/2],[len,0],[len/2,-wid/2]]);
}
function dirv(a)=[cos(a),sin(a)];

// A line from point a in direction ang, length l, width w, ending in a tip of the given style
// pw: width of the parent line; a stem too short to show is left out with everything on it
module stem(a,ang,l,w,style,twigs=0,ti=0,pw=0) if(l-pw/2>=min_segment) {
  b=a+l*dirv(ang);
  seg(a,b,w);
  if(style==1) let(dw=dwid(w*2.2,w)) diamond(b-dirv(ang)*w*0.6,ang,dw*1.45,dw);
  if(style==2) for(t=[-1,1]) seg(b,b+w*1.8*dirv(ang+45*t),max(min_width,w*0.85),w);
  // twigs: short lines at 60 degrees on both sides of the stem
  if(twigs>0) for(k=[1:twigs]) let(q=a+l*(0.35+0.4*(k-0.5)/twigs)*dirv(ang),tl=l*rr(60+ti*3+k,0.22,0.35),tw=max(min_width,w*0.8))
    for(s=[-1,1]) seg(q,q+tl*dirv(ang+60*s),tw,w);
}

// One arm along +x, symmetric about the x axis
module arm() {
  // main shaft, tapering
  hull() { circle(d=arm_width); translate([R-tip_w/2,0]) circle(d=tip_w); }
  // arm tip
  tl=R*0.16;
  if(tip_style==1) let(dw=dwid(tl*0.7,tip_w)) diamond([R-dw*1.64,0],0,dw*1.64,dw);
  if(tip_style==2) translate([R-tl*0.55,0]) hex_ring(tl*0.42,max(min_width,tip_w*0.9));
  if(tip_style==3) for(s=[-1,1]) seg([R-tl*1.1,0],[R-tl*1.1,0]+tl*0.9*dirv(30*s),tip_w,tip_w);
  // side branches, mirrored
  for(s=[-1,1]) for(i=[0:branch_count-1])
    stem([bpos(i),0],60*s,blen(i),bw(i),branch_tip,blen(i)>R*0.18?twig_count:0,i,aw(bpos(i)));
  // hexagonal plate around the arm, inside the first branch
  if(plate_on_arm) let(x0=center_r*0.9,x1=p0-bw(0)*0.8,hw=(x1-x0)*0.45)
    if(x1>x0+2) difference() {
      polygon([[x0,0],[x0+(x1-x0)*0.35,hw],[x1,hw*0.6],[x1,-hw*0.6],[x0+(x1-x0)*0.35,-hw]]);
      offset(delta=-max(min_width,arm_width*0.6)) polygon([[x0,0],[x0+(x1-x0)*0.35,hw],[x1,hw*0.6],[x1,-hw*0.6],[x0+(x1-x0)*0.35,-hw]]);
    }
}

module center() {
  w=max(min_width,arm_width*0.8);
  if(center_style==0) rotate(30) hexagon(center_r);
  if(center_style==1) { rotate(30) hex_ring(center_r-w/2,w); }
  if(center_style==2) for(k=[0:5]) rotate(60*k+30) polygon([[0,0],[center_r*0.55,center_r*0.32],[center_r*1.1,0],[center_r*0.55,-center_r*0.32]]);
  if(center_style==3) { circle(r=arm_width*1.2); rotate(30) hex_ring(center_r,w); }
}

module flake2d() {
  difference() {
    union() {
      if(name_tag) tag_with_joint() union() { for(k=[0:5]) rotate(60*k) arm(); }
      for(k=[0:5]) rotate(60*k) arm();
      center();
      // ring with its corners on the arms, through one of the branch roots
      if(outer_ring) hex_ring(bpos(pick(13,branch_count)),max(min_width,aw(R/2)*0.7));
      if(hanger=="loop") translate([R+loop_outer_radius-tip_w,0]) circle(r=loop_outer_radius);
    }
    if(hanger=="loop") translate([R+loop_outer_radius-tip_w,0]) circle(r=loop_hole_radius);
    if(name_tag && dimension=="2d") tag_text2d();
    if(hanger=="hole") translate([R-max(loop_hole_radius+min_width,R*0.08),0]) circle(r=loop_hole_radius);
  }
}

// Extrude a 2D shape to thickness with 45 degree chamfers on its top and bottom edges:
// shrink the outline, extrude the middle, and grow it back with a double-cone kernel.
cm=max(chamfer_top,chamfer_bottom);
assert(chamfer_top+chamfer_bottom<thickness, "chamfers are taller than the snowflake");
assert(2*cm<min_width, "chamfer too large for min_width: thin lines would vanish");
module chamfered() {
  if(cm==0) linear_extrude(height=thickness,convexity=10) children();
  else minkowski(convexity=10) {
    translate([0,0,chamfer_bottom]) linear_extrude(height=thickness-chamfer_top-chamfer_bottom,convexity=10)
      offset(delta=-cm) children();
    hull() {
      translate([0,0,chamfer_top-0.001]) cylinder(h=0.001,r=cm-chamfer_top+0.001,$fn=12);
      cylinder(h=0.001,r=cm,$fn=12);
      translate([0,0,-chamfer_bottom]) cylinder(h=0.001,r=cm-chamfer_bottom+0.001,$fn=12);
    }
  }
}

// ---------- Name tag ----------
TAG_TXT=tag_text==""?name:tag_text;
TAG_FONT="Liberation Sans:style=Bold";
tag_w0=textmetrics(TAG_TXT,size=tag_text_size,font=TAG_FONT).size[0];
// Shrink the letters if the tag would get wider than tag_max_width
TAG_SIZE=tag_text_size*min(1,(tag_max_width-2*tag_padding)/max(tag_w0,0.01));
TAG_W=max(tag_w0*TAG_SIZE/tag_text_size+2*tag_padding,2*tag_corner_radius+1,R*0.4);
TAG_H=TAG_SIZE*1.15+2*tag_padding;
TAG_X=R+tag_neck+TAG_H/2;   // tag centre, on the -x side
if(name_tag && TAG_SIZE<tag_text_size) echo(str("NOTE: tag text shrunk to ",round(TAG_SIZE*10)/10," mm to fit tag_max_width"));
if(name_tag && TAG_SIZE<4) echo("NOTE: tag letters are below 4 mm and may not print cleanly: shorten the text or raise tag_max_width");
// Tag frame: local x along the text, local +y points to the snowflake (up when it hangs)
module at_tag() { translate([-TAG_X,0]) rotate(-90) children(); }
module tag_shape() { at_tag() offset(r=tag_corner_radius) square([TAG_W-2*tag_corner_radius,TAG_H-2*tag_corner_radius],center=true); }
module tag_text2d() { at_tag() text(TAG_TXT,size=TAG_SIZE,halign="center",valign="center",font=TAG_FONT); }
// The tag, a neck from the arm tip, and rounded fillets where they meet the snowflake.
// children(): the snowflake, used to round off only the joint region.
module tag_with_joint() {
  nw=max(1.5*min_width,1.5*tip_w);
  tag_shape();
  seg([-R+tip_w,0],[-TAG_X,0],nw);
  if(tag_fillet>0) intersection() {
    offset(r=-tag_fillet) offset(r=tag_fillet) union() { children(); tag_shape(); seg([-R+tip_w,0],[-TAG_X,0],nw); }
    // only between the arm tip and the tag, so the tip decoration keeps its shape
    translate([-(R+tag_neck+tag_fillet*1.5),-(TAG_W/2+tag_fillet)]) square([tag_neck+tag_fillet*1.5+0.01,TAG_W+2*tag_fillet]);
  }
}

// Name engraving fits only on a solid centre plate
name_fits=center_style==0 && center_r>8;
if(engrave_name && !name_fits) echo("NOTE: this snowflake has no solid centre plate big enough for the name; set engrave_name=false or try another seed_override");

color(flake_color)
if(dimension=="2d") flake2d();
else difference() {
  union() {
    chamfered() flake2d();
    if(name_tag && tag_text_style=="raised")
      translate([0,0,thickness-0.01]) linear_extrude(height=tag_text_depth+0.01) tag_text2d();
  }
  if(name_tag && tag_text_style=="engraved")
    translate([0,0,thickness-tag_text_depth]) linear_extrude(height=tag_text_depth+1) tag_text2d();
  if(engrave_name && name_fits)
    translate([0,0,thickness-engrave_depth]) linear_extrude(height=engrave_depth+1)
      resize([center_r*1.3,0],auto=true) text(name,size=5,halign="center",valign="center",font="Liberation Sans:style=Bold");
}

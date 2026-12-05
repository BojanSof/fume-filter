/* P12 MAX BENCH FILTER V2.4 PLA - parametric printable enclosure
   Units mm. Construction coordinates: X toward controls, Y up, Z rearward.
   Final output is mirrored to put controls on the viewer's right.
   Front intake at Z=0. Change part below or use -D 'part="body"'.
   Export parts using F6 then File > Export > STL.
*/
/* [Display] */
part = "assembly"; // [assembly,exploded,body,front_grille,filter_support,electronics_cover,led_hood,led_hood_flat,foot,pd_mount,pd_lock,pd_fit,pd_exploded,magnet_test,foot_fit,foot_exploded,layout]
show_hardware = true;
/* [Main dimensions] */
fan_size=120;
fan_thickness=25;
fan_pitch=105;
fan_hole=4.5;
wall=3;
main_w=138;
body_h=138;
bay_w=32;
foam_t=10;
foam_size=122;
foam_compression=0.5;
fan_gap=7;
/* [Controls and lighting] */
pot_hole=7.2;
pot_spacing=46;
// PD mounting cassette: user-confirmed PCB footprint, socket position provisional.
usb_w=10.5;
usb_h=5.0;
usb_y=26;
pd_board_w=20; // confirmed by supplied dimension image
pd_board_l=30; // confirmed by supplied dimension image
pd_terminal_clearance=8; // unsupported PCB end for VCC/GND solder joints and wiring
pd_board_floor_offset=3.3; // port centre to PCB underside; provisional
pd_pcb_t=1.6;
pd_width_clear=0.5; // total side clearance
pd_height_clear=0.4;
pd_axial_clear=0.40;
pd_rail_wall=2.2; // thicker PLA guides
pd_lip_overlap=0.55; // unchanged to avoid live PCB pads
pd_lip_t=2.0;
pd_key_t=5.0; // rigid crossbar axial thickness
pd_key_clear=0.35;
pd_key_side_clear=0.4;
pd_key_h=4.8;
pd_base_t=3.6;
pd_key_screw_d=2.7; // M2.5 clearance
pd_key_pilot_d=2.05; // starting pilot for M2.5 screw, test first
pd_shoulder=2.8;
pd_key_bottom=0.10;
pd_panel_t=3;
pd_shelf_t=2;
led_angle=35; // forward angle from downward vertical
led_overhang=22;
led_flange=22;
led_strip_w=8;
led_strip_l=150;
led_landing_w=10.5;
magnet_d=4.9;
magnet_t=1.5;
magnet_clearance=0.25; // diametral, not radial
magnet_glue=0.1;
/* [Foot fasteners] */
foot_screw_d=3.4; // M3 clearance through foot
foot_head_d=6.5; // verify head diameter of actual screw
foot_head_depth=2.8; // counterbore, pan-head screw
foot_pilot_d=2.6; // starting pilot for M3 thread-forming screw for plastic
foot_boss_d=8;
foot_boss_h=7.6; // overall height measured from exterior bottom
foot_pilot_depth=7.0; // blind hole, 0.6 mm material remaining
foot_screw_l=10; // measured under head
/* [Printing] */
fit=0.4;
cover_t=3;
support_t=2.4;
pilot_d=2.6;
cover_hole=3.3;
$fn=48;
/* [Hidden] */
e=0.03;
W=main_w+bay_w;
H=body_h;
cx=main_w/2; cy=H/2;
seat_z=cover_t+foam_t-foam_compression;
fan_z=seat_z+support_t+fan_gap;
rear_z=fan_z+fan_thickness;
D=rear_z+wall;
post_z=cover_t;
post_h=8;
post_d=8.4;
post_in=5.7;
plate_w=main_w-2*(wall+fit);
plate_h=H-2*(wall+fit);
plate_x=wall+fit;
plate_y=wall+fit;
vent_d=114;
front_open=foam_size-8;
pot_z=cover_t+14;
pot_ys=[H/2-pot_spacing/2,H/2+pot_spacing/2];
usb_x=main_w+(bay_w-wall)/2;
pd_open_w=26; // wider opening for reinforced cassette
pd_open_h=20;
pd_panel_w=29; // retains original screw centers
pd_panel_h=34;
pd_screws=[usb_y-13,usb_y+13];
mag_d=magnet_d+magnet_clearance;
mag_depth=magnet_t+magnet_glue;
pd_inner_w=pd_board_w+pd_width_clear;
pd_half=pd_inner_w/2+pd_rail_wall;
pd_shelf_w=2*pd_half;
pd_shelf_l=pd_board_l-pd_terminal_clearance;
pd_key_z=pd_board_l+pd_axial_clear+pd_key_clear/2;
pd_slot_z=pd_key_z-pd_key_clear/2;
pd_rail_l=pd_slot_z+pd_key_t+pd_key_clear+pd_shoulder;
pd_key_center=pd_key_z+pd_key_t/2;
pd_key_w=pd_shelf_w-pd_key_side_clear;
board_x=main_w+4;
board_w=21;
board_y=54;
board_l=64;
hood_xs=[16,W-16];
hood_z=12;
wire_x=usb_x;
wire_z=12;
foot_w=32;
foot_front=28;
foot_back=30;
foot_t=6;
foot_lip=8;
foot_lip_t=3;
foot_xs=[12,main_w-36];
foot_zs=[7.5,D-9];
foot_engagement=foot_screw_l-(foot_t-foot_head_depth);
assert(foot_boss_h<min((H-fan_size)/2,(H-foam_size)/2),"Foot bosses would intersect fan or foam");
assert(foot_zs[0]-foot_boss_d/2>=cover_t && foot_zs[0]+foot_boss_d/2<seat_z,"Front boss must remain ahead of filter support");
assert(foot_zs[1]+foot_boss_d/2<rear_z,"Rear foot boss must remain inside rear wall");
assert(foot_head_depth<foot_t-2 && foot_engagement>4 && foot_engagement<foot_pilot_depth,"Check screw length and counterbore");
assert(foot_pilot_depth<foot_boss_h-0.4,"Foot pilot needs blind end");
assert(foam_t>2 && foam_compression>=0 && foam_compression<foam_t-1,"Invalid foam thickness/compression");
assert(main_w>=fan_size+2*wall+8 && H>=fan_size+2*wall+8,"Fan needs clearance around frame");
assert(foam_size<=min(main_w,H)-2*wall-2*fit,"Foam too wide for cavity");
assert(foam_size>100,"Foam must cover air path");
assert(pot_z>cover_t+8 && pot_z<D-wall-8,"Pot depth may not fit");
assert(led_angle>=0 && led_angle<=60,"LED angle out of range");
assert(led_landing_w<=led_overhang/cos(led_angle),"Strip wider than angled surface");
assert(led_strip_l<=W-12,"LED strip too long");
assert(mag_depth<cover_t-0.9 && mag_d<post_d-1.5,"Magnet pockets too large");
assert(pd_shelf_w<=pd_open_w-0.5+e,"PD board shelf exceeds opening; widen bay or reduce shelf");
assert(pd_rail_l<D-wall-5,"PD board too long");
assert(pd_shelf_l>12 && pd_terminal_clearance>=0,"Invalid PD shelf length");
assert(bay_w-wall>=26,"Check potentiometer and PCB fit");

echo(str("BODY: ",W," x ",H," x ",D," mm; filter ",foam_size," x ",foam_size," x ",foam_t," mm"));

module rr2(w,h,r=4){ hull() for(x=[r,w-r],y=[r,h-r]) translate([x,y]) circle(r=r); }
module rrbox(w,h,d,r=4){linear_extrude(d) rr2(w,h,r);}
module hole_z(x,y,z,d,h){translate([x,y,z]) cylinder(d=d,h=h);}
module hole_x(x,y,z,d,h){translate([x,y,z]) rotate([0,90,0]) cylinder(d=d,h=h);}
module hole_y(x,y,z,d,h){translate([x,y,z]) rotate([-90,0,0]) cylinder(d=d,h=h);}
module front_points(){for(x=[post_in,main_w-post_in],y=[post_in,H-post_in]) translate([x,y,0]) children();}
module bay_points(){for(x=[main_w+3.6,W-post_in],y=[post_in,H-post_in]) translate([x,y,0]) children();}
module fan_points(){for(x=[cx-fan_pitch/2,cx+fan_pitch/2],y=[cy-fan_pitch/2,cy+fan_pitch/2]) translate([x,y,0]) children();}
// Grille voids: square opening minus orthogonal ribs. Clipped to rectangular opening.
module grid_void(w,h,pitch,rib,depth){
 difference(){
  translate([-w/2,-h/2,-e]) cube([w,h,depth+2*e]);
  for(x=[-ceil(w/2/pitch)*pitch:pitch:ceil(w/2/pitch)*pitch]) translate([x-rib/2,-h/2-e,-2*e]) cube([rib,h+2*e,depth+4*e]);
  for(y=[-ceil(h/2/pitch)*pitch:pitch:ceil(h/2/pitch)*pitch]) translate([-w/2-e,y-rib/2,-2*e]) cube([w+2*e,rib,depth+4*e]);
 }
}
// Rear exhaust guard with horizontal ribs; verify blade clearance and add a wire guard if needed.
module rear_void(){difference(){
 translate([cx,cy,rear_z-e]) cylinder(d=vent_d,h=wall+2*e);
 for(y=[-60:10:60]) translate([cx-60,cy+y-1.25,rear_z-2*e]) cube([120,2.5,wall+4*e]);
 // Two reinforcing vertical ribs
 for(x=[-28,28]) translate([cx+x-1.25,cy-60,rear_z-2*e]) cube([2.5,120,wall+4*e]);
}}
// Four reinforced bosses integrated into the lower wall. No change to magnet/PD geometry.
module foot_bosses(){
 for(x=foot_xs,z=foot_zs) hole_y(x+foot_w/2,wall-e,z,foot_boss_d,foot_boss_h-wall+e);
}
module foot_pilots(){
 for(x=foot_xs,z=foot_zs) hole_y(x+foot_w/2,-e,z,foot_pilot_d,foot_pilot_depth+e);
}
module body(){
 difference(){
  union(){
   difference(){
    translate([0,0,cover_t]) rrbox(W,H,D-cover_t,4);
    // Two open-front cavities, isolated by a continuous partition.
    translate([wall,wall,cover_t-e]) cube([main_w-2*wall,H-2*wall,rear_z-cover_t+e]);
    translate([main_w,wall,cover_t-e]) cube([bay_w-wall,H-2*wall,rear_z-cover_t+e]);
   }
   foot_bosses();
   // Filter support ledges: narrow, only beside the fan envelope.
   for(side=[0,1]) translate([side==0?wall-e:main_w-wall+e,H-18,seat_z+support_t-e]) scale([side==0?1:-1,1,1]) rotate([90,0,0]) linear_extrude(H-36) polygon([[0,0],[5+e,0],[0,5+e]]);
   // Cover screw bosses. Extend to back wall with small square ribs so they print continuously.
   // Posts run to rear wall at extreme corners, outside fan footprint. Notched support clears them.
   front_points() translate([0,0,cover_t]) cylinder(d=post_d,h=rear_z-cover_t+e);
   bay_points() translate([0,0,cover_t]) cylinder(d=post_d,h=rear_z-cover_t+e);
   // Controller board behind the potentiometers. Generic mounting holes.
   for(x=[board_x+2,board_x+board_w-2],y=[board_y+2,board_y+board_l-2]) translate([x,y,rear_z-5]) cylinder(d=6,h=5+e);
   // Rear cassette screw bosses, outside the cassette opening.
   for(y=pd_screws) hole_z(usb_x,y,rear_z-4,6,4+e);
  }
  foot_pilots();
  rear_void();
  fan_points() translate([0,0,rear_z-e]) cylinder(d=fan_hole,h=wall+2*e);
  // Four blind pockets facing front, for adhesive-mounted magnets.
  front_points() translate([0,0,cover_t-e]) cylinder(d=mag_d,h=mag_depth+e);
  // Finger relief on the intake-side outer wall (not into the electronics).
  hole_x(-e,H/2,cover_t-1,13,wall+2*e);
  bay_points() translate([0,0,cover_t-e]) cylinder(d=pilot_d,h=post_h+e);
  for(x=[board_x+2,board_x+board_w-2],y=[board_y+2,board_y+board_l-2]) hole_z(x,y,rear_z-5-e,pilot_d,4);
  for(y=pd_screws) hole_z(usb_x,y,rear_z-4-e,pilot_d,wall+4+2*e);
  // Right-hand side potentiometers, with a common 7 mm threaded bushing assumption.
  for(y=pot_ys) hole_x(W-wall-e,y,pot_z,pot_hole,wall+2*e);
  // Rear connector aperture (USB-C plug shell / panel opening).
  translate([usb_x-pd_open_w/2,usb_y-pd_open_h/2,rear_z-e]) rrbox(pd_open_w,pd_open_h,wall+2*e,1.2);
  // Wire pass-through from fan chamber to isolated side compartment.
  hole_x(main_w-wall-e,27,fan_z+10,7,wall+2*e);
  // Hood fasteners and LED wire feed-through, vertical holes through top wall.
  for(x=hood_xs) hole_y(x,H-wall-e,hood_z,3.3,wall+2*e);
  hole_y(wire_x,H-wall-e,wire_z,4,wall+2*e);
 }
}
module front_grille(){difference(){
 union(){
  rrbox(main_w-fit/2,H,cover_t,4);
  // Two locating tabs enter the housing above/below the foam; magnets take axial load.
  for(y=[wall+fit,H-wall-fit-2.4]) translate([cx-9,y,cover_t-e]) cube([18,2.4,2+e]);
 }
 translate([cx,cy,0]) grid_void(front_open,front_open,12,2.2,cover_t);
 // Back face blind pockets, leaving a solid cosmetic front face.
 front_points() translate([0,0,cover_t-mag_depth]) cylinder(d=mag_d,h=mag_depth+e);
}}
// Local cassette coordinates: X across PCB, Y above PCB underside, Z inward.
module pd_local(){translate([usb_x,usb_y-pd_board_floor_offset,D]) mirror([0,0,1]) children();}
module pd_rails(){difference(){
 union(){
  for(sign=[-1,1]) scale([sign,1,1]) {
   // Thick rails continuous from mounting panel to rear stop.
   translate([pd_inner_w/2,-pd_base_t,-e]) cube([pd_rail_wall,pd_base_t+pd_key_h,pd_rail_l+e]);
   // PCB underside ledges; leave terminal region open.
   translate([pd_board_w/2-1.0,-pd_base_t,-e]) cube([pd_half-pd_board_w/2+1.0,pd_base_t,pd_shelf_l+e]);
   // Thick, short edge lips, same overlap as V2.2.
   for(z=[1.5,12]) translate([pd_board_w/2-pd_lip_overlap,pd_pcb_t+pd_height_clear,z]) cube([pd_half-pd_board_w/2+pd_lip_overlap,pd_lip_t,4]);
  }
  // Integral rear bridge supports screw and joins both rails below the key.
  // Starts behind nominal PCB end; VCC/GND solder area remains open.
  translate([-pd_half,-pd_base_t,pd_slot_z]) cube([pd_shelf_w,pd_base_t+pd_key_bottom,pd_rail_l-pd_slot_z]);
 }
 // Rigid key seats between shoulders, with axial load borne by rails.
 translate([-pd_half-e,pd_key_bottom,pd_slot_z]) cube([pd_shelf_w+2*e,pd_key_h+e,pd_key_t+pd_key_clear]);
 // Through pilot in bridge, screw enters from top of key.
 hole_y(0,-pd_base_t-e,pd_key_center,pd_key_pilot_d,pd_base_t+pd_key_bottom+2*e);
}}
module pd_mount(){difference(){
 union(){
  translate([usb_x-pd_panel_w/2,usb_y-pd_panel_h/2,D]) rrbox(pd_panel_w,pd_panel_h,pd_panel_t,2);
  pd_local() pd_rails();
 }
 translate([usb_x-usb_w/2,usb_y-usb_h/2,D-e]) rrbox(usb_w,usb_h,pd_panel_t+2*e,1.2);
 translate([usb_x-7,usb_y-4,D+1.2]) rrbox(14,8,pd_panel_t-1.2+e,1.6);
 for(y=pd_screws) hole_z(usb_x,y,D-e,3.3,pd_panel_t+2*e);
}}
// Rigid crossbar: no snap flexure. M2.5 x 8 mm screw into rear bridge.
// Wide shoulders take cable insertion force; screw prevents key lifting.
module pd_lock_local(){difference(){
 translate([-pd_key_w/2,pd_key_bottom,pd_key_z]) cube([pd_key_w,pd_key_h-pd_key_bottom,pd_key_t]);
 hole_y(0,pd_key_bottom-e,pd_key_center,pd_key_screw_d,pd_key_h-pd_key_bottom+2*e);
}}
module pd_lock(){pd_local() pd_lock_local();}
// Print on broad bottom face, screw clearance hole vertical.
module final_pd_lock(){translate([pd_key_w/2,pd_key_z+pd_key_t,-pd_key_bottom]) rotate([90,0,0]) pd_lock_local();}
// Simplified reference PCB, NOT a printable component. USB geometry provisional.
module pd_board_ref(){pd_local(){
 color([0.36,0.10,0.32]) translate([-pd_board_w/2,0,0]) cube([pd_board_w,pd_pcb_t,pd_board_l]);
 color([0.70,0.72,0.75]) translate([-4.5,pd_pcb_t,-1]) cube([9,3.2,8]);
 color([0.13,0.13,0.15]) translate([-3.5,pd_pcb_t,10]) cube([7,1.8,7]);
 color([0.85,0.62,0.14]) translate([2,pd_pcb_t,17]) cube([6,2.5,6]);
 for(x=[-6,6]) color([0.78,0.66,0.30]) translate([x,pd_pcb_t,pd_board_l-3]) rotate([-90,0,0]) cylinder(d=3,h=0.15);
}}
module magnet_test(){difference(){
 cube([34,12,3]);
 for(i=[0:2]) hole_z(6+11*i,6,3-mag_depth,magnet_d+[0.1,0.25,0.4][i],mag_depth+e);
}}
module filter_support(){difference(){
 translate([plate_x,plate_y,seat_z]) cube([plate_w,plate_h,support_t]);
 translate([cx,cy,seat_z]) grid_void(front_open,front_open,19,2,support_t);
 // Clear continuous corner bosses during insertion.
 for(x=[plate_x-e,plate_x+plate_w-10],y=[plate_y-e,plate_y+plate_h-10]) translate([x,y,seat_z-e]) cube([10+2*e,10+2*e,support_t+2*e]);
}}
module electronics_cover(){difference(){
 translate([main_w+fit/2,0,0]) rrbox(bay_w-fit/2,H,cover_t,4);
 bay_points() translate([0,0,-e]) cylinder(d=cover_hole,h=cover_t+2*e);
}}
// Hood: extruded polygon, slopes down toward the housing so the light aims down and forward.
// Flat flange rests on top wall. LED strip mounts on angled underside (aluminium backing recommended).
module led_hood(){
 lift=led_overhang*tan(led_angle);
 difference(){
  translate([0,H,0]) rotate([0,90,0]) linear_extrude(W,convexity=10)
   polygon([[-led_flange,0],[0,0],[led_overhang,lift],[led_overhang,lift+3],[0,3],[-led_flange,3]]);
  for(x=hood_xs) hole_y(x,H-e,hood_z,3.3,4);
  hole_y(wire_x,H-e,wire_z,4,4);
  // LED wire from sloping face to upper side, then along hood to bay feed-through.
  hole_y(W-7,H-e,-10,3.5,lift+5);
 }
}
// One of two identical removable feet. Counterbored holes open toward the bench.
module foot(){difference(){
 union(){
  translate([0,-foot_t,-foot_front]) cube([foot_w,foot_t,D+foot_front+foot_back]);
  translate([0,-e,D+fit]) cube([foot_w,foot_lip+e,foot_lip_t]);
 }
 for(z=foot_zs){
  hole_y(foot_w/2,-foot_t-e,z,foot_screw_d,foot_t+2*e);
  hole_y(foot_w/2,-foot_t-e,z,foot_head_d,foot_head_depth+e);
 }
}}
// Reference screws, no threads; preview only.
module foot_screws(drop=0){
 for(x=foot_xs,z=foot_zs) color([0.72,0.74,0.77]) {
  hole_y(x+foot_w/2,-foot_t+foot_head_depth-2.4-drop,z,5.6,2.4);
  hole_y(x+foot_w/2,-foot_t+foot_head_depth-drop,z,3,foot_screw_l);
 }
}
module foot_view(exploded=false){
 // Interior visible through open front; show both feet and screw axes.
 color([0.72,0.76,0.81]) body();
 for(x=foot_xs) color([0.25,0.30,0.36]) translate([x,exploded?-14:0,0]) foot();
 foot_screws(exploded?27:0);
}
// Reference parts only; not included in exported print files.
module fan_ref(){color([0.10,0.11,0.13]) difference(){translate([cx-fan_size/2,cy-fan_size/2,fan_z]) cube([fan_size,fan_size,fan_thickness]); translate([cx,cy,fan_z-e]) cylinder(d=113,h=fan_thickness+2*e); fan_points() translate([0,0,fan_z-e]) cylinder(d=4.4,h=fan_thickness+2*e);}
 color([0.18,0.19,0.21]) translate([cx,cy,fan_z+5]) cylinder(d=42,h=fan_thickness-10);
 color([0.22,0.23,0.25]) for(a=[0:72:359]) translate([cx,cy,fan_z+11]) rotate([0,0,a]) linear_extrude(2) polygon([[12,-8],[32,-23],[55,-12],[52,0],[30,12],[15,10]]);
}
module foam_ref(){color([0.13,0.14,0.16,0.9]) translate([cx-foam_size/2,cy-foam_size/2,cover_t]) linear_extrude(foam_t-foam_compression) polygon([[3,0],[foam_size-3,0],[foam_size,3],[foam_size,foam_size-3],[foam_size-3,foam_size],[3,foam_size],[0,foam_size-3],[0,3]]);}
module pot_ref(){for(y=pot_ys){color([0.18,0.19,0.20]) hole_x(W-10,y,pot_z,17,7); color([0.18,0.19,0.20]) hole_x(W+1,y,pot_z,19,13); color([0.8,0.8,0.8]) translate([W+14,y-0.7,pot_z+2]) cube([0.4,1.4,6]);}}
module light_ref(){color([1,0.79,0.28]) translate([(W-led_strip_l)/2,H+led_overhang*tan(led_angle),-led_overhang]) rotate([led_angle,0,0]) translate([0,-2, (led_overhang/cos(led_angle)-led_strip_w)/2]) cube([led_strip_l,2,led_strip_w]);}
module magnet_refs(){color([0.74,0.76,0.80]) front_points(){translate([0,0,cover_t+magnet_glue]) cylinder(d=magnet_d,h=magnet_t); translate([0,0,cover_t-mag_depth]) cylinder(d=magnet_d,h=magnet_t);}}
module assembly(exploded=false){
 s=exploded?1:0;
 color([0.72,0.76,0.81]) body();
 color([0.23,0.29,0.35]) translate([0,0,-55*s]) front_grille();
 color([0.50,0.56,0.61]) translate([0,0,-20*s]) filter_support();
 color([0.23,0.29,0.35]) translate([28*s,0,-25*s]) electronics_cover();
 color([0.30,0.37,0.44]) translate([0,0,20*s]) pd_mount();
 color([0.94,0.52,0.16]) translate([0,10*s,20*s]) pd_lock();
 color([0.30,0.37,0.44]) translate([0,18*s,0]) render(convexity=10) led_hood();
 for(x=foot_xs) color([0.25,0.30,0.36]) translate([x,-18*s,0]) foot();
 if(show_hardware){translate([0,0,-5*s]) fan_ref(); translate([0,0,-37*s]) foam_ref(); pot_ref(); translate([0,18*s,0]) light_ref(); if(!exploded) magnet_refs();}
}
// Print orientations: rear down for main shell; hood top face not flat, so print on its narrow end
// OR use the flange outer face down with supports under overhang. End-down orientation supplied.
module print_body(){translate([0,H,D]) rotate([180,0,0]) body();}
module print_support(){translate([-plate_x,-plate_y,-seat_z]) filter_support();}
module print_cover(){translate([-main_w-fit/2,0,0]) electronics_cover();}
// Hood lies on its X-end (height W); support-free profile, tall print requires brim.
// Alternative: place flange underside on bed and use supports below angled visor.
module print_hood(){translate([led_flange,-H,0]) rotate([0,-90,0]) led_hood();}
module print_foot(){translate([0,D+foot_back,foot_t]) rotate([90,0,0]) foot();}
// Mirror finished parts consistently (X in construction coordinates).
module flip_x(w){translate([w,0,0]) mirror([1,0,0]) children();}
module final_pd(){ // rear external face flat on bed, shelf grows upwards
 translate([usb_x+pd_panel_w/2,usb_y+pd_panel_h/2,D+pd_panel_t]) rotate([180,0,0]) mirror([1,0,0]) pd_mount();
}
module final_body(){flip_x(W) print_body();}
module final_front(){flip_x(main_w-fit/2) front_grille();}
module final_support(){flip_x(plate_w) print_support();}
module final_cover(){flip_x(bay_w-fit/2) print_cover();}
module final_hood(){translate([0,0,W]) mirror([0,0,1]) print_hood();}
// Flange-down alternative: broad bed contact; enable support under tilted visor.
module final_hood_flat(){translate([0,led_flange,-H]) rotate([90,0,0]) flip_x(W) led_hood();}
module final_assembly(exploded=false){rotate([90,0,0]) flip_x(W) assembly(exploded);}
if(part=="assembly") final_assembly();
else if(part=="exploded") final_assembly(true);
else if(part=="body") final_body();
else if(part=="front_grille") final_front();
else if(part=="filter_support") final_support();
else if(part=="electronics_cover") final_cover();
else if(part=="led_hood") final_hood();
else if(part=="led_hood_flat") final_hood_flat();
else if(part=="foot") print_foot();
else if(part=="pd_mount") final_pd();
else if(part=="pd_lock") final_pd_lock();
else if(part=="pd_fit" || part=="pd_exploded"){
 // In-use orientation: shelf horizontal, rear panel upright; preview only.
 rotate([90,0,0]) translate([-usb_x, -usb_y, -D]) {color([0.35,0.40,0.46]) pd_mount(); translate([0,0,part=="pd_exploded"?-11:0]) pd_board_ref(); color([0.94,0.52,0.16]) translate([0,part=="pd_exploded"?11:0,0]) pd_lock();}
}
else if(part=="magnet_test") magnet_test();
else if(part=="foot_fit" || part=="foot_exploded") rotate([90,0,0]) flip_x(W) foot_view(part=="foot_exploded");
else if(part=="layout"){
 final_body(); translate([W+12,0,0]) final_front(); translate([0,H+12,0]) final_support();
 translate([W+12,H+12,0]) final_cover(); translate([W+bay_w+24,H+12,0]) print_foot();
 translate([W+bay_w+66,H+12,0]) print_foot(); translate([W+12,H+H+24,0]) final_pd(); translate([W+60,H+H+24,0]) final_pd_lock(); translate([W+main_w+24,0,0]) final_hood();
}
else assert(false,"Unknown part selector");

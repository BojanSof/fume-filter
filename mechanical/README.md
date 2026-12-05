# P12 Max bench fume filter — V2.4 PLA

All dimensions in millimetres. Parametric OpenSCAD source and nine printable STL files. This revision is designed around ordinary PLA, a 0.4 mm nozzle and a rigid, screw-secured PD-board retainer, not a flexing snap fit.

## V2.4 changes from V2.3: screw-mounted feet

Only `body.stl` and `foot.stl` changed; all seven remaining STL files are byte-for-byte identical to V2.3, including the magnetic grille, magnet coupon, PD mount and lock. The user has reported successful magnet and PD holder fit tests. The housing external envelope and feet dimensions are unchanged. Print two identical feet.

- Four integrated cylindrical bosses, 8 mm diameter, extend to 7.6 mm above housing bottom (4.6 mm above the 3 mm bottom wall). Front bosses lie before filter support; nominal 0.4 mm clearance below foam and 1.4 mm below fan. Rear bosses lie below fan. Do not change foam/filter position without checking boss clearance.
- Foot fasteners: four M3 x 10 mm pan-head thread-forming screws for plastic (length measured under head). 3.4 mm through holes; 6.5 mm diameter x 2.8 mm deep counterbores from underside; 3.2 mm material beneath screw head. Nominal engagement 6.8 mm into 2.6 mm diameter x 7 mm deep blind pilots. Check screw head diameter, height, tip and pilot fit on your printer; do not force screws or over-tighten. Screw heads should be fully recessed. No glue required. Optional rubber pads at ends of feet.
- Each foot screw pair is on its width centerline; axes 35.5 and 68.9 mm from front tip, 33.4 mm apart. Both feet mount at original locations; rear lip locates housing, front remains clear for filter cover.
- Assembly: seat both feet against housing bottom, with lips behind housing; insert screws from underside and hand tighten. Test on flat surface before fitting fan and electrical components. If using different screws, adjust `foot_screw_l`, `foot_head_depth`, `foot_pilot_d` and associated parameters.
- PLA: body rear down, 0.20 mm layers, 4–5 walls, 20% gyroid; use local 100% infill modifier around boss roots if slicer shows sparse fill. Inspect horizontal blind pilot holes and bosses for overhangs (local supports if needed, keep pilots clear). Feet base down, 0.20 mm layers, 5 walls, 30–40% gyroid, at least 5 top/bottom layers. Inspect counterbore bridging; local supports only if needed. Clear pilot holes with appropriate bit by hand if necessary. Test screw fit and load in the actual print; CAD and mesh checks do not establish physical strength.
- Preview modes `foot_fit` and `foot_exploded` show the open housing and schematic fasteners; reference screws are not printable. Only housing and feet were re-rendered. All nine STLs checked watertight and single connected; no physical testing of new foot attachment.

## V2.3 changes from V2.2 (retained)
- PD PCB 30 x 20 mm, assumed 1.6 mm thick; nominal 0.5 mm total width clearance, 0.4 mm vertical clearance, 0.40–0.75 mm axial play. USB centre to PCB underside offset remains provisional at 3.3 mm.
- Rail walls 2.2 mm (previously 1.05), retaining lips 2.0 mm thick (previously 1.2) with unchanged 0.55 mm overlap, bottom supports 3.6 mm thick (previously 2.2). Lip positions are unchanged; check actual edge pads/components and use insulation if necessary.
- Rigid 24.5 x 5 x 4.7 mm crossbar replaces spring clip. One M2.5 x 8 mm screw (nominal; verify actual length, head and tip) secures the key to the integral rear bridge. Hole in key 2.7 mm, pilot in bridge 2.05 mm; use an appropriate screw for plastic, test and adjust pilot as necessary. Do not force a tight machine screw into PLA. A screw with a suitable thread-forming profile is preferable; hand tighten only. Ensure screw does not protrude into wiring. Key's axial load is transferred into 2.8 mm shoulders, not the screw alone.
- Cassette external width 24.9 mm; rear aperture widened from 23 to 26 mm, panel widened from 27 to 29 mm. Original 26 mm panel screw spacing retained. Main enclosure dimensions and other features unchanged. **V2.3 holder does NOT fit the unmodified V2.2 body.** Reprint body, pd_mount and pd_lock; other six STL files unchanged. If body already printed, only consider carefully enlarging the opening if there is adequate wall material; reprinting is the recommended route.

## PLA print starting points (0.4 mm nozzle)
Use filament manufacturer's range and calibrated printer profile. Nozzle 210–215 C, bed 55–60 C, part cooling 80–100% after first layers (adjust for adhesion); first layer 0.20 mm. Avoid excessive heat around PLA in service. Use Arachne/variable width if available; nominal width 0.45 mm. Inspect sliced walls before printing.

| Part | Layer | Walls | Infill | Orientation / support |
|---|---|---|---|---|
| PD mount | 0.16–0.20 | 5 | 100% | Panel exterior down; inspect rail lips, bridge pilot, key slots and USB recess; local supports as necessary; 4–6 mm brim if needed |
| Rigid lock | 0.16–0.20 | 5 | 100% | Broad face flat, screw hole vertical; normally no supports |
| Main body | 0.20 | 4 | 20% gyroid | Rear side down; inspect ledges, rear grille and screw bosses; 5 mm brim if needed |
| Front grille / support | 0.20 | 4 | 20% | Flat; grille ribs mostly solid |
| Electronics cover / magnet coupon | 0.20 | 4 | 20–100% | Flat; verify pockets with coupon |
| Feet | 0.20 | 5 | 30–40% | Flat, counterbores down; inspect bridging |
| LED visor | 0.20 | 4 | 20% | Flange down; supports under angled portion as needed |

PD parts: outer wall 25–35 mm/s, inner walls 35–45 mm/s as a conservative starting point. Elephant-foot compensation ~0.1–0.2 mm if needed. Keep seams away from sliding surfaces where practical. Remove support debris and test sliding fit without force. Check that pilot and screw hole are clear. Small retaining features should be effectively solid in slicer preview.

## PD assembly
1. With cassette removed and unpowered, slide PCB in, USB socket first. Ensure lips touch only safe board edges and connector aligns; verify port reach with your cable. If not, adjust pd_board_floor_offset, pd_pcb_t, pd_width_clear, pd_height_clear, or USB aperture. Solder wires with the board removed from plastic, then route away from rails and screw.
2. Insert rigid crossbar from above into its two slots behind PCB. Insert one M2.5 x 8 mm screw through crossbar into bridge pilot; hand tighten lightly. No bending or glue required. Check PCB cannot move substantially in either direction. Verify clearance under screw tip and strain-relieve wires.
3. Secure cassette with existing two M3 screws. Before connecting fan and LEDs, verify negotiated 12 V with a multimeter. Test several gentle USB plug cycles on the assembled unpowered holder and check for movement or cracking. Do not use the board if it is loose. For service, remove cassette and undo crossbar screw.

## Remaining enclosure / assembly
- Body 170 W x 138 H x 49.9 D including front cover; 32 mm bay, 29 mm clear. P12 Max 120 x 120 x 25, 105 mm mounting pitch. Foam 122 x 122 x 10 nominal, trim corners as required. Filter support sits behind foam; fan draws air from front to rear. Verify fan blade clearance and safe guarding. Thin activated carbon foam alone is not reliable protection from solder fumes; maintain ventilation/source extraction.
- Two 7.2 mm potentiometer holes, 46 mm vertical spacing. Generic controller area 21 x 64 mm, hole centres 17 x 60; check component height and wiring clearance. Electronics cover attaches with four M3 screws.
- Magnetic front grille uses 4 pairs of 4.9 x 1.5 mm magnets; blind pockets nominal 5.15 x 1.60 mm. Print magnet coupon and measure fit before gluing. Current source coupon tests diameters 5.25, 5.40, 5.55 mm (mag_d + 0.1/0.25/0.4); check actual printed hole size; it is a clearance exploration, not an exact replica of default pocket. Adjust magnet_clearance and re-export body/front if necessary. Glue magnets securely, with opposing poles attracting. Feet attach underneath with two screws each without blocking front cover.
- LED visor 35 degrees forward from vertical-down. Optonica 12 V 8 mm wide strip, nominal 150 mm; use marked cutting points. Attach via an aluminium backing strip for heat spreading; do not expose PLA to soldering iron or hot components. Monitor temperatures with LED and fan at maximum, including controller/PD board. Stop if the plastic becomes hot or deforms.

## OpenSCAD and verification
Set `part` to assembly, exploded, body, front_grille, filter_support, electronics_cover, led_hood, led_hood_flat, foot, pd_mount, pd_lock, pd_fit, pd_exploded, magnet_test foot_fit, foot_exploded or layout. `pd_fit` and `pd_exploded` include non-printable reference electronics. F6 and export STL or `openscad -o pd_mount.stl -D 'part="pd_mount"' fume_filter_v2_4.scad`.

In V2.3, all three modified meshes rendered with OpenSCAD; all nine STL files are single connected watertight meshes. Nominal CAD checks found no positive-volume intersection between holder/housing, holder/reference board, key/holder or key/reference board; mating faces may touch. Physical PCB thickness, connector position, real component clearances, printed hole tolerances, screw retention and repeated cable insertion loads have not been tested. No strength or temperature certification is implied. Print the holder and key first before the main enclosure.

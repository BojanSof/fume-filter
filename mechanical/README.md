# Mechanical assembly

[![Exploded view of the fume filter](imgs/exploded.png)](imgs/exploded.png)

## Printing

Open the [STL files](stl/) in your slicer. All parts in this build were printed in PLA with **20% infill**. Use nozzle and bed temperatures recommended for your filament. Print two copies of `foot.stl`. Use `magnet_test.stl` to check magnet fit before assembly.

## Assembly and hardware

| Part | Fit and hardware |
|---|---|
| Fan and filter | Fit the 120 × 120 × 25 mm P12 Max with airflow from front to rear. Place the filter support behind the foam. Trim the nominal 122 × 122 × 10 mm foam to fit. Check that the fan blades clear the housing and stay guarded. |
| Front grille | Fit four pairs of 4.9 × 1.5 mm magnets. Check that each pair attracts before gluing. |
| Feet | Seat the rear lips behind the housing. Fasten from underneath with four M3 × 10 mm pan-head thread-forming screws for plastic. |
| Electronics cover | Fasten with four M3 screws. The enclosure has two 7.2 mm potentiometer holes. |
| USB-C PD holder | Slide the nominal 30 × 20 mm board into the holder, USB socket first. Secure the crossbar behind the board with one M2.5 × 8 mm screw for plastic and attach the holder with two M3 screws. Check connector clearance and keep wires away from the screw. |
| LED visor | Cut the 8 mm LED strip at a marked cut point to fit the visor. Mount it on an aluminium backing strip. |

Hand-tighten screws in the printed parts. Verify the PD output is 12 V before connecting the fan and LED strip. Use ventilation alongside the bench filter.

## OpenSCAD

To adapt the enclosure, open [`fume_filter.scad`](fume_filter.scad), select the part in the Customizer, render it, and export it as STL.

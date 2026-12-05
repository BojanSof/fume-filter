# USB-C soldering fume filter

<img src="imgs/fume_filter.webp" alt="Assembled soldering fume filter with its LED work light on" width="720">
<br>
<img src="imgs/fume_filter_1.webp" alt="Front and side view showing the two control knobs" width="355">
<img src="imgs/fume_filter_2.webp" alt="Rear view showing the exhaust grille and USB-C inlet" width="355">

A 3D-printed bench fume filter with two knobs for fan speed and work-light brightness.

## Parts to buy

| Qty | Part |
|---:|---|
| 1 | [ARCTIC P12 Max](https://www.arctic.de/en/P12-Max/ACFAN00280A/) 120 mm, 12 V, four-pin PWM fan |
| 1 each | USB-C PD charger and cable that support 12 V, plus a 12 V PD trigger board. The printed holder fits a nominal 30 × 20 mm board. |
| 1 | Optonica 12 V 2835 LED strip, 4500 K, 8 mm wide. Cut to fit the hood at the marked cut points. |
| 1 each | ATtiny45-20PU (DIP-8), 78L05 regulator, 2N7000 and IRLZ44N MOSFETs |
| 2 each | [B10K linear panel-mount pots](https://www.adafruit.com/product/562) and matching knobs. Check the bushings against the 7.2 mm panel holes. |
| 1 set | Perfboard, hookup wire, resistors, capacitors and connectors shown in the [schematic](electronics/schematic.png) |
| 1 set | PLA filament, activated carbon foam (about 122 × 122 × 10 mm), eight 4.9 × 1.5 mm magnets and [mounting hardware](mechanical/README.md#remaining-enclosure--assembly) |

<a href="https://www.arctic.de/en/blog/p12-max"><img src="https://www.arctic.de/media/23/bf/01/1676893028/PR_P12_Max_Launch.jpg" alt="ARCTIC P12 Max fan product photo" width="270"></a>
<a href="https://www.adafruit.com/product/562"><img src="https://cdn-shop.adafruit.com/970x728/562-04.jpg" alt="Adafruit 10 kΩ linear panel-mount potentiometer example" width="200"></a>

Product reference photos from ARCTIC and Adafruit.

## Electronics

[![Controller schematic](electronics/schematic.png)](electronics/schematic.png)

The controller was hand-soldered on perfboard. The two pots independently adjust the duty cycle of two rectangular PWM signals:

| Control | Signal |
|---|---|
| Fan speed | **25 kHz** open-drain PWM on the fan's control pin. The 2N7000 inverts the MCU output. The fan's power stays at 12 V. |
| LED brightness | **3.906 kHz** active-high PWM drives the low-side MOSFET. The endpoints are steady off and steady on. |

You can adapt the circuit or use a different controller. Keep the two PWM channels independent and preserve their frequencies and output stages. Verify that your PD board delivers **12 V** before connecting the fan and strip.

## Mechanical

<img src="mechanical/imgs/exploded.png" alt="Exploded view of the housing, fan, filter, grille and other enclosure parts" width="620">

Open the [STL files](mechanical/stl/) in your slicer. Print **two feet** and use the magnet coupon to check fit before printing the enclosure. See the [print and assembly notes](mechanical/README.md) for orientations and fasteners, or edit the [OpenSCAD model](mechanical/fume_filter.scad) to adapt the design.

## Firmware

The ATtiny45 drives both PWM outputs and reads the two knobs. The fan starts at full speed for about one second, then follows the fan knob. The LED knob works during startup.

**[Download the ready-to-flash Intel HEX](firmware/release/fume-filter.hex?raw=true)** · [SHA-256 checksum](firmware/release/SHA256SUMS)

Flash the downloaded file with a USBasp using AVRDUDE:

```sh
avrdude -p t45 -c usbasp -P usb -U flash:w:fume-filter.hex:i
```

To build and flash from source with AVR-GCC, CMake and Ninja:

```sh
cd firmware
cmake --preset usbasp
cmake --build --preset usbasp --target flash
```

See the [firmware guide](firmware/README.md) for tool installation, ISP wiring, Slow SCK, ArduinoISP, and optional fuse setup. If in-circuit ISP fails, disconnect the LED pot wiper from PB2 or program the chip on a separate breadboard.

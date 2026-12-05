# ATtiny45 USB-C fume filter firmware

Bare-metal C++ firmware for an ATtiny45-20PU running at a nominal 8 MHz. Two
linear potentiometers independently control an ARCTIC P12 Max four-wire fan
and an Optonica 12 V LED strip. The fan receives a full-speed command during
reset and for approximately one second after initialization. The LED starts
off and responds as soon as the first pair of ADC readings is available.

## Hardware and wiring

| DIP pin | AVR pin | Connection |
|---|---|---|
| 1 | PB5 / RESET | ISP RESET |
| 2 | PB3 / ADC3 | Fan pot wiper |
| 3 | PB4 / OC1B | Fan 2N7000 gate through 220 Ω |
| 4 | GND | Common ground, including programmer GND |
| 5 | PB0 / OC0A | LED MOSFET gate through 220 Ω and ISP MOSI |
| 6 | PB1 | ISP MISO |
| 7 | PB2 / ADC1 | LED pot wiper and ISP SCK |
| 8 | VCC | Regulated 5 V and ISP voltage reference or isolated programming supply |

| Part | Wiring |
|---|---|
| USB-C PD trigger | Set to 12 V. Connect the onboard 78L05's 5 V output to the MCU and pot rails. |
| P12 Max connector | Pin 1 to GND, pin 2 to verified 12 V, pin 3 tachometer unconnected, pin 4 PWM to 2N7000 drain. The fan supplies the PWM pull-up. |
| Fan 2N7000 | Source to GND, drain to fan PWM, 100 kΩ from gate to source. |
| LED strip | Optonica 2835, 4500 K, 60 LEDs/m, 4.8 W/m. Connect the 18-LED segment's positive lead to 12 V and its negative lead to the LED MOSFET drain. Nominal load is 120 mA / 1.44 W. |
| LED logic-level MOSFET | IRLZ44N or AO3400A, source to GND and 100 kΩ from gate to source. Confirm the package pinout for the actual part. |
| Two B10K potentiometers | Outer terminals to regulated 5 V and GND, wipers to their respective ADC pins. Connect the outer terminals so a clockwise turn raises wiper voltage, or select reversed direction in firmware. |
| MCU decoupling | Place a 100 nF ceramic capacitor across VCC and GND near the DIP pins. |

A linear pot with suitable ADC source impedance works with the same firmware.
The ADC is optimized for a source impedance of about 10 kΩ or less, measured
at the wiper. A 10 kΩ pot has at most 2.5 kΩ wiper impedance before any added
series resistance. [ATtiny25/45/85 datasheet, ADC input circuitry](https://ww1.microchip.com/downloads/en/DeviceDoc/atmel-2586-avr-8-bit-microcontroller-attiny25-attiny45-attiny85_datasheet.pdf#page=128)

## Build and test on Linux

Install CMake 3.21+, Ninja, a native C++ compiler, AVR GCC with C++17 or newer
and ATtiny45 avr-libc support, AVR binutils, and AVRDUDE. On Debian or Ubuntu:

```sh
sudo apt install cmake ninja-build g++ gcc-avr avr-libc binutils-avr avrdude
avr-g++ --version
```

If the distribution's AVR GCC predates C++17, install a newer AVR GNU
toolchain and put its `bin` directory on PATH or pass
`-DAVR_TOOLCHAIN_BIN=/path/to/bin` at the first configure of each preset.
The build selects C++23, C++20, or C++17 in that order.

Run these commands from `firmware/`:

```sh
cmake --preset avr-release
cmake --build --preset avr-release
cmake --preset avr-debug
cmake --build --preset avr-debug
cmake --preset native
cmake --build --preset native
ctest --preset native
```

Each AVR build produces `fume-filter.elf`, `fume-filter.hex`, and
`fume-filter.map` under `build/<preset>/`. The debug preset adds debug
information and retains size optimization. The build reports
`.text + .data` against the 4096-byte flash limit and
`.data + .bss + .noinit` against the 256-byte SRAM limit. The measured
release and debug images each use **992 bytes flash** and **2 bytes static
SRAM** with AVR GCC 15.2.0, avr-libc 2.2.1 and AVR binutils 2.45.
The firmware uses stack storage for the control state and has no heap.
Native tests passed with GCC 16.2.1. The presets were verified with
CMake 4.3.1, Ninja 1.13.2 and AVRDUDE 8.3.

## ISP programming

Connect MOSI, MISO, SCK, RESET, voltage reference as required by the programmer,
and common GND. Use only one target power source. Disconnect the programmer's
target-power output when the target is externally powered. If the programmer
powers the target, isolate its 5 V feed from the 78L05 output to prevent
backfeeding. Keep the 12 V loads unpowered while programming. MOSI activity
can drive the LED MOSFET. Isolate the LED pot wiper from PB2 during ISP if
its position or wiring can load SCK, especially at either hard end of travel.

### USBasp

```sh
cmake --preset usbasp
cmake --build --preset usbasp --target read-fuses
cmake --build --preset usbasp --target flash
cmake --build --preset usbasp --target verify
```

The default USBasp bit-clock period is 10 µs (100 kHz nominal), safe for
factory CKDIV8 at approximately 1 MHz. If USBasp firmware cannot set SCK
through AVRDUDE, use its slow-SCK jumper and confirm the target signature.
`AVR_PROGRAMMER`, `AVR_PORT`, `AVR_BAUD`, `AVR_ISP_PERIOD` (microseconds),
and `AVRDUDE` (executable path) are configurable cache entries. Set a blank
`AVR_ISP_PERIOD` to omit AVRDUDE's `-B` argument.

### ArduinoISP

Upload the ArduinoISP example sketch to a 5 V Arduino. For an Uno, connect
D10 to target RESET and use D11/D12/D13 for MOSI/MISO/SCK, respectively.
For other boards use the sketch's RESET assignment and the board's hardware
SPI pins. Configure the sketch's `SPI_CLOCK` at 166 kHz or slower for a
factory-clocked target. The preset uses STK500v1 and 19200 baud. The sketch
sets the ISP clock, while AVRDUDE sets the serial baud. Follow Arduino's
auto-reset instructions if opening the serial port resets the programmer.
[Arduino as ISP](https://docs.arduino.cc/built-in-examples/arduino-isp/ArduinoISP)

```sh
cmake --preset arduinoisp -DAVR_PORT=/dev/ttyACM0
cmake --build --preset arduinoisp --target read-fuses
cmake --build --preset arduinoisp --target flash
cmake --build --preset arduinoisp --target verify
```

### Clock and fuses

Read fuses before changing them. The image assumes the internal calibrated
8 MHz RC oscillator and sets CLKPR to divide by 1 at runtime. Keeping CKDIV8
programmed lets the chip start and enter ISP at approximately 1 MHz even
after deployment. CKOUT stays disabled so PB4 remains available for PWM.

| Fuse | Value | Meaning |
|---|---|---|
| Low | `0x62` | Internal 8 MHz RC (`CKSEL=0010`), factory startup setting (`SUT=10`), CKDIV8 programmed, CKOUT disabled |
| High | `0xDC` | RESET and SPI programming enabled, debugWIRE and always-on watchdog disabled, BODLEVEL=`100` (4.3 V nominal) |
| Extended | `0xFF` | Self-programming disabled, reserved bits left unprogrammed |

After reviewing the readback, explicitly provision brownout detection with
`cmake --build --preset usbasp --target program-fuses` (or substitute
`arduinoisp`). Run `read-fuses` again to confirm the values. Default builds
and flash targets leave the fuses as found. Fuse values follow datasheet
§20.2 and Table 21-7. [ATtiny25/45/85 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/atmel-2586-avr-8-bit-microcontroller-attiny25-attiny45-attiny85_datasheet.pdf)

## Architecture and configuration

- `include/fume_filter/board.hpp` defines GPIO and ADC assignments, CPU clock and timer constants.
- `include/fume_filter/control.hpp` contains the compile-time control defaults, fixed-point EMA, deadband, mappings, and startup state.
- `src/main.cpp` owns AVR registers, the Timer0 overflow counter and the cooperative control loop. `src/early_watchdog.S` clears reset flags and disables the inherited watchdog in the AVR startup sequence.
- `tests/control_tests.cpp` exercises the algorithms and checks monotonicity across all 1024 ADC codes. `cmake/` contains the toolchain, size check and programmer targets.

Timer0 overflow advances a 16-bit counter every 256 µs. The main loop takes
atomic snapshots and uses modulo subtraction for rollover. Every 40 ticks
(10.24 ms nominal), it samples ADC3 and ADC1 at 125 kHz (prescale 64), with
VCC reference, disabled digital buffers, and one discarded conversion per
channel selection. The bounded ADC polls leave hardware PWM and the overflow
interrupt running. An ADC timeout commands full fan and LED off and allows
the nominal 120 ms watchdog to restart the application. Watchdog servicing
requires a successful pair of readings and output updates.

The EMA weight is 1/8 with fractional state, the control deadband is 3 ADC
counts, and the endpoint margin is 8 counts. Edit the `config` constants in
`control.hpp` to reverse either pot, adjust these settings, change the update
interval and startup duration, select linear or quadratic LED response, or
change the fan range. The normal range is 30–100%, rounded to available
Timer1 steps. Setting `fan_can_stop` requests 0% in the low endpoint region
after startup. Whether the fan physically stops depends on the fan hardware.
The default 30% is an experimental starting point for airflow testing.

| Output | Registers | Nominal frequency |
|---|---|---|
| Fan, PB4 | `PLLCSR=0`, `TCCR1=0x02`, `GTCCR=0x60`, `OCR1C=159`, duty in `OCR1B` | 8 MHz / (2 × 160) = 25 kHz |
| LED, PB0 | `TCCR0A=0x83` for interior non-inverting PWM or `0x03` for GPIO endpoints, `TCCR0B=0x02`, TOP=255, duty in `OCR0A` | 8 MHz / (8 × 256) = 3906.25 Hz |

Timer1 drives OC1B with COM1B=`10`, which leaves complementary PB3
disconnected. Channel A stays disconnected, leaving PB0 to Timer0.
The logical high time is defined at the fan connector. A 75% command writes
`OCR1B=40` for approximately 25% MCU gate high time. Timer1's endpoint
behavior holds PB4 low at compare zero (fan full speed) and high at compare
TOP (fan stop command). The 159-clock gate request also maps to the static-high
endpoint because that compare value equals TOP. ATtiny45 revisions B and C
have a channel B erratum requiring matching COM1A and COM1B settings. Use
revision D or later with this wiring and timer configuration. See datasheet
§12.2.2, Tables 12-1 and 12-2, and §27.2. [ATtiny25/45/85 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/atmel-2586-avr-8-bit-microcontroller-attiny25-attiny45-attiny85_datasheet.pdf)

Timer0 uses `OCR0A = high_clocks - 1` for interior LED commands. For 0% and
100%, the GPIO latch is preloaded before disconnecting the compare output.
On return to PWM, the firmware waits for the compare buffer to latch before
reattaching OC0A. The first PWM frame may be partial. Timer0 keeps running
for timekeeping at both endpoints. See datasheet §11.7.3 and Table 11-3.
[ATtiny25/45/85 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/atmel-2586-avr-8-bit-microcontroller-attiny25-attiny45-attiny85_datasheet.pdf)

The design follows the reference project's separation of host tests and AVR
builds. It uses target-scoped flags, explicit programmer targets and direct
avr-libc register access. These avoid ABI-altering flags, a general MMIO
library, and a GoogleTest dependency for this board.
[avr-modern-cpp](https://github.com/BojanSof/avr-modern-cpp)

## Hardware bring-up checklist

1. Measure the PD output before attaching either 12 V load. Confirm it
   negotiates 12 V with the intended charger and remains stable with the loads.
2. Measure the 78L05 output at MCU pins 8 and 4 during fan startup and with
   the LEDs on. Confirm a stable 5 V supply and verify fuse readback.
3. With a knob giving an interior PWM duty, verify the 8 MHz CPU clock by
   multiplying the measured Timer1 PWM frequency by 320 or the Timer0 PWM
   frequency by 2048.
4. Scope PB4 at an interior fan setting and confirm approximately 25 kHz.
   The calibrated RC clock varies with voltage, temperature and part. Verify
   with an oscilloscope and calibrate OSCCAL on the actual board if needed.
   [Intel four-wire fan timing guidance](https://www.intel.com/content/dam/develop/external/us/en/documents/intel-qst-programmers-reference-manual.pdf#page=80)
5. Scope PB4 and fan connector pin 4 together. Confirm opposite polarity,
   about 70% PB4 high and 30% connector high at minimum, and steady PB4 low
   and connector high at maximum. Check the waveform at the fan connector.
   [ARCTIC P12 Max manual](https://support.arctic.de/en/p12-max)
6. Scope PB0 at intermediate brightness. Expect approximately 3.906 kHz
   and an active-high gate waveform.
7. Sweep both pots and measure the wipers near 0 V and VCC at their ends.
   Confirm the intended knob direction and stable output with stationary knobs.
8. Verify PB0 is steady low and the strip is dark at minimum. Verify PB0
   is steady high and the strip reaches full brightness at maximum.
9. Hold RESET low with the fan and strip powered. Confirm full fan speed and
   LED off. Release RESET with the fan knob at minimum, verify approximately
   one second of full-speed command, and check LED adjustment during that time.
10. On a bench test image, insert a deliberate main-loop stall immediately
    before the normal `wdt_reset()` after the fan has entered normal
    operation (use a temporary `if (elapsed(now, start, 5000)) { for (;;) {} }`).
    Confirm the watchdog restores LED off and the full-speed fan startup pulse.
    Restore the production image and verify it.
11. Vary each knob while watching the other output. Confirm independent
    frequency and duty, including transitions into and out of LED endpoints.
12. In the final enclosure, verify fan restart and adequate capture at the
    minimum setting with the installed filter and expected working distance.
    Raise the configured minimum if capture is insufficient.

The board requires a verified 12 V supply or separate hardware voltage
protection. The regulated 5 V rail gives the firmware no measurement of the
negotiated rail. This hardware has no 12 V monitor or disconnect, so an
incorrect 15 V supply must be corrected upstream. PWM cannot make it safe.
Fan RPM is unmeasured because the tachometer is unconnected. Native tests
cover control math. Waveforms, regulator behavior, reset recovery, and
capture performance require the bench checks above.

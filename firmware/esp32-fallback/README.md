# Plan B: ESP32 firmware

Use this only if none of the Ender boards can run the [motion files](../ender-sdcard/README.md). It means buying an ESP32 (~$5), a TMC2209 driver (~$5) and a 100 µF capacitor. The Ender power supply still powers the motor.

## Wiring

**Power:** the 12 to 24 V supply goes only to the driver's VM and GND, with the 100 µF capacitor right beside those pins. The ESP32 runs from a USB phone charger through the window in the front of the base. **Join the two grounds** (driver GND to ESP32 GND). The driver's logic supply (VIO) comes from the ESP32's 3V3 pin. Use a sealed plug-in supply, not a bare mains one.

| Function | ESP32 | Goes to |
| --- | --- | --- |
| Motor STEP / DIR / EN | GPIO 25 / 26 / 27 | the same pins on the TMC2209 |
| Logic supply | 3V3, GND | VIO, MS1 and MS2; GND |
| Home switch | GPIO 32, GND | Ender endstop, S and GND. Pressed reads HIGH |
| Start / stop | GPIO 0 | already on the board: the BOOT button |
| Extra button (optional) | GPIO 4 | a push button to GND |
| Status light | GPIO 2 | on-board LED: on = running, blinking = fault |

**Driver:** tying MS1 and MS2 to VIO sets 16 microsteps. Set the motor current with the module's trim pot: start at about 0.8 A, using the formula in your module's guide. Never unplug the motor with the power on.

**Optional extras:** build with `USE_TMC_UART=1` to set the current from the phone page and detect jams. That needs GPIO 16 to PDN\_UART, GPIO 17 to PDN\_UART through a 1 kΩ resistor, and MS1 and MS2 to GND instead. Build with `DISPLAY_TYPE=1` for the Ender 3 display (it needs a 74HCT125 buffer) or `2` for a small OLED. The pins are at the top of the firmware. This CAD has no mount for a display.

## Firmware

The firmware is in `PaintRoller/PaintRoller.ino` and needs only the FastAccelStepper library in its default build. The run, pause, reverse, parking, button and fault logic was tested in a desktop simulation. **It has not been built with the real libraries yet**, so expect a small fix or two.

- **Cycle:** run forward, pause, run in reverse, pause, and repeat for the session. Then park caps up and wait for the next one (default 10 min every 6 h).
- **Phone page:** join the Wi-Fi network "PaintRoller" and open 192.168.4.1 to mix, boost, stop or change the settings. Change the password in the firmware before you flash it.
- **Button:** a short press starts a session, stops one, or clears a fault. A long press starts boost (40 RPM for 2 min).
- **Settings** survive power loss.
- **Parking:** the motor runs on at 10 RPM bottle speed until the home switch trips, which takes up to 28 s. It gives up after 60 s and reports a fault.
- **More levels need no change** to the firmware.

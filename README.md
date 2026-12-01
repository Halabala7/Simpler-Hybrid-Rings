<!-- creator: dawid halamoda -->

![Simpler Hybrid Rings](store/hero_1440x720.png)

# Simpler Hybrid Rings

A clean hybrid watch face for Garmin watches, built with Connect IQ (Monkey C). Analog hands and digital time on one dial, with the date, heart rate and steps.

## Features

- Uniform-width analog hands with a colored second hand
- Digital time
- Weekday and date (e.g. `TUE 01.12`)
- Heart rate and daily steps
- Always-on mode with burn-in protection for AMOLED screens
- English and Polish

## Customization

Long-press the watch face → **Customize**, or change settings in the Garmin Connect app:

| Setting | Options |
|---|---|
| Font | System, Sport, Narrow, Elegant |
| Weekday color | Orange, Blue, Red, Green, Yellow, White |
| Second hand color | Orange, Blue, Red, Green, Yellow, White |
| Second hand | on / off |
| Digital time | on / off |

## Screenshots

| Narrow | Sport | Elegant | System | Always-on |
|---|---|---|---|---|
| ![](screenshots/01_waska_pomaranczowy_niebieski.png) | ![](screenshots/02_sport_zielony_czerwony.png) | ![](screenshots/03_elegancka_niebieski_pomaranczowy.png) | ![](screenshots/04_systemowa_czerwony_zolty.png) | ![](screenshots/05_always_on.png) |

## Supported devices

51 round AMOLED Garmin watches with Connect IQ 5.0 or newer, including vívoactive 5/6, Venu 2/3/4, Forerunner 165/265/965/970, epix Pro and fēnix 8/9. The full list is in [manifest.xml](manifest.xml).

## Building

Requirements: [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) and your own developer key.

```sh
monkeyc -d vivoactive6 -f monkey.jungle -o bin/HybridRings.prg -y path/to/developer_key.der
monkeydo bin/HybridRings.prg vivoactive6
```

Store package:

```sh
monkeyc -e -r -f monkey.jungle -o dist/HybridRings.iq -y path/to/developer_key.der
```

You can also use the Monkey C extension for VS Code (**Ctrl+F5** runs the face in the simulator).

## Project structure

| Path | Contents |
|---|---|
| `source/` | Watch face code (view, settings menu, config) |
| `resources/` | Strings, settings, launcher icon, fonts for 390 px screens |
| `resources-round-*/` | Fonts for other screen sizes |
| `resources-pol/` | Polish strings |
| `fonts_src/` | Barlow source fonts |
| `tools/` | Python scripts that generate the bitmap fonts and store graphics (require Pillow) |
| `screenshots/`, `store/` | Store screenshots and graphics |

## Fonts

Barlow and Barlow Condensed © The Barlow Project Authors, licensed under the [SIL Open Font License 1.1](fonts_src/OFL.txt).

## Author

Dawid Halamoda

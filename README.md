# AVR Room Monitor

An embedded system for monitoring room occupancy with automatic door control, visitor counting, and visual/audio feedback. Built with AVR assembly language for the ATmega128 microcontroller.

## Overview

This project implements a smart room monitoring system that tracks visitors entering and exiting a room using infrared distance sensors. The system automatically controls door access based on room capacity, displays visitor count on an LED matrix, and provides LCD status information.

## Features

- **Visitor Counting**: Tracks entries and exits using Sharp GP2Y0A21 infrared distance sensors
- **Automatic Door Control**: Servo motor opens/closes door based on available capacity
- **LED Matrix Display**: WS2812B RGB LEDs show current visitor count with color-coded status
- **LCD Information**: Displays total visitors and remaining places
- **Doorbell**: Plays "Twinkle Twinkle Little Star" melody when triggered
- **Capacity Management**: Automatically closes door when room reaches maximum capacity

## Hardware Requirements

### Microcontroller
- **MCU**: ATmega128L @ 4MHz
- **Development Board**: STK-300

### Peripherals

| Component | Description | Pin |
|-----------|-------------|-----|
| Sharp GP2Y0A21 | Entry distance sensor | ADC3 |
| Sharp GP2Y0A21 | Exit distance sensor | ADC1 |
| Servo Motor | Door control (Futaba) | PD4 |
| WS2812B | RGB LED strip (64 LEDs) | PD1 |
| LCD Display | 16x2 character display | See lcd.asm |
| Piezo Speaker | Audio output | PE2 |
| Push Button | Doorbell trigger | PB0 |

## System Architecture

```
                    ┌─────────────────────┐
                    │    ATmega128L       │
                    │    @ 4MHz           │
                    └──────────┬──────────┘
                               │
        ┌──────────────────────┼──────────────────────┐
        │                      │                      │
        ▼                      ▼                      ▼
┌───────────────┐    ┌─────────────────┐    ┌───────────────┐
│ Distance      │    │ Output Devices  │    │ User Input    │
│ Sensors       │    │                 │    │               │
├───────────────┤    ├─────────────────┤    ├───────────────┤
│ Entry (ADC3)  │    │ Servo Motor     │    │ Doorbell Btn  │
│ Exit  (ADC1)  │    │ WS2812B LEDs    │    │               │
└───────────────┘    │ LCD Display     │    └───────────────┘
                     │ Piezo Speaker   │
                     └─────────────────┘
```

## Project Structure

```
avr-room-monitor/
├── src/
│   ├── main.asm              # Main program with state machine
│   └── lib/
│       ├── definitions.asm   # Hardware definitions and constants
│       ├── macros.asm        # General-purpose macros
│       ├── Macros_P.asm      # Project-specific macros (WS2812B, servo)
│       ├── Routines_P.asm    # Project routines (LED, sensors, etc.)
│       ├── lcd.asm           # LCD driver library
│       ├── printf.asm        # Printf formatting library
│       ├── sound.asm         # Sound generation with musical scale
│       └── Twinkle_Twinkle.asm # Melody data
├── docs/
│   ├── Rapport_MCU.pdf       # Project report (French)
│   └── Projet MCU video.mp4  # Demo video
├── projet_MCU.atsln          # Atmel Studio solution file
├── README.md
├── LICENSE
└── .gitignore
```

## Memory Map

### Data Segment (SRAM @ 0x0400)

| Address | Variable | Size | Description |
|---------|----------|------|-------------|
| 0x0400 | ETAT | 1 byte | State: bit7=door, bits0-4=visitor count |
| 0x0401 | NB_TOTAL | 1 byte | Total daily visitors |
| 0x0402 | NB_A_AFFICH | 200 bytes | LED display buffer |

### State Register (ETAT) Bit Layout

```
┌───┬───┬───┬───┬───┬───┬───┬───┐
│ 7 │ 6 │ 5 │ 4 │ 3 │ 2 │ 1 │ 0 │
├───┴───┴───┴───┼───┴───┴───┴───┤
│  Door State   │ Visitor Count │
│  (0=closed)   │   (0-31)      │
└───────────────┴───────────────┘
```

## LED Color Coding

The WS2812B LED display changes color based on room occupancy:

| Visitors | Color | Status |
|----------|-------|--------|
| 0-3 | Red | Low occupancy |
| 4-6 | Green | Normal occupancy |
| 7-9 | Blue | High occupancy |
| 10+ | Off | Full capacity |

## Main Program Flow

```
┌─────────────────┐
│     Reset       │
│  Initialize     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Update LED     │◄───────────────┐
│  Display        │                │
└────────┬────────┘                │
         │                         │
         ▼                         │
┌─────────────────┐                │
│  Check Capacity │                │
│  Update Door    │                │
└────────┬────────┘                │
         │                         │
         ▼                         │
┌─────────────────┐                │
│  Control Servo  │                │
│  Motor          │                │
└────────┬────────┘                │
         │                         │
         ▼                         │
┌─────────────────┐                │
│  Check Doorbell │                │
│  Play Sound     │                │
└────────┬────────┘                │
         │                         │
         ▼                         │
┌─────────────────┐                │
│  Read Distance  │                │
│  Sensors        │                │
└────────┬────────┘                │
         │                         │
         ▼                         │
┌─────────────────┐                │
│  Update LCD     │                │
│  Display        │────────────────┘
└─────────────────┘
```

## Musical Notes

The sound library defines a full musical scale for melody generation:

| Note | Frequency | Period (10μs) |
|------|-----------|---------------|
| do (C) | 517 Hz | 193 |
| re (D) | 580 Hz | 172 |
| mi (E) | 651 Hz | 153 |
| fa (F) | 690 Hz | 145 |
| so (G) | 775 Hz | 129 |
| la (A) | 869 Hz | 115 |
| si (B) | 975 Hz | 102 |

Three octaves are available (do, do2, do3, etc.)

## Building

### Requirements
- Atmel Studio 7 or newer
- AVR-GCC toolchain (for command-line builds)

### Using Atmel Studio
1. Open `projet_MCU.atsln`
2. Build the solution (F7)
3. Program the ATmega128 using your preferred programmer

### Command Line (Linux/macOS)
```bash
avra src/main.asm -o build/main.hex
avrdude -c usbasp -p m128 -U flash:w:build/main.hex
```

## Configuration

### Room Capacity
The default visitor limit is set to 9 in `main.asm`:
```asm
STI  ETAT, 0x09  ; Door open, limit = 9 visitors
```

### Sensor Threshold
Distance sensor threshold is set to ADC value 3 (approximately 30cm):
```asm
cpi  a1, 3  ; Compare with threshold
```

## Author

**Daniel Abraham Elmaleh**

Created: May 2022

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Course instructors for AVR programming guidance
- STK-300 development board documentation
- WS2812B LED datasheet
- Sharp GP2Y0A21 distance sensor specifications

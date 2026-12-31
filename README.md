# GestureFi: A Wearable Reconfigurable Textile Antenna for Gesture-Based Communication

> A patient who cannot speak moves one hand, and the fabric on their chest asks for water.

GestureFi is a soft, chest-worn, **receive-only** antenna for patients who cannot speak, for example after a stroke, on a ventilator or after throat surgery. One fabric antenna does two jobs:

- **Sensing (5.15–5.25 GHz):** it picks up how a moving hand disturbs an ordinary Wi-Fi signal, so a gesture becomes a request such as "Water". No camera is needed.
- **Communication (2.40–2.48 GHz):** it turns its beam toward the caregiver's phone to receive the reply over Bluetooth Low Energy (BLE).

This makes it a working example of **integrated sensing and communication (ISAC)**. It was designed for the **2027 IEEE AP-S Student Design Contest**.

**This is a student-built project**, mentored by **Dr. M. Palanivelan**. See [Team and mentor](#team-and-mentor).

> [!IMPORTANT]
> **Project status: design and simulation stage.** The antenna and both circuit boards are designed, but nothing has been fabricated or measured yet. All performance figures below are simulated. The firmware, gesture classifier and phone app are planned and are not in this repository.

## Contents

- [Team and mentor](#team-and-mentor)
- [How it works](#how-it-works)
- [Repository structure](#repository-structure)
- [Antenna design](#antenna-design)
- [Simulated performance](#simulated-performance)
- [Electronics](#electronics)
- [How to reuse this project](#how-to-reuse-this-project)
- [Build and test guide](#build-and-test-guide)
- [Demonstration and measurement targets](#demonstration-and-measurement-targets)
- [Cost](#cost)
- [Safety](#safety)
- [Known limitations](#known-limitations)
- [Documents and references](#documents-and-references)
- [Licence and credit](#licence-and-credit)

## Team and mentor

### Students

| Sl. No. | Name | Year |
|:---:|---|:---:|
| 01 | Ahamed Faisal A | IV |
| 02 | Presana M | IV |
| 03 | Boomika MBG | IV |
| 04 | Deepak Kumar S.P | III |
| 05 | Yogeeshwaran Chandru | II |

### Mentor

**Dr. M. Palanivelan, M.E., Ph.D., SMIEEE., MISTE.**
Professor and Director (PG Studies)
Department of Electronics and Communication Engineering

### Institution

Rajalakshmi Engineering College, Chennai, India

## How it works

```mermaid
flowchart LR
    R["Wi-Fi router<br/>5.2 GHz"] -->|"signal disturbed by hand"| A
    C["Caregiver phone<br/>2.4 GHz BLE"] -->|reply| A
    A["Fabric antenna<br/>on the chest"] -->|coax| D["Diplexer"]
    D -->|5 GHz| S["ESP32-C5<br/>gesture sensing, control"]
    D -->|2.4 GHz| B["ESP32-WROOM-32UE<br/>BLE listening"]
    B <-->|UART| S
    S -->|"bias, one strip at a time"| W["2 switch boards<br/>PIN diodes"]
    W --> A
    S --> O["Wrist OLED<br/>and vibration motor"]
    S -->|USB| P["Patient's phone"]
    P -->|request| C
```

One request-and-reply cycle:

1. **Calibrate.** The user sits still for 10 seconds.
2. **Sense.** With both side strips off, the user makes a gesture 20–40 cm from the chest.
3. **Request.** The request goes by USB to the patient's phone, which sends it to the caregiver.
4. **Reply.** The antenna tries all three beams, keeps the one with the best caregiver-to-interferer ratio, and shows the reply on the wrist display.

| Gesture | Request |
|---|---|
| Push | Water |
| Swipe | Pain |
| Circle | Call nurse |
| Pull | Yes/No |

**Planned signal processing:** Wi-Fi channel state information (CSI) → Hampel filter (removes spikes) → 0.5–10 Hz band-pass → principal component analysis → k-nearest neighbours or random forest classifier, trained on about 30 samples of each gesture per person.

### One patch, three beams

A narrow fabric strip sits on each side of the patch, split by a 1 mm gap. PIN diodes bridge the gap. With the diodes off, the strip has little effect. With them on, it becomes one long strip that pulls the 2.4 GHz beam toward its side.

| State | Strip 1 (`D1`, +y) | Strip 2 (`D2`, −y) | 2.44 GHz beam | Use |
|---|:---:|:---:|:---:|---|
| Forward | Off | Off | +1° | Gesture sensing |
| Tilt 1 | **On** | Off | +21° | Caregiver on one side |
| Tilt 2 | Off | **On** | −17° | Caregiver on the other side |

Never switch both strips on together. The 5.2 GHz beam is not steered.

## Repository structure

```text
.
├── README.md
├── GestureFi_SDC2027_Proposal.docx      Contest proposal, with figures and full bill of materials
├── design/
│   ├── gesturefi.cst                    CST Studio Suite 2019 project (open this)
│   ├── gesturefi/                       CST model data and results; keep beside the .cst file
│   └── macros/
│       └── GestureFi_v2.5_final_build.mcr   Builds the whole parametric antenna in CST
├── GestureFi_PCBs/
│   ├── lib/                             Shared KiCad symbols and footprints; both boards need it
│   ├── switch_board/                    PIN-diode board, two per antenna
│   │   └── factory/                     Gerbers, parts list, positions
│   └── receiver_board_r2/               Main board for the belt pouch
│       └── factory/                     Gerbers, parts list, positions
├── ref_docs/                            Analysis reports and working notes
└── papers/                              Background reading
```

## Antenna design

The antenna has three layers: a conductive-fabric patch, strips and feed line on top; 4 mm EVA foam in the middle; and a full conductive-fabric ground plane at the back, which shields it from the body. Overall size is about **84 × 120 mm**, with an edge-mounted SMA connector.

These are the dimensions in the two simulation models. They differ slightly, so do not mix the columns.

| Part | openEMS model (mm) | CST v2.5 model in this repo (mm) | CST parameter |
|---|:---:|:---:|---|
| Patch, length × width | 49.2 × 58.5 | 49.0 × 58.5 | `L`, `W` |
| Centre slot | 18 × 4 | 18 × 4 | `cs_len`, `cs_w` |
| Strip 1 (+y), length × width | 48.2 × 10 | 48.55 × 10 | `s_len_p`, `s_w` |
| Strip 2 (−y), length × width | 48.5 × 10 | 48.7 × 10 | `s_len_n`, `s_w` |
| Diode gap in each strip | 1 | 1 | `d_gap` |
| Feed line, patch end, width × length | 9 × 14 | 9 × 14 | `fl_w1`, `fl_l1` |
| Feed line, connector end, width × length | 6.5 × 12.5 | 6.5 × 11.5 | `fl_w2`, `fl_l2` |

Other values used by the CST model:

| Quantity | Value | CST parameter |
|---|---|---|
| Foam permittivity / loss tangent | 1.3 / 0.005 (**assumed, measure yours**) | `er_foam`, `tand_foam` |
| Foam thickness | 4 mm | `h` |
| Ground width | 120 mm | `Gy` |
| Patch-to-strip gap, strip 1 / strip 2 | 5 / 4.5 mm | `s_gap_p`, `s_gap_n` |
| Diode gap position | 8 mm off-centre | `d_pos` |
| Diode model: on resistance / off capacitance / inductance | 2 Ω / 0.15 pF / 0.45 nH | `Ron`, `Coff`, `Ls` |

### Why this design

| Tried | Simulation result | Decision |
|---|---|---|
| U-slot patch | 5.2 GHz beam pointed about 54° off | Wide patch without a U-slot |
| One diode per strip | Only 10–15° tilt | Two in parallel, about 21° |
| Steering 5.2 GHz as well | Split beam or large side lobes | Fixed forward beam |
| Connector at the back | Good gain, but presses into the chest | Edge connector |

## Simulated performance

Free space / on body. The body model is flat: 2 mm skin, 8 mm fat and 25 mm muscle, 3 mm behind the antenna.

| Property | Forward | Tilt 1 | Tilt 2 |
|---|:---:|:---:|:---:|
| Worst S11, 2.40–2.48 GHz | −11.4 / −10.9 dB | −11.4 / −12.0 dB | −10.7 / −11.4 dB |
| Worst S11, 5.15–5.25 GHz | −17.8 / −19.2 dB | −18.4 / −20.2 dB | −13.3 / −13.1 dB |
| Beam angle, 2.44 GHz | +1° / +1° | +21° / +21° | −17° / −18° |
| Peak gain, 2.44 GHz | 8.6 / 8.8 dBi | 7.2 / 7.5 dBi | 7.1 / 7.4 dBi |
| Forward gain, 5.2 GHz | 6.4 / 5.1 dBi | 6.5 / 5.2 dBi | 6.1 / 5.1 dBi |
| Wanted over opposite side, ±30°, 2.44 GHz | 0.7 / 0.6 dB | 12.7 / 12.2 dB | 8.0 / 8.0 dB |

These values match the [antenna analysis data](<ref_docs/GestureFi antenna analysis data.pdf>), which gives openEMS as their source. The CST model has slightly different dimensions, so expect slightly different numbers when you run it.

**Bending (CST, free space).** At 2.44 GHz the beam still turns the correct way at 150 mm and 80 mm bend radius, in both directions, and the 5.2 GHz band stays matched. The weak points are 2.48 GHz steering when bent across the chest, and the 2.4 GHz match when bent along the body. See the [bend analysis](<ref_docs/GestureFi antenna v2.5 bend analysis.pdf>).

## Electronics

Both boards are two-layer FR-4, made in KiCad 10. Both pass its electrical (ERC) and layout (DRC) checks with no violations.

| | Switch board | Receiver board r2 |
|---|---|---|
| Quantity per system | 2 | 1 |
| Size | 20 × 18.3 mm | 86.5 × 56 mm |
| Thickness | **0.8 mm** | **1.6 mm** (needed for the 50 Ω tracks and SMA connector) |
| Purpose | Joins or splits one fabric strip | Splits the bands, senses, listens, controls the beam, drives the outputs |
| Main parts | 2 × SMP1345-079LF, 2 × 27 nH, 1 × 10 pF, 2 snaps | ESP32-C5-WROOM-1U, ESP32-WROOM-32UE, Johanson 2450DP39K5400001E diplexer |
| Schematic | [PDF](GestureFi_PCBs/switch_board/switch_board_schematic.pdf) | [PDF](GestureFi_PCBs/receiver_board_r2/receiver_board_r2_schematic.pdf) |
| Parts list | [CSV](GestureFi_PCBs/switch_board/factory/switch_board_parts.csv) | [CSV](GestureFi_PCBs/receiver_board_r2/factory/receiver_board_r2_parts.csv) |
| Gerbers | [ZIP](GestureFi_PCBs/switch_board/factory/switch_board_gerbers_0.8mm.zip) | [ZIP](GestureFi_PCBs/receiver_board_r2/factory/receiver_board_r2_gerbers_1.6mm.zip) |

### Receiver board connectors

| Ref | Connects to | Notes |
|---|---|---|
| J1 | Antenna | SMA, thin coax |
| J2 | U2 (ESP32-WROOM-32UE) | U.FL cable, 2.4 GHz |
| J3 | U1 (ESP32-C5) | U.FL cable, 5 GHz |
| J5 | +y switch board | Pin 1 = A (+), pin 2 = K (−) |
| J6 | −y switch board | Pin 1 = A (+), pin 2 = K (−) |
| J7 | USB-C **power** and charging | Also programs the ESP32-WROOM-32UE |
| J8 | SSD1306 OLED | GND, 3V3, SCL, SDA. Check your module's pin order |
| J9 | 3 V coin vibration motor | Pin 1 = + |
| J10 | USB-C to patient's phone | **Data only**, does not power the board. Also programs the ESP32-C5 |
| J11 | One 3.7 V Li-ion or LiPo cell | Pin 1 = +. Plug wiring is not standardised, so check yours |

### Pin map for firmware

**ESP32-C5 (U1), main controller**

| GPIO | Signal | Behaviour |
|:---:|---|---|
| 1 | +y strip (`SW1_ON_N`) | **Low = on**, high = off |
| 0 | −y strip (`SW2_ON_N`) | **Low = on**, high = off |
| 8 | Vibration motor | High = on |
| 6 | Battery voltage (ADC) | Half the battery voltage (100 kΩ / 100 kΩ divider) |
| 23 / 24 | OLED SDA / SCL | 4.7 kΩ pull-ups fitted |
| TX0 / RX0 | UART to the ESP32-WROOM-32UE | To GPIO16 / from GPIO17 of U2 |
| 13 / 14 | USB D− / D+ | To J10 |
| 28 | BOOT button (S2) | |

**ESP32-WROOM-32UE (U2), BLE listener**

| GPIO | Signal |
|:---:|---|
| 16 | UART receive, from the ESP32-C5 |
| 17 | UART transmit, to the ESP32-C5 |
| 1 / 3 | Programming UART, through the CH340C to J7 |
| 0 | Boot button (S4) |

> [!WARNING]
> The board does not stop both strips from being on together. Firmware must turn one strip off before turning the other on. Pull-ups keep both off at start-up.

## How to reuse this project

### 1. Get the files

```bash
git clone https://github.com/ahamedfaisal-dot/GESTUREFI_RECONFIGGURABLE_ANTENNA.git
```

| To do this | You need |
|---|---|
| Open or change the antenna | CST Studio Suite 2019 or later (full version) |
| Open or change the boards | KiCad 10 or later |
| Order the boards | Only the Gerber zip files |
| Read the documents | A PDF reader and Word or LibreOffice |

The project team found that the CST **Learning Edition** could not open their licensed CST files or run macros, and was limited to 100,000 mesh cells. If that is all you have, rebuild the model by hand from the dimensions above.

### 2. Reuse the antenna

**Open the finished model:** open `design/gesturefi.cst`. Keep the `design/gesturefi/` folder beside it.

**Or rebuild it from the macro:**

1. Create a **new** CST project from the *Antenna – Planar* template.
2. Set the units to mm, GHz, H (inductance) and F (capacitance). The diode values depend on this.
3. Go to **Home > Macros > Edit Macro…**, open `design/macros/GestureFi_v2.5_final_build.mcr` and run it **once**.
4. Choose a beam state in the Parameter List, then rebuild:

   | State | `D1` | `D2` |
   |---|:---:|:---:|
   | Forward | 0 | 0 |
   | Tilt 1 | 1 | 0 |
   | Tilt 2 | 0 | 1 |

5. Run the time-domain solver. Check S11, and the far-field results at 2.40, 2.44, 2.48 and 5.2 GHz.

**Adapt it to your own materials or bands** by editing parameters, not geometry:

| To change | Start with | Effect |
|---|---|---|
| Foam | `er_foam`, `tand_foam`, `h` | Put in your measured values first, then retune the rest |
| 2.4 GHz band | `L` | Longer = lower frequency |
| 5.2 GHz band | `W` | About 50 MHz per mm |
| Beam tilt | `s_len_p`, `s_len_n` | Longer = more tilt, but a worse 2.4 GHz match |
| 5.2 GHz side lobes | `cs_len` | Longer = lower side lobes, but a weaker 5.2 GHz match |
| 5.2 GHz input match | `fl_l2`, `fl_w2` | Longer `fl_l2` moves the 5.2 GHz dip down |
| Diode type | `Ron`, `Coff`, `Ls` | Use your diode's datasheet values |

Change one thing at a time and recheck **all three states**. A strip length change of 0.25 mm or less can move S11 by a few dB.

### 3. Reuse the circuit boards

1. Keep `GestureFi_PCBs/lib/` beside the board folders. Both projects find their symbols and footprints through a relative path.
2. Open `switch_board.kicad_pro` or `receiver_board_r2.kicad_pro` in KiCad.
3. After any change, run ERC and DRC and **export new Gerbers**. The supplied zips match only the supplied design.
4. To order without changes, upload the Gerber zip and choose the board thickness from the table above, 1 oz copper and a lead-free finish (ENIG preferred).

The switch board can be used alone to test another reconfigurable antenna. Drive it through a series resistor (120 Ω from 3.3 V gives about 20 mA). **Never connect 3.3 V straight to it.**

### 4. Write the firmware

No firmware is included. Yours needs to:

- set GPIO0 and GPIO1 high first, so both strips start off;
- capture Wi-Fi CSI on the ESP32-C5 in listen-only mode, with both strips off;
- scan for BLE **passively** on the ESP32-WROOM-32UE and send signal strength and replies over UART;
- try the three beam states, never with both strips on, and keep the best one;
- drive the OLED and motor, and send requests over USB.

### 5. Use it for something else

The same antenna and boards could be a starting point for contact-free gesture control, Wi-Fi sensing experiments, BLE interference rejection, or teaching reconfigurable antennas. These uses have not been tested.

## Build and test guide

### Antenna

1. Measure the foam's permittivity. If it is not 1.3, retune the model first.
2. Print the shapes at 100% scale and cut the conductive fabric. Cut the strips slightly long: real diodes have more inductance than modelled, so the final strips may need to be about 0.4 mm shorter.
3. Bond the patch, feed line, strips and ground plane flat to the foam.
4. Fit the edge SMA connector and the sew-on snaps. Do not solder near the fabric.

### Boards

1. Before ordering, print each board at 100% scale and check your real connectors and snaps against it.
2. Solder the small parts first, then the modules, connectors and headers. Check the direction of every diode and of the diplexer.
3. Solder the snaps to the switch boards away from the fabric.
4. With no antenna, switch boards or battery connected, power J7 and check for 3.3 V at TP2.
5. Check that J5 and J6 both read 0 V at start-up.
6. Connect one switch board and turn it on. Expect about 0.9 V across its diodes. Repeat for the other side.
7. Load firmware through J10 (ESP32-C5) and J7 (ESP32-WROOM-32UE). J10 is data only, so power the board from J7 or the battery. If loading does not start, hold BOOT (S2) and tap EN (S1), or hold IO0 (S4) and tap EN (S3).

If the board stays dead after fitting a new battery, plug in USB power once to wake the protection chip.

### Complete system

1. Snap on the switch boards and measure S11 with a network analyser in all three states.
2. Trim the strips a little at a time until every state is below −10 dB in both bands.
3. Measure the beam patterns, then repeat S11 on the body and when bent.
4. Connect the antenna to J1, fit it into the vest and test the full request-and-reply cycle.

Remove the switch boards before washing the fabric.

## Demonstration and measurement targets

The planned demonstration is a mock hospital bedside. The router is about 1.5 m in front of the user, the caregiver's phone about 3 m away and 30° to one side, and two interfering phones on the other side.

| Group | Property | Target |
|---|---|---|
| Antenna | S11, both bands, all states, also when worn | Below −10 dB |
| Antenna | Beam tilt at 2.44 GHz | At least 15° |
| Antenna | Gain, 2.44 / 5.2 GHz | At least 6 / 5 dBi |
| Antenna | Frequency shift at 150 and 80 mm bend radius | Under 3% |
| Sensing | Gesture signal-to-noise ratio | At least 10 dB |
| Sensing | Gesture accuracy, 5–10 volunteers | At least 85% |
| Sensing | False alarms | Under 1 per minute |
| Reply | Caregiver-to-interferer ratio, steering on | At least 8 dB |
| Reply | Delivery rate, out of 50 replies | At least 95% |
| Reply | Delay from tap to display | Under 3 seconds |

These are targets, not results.

## Cost

Estimated in December 2026. The full item list is in the [proposal](GestureFi_SDC2027_Proposal.docx).

| Group | USD |
|---|---:|
| Fabric antenna | 80 |
| Switch boards | 20 |
| Receiver board | 66 |
| Modules and cables | 57 |
| Outputs, routers, phones | 375 |
| Test equipment | 540 |
| Booth and spares | 190 |
| **Total** | **1,328** |

The antenna, boards, modules and cables come to about USD 223. Most of the rest is test equipment, phones and routers that you may already have.

## Safety

- **Keep it receive-only.** Wi-Fi must stay in listen mode and BLE in passive scan. If you change the firmware to transmit, assess the wearer's radio exposure (SAR) first.
- **Not a medical device.** This is a student prototype design. Do not rely on it for patient care or emergencies.
- **Battery.** Use a single 3.7 V cell, check its polarity, and do not charge it unattended while testing.
- **Radio rules.** Use certified routers and phones for the country you are in.

## Known limitations

- Nothing has been built or measured. Foam and diode values are estimates.
- The switch boards, snaps and bias wires were not included in the antenna simulation.
- The 2.4 GHz match has little margin: the worst value is −10.7 dB against a −10 dB target.
- The body model is flat and uses 2.45 GHz tissue values, so its 5.2 GHz results are approximate.
- The CST macro says it was generated by `tools/make_cst_macro_v25.py`. That script, and the openEMS files, are not in this repository.

## Documents and references

**Use the proposal, the v2.5 files and the r2 board files as the current design.** Some files in `ref_docs/` describe earlier versions.

| Document | Contents | Status |
|---|---|---|
| [Contest proposal](GestureFi_SDC2027_Proposal.docx) | Complete overview, figures and costs | Current |
| [Antenna analysis data](<ref_docs/GestureFi antenna analysis data.pdf>) | S11, patterns, on-body results, design choices | Current |
| [v2.5 bend analysis](<ref_docs/GestureFi antenna v2.5 bend analysis.pdf>) | Bending at 150 and 80 mm | Current |
| [Antenna and demonstration setup](<ref_docs/GestureFi antenna and demonstration setup.pdf>) | Two-page summary | Current |
| [Demonstration and antenna system](ref_docs/GestureFi_Demonstration_and_Antenna_System.pdf) | Detailed system description | Antenna current; describes the earlier receiver board |
| [Boards, parts and requirements](<ref_docs/GestureFi boards parts and requirements.pdf>) | Switch board, assembly notes | Receiver section is for the earlier 76 × 46 mm board, **not r2** |
| [v2 study summary](<ref_docs/GestureFi Antenna v2 Study Summary.pdf>) and [detailed report](<ref_docs/GestureFi Antenna v2 Detailed Report(detailed).pdf>) | Side lobes, band filtering, SAR discussion | Earlier antenna (v2) |
| [Technical summary](ref_docs/GestureFi_on_Fabric_Technical_Summary.pdf) and [preliminary proposal](<ref_docs/GestureFi on Fabric – 2027 IEEE AP-S SDC Preliminary Proposal (1).pdf>) | First concept, using 5.8 GHz and a U-slot | Superseded |

References cited in the proposal:

1. D. Ghosh et al., "Conformal multiband antenna for wearable and gesture-sensing applications," *IEEE Sensors J.*, vol. 25, no. 1, pp. 670–682, 2025.
2. S. Lin et al., "Compact wearable pattern-reconfigurable button antenna for on-body transmission in WBAN," *IEEE Trans. Antennas Propag.*, vol. 74, no. 1, pp. 283–297, 2026.
3. J. Cui et al., "Textile compact pattern-reconfigurable antenna for 2.45 GHz off-/on-body communications," *IET Microw. Antennas Propag.*, vol. 20, no. 1, e70142, 2026.

The files in `papers/` are background reading. They belong to their authors and publishers and are not part of this project's work.

## Licence and credit

No licence file has been added yet. Until one is, please ask the team before redistributing the design or using it commercially.

If you use this work, please credit it as:

> *GestureFi: A Wearable Reconfigurable Textile Antenna for Gesture-Based Communication.* Ahamed Faisal A, Presana M, Boomika MBG, Deepak Kumar S.P and Yogeeshwaran Chandru. Mentored by Dr. M. Palanivelan, Department of Electronics and Communication Engineering, Rajalakshmi Engineering College, Chennai, India.

For questions or improvements, open an issue on the [GitHub repository](https://github.com/ahamedfaisal-dot/GESTUREFI_RECONFIGGURABLE_ANTENNA).

# PCM Simulator and FM Radio Link

Final project for CIE 337 (Communication Theory) at Zewail City of Science and Technology, by **Shrouk Ali Hassan** and **Alaa Mohamed Saleh**.

The project has two parts: a pulse code modulation (PCM) simulator in MATLAB, and a frequency modulation (FM) study that goes from theory to simulation to a two-board radio link near 92 MHz.

![Transmitter and receiver breadboards](Part_II/Photos/Link_microphone.jpg)

## Main results

| Part | What we built | Result |
| --- | --- | --- |
| PCM simulator | Sampler, quantizer, encoder, decoder, and reconstruction filter as separate MATLAB functions | All bits decoded correctly in four test cases. Sampling a 10 Hz tone at 15 Hz shows aliasing: it comes out as 5 Hz |
| FM in MATLAB | Modulator, noisy channel, and receiver | Above threshold, the simulated SNR gain agrees with theory within 0.1 dB |
| FM hardware | One-transistor transmitter, and a two-transistor receiver with an LM386 audio amplifier | The transmitter oscillates at 91.9 MHz in ngspice and 91.1 MHz in Proteus |

The hardware figures come from circuit simulation. We did not take instrument readings from the boards.

![Output SNR against channel SNR](Part_II/MATLAB/FM_Results/FM_Fig4_SNR.png)

## A wiring error we found

The published receiver schematic connects 9 V directly to the transistor bases. Our simulation gives about 0.26 A into each base, which would destroy the transistors. In the corrected circuit, the battery feeds LM386 pin 6 directly and reaches the detector only through the 22 kΩ resistor (R8). Check this on the breadboard before connecting the battery.

## How to run it

**PCM (MATLAB):** open `Part_I/MATLAB` and run `main_PCM.m`. Choice 1 runs the four test cases. Choice 2 takes your own signal and settings.

**FM (MATLAB):** open `Part_II/MATLAB` and run `main_FM.m`. The figures are saved in `FM_Results`.

**Circuits (ngspice):**

```
cd Part_II/SPICE
ngspice -b transmitter.cir
ngspice -b receiver.cir
```

**Circuits (Proteus 9):** open the projects in `Part_II/Proteus`. Live mode is too slow for 92 MHz, so use a graph:

1. Place a voltage probe on the collector of Q1 (transmitter) or the base of Q3 (receiver).
2. Add an analogue graph and select the probe as its trace.
3. Set the stop time to 3 µs, the number of steps to 30000, and the integration method to trapezoidal.
4. Run Simulate Graph.

## Files

```
CIE337_Final_Report.pdf   Summary of the whole project
Part_I/                   PCM report, MATLAB code, and figures
Part_II/                  FM report
  MATLAB/                 FM simulation and figures
  SPICE/                  ngspice circuits, including the faulty receiver
  Proteus/                Transmitter and receiver projects
  Photos/                 Our breadboards
```

## Credits

Both circuits, their component values, and the original Proteus project come from *Complete FM Transceiver System* by A. Houmadi and A. Kadiri (GitHub, 2026). We built our own boards, corrected the receiver supply, and adapted the Proteus files for simulation. Full references are in the reports.

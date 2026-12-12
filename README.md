# 18th-Order-Digital-Firfilter-
18th-order linear-phase FIR low-pass filter in Verilog on Nexys A7-100T (Artix-7). XADC input, 4 kHz sampling, 1 kHz cutoff, PWM output with RC reconstruction for DSO viewing.

# 18th Order FIR Low-Pass Filter on FPGA (Verilog HDL)

A 19-tap linear-phase FIR low-pass filter written in Verilog for the Nexys A7-100T (`xc7a100tcsg324-1`). A signal from a function generator is read by the on-chip XADC, filtered in the FPGA and sent out as PWM. One resistor and one capacitor turn the PWM back into an analog signal for the DSO.

This is Part B (digital implementation) of the course project *FIR Filter and its Analog Counterparts*, by Tirth Andhariya.

## Specification

| Parameter | Value |
|---|---|
| Filter type | Low-pass FIR, rectangular window |
| Order / taps | 18 / 19 |
| Sampling frequency | 4 kHz |
| Cutoff (-6 dB) | 1 kHz |
| Attenuation at 1.1 kHz | 24.02 dB |
| Word length | 16 bit, Q15 coefficients |
| Group delay | 9 samples = 2.25 ms |

## About FIR filters

An FIR (Finite Impulse Response) filter gives each output as a weighted sum of the present and past inputs:

```
y[n] = b0*x[n] + b1*x[n-1] + ... + b18*x[n-18]
```

- It has no feedback, so it is always stable.
- Symmetric coefficients give linear phase, so every frequency is delayed equally and the wave shape is preserved.
- It needs a higher order than an analog filter for the same sharp transition.

## Coefficients

| Taps | Value (Q15) |
|---|---|
| b0, b18 | 1160 |
| b2, b16 | -1491 |
| b4, b14 | 2088 |
| b6, b12 | -3477 |
| b8, b10 | 10431 |
| b9 | 16384 |
| other odd taps | 0 |

## Hardware saving

| Structure | Multipliers | Adders |
|---|---|---|
| Direct form | 19 | 18 |
| Folded | 10 | 18 |
| Folded, zero taps removed (used here) | 6 | 10 |

## Coefficient quantization

| Coefficient width | Stopband attenuation |
|---|---|
| 8 bit | 19.99 dB |
| 12 bit | 20.88 dB |
| 16 bit | 20.80 dB |

## Files

- `top.v` : sampling clock, XADC input, filter connection and PWM output
- `firfilter18.v` : the FIR filter (module `firf18`)
- `tb.v` : filter testbench, with an empty XADC module below it so Icarus Verilog can compile `top.v`
- `top.xdc` : pin constraints
- `fir_out.txt` : simulation output of the testbench
- `firoutput.m` : MATLAB script that plots the filter output from `fir_out.txt`
- `quntization.m` : MATLAB script that shows the effect of coefficient quantization

## How it works

1. A counter divides the 100 MHz clock to make a 4 kHz clock for the filter.
2. The XADC converts the input voltage into a 12 bit number.
3. Once every 4 kHz period the number is centred on zero and given to the filter.
4. The filter shifts its delay line, adds the symmetric sample pairs, multiplies by the coefficients and sums the results.
5. The output sets the duty cycle of an 8 bit PWM signal (390 kHz).
6. The RC circuit averages the PWM into the analog output.

## Connections

The XADC input accepts only 0 V to 1 V. Set the function generator to sine, 0.8 Vpp, +0.5 V offset, High-Z load, and check it on the DSO before connecting.

| Signal | Board connection |
|---|---|
| Generator signal | JXADC pin 1 |
| Ground link | JXADC pin 7 to JXADC pin 5 |
| Generator ground | JXADC pin 5 |
| Output | JA pin 1 |
| DSO ground | JA pin 5 |
| Reset | CPU RESET button |

Output circuit:

```
JA pin 1 ──[ 1 kΩ ]──┬── DSO probe
                     │
                   33 nF
                     │
JA pin 5 ────────────┴── DSO ground
```

## Simulation

```bash
iverilog -o top.out top.v firfilter18.v tb.v
vvp top.out
```

The testbench applies a 250 Hz and 1500 Hz mixture. The output keeps the 250 Hz wave and removes the 1500 Hz wave. Results are also saved in `fir_out.txt` and `dump.vcd`.

## MATLAB

Keep `fir_out.txt` and both scripts in the same folder, and make that the MATLAB current folder.

`fir_out.txt` has one row per sample with three columns: simulation time in ns, input and output.

1. Run `firoutput` to see the filter output signal.
2. Run `quntization` to see the effect of coefficient quantization on the filter response.

## Vivado

1. Create an RTL project for part `xc7a100tcsg324-1`.
2. Add `top.v` and `firfilter18.v` as design sources.
3. Add `tb.v` as a simulation source only.
4. Add `top.xdc` as the constraints file and set `top` as the top module.
5. Run synthesis, implementation and generate the bitstream, then program the board.

## Expected output

For a 0.8 Vpp input, a low frequency appears at about 2.6 Vpp because the 0 V to 1 V input range maps to the 3.3 V output.

| Input frequency | Output |
|---|---|
| 250 Hz, 500 Hz | about 2.6 Vpp |
| 1 kHz | about half |
| 1.5 kHz | almost zero |

Small steps are visible on the trace because of the 4 kHz sample rate. Keep the input below 2 kHz, since higher frequencies alias back into the band.

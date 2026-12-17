# Weight-Stationary Systolic Array

A parameterized systolic array for signed 8-bit matrix multiplication, written in SystemVerilog. A 2×2 configuration was taken from RTL to GDSII in SkyWater 130 nm using the open-source LibreLane flow.

# Whole 2x2 layout 
<img width="1200" height="1200" alt="image" src="https://github.com/user-attachments/assets/7fbabcab-2ec9-4c55-9af8-65b076700219" />

# Close-up 
<img width="1200" height="1200" alt="image" src="https://github.com/user-attachments/assets/b65a429f-2508-4c5b-8cf4-8e1991bc6322" />

## Results

The 2×2 array meets timing at 100 MHz (10 ns clock) after layout, with **zero DRC and LVS violations**.

| Check | Worst slack |
|---|---|
| Setup | +1.60 ns |
| Hold | +0.11 ns |

Slack is the worst case across nine process, voltage, temperature and wire-parasitic corners.


#!/bin/bash

# Move to the project root directory
cd "$(dirname "$0")/.." || exit 1

echo "=================================="
echo " TRAFFIC LIGHT CONTROLLER SIMULATION"
echo "=================================="

# Create simulation output directory
mkdir -p simulation

# Compile Verilog files
iverilog -g2012 -Wall \
    -o simulation/traffic_light.vvp \
    rtl/traffic_light_controller.v \
    testbench/traffic_light_tb.v

# Stop if compilation fails
if [ $? -ne 0 ]; then
    echo "Compilation FAILED!"
    exit 1
fi

echo "Compilation successful!"

# Run simulation
vvp simulation/traffic_light.vvp

echo "=================================="
echo " Simulation finished"
echo " Waveform: simulation/traffic_light.vcd"
echo "=================================="

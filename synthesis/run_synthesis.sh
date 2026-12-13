
#!/bin/bash

# Move to project root
cd "$(dirname "$0")/.." || exit 1

echo "=================================="
echo " TRAFFIC LIGHT SYNTHESIS"
echo "=================================="

# Run Yosys synthesis
yosys -s synthesis/traffic_light_synth.ys \
      -l synthesis/synthesis.log

if [ $? -ne 0 ]; then
    echo "SYNTHESIS FAILED!"
    exit 1
fi

echo ""
echo "SYNTHESIS COMPLETED SUCCESSFULLY"
echo "Netlist: synthesis/traffic_light_netlist.v"
echo "Log: synthesis/synthesis.log"
echo "=================================="

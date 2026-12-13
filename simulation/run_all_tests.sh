
#!/bin/bash

# Move to project root
cd "$(dirname "$0")/.." || exit 1

echo "=================================="
echo " TRAFFIC LIGHT VERIFICATION"
echo "=================================="

# Compile the RTL and testbench
iverilog -g2012 -Wall \
    -o simulation/traffic_light_test.vvp \
    rtl/traffic_light_controller.v \
    testbench/traffic_light_tb.v

if [ $? -ne 0 ]; then
    echo "TEST FAILED: Compilation error."
    exit 1
fi

# Run simulation and save output
vvp simulation/traffic_light_test.vvp > simulation/test_results.log

if [ $? -ne 0 ]; then
    echo "TEST FAILED: Simulation error."
    exit 1
fi

# Check that simulation completed
if grep -q "ALL TESTS PASSED" simulation/test_results.log; then
    echo "PASS: Simulation completed."
else
    echo "FAIL: Simulation did not complete."
    cat simulation/test_results.log
    exit 1
fi

# Check for conflicting green signals
if grep -q "ERROR: Both directions are GREEN!" simulation/test_results.log; then
    echo "FAIL: Conflicting green signals detected."
    exit 1
else
    echo "PASS: No conflicting green signals detected."
fi

echo "=================================="
echo " ALL CHECKS COMPLETED"
echo "=================================="

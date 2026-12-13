
`timescale 1ns/1ps

module traffic_light_tb;

    reg clk;
    reg reset;

    wire NS_R, NS_Y, NS_G;
    wire EW_R, EW_Y, EW_G;

    integer errors = 0;
    integer checks = 0;
    integer i;

    traffic_light_controller #(
        .NS_GREEN_TIME(10),
        .NS_YELLOW_TIME(3),
        .ALL_RED_TIME(2),
        .EW_GREEN_TIME(10),
        .EW_YELLOW_TIME(3)
    ) DUT (
        .clk(clk),
        .reset(reset),
        .NS_R(NS_R), .NS_Y(NS_Y), .NS_G(NS_G),
        .EW_R(EW_R), .EW_Y(EW_Y), .EW_G(EW_G)
    );

    // 10 ns clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Check expected traffic-light output
    task check_state;
        input [5:0] expected;
        input [8*30:1] state_name;

        begin
            checks = checks + 1;

            if ({NS_R, NS_Y, NS_G, EW_R, EW_Y, EW_G}
                !== expected) begin

                $display("FAIL: %0s at time %0t",
                         state_name, $time);

                $display("Expected: %b Actual: %b",
                         expected,
                         {NS_R, NS_Y, NS_G, EW_R, EW_Y, EW_G});

                errors = errors + 1;
            end
        end
    endtask

    // Check every cycle of a state
    // The current state is checked first.
    task check_duration;
        input integer cycles;
        input [5:0] expected;
        input [8*30:1] state_name;

        begin
            check_state(expected, state_name);

            for (i = 1; i < cycles; i = i + 1) begin
                @(posedge clk);
                #1;
                check_state(expected, state_name);
            end

            $display("PASS: %0s duration = %0d cycles",
                     state_name, cycles);
        end
    endtask

    // Safety monitor
    always @(negedge clk) begin
        if (!reset && NS_G && EW_G) begin
            $display("FAIL: Both directions GREEN at %0t", $time);
            errors = errors + 1;
        end
    end

    // Main verification
    initial begin

        $dumpfile("simulation/traffic_light.vcd");
        $dumpvars(0, traffic_light_tb);

        // Apply reset
        reset = 1;

        #2;
        check_state(6'b001100, "RESET: NS GREEN");

        // Release reset safely after a falling clock edge
        @(negedge clk);
        #1;
        reset = 0;

        // S0: NS Green - 10 cycles
        check_duration(10, 6'b001100, "NS GREEN");

        // Advance into S1
        @(posedge clk);
        #1;

        // S1: NS Yellow - 3 cycles
        check_duration(3, 6'b010100, "NS YELLOW");

        // Advance into S2
        @(posedge clk);
        #1;

        // S2: All Red - 2 cycles
        check_duration(2, 6'b100100, "ALL RED 1");

        // Advance into S3
        @(posedge clk);
        #1;

        // S3: EW Green - 10 cycles
        check_duration(10, 6'b100001, "EW GREEN");

        // Advance into S4
        @(posedge clk);
        #1;

        // S4: EW Yellow - 3 cycles
        check_duration(3, 6'b100010, "EW YELLOW");

        // Advance into S5
        @(posedge clk);
        #1;

        // S5: All Red - 2 cycles
        check_duration(2, 6'b100100, "ALL RED 2");

        // Advance and verify return to S0
        @(posedge clk);
        #1;
        check_state(6'b001100, "RETURN TO NS GREEN");

        // Final result
        $display("--------------------------------");
        $display("TOTAL CHECKS: %0d", checks);
        $display("TOTAL ERRORS: %0d", errors);

        if (errors == 0) begin
            $display("ALL TESTS PASSED");
        end
        else begin
            $display("TESTS FAILED");
            $fatal(1, "Verification failed");
        end

        $display("--------------------------------");

        $finish;
    end

endmodule

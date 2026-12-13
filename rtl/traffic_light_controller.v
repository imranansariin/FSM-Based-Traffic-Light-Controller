
`timescale 1ns/1ps

module traffic_light_controller #(
    parameter integer NS_GREEN_TIME  = 10,
    parameter integer NS_YELLOW_TIME = 3,
    parameter integer ALL_RED_TIME   = 2,
    parameter integer EW_GREEN_TIME  = 10,
    parameter integer EW_YELLOW_TIME = 3
)(
    input wire clk,
    input wire reset,

    output reg NS_R,
    output reg NS_Y,
    output reg NS_G,

    output reg EW_R,
    output reg EW_Y,
    output reg EW_G
);

    // FSM state encoding
    localparam S0 = 3'd0;
    localparam S1 = 3'd1;
    localparam S2 = 3'd2;
    localparam S3 = 3'd3;
    localparam S4 = 3'd4;
    localparam S5 = 3'd5;

    // Calculate maximum timing value
    localparam integer MAX1 =
        (NS_GREEN_TIME > NS_YELLOW_TIME) ?
        NS_GREEN_TIME : NS_YELLOW_TIME;

    localparam integer MAX2 =
        (ALL_RED_TIME > EW_GREEN_TIME) ?
        ALL_RED_TIME : EW_GREEN_TIME;

    localparam integer MAX3 =
        (MAX1 > MAX2) ? MAX1 : MAX2;

    localparam integer MAX_TIME =
        (MAX3 > EW_YELLOW_TIME) ? MAX3 : EW_YELLOW_TIME;

    // Calculate timer width
    localparam integer TIMER_WIDTH =
        (MAX_TIME <= 1) ? 1 : $clog2(MAX_TIME);

    // Timer register
    reg [TIMER_WIDTH-1:0] timer;

    // Convert integer timing values to timer width
    function [TIMER_WIDTH-1:0] timer_value;
        input integer value;
        integer i;
        begin
            for (i = 0; i < TIMER_WIDTH; i = i + 1)
                timer_value[i] = value[i];
        end
    endfunction

    // State registers
    reg [2:0] current_state;
    reg [2:0] next_state;

    // Next-state logic
    always @(*) begin
        case (current_state)
            S0: next_state = S1;
            S1: next_state = S2;
            S2: next_state = S3;
            S3: next_state = S4;
            S4: next_state = S5;
            S5: next_state = S0;
            default: next_state = S0;
        endcase
    end

    // State register and timer logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            current_state <= S0;
            timer <= timer_value(NS_GREEN_TIME - 1);
        end
        else if (timer > 0) begin
            timer <= timer - 1'b1;
        end
        else begin
            current_state <= next_state;

            case (next_state)
                S0: timer <= timer_value(NS_GREEN_TIME - 1);
                S1: timer <= timer_value(NS_YELLOW_TIME - 1);
                S2: timer <= timer_value(ALL_RED_TIME - 1);
                S3: timer <= timer_value(EW_GREEN_TIME - 1);
                S4: timer <= timer_value(EW_YELLOW_TIME - 1);
                S5: timer <= timer_value(ALL_RED_TIME - 1);
                default: timer <= timer_value(NS_GREEN_TIME - 1);
            endcase
        end
    end

    // Moore FSM output logic
    always @(*) begin

        // Default outputs
        NS_R = 1'b0;
        NS_Y = 1'b0;
        NS_G = 1'b0;

        EW_R = 1'b0;
        EW_Y = 1'b0;
        EW_G = 1'b0;

        case (current_state)

            // North-South Green
            S0: begin
                NS_G = 1'b1;
                EW_R = 1'b1;
            end

            // North-South Yellow
            S1: begin
                NS_Y = 1'b1;
                EW_R = 1'b1;
            end

            // All Red
            S2: begin
                NS_R = 1'b1;
                EW_R = 1'b1;
            end

            // East-West Green
            S3: begin
                NS_R = 1'b1;
                EW_G = 1'b1;
            end

            // East-West Yellow
            S4: begin
                NS_R = 1'b1;
                EW_Y = 1'b1;
            end

            // All Red
            S5: begin
                NS_R = 1'b1;
                EW_R = 1'b1;
            end

            // Safe default
            default: begin
                NS_R = 1'b1;
                EW_R = 1'b1;
            end

        endcase
    end

    // Simulation-time parameter validation
    initial begin
        if (NS_GREEN_TIME < 1 ||
            NS_YELLOW_TIME < 1 ||
            ALL_RED_TIME < 1 ||
            EW_GREEN_TIME < 1 ||
            EW_YELLOW_TIME < 1) begin

            $error("All timing parameters must be at least 1.");
            $finish;
        end
    end

endmodule

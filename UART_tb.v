
`timescale 1ns/1ps

module uart_tb;

    parameter CLKS_PER_BIT = 16;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx_serial;
    wire tx_done;
    wire [7:0] rx_data;
    wire rx_valid;

    uart_top #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) DUT (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_serial(tx_serial),
        .tx_done(tx_done),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    // Clock: 10 ns period
    always #5 clk = ~clk;

    // Transmit and verify one byte
    task send_byte;
        input [7:0] data;
        begin
            @(negedge clk);
            tx_data  = data;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            wait(rx_valid == 1'b1);

            if (rx_data == data)
                $display("PASS: TX=%h RX=%h", data, rx_data);
            else
                $display("FAIL: TX=%h RX=%h", data, rx_data);

            @(negedge clk);
        end
    endtask

    initial begin
        clk      = 0;
        rst      = 1;
        tx_start = 0;
        tx_data  = 0;

        // Reset
        repeat(5) @(negedge clk);
        rst = 0;

        // UART test cases
        send_byte(8'h41); // A
        send_byte(8'h55);
        send_byte(8'hA3);
        send_byte(8'hFF);
        send_byte(8'h00);

        $display("--------------------------------");
        $display("UART SIMULATION COMPLETED");
        $display("--------------------------------");

        #100;
        $finish;
    end

endmodule

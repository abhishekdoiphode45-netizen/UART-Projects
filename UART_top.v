module uart_top #(
    parameter CLKS_PER_BIT = 16
)(
    input clk,
    input rst,
    input tx_start,
    input [7:0] tx_data,

    output tx_serial,
    output tx_done,

    output [7:0] rx_data,
    output rx_valid
);

    wire serial_loopback;

    // UART Transmitter
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) transmitter (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_serial(serial_loopback),
        .tx_done(tx_done)
    );

    // UART Receiver
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) receiver (
        .clk(clk),
        .rst(rst),
        .rx_serial(serial_loopback),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    assign tx_serial = serial_loopback;

endmodule

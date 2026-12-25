//------------------------------------------------------------------------------
// Модуль      : spi_top
// Призначення : Верхній рівень SPI Master: дільник частоти, передавач
//               і приймач. Обмін дуплексний: байт передається і приймається
//               в одному кадрі.
//------------------------------------------------------------------------------
`timescale 1ns / 1ps

module spi_top #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer SCK_FREQ = 5_000_000
) (
    input  wire       clk,
    input  wire       rst,
    // інтерфейс користувача
    input  wire       start,
    input  wire [7:0] tx_data,
    input  wire       cpol,
    input  wire       cpha,
    output wire       busy,
    output wire       done,
    output wire [7:0] rx_data,
    output wire       rx_valid,
    // лінії SPI
    output wire       ss_n,
    output wire       sck,
    output wire       mosi,
    input  wire       miso
);
    wire htick, sample;

    spi_clk_gen #(.CLK_FREQ(CLK_FREQ), .SCK_FREQ(SCK_FREQ)) u_clk (
        .clk(clk), .rst(rst), .en(busy), .htick(htick));

    spi_master_tx u_tx (
        .clk(clk), .rst(rst), .htick(htick), .start(start), .tx_data(tx_data),
        .cpol(cpol), .cpha(cpha), .ss_n(ss_n), .sck(sck), .mosi(mosi),
        .busy(busy), .done(done), .sample(sample));

    spi_master_rx u_rx (
        .clk(clk), .rst(rst), .ss_n(ss_n), .sample(sample), .miso(miso),
        .rx_data(rx_data), .rx_valid(rx_valid));
endmodule

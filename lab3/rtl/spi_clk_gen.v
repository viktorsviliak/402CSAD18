//------------------------------------------------------------------------------
// Модуль      : spi_clk_gen
// Призначення : Дільник тактової частоти SPI Master.
//               Поки en = 1, формує однотактовий строб htick кожні
//               пів періоду SCK. За en = 0 лічильник скинуто, тому перший
//               півперіод кадру завжди має повну тривалість.
//
// Приклад     : CLK_FREQ = 50 МГц, SCK_FREQ = 5 МГц
//               HALF_DIV = 50e6 / (2 * 5e6) = 5 тактів на півперіод SCK
//------------------------------------------------------------------------------
`timescale 1ns / 1ps

module spi_clk_gen #(
    parameter integer CLK_FREQ = 50_000_000,   // системний такт, Гц
    parameter integer SCK_FREQ = 5_000_000     // частота SCK, Гц
) (
    input  wire clk,     // системний тактовий сигнал
    input  wire rst,     // синхронне скидання, активний 1
    input  wire en,      // дозвіл лічби (йде кадр)
    output wire htick    // строб 1 такт кожні пів періоду SCK
);
    localparam integer HALF_DIV = CLK_FREQ / (2 * SCK_FREQ);
    localparam integer CNT_W    = $clog2(HALF_DIV);

    reg [CNT_W-1:0] cnt = 0;                   // лічильник 0 .. HALF_DIV-1

    assign htick = en && (cnt == HALF_DIV - 1);

    always @(posedge clk)
        if (rst || !en || htick) cnt <= 0;
        else                     cnt <= cnt + 1'b1;
endmodule

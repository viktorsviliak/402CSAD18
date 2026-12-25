//------------------------------------------------------------------------------
// Модуль      : spi_master_tx
// Призначення : Передавач SPI Master. Керує кадром (SS, SCK) та видає байт
//               на MOSI старшим бітом вперед. Підтримує режими SPI 0..3.
//
// Автомат станів (FSM):
//   IDLE --start--> SETUP --htick--> SHIFT --16-й фронт--> HOLD --htick--> IDLE
//
// Фронти SCK нумерує edge_cnt: парні (0,2,..) - передні, непарні - задні.
//   CPHA = 0: вибірка на передньому фронті, зсув на задньому;
//   CPHA = 1: вибірка на задньому фронті, зсув на передньому (крім першого,
//             бо старший біт уже стоїть на MOSI).
//------------------------------------------------------------------------------
`timescale 1ns / 1ps

module spi_master_tx (
    input  wire       clk,        // системний тактовий сигнал
    input  wire       rst,        // синхронне скидання, активний 1
    input  wire       htick,      // строб пів періоду SCK від spi_clk_gen
    input  wire       start,      // запит на передачу (1 такт)
    input  wire [7:0] tx_data,    // байт для передачі
    input  wire       cpol,       // рівень SCK у спокої
    input  wire       cpha,       // фаза вибірки
    output reg        ss_n,       // вибір Slave, активний 0
    output wire       sck,        // тактовий сигнал SPI
    output wire       mosi,       // вихідні дані
    output wire       busy,       // 1 - кадр триває
    output reg        done,       // імпульс 1 такт: кадр завершено
    output wire       sample      // строб вибірки MISO для приймача
);
    localparam [1:0] S_IDLE  = 2'd0,
                     S_SETUP = 2'd1,
                     S_SHIFT = 2'd2,
                     S_HOLD  = 2'd3;

    reg [1:0] state    = S_IDLE;
    reg [3:0] edge_cnt = 4'd0;    // номер наступного фронту SCK (0..15)
    reg [7:0] shreg    = 8'd0;    // зсувний регістр, MSB іде на MOSI
    reg       sck_r    = 1'b0;    // SCK без урахування полярності
    reg       cpol_r   = 1'b0;    // режим фіксується на весь кадр
    reg       cpha_r   = 1'b0;

    initial begin ss_n = 1'b1; done = 1'b0; end

    // Фронт SCK формується у SETUP (перший) та у SHIFT (решта 15)
    wire sck_edge = htick && (state == S_SETUP || state == S_SHIFT);
    wire shift    = sck_edge && (edge_cnt[0] != cpha_r)
                             && !(cpha_r  && edge_cnt == 4'd0)
                             && !(!cpha_r && edge_cnt == 4'd15);

    assign sample = sck_edge && (edge_cnt[0] == cpha_r);
    assign sck    = sck_r ^ cpol_r;
    assign mosi   = shreg[7];
    assign busy   = (state != S_IDLE);

    always @(posedge clk) begin
        done <= 1'b0;                          // за замовчуванням неактивний
        if (rst) begin
            state <= S_IDLE; edge_cnt <= 4'd0; shreg  <= 8'd0;
            sck_r <= 1'b0;   cpol_r   <= 1'b0; cpha_r <= 1'b0;
            ss_n  <= 1'b1;
        end else begin
            if (sck_edge) begin                // новий фронт SCK
                sck_r    <= ~sck_r;
                edge_cnt <= edge_cnt + 1'b1;
            end
            if (shift) shreg <= {shreg[6:0], 1'b0};

            case (state)
                S_IDLE: begin                  // очікування запиту
                    cpol_r <= cpol;
                    cpha_r <= cpha;
                    if (start) begin
                        shreg    <= tx_data;
                        edge_cnt <= 4'd0;
                        ss_n     <= 1'b0;
                        state    <= S_SETUP;
                    end
                end
                S_SETUP:                       // пауза SS -> перший фронт
                    if (htick) state <= S_SHIFT;
                S_SHIFT:                       // фронти 1..15
                    if (htick && edge_cnt == 4'd15) state <= S_HOLD;
                S_HOLD:                        // пауза останній фронт -> SS
                    if (htick) begin
                        ss_n  <= 1'b1;
                        done  <= 1'b1;
                        state <= S_IDLE;
                    end
            endcase
        end
    end
endmodule

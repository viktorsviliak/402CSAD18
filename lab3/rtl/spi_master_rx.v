//------------------------------------------------------------------------------
// Модуль      : spi_master_rx
// Призначення : Приймач SPI Master. Збирає байт із MISO за стробами sample,
//               які формує передавач відповідно до CPHA.
//
// Автомат станів (FSM):
//   IDLE --ss_n = 0--> RECV --8-й sample--> DONE --ss_n = 1--> IDLE
//
// MISO проходить через два тригери (захист від метастабільності). Затримка
// 2 такти (40 нс) менша за півперіод SCK (100 нс), тому біт читається вірно.
//------------------------------------------------------------------------------
`timescale 1ns / 1ps

module spi_master_rx (
    input  wire       clk,        // системний тактовий сигнал
    input  wire       rst,        // синхронне скидання, активний 1
    input  wire       ss_n,       // межі кадру
    input  wire       sample,     // строб вибірки біта
    input  wire       miso,       // вхідні дані від Slave
    output reg  [7:0] rx_data,    // прийнятий байт
    output reg        rx_valid    // імпульс 1 такт: байт готовий
);
    localparam [1:0] S_IDLE = 2'd0,
                     S_RECV = 2'd1,
                     S_DONE = 2'd2;

    reg [1:0] state   = S_IDLE;
    reg [1:0] miso_s  = 2'b00;    // синхронізатор MISO
    reg [2:0] bit_cnt = 3'd0;     // кількість прийнятих бітів
    reg [6:0] shreg   = 7'd0;     // перші сім бітів кадру

    initial begin rx_data = 8'd0; rx_valid = 1'b0; end

    always @(posedge clk) begin
        rx_valid <= 1'b0;
        miso_s   <= {miso_s[0], miso};
        if (rst) begin
            state   <= S_IDLE; bit_cnt <= 3'd0;
            shreg   <= 7'd0;   rx_data <= 8'd0;
        end else
            case (state)
                S_IDLE: begin                  // чекаємо вибору Slave
                    bit_cnt <= 3'd0;
                    if (!ss_n) state <= S_RECV;
                end
                S_RECV:                        // вдвигаємо біти, MSB перший
                    if (sample) begin
                        shreg   <= {shreg[5:0], miso_s[1]};
                        bit_cnt <= bit_cnt + 1'b1;
                        if (bit_cnt == 3'd7) begin
                            rx_data  <= {shreg, miso_s[1]};
                            rx_valid <= 1'b1;
                            state    <= S_DONE;
                        end
                    end
                S_DONE:                        // чекаємо кінця кадру
                    if (ss_n) state <= S_IDLE;
                default: state <= S_IDLE;
            endcase
    end
endmodule

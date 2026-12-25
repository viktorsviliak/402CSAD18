//------------------------------------------------------------------------------
// Тестбенч    : tb_spi
// Призначення : Функціональна верифікація SPI Master (spi_top).
//   * генерує CLK 50 МГц і RESET;
//   * містить поведінкову модель Slave, яка працює лише від ліній SPI
//     (SS, SCK, MOSI) і не бачить внутрішніх сигналів DUT;
//   ТЕСТ 1: передача (Tx), Slave має прийняти надіслані байти;
//   ТЕСТ 2: прийом (Rx), Master має прочитати байти, які видає Slave;
//   ТЕСТ 3: дуплексний обмін у режимах SPI 0..3;
//   ТЕСТ 4: start під час кадру ігнорується, кадр не псується.
//------------------------------------------------------------------------------
`timescale 1ns / 1ps

module tb_spi;
    reg        clk = 1'b0, rst = 1'b1, start = 1'b0;
    reg  [7:0] tx_data = 8'h00;
    reg        cpol = 1'b0, cpha = 1'b0;
    wire       busy, done, rx_valid, ss_n, sck, mosi;
    wire [7:0] rx_data;
    reg        miso = 1'b0;

    integer    err_cnt = 0, frames = 0, sck_cnt = 0, i;
    reg  [7:0] vec [0:3];

    always #10 clk = ~clk;                      // 50 МГц

    spi_top dut (
        .clk(clk), .rst(rst), .start(start), .tx_data(tx_data),
        .cpol(cpol), .cpha(cpha), .busy(busy), .done(done),
        .rx_data(rx_data), .rx_valid(rx_valid),
        .ss_n(ss_n), .sck(sck), .mosi(mosi), .miso(miso));

    //--------------------------------------------------------------------------
    // Модель Slave: затримка виходу 15 нс, MSB first
    //--------------------------------------------------------------------------
    reg  [7:0] slv_out = 8'h00;                 // байт, який віддає Slave
    reg  [7:0] slv_in  = 8'h00;                 // байт, який прийняв Slave
    reg  [7:0] slv_sh  = 8'h00;
    integer    slv_n   = 0;

    always @(negedge ss_n) begin
        slv_sh = slv_out; slv_n = 0; sck_cnt = 0;
        if (!cpha) miso <= #15 slv_sh[7];       // CPHA=0: біт до першого фронту
    end
    always @(posedge ss_n) frames = frames + 1;

    always @(sck) if (!ss_n) begin
        sck_cnt = sck_cnt + 1;
        if ((sck != cpol) ^ cpha) begin         // фронт вибірки
            slv_in = {slv_in[6:0], mosi};
            slv_n  = slv_n + 1;
        end else if (slv_n < 8)                 // фронт зсуву
            miso <= #15 slv_sh[7 - slv_n];
    end

    //--------------------------------------------------------------------------
    // Один кадр: запуск і очікування done
    //--------------------------------------------------------------------------
    task xfer(input [7:0] m, input [7:0] s);
        begin
            slv_out = s;
            @(negedge clk); tx_data = m; start = 1'b1;
            @(negedge clk); start = 1'b0; tx_data = 8'h00;
            @(posedge done); @(negedge clk);
        end
    endtask

    task check(input integer t, input [7:0] m, input [7:0] s);
        begin
            if (slv_in === m && rx_data === s && sck_cnt == 16)
                $display("TEST%0d OK  : mode %0d  MOSI 0x%h -> slave 0x%h | MISO 0x%h -> rx_data 0x%h",
                         t, {cpol, cpha}, m, slv_in, s, rx_data);
            else begin
                $display("TEST%0d FAIL: mode %0d  MOSI 0x%h -> 0x%h | MISO 0x%h -> 0x%h, edges %0d",
                         t, {cpol, cpha}, m, slv_in, s, rx_data, sck_cnt);
                err_cnt = err_cnt + 1;
            end
            #300;
        end
    endtask

    initial begin
        $dumpfile("sim/tb_spi.vcd");
        $dumpvars(0, tb_spi);
        #95 rst = 1'b0;
        #100;

        $display("=== TEST 1: Tx, master -> slave ===");
        vec[0] = 8'hD2; vec[1] = 8'h35; vec[2] = 8'hFF; vec[3] = 8'h01;
        for (i = 0; i < 4; i = i + 1) begin
            xfer(vec[i], 8'h00); check(1, vec[i], 8'h00);
        end

        $display("=== TEST 2: Rx, slave -> master ===");
        vec[0] = 8'h9C; vec[1] = 8'h47; vec[2] = 8'hE8; vec[3] = 8'h80;
        for (i = 0; i < 4; i = i + 1) begin
            xfer(8'h00, vec[i]); check(2, 8'h00, vec[i]);
        end

        $display("=== TEST 3: full duplex, SPI modes 0..3 ===");
        for (i = 0; i < 4; i = i + 1) begin
            {cpol, cpha} = i[1:0];
            #100;
            xfer(8'hB4 + i, 8'h6A - i); check(3, 8'hB4 + i, 8'h6A - i);
        end
        {cpol, cpha} = 2'b00;
        #100;

        $display("=== TEST 4: start while busy is ignored ===");
        frames = 0;
        fork
            xfer(8'h5E, 8'hC3);
            begin
                #700;
                @(negedge clk); start = 1'b1; tx_data = 8'hAA;
                @(negedge clk); start = 1'b0; tx_data = 8'h00;
            end
        join
        check(4, 8'h5E, 8'hC3);
        #2000;
        if (frames != 1) begin
            $display("TEST4 FAIL: %0d frames instead of 1", frames);
            err_cnt = err_cnt + 1;
        end

        if (err_cnt == 0) $display("=== ALL TESTS PASSED ===");
        else              $display("=== ERRORS: %0d ===", err_cnt);
        $display("simulation finished @ %0.2f us", $realtime / 1000.0);
        $finish;
    end
endmodule

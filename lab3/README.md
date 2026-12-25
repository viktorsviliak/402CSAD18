# Лабораторна 3: SPI Master (Verilog)

**Варіант 18.** SPI, Verilog. Кадр 8 біт, MSB first, режими SPI 0-3.
Системний такт 50 МГц, SCK 5 МГц.

| Файл | Призначення |
|---|---|
| `rtl/spi_clk_gen.v` | дільник частоти |
| `rtl/spi_master_tx.v` | передавач: SS, SCK, MOSI |
| `rtl/spi_master_rx.v` | приймач MISO |
| `rtl/spi_top.v` | верхній рівень |
| `tb/tb_spi.v` | самоперевірний тестбенч з моделлю Slave |
| `syn/synth.ys` | синтез Yosys для iCE40 HX8K |

## Запуск (з каталогу `lab3`)
```
mkdir -p sim
iverilog -g2005 -o sim/tb rtl/*.v tb/tb_spi.v && vvp sim/tb
yosys syn/synth.ys
nextpnr-ice40 --hx8k --package ct256 --json syn/spi_top.json --freq 50 --seed 1
```
Результат: 13 перевірок пройдено, Fmax 149,03 МГц, 62 LUT4, 45 тригерів.

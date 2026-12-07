/*
eYRC26-27: Logic Quest
Task 2A: SPI Master Module
Description : Parameterizable SPI master controller supporting all 4 SPI
              modes (via CPOL/CPHA), configurable bit order (MSB/LSB
              first), and configurable word length. Derives SCLK by
              dividing down the 50MHz input clock (HALF_PERIOD sets the
              divide ratio). On `start`, shifts tx_data out on MOSI while
              simultaneously shifting MISO into rx_data; `busy` is high
              for the duration and `cs_out` is driven low for the transfer.
Parameters:
  CPOL             - Clock polarity (0: idle low, 1: idle high)        [default: 0]
  CPHA             - Clock phase (0: sample leading edge,
                      1: sample trailing edge)                        [default: 0]
  LSB_FIRST        - Bit order (0: MSB first, 1: LSB first)           [default: 0]
  SPI_WORD_LENGTH  - Number of bits per transfer                      [default: 8]
  HALF_PERIOD      - clk_50MHz cycles per SCLK half-period.
                      SCLK freq = 50MHz / (2 x HALF_PERIOD)           [default: 25 -> 1MHz]
Ports:
  clk_50MHz    (in )  1 bit               - System clock (50MHz)
  rst_n        (in )  1 bit               - Active-low async reset
  start        (in )  1 bit               - Pulse high (sampled in IDLE) to begin transfer
  tx_data      (in )  SPI_WORD_LENGTH     - Data word to transmit on MOSI
  miso_input   (in )  1 bit               - Serial data in from SPI slave
  sclk_out     (out)  1 bit               - SPI serial clock, idles at CPOL
  cs_out       (out)  1 bit               - Chip select, active-low during transfer
  mosi_output  (out)  1 bit               - Serial data out to SPI slave
  rx_data      (out)  SPI_WORD_LENGTH     - Data received from MISO (valid once busy=0)
  busy         (out)  1 bit               - High for the duration of an active transfer
*/

module t2a_spi
#(
    parameter CPOL             = 1'b0,
    parameter CPHA             = 1'b0,
    parameter LSB_FIRST        = 1'b0,
    parameter SPI_WORD_LENGTH  = 8,
    parameter HALF_PERIOD      = 25   // clk_50MHz cycles per half sclk period
)
(
    input wire clk_50MHz,
    input wire rst_n,

    input wire start,
    input wire [SPI_WORD_LENGTH-1:0] tx_data,
    input wire miso_input,

    output reg sclk_out,
    output reg cs_out,
    output reg mosi_output,

    output reg [SPI_WORD_LENGTH-1:0] rx_data,
    output reg busy
);

//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

localparam CYCLES = $clog2(2 * HALF_PERIOD);
localparam BIT_WIDTH = $clog2(SPI_WORD_LENGTH);

reg [BIT_WIDTH - 1:0] bit_counter;
reg [CYCLES - 1:0] pulse_counter;
reg [1:0] state;
reg [SPI_WORD_LENGTH-1:0] buffer_transmitter;
reg [SPI_WORD_LENGTH-1:0] buffer_receiver;

localparam IDLE = 2'b00;
localparam TRANSFER = 2'b01;

always @(posedge clk_50MHz or negedge rst_n) 
begin
  if (!rst_n) 
  begin
    sclk_out <= CPOL;
    cs_out <= 1'b1;
    mosi_output <= 1'b0;
    rx_data <= 0;
    busy <= 1'b0; 
    state <= IDLE; 
    bit_counter <= 0;
    pulse_counter <= 0;
  end

  case (state)

  IDLE:begin
    sclk_out <= CPOL;
    cs_out <= 1'b1;
    mosi_output <= 1'b0;
    busy <= 1'b0; 
    pulse_counter <= 0;
    

    if(start)begin
      buffer_transmitter <= tx_data;
      cs_out <= 1'b0;
      busy <= 1'b1;
      state <= TRANSFER;
      bit_counter <= SPI_WORD_LENGTH - 1;
      mosi_output <= tx_data[SPI_WORD_LENGTH - 1];
    end
    else state <= IDLE;

  end

  TRANSFER:begin
    pulse_counter <= pulse_counter + 1;

    // SCLK Rising Edge: Sample MISO bit
    if (pulse_counter == HALF_PERIOD) begin
        sclk_out <= ~sclk_out;
        buffer_receiver[bit_counter] <= miso_input;
    end

    // SCLK Falling Edge: Update MOSI / Decrement / Check Done
    if (pulse_counter == 2 * HALF_PERIOD) begin
        sclk_out <= ~sclk_out;
        pulse_counter <= 0;

        if (bit_counter == 0) begin
            // Cycle 16H + 1: Transfer finishes cleanly
            cs_out   <= 1'b1;
            busy     <= 1'b0;
            rx_data  <= buffer_receiver;
            state    <= IDLE;
        end else begin
            bit_counter <= bit_counter - 1;
            mosi_output <= buffer_transmitter[bit_counter - 1];
        end
    end
  end

    default:begin
      state <= IDLE;
    end 
  endcase

  
  
end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule
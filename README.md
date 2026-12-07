
# 🔌 Parameterized Full-Duplex SPI Master Controller

**Verilog HDL | Intel Quartus Prime | e-Yantra 2026–27**

## 📖 About the Project

This project is based on the implementation of an SPI (Serial Peripheral Interface) Master Controller using Verilog HDL.

The main objective was to understand how SPI communication works and implement a controller capable of transmitting and receiving data simultaneously (Full-Duplex Communication).

The design uses a Finite State Machine (FSM) to control the communication process, along with a clock divider, shift registers and counters to manage data transfer.

## ⚡ Features

- Full-duplex serial communication using MOSI and MISO.
- FSM-based design with IDLE and TRANSFER states.
- Programmable SPI clock generation using a clock divider.
- Configurable clock polarity (CPOL).
- Parameterized data word length.
- Active-low Chip Select (CS) control.
- Busy signal and transfer completion detection.
- Asynchronous active-low reset.

## 🏗️ How It Works

The controller mainly consists of the following blocks:

1. **FSM:** Controls the overall communication process through IDLE and TRANSFER states.
2. **Clock Divider:** Generates the SPI clock from the 50 MHz input clock.
3. **Transmitter:** Loads parallel data and sends it serially through MOSI.
4. **Receiver:** Receives serial data through MISO and stores it in a parallel register.
5. **Bit Counter:** Keeps track of the number of bits transferred.

## ⚙️ Default Configuration

| Parameter | Value |
|---|---|
| System Clock | 50 MHz |
| SPI Clock | 1 MHz |
| Word Length | 8 bits |
| CPOL | 0 |
| HALF_PERIOD | 25 |

The SPI clock frequency is calculated as:

\[
f_{SCLK} = \frac{f_{SYS}}{2 \times HALF\_PERIOD}
\]

**Note:** CPHA and LSB_FIRST are declared in the code but their configurable functionality is not implemented yet. The current implementation uses MSB-first data ordering.

## 🔌 Main Signals

| Signal | Purpose |
|---|---|
| clk_50MHz | System clock |
| rst_n | Active-low reset |
| start | Starts communication |
| tx_data | Data to be transmitted |
| mosi_output | Serial data output |
| miso_input | Serial data input |
| sclk_out | SPI clock |
| cs_out | Slave selection |
| rx_data | Received data |
| busy | Transfer status |

## 🛠️ Tools Used

- Verilog HDL
- Intel Quartus Prime
- RTL Design
- Digital Electronics

## 📂 Project Files

```text
SPI-Master-Controller/
│
├── t2a_spi.v
├── testbench/
│   └── tb_spi.v
└── README.md
```

## 🌱 Future Improvements

- Implement all four SPI modes.
- Add configurable MSB-first and LSB-first transmission.
- Perform simulation using different test cases.
- Test the design on FPGA hardware.

## 👨‍💻 About

**Udit Sethi**  
National Institute of Technology, Rourkela

Developed as part of the e-Yantra Logic Quest 2026–27 competition.


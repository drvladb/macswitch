# Ethernet Switch

## Overview

### Architecture

### Functional Units

### Top Level Behavior

### Key Specifications

## Router Operation

## Arbiter and Memory Operation

## RX Operation

## TX Operation

## Appendix

### Module Defintions

#### Switch Top Level

#### Router

#### Arbiter

#### Memory

#### RX Top Level

#### RX PHY Interface

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock used by the interface and rising-edge detector |
| n_rst | Input | Async active low reset |
| rx_clk | Input | MII clock, synchronous to clk|
| rxd\[3:0\] | Input | 4 bit nibble from PHY |
| rx_er | Input | Error signal from PHY |
| rx_dv | Input | Active high signal indicating rxd data valid |
| rx_byte\[7:0\] | Output | Assmebled byte from rxd starting after preamble and SFD |
| byte_valid | Output | Indicates new valid byte in rx_byte |
| frame_start | Output | Indicates SFD detected for new frame |
| frame_end | Output | Indicates end of frame when rx_dv goes low |
| phy_er | Output | Latched rx_er to indicate PHY errors |

#### RX MAC Controller

#### TX Top Level

#### TX PHY Interface

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock used by the interface and rising-edge detector |
| n_rst | Input | Async active low reset |
| tx_clk | Input | MII clock, synchronous to clk|
| tx_en | Output | |
| tx_byte | Input | |
| frame_active | Input | |

#### TX MAC Controller

#### TX FIFO

#### CRC

#### Rising Edge Det

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| in | Input | Serial input |
| det | Output | Registered active high signal for rising edge detected |

### References

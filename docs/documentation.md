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

#### RX Interface

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| rx_clk | Input | MII clock (2.5 or 25 MHz for MII) |
| rx_tick | Input | |
| rxd\[3:0\] | Input | 4 bit nibble from PHY |
| rx_er | Input | Error signal from PHY |
| rx_dv | Input | Active high signal indicating rxd data valid |
| rx_byte\[7:0\] | Output | Assmebled byte from rxd starting after preamble and SFD |
| byte_valid | Output | Indicates new valid byte in rx_byte |
| frame_start | Output | Indicates SFD detected for new frame |
| frame_end | Output | Indicates end of frame when rx_dv goes low |
| phy_er | Output | Latched rx_er to indicate PHY errors |

#### RX MAC Controller

#### RX CRC

#### TX Top Level

#### TX Interface

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| tx_clk | Input | MII clock (2.5 or 25 MHz for MII) |
| tx_tick | Input | |
| txd\[3:0\] | Output | |
| tx_er | Output | |
| tx_en | Output | |
| tx_byte | Input | |
| frame_active | Input | |

#### TX MAC Controller

#### TX CRC

#### TX FIFO

### References

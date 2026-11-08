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

### Parameters

Top level paramters for synthesis-time design parametrization

| Parameter Name | Bounds | Description |
| --------- | --------- | ----------- |
| MEM_FRAMES | `[4, 32]`, default `16` | Number of frame SRAMs to generate |
| FRAME_SIZE | `1516, 9000`, default `1516` | The maximum size of any given frame |
| PORT_NO | `[3, 16]`, default `4` | The number of full-duplex ports to be spawned in the final design, normally dicates `[n]` |
| FRAME_NUM | `$clog2(MEM_FRAMES) == 4` | Width of the frame number bus|
| FRAME_LEN | `$clog2(FRAME_SIZE) == 11` | Maximum size of the portion of a frame that needs to be stored |

> [!WARNING]
> TODO: Remove these `FRAME_NUM` and `FRAME_LEN` in exchange for `localparam` + `$clog2` in the systeem

### Module Defintions

#### Switch Top Level

> [!NOTE] 
>  `[n] a [b:0]` signifies a signal `a`, which is an unpacked array size `n` with a width of `b+1` (`[b:0]`), for an effective size of `a * b`.

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core Clock |
| n_rst | Input | Async active low reset |
| \[PORT_NO\] rx_clk | Input | \[RX\] A clock input from every port MII for RX |
| \[PORT_NO\] rxd \[3:0\] | Input | \[RX\] Recieved frame data, packet msb = lsb (rcv order) |
| \[PORT_NO\] rx_er | Input | \[RX\] Recieving packet invalidation requests |
| \[PORT_NO\] rx_dv | Input | \[RX\] Recieving packet data valid |
| \[PORT_NO\] tx_clk | Input | \[TX\] A clock input per port MII for TX (eg when the PHY expects data) |
| \[PORT_NO\] txd \[3:0\] | Output | \[TX\] Data to send as part of the packet |
| \[PORT_NO\] rx_er | Output | \[TX\] PHY purposeful invalidation signal |
| \[PORT_NO\] tx_en | Output | \[TX\] Start TX transaction |

> [!NOTE]
> RX and TX and be defined as interfaces and modports, which would simplify this table substantially

> [!NOTE]
> SRAMs will be binded into the top level using `bind`, thus they do not have any top level signals

#### Router Top Level (`core_top`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| RX Controls | | |
| \[PORT_NO\] alloc_frame_num\[FRAME_NUM-1:0\] | Output | Allocated frame number |
| \[PORT_NO\] alloc_done | Output | Allocation complete, does not guarantee success |
| \[PORT_NO\] alloc_er | Output | Allocation failed, valid when alloc_done is high |
| \[PORT_NO\] frame_done | Input | Frame validation complete, does not guarantee success |
| \[PORT_NO\] frame_er | Input | Frame validation failed, valid when frame_done is high |
| \[PORT_NO\] frame_num\[FRAME_NUM-1:0\] | Input | Allocated frame index, when frame is done |
| \[PORT_NO\] frame_len\[FRAME_LEN-1:0\] | Input | Frame length excluding preamble and SFD, when frame is done |
| \[PORT_NO\] src_mac\[47:0\] | Input | Metadata for MAC learning |
| \[PORT_NO\] dst_mac\[47:0\] | Input | Metadata for MAC LUT and router |
| TX Controls | | |
| \[PORT_NO\] frame_num\[FRAME_NUM-1:0\] | Input | Allocated frame index, when frame is done |
| \[PORT_NO\] tx_done | Input | Frame tx complete (everything handed off to phy) |
| \[PORT_NO\] fifo_full | Input | The TX's send fifo is full, and it can not take any more reqs, this should not happen |
| \[PORT_NO\] write_fifo | Ouput | Write to TX's fifo |
| \[PORT_NO\] write_frame_len\[FRAME_LEN-1:0\] | Output | Frame length in memory, excluding preamble and SFD |
| \[PORT_NO\] frame_num\[FRAME_NUM-1:0\] | Input | Frame index to read frame from |

#### Arbiter

Does memory access on behalf of the ports.

For now, ports should should `read` or `write` high for one core clock period, and data will be valid for on MII clock period after the end of the previous clock.

Eventually, the plan is to switch a one core clock read and write, with ack, and the same guarantees.

TODO: wavedrom?

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| \[MEM_FRAMES\] read | Output | SRAM read request |
| \[MEM_FRAMES\] write | Output | SRAM write request |
| \[MEM_FRAMES\] data_i\[31:0\] | Output | SRAM write to data |
| \[MEM_FRAMES\] data_o\[31:0\] | Input | SRAM read from data |
| RX Writes| | |
| \[PORT_NO\] w_addr\[FRAME_LEN-1:0\] | Input | Word offset within a frame for write transaction |
| \[PORT_NO\] w_data\[31:0\] | Input | 32 bit data assembled from 4 rx_bytes |
| \[PORT_NO\] w_frame\[FRAME_NUM-1:0\] | Input | Frame number to write to |
| \[PORT_NO\] write | Input | Active high pulse indicating valid write transaction |
| RX Reads | | |
| \[PORT_NO\] r_addr\[FRAME_LEN-1:0\] | Input | Word offset within a frame for read |
| \[PORT_NO\] w_frame\[FRAME_NUM-1:0\] | Input | Frame number to read from |
| \[PORT_NO\] read | Input | Active high pulse indicating valid read transaction |
| \[PORT_NO\] w_data\[31:0\] | Input | 32 bit data from memory |

#### Memory

"Fake" single-port SRAM simulator (equivalent to FFRAM). A word is 32 bits, or 4 bytes.

It is predicted that single ported memory should be good enough for our timing constraints.

This design may be expanded to enable simultanious read and write (by using 2 addr lines).

<!--Read and write requests can be done at the same time, provided they are not to the same address. If they are to the same address, RAW will NOT be handled (read will get stale value). In practice, this should not happen.-->

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| read | Input | Read request |
| write | Input | Write request |
| data_i\[31:0\] | Input | Write (input) data |
| data_o\[31:0\] | Output | Read (output) data |

#### MAC LUT


| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low rest |
| req_valid | Input | Valid MAC table request for learning and searching from RX |
| src_port\[PORT_NO-1:0\] | Input | Source port number to be learned/updated |
| src_mac\[47:0\] | Input | Source MAC address to be learned/updated |
| dst_mac\[47:0\] | Input | Destination MAC address to be searched in MAC table for port number |
| req_done | Output | MAC table request done |
| dst_hit | Output | Successful MAC table hit for `dst_mac` |
| dst_port\[PORT_NO-1:0\] | Output | Destination port number |

#### RX Top Level

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| rx_clk | Input | MII clock, synchronous to clk|
| rxd\[3:0\] | Input | 4 bit nibble from PHY |
| rx_er | Input | Error signal from PHY |
| rx_dv | Input | Active high signal indicating rxd data valid |
| w_frame\[FRAME_NUM-1:0\] | Output | Frame number to write to |
| w_addr\[FRAME_LEN-1:0\] | Output | Word offset within a frame for write transaction |
| w_data\[31:0\] | Output | 32 bit data assembled from 4 rx_bytes |
| write | Output | Active high pulse indicating valid write transaction |
| alloc | Output | Allocate free frame |
| alloc_frame_num\[FRAME_NUM-1:0\] | Input | Allocated frame number |
| alloc_done | Input | Allocation complete, does not guarantee success |
| alloc_er | Input | Allocation failed, valid when alloc_done is high |
| frame_done | Output | Frame validation complete, does not guarantee success |
| frame_er | Output | Frame validation failed, valid when frame_done is high |
| frame_num\[FRAME_NUM-1:0\] | Output | Allocated frame index |
| frame_len\[FRAME_LEN-1:0\] | Output | Frame length excluding preamble and SFD |
| src_mac\[47:0\] | Output | Metadata for MAC learning |
| dst_mac\[47:0\] | Output | Metadata for MAC LUT and router |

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

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| rx_byte\[7:0\] | Input | Assembled byte from rxd starting after preabmle and SFD |
| byte_valid | Input | Indicates new valid byte in rx_byte |
| frame_start | Input | Indicates SFD detected for new frame |
| frame_end | Input | Indicates end of frame when rx_dv goes low |
| phy_er | Input | Latched rx_er to indicate PHY errors |
| w_frame\[FRAME_NUM-1:0\] | Output | Frame number to write to |
| w_addr\[FRAME_LEN-1:0\] | Output | Word offset within a frame for write transaction |
| w_data\[31:0\] | Output | 32 bit data assembled from 4 rx_bytes |
| write | Output | Active high pulse indicating valid write transaction |
| alloc | Output | Allocate free frame |
| alloc_frame_num\[FRAME_NUM-1:0\] | Input | Allocated frame number |
| alloc_done | Input | Allocation complete, does not guarantee success |
| alloc_er | Input | Allocation failed, valid when alloc_done is high |
| frame_done | Output | Frame validation complete, does not guarantee success |
| frame_er | Output | Frame validation failed, valid when frame_done is high |
| frame_num\[FRAME_NUM-1:0\] | Output | Allocated frame index |
| frame_len\[FRAME_LEN-1:0\] | Output | Frame length excluding preamble and SFD |
| src_mac\[47:0\] | Output | Metadata for MAC learning |
| dst_mac\[47:0\] | Output | Metadata for MAC LUT and router |
| crc_i\[31:0\] | Input | Current CRC output |
| crc_init | Output | Initialize CRC for new frame |
| crc_en | Output | Enable CRC calculation |

#### TX Top Level

#### TX PHY Interface

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock used by the interface and rising-edge detector |
| n_rst | Input | Async active low reset |
| tx_clk | Input | MII clock, synchronous to clk|
| tx_byte\[7:0\] | Input | |
| frame_active | Input | |
| txd\[3:0\] | Output | 4 bit nibble to PHY |
| tx_er | Output | |
| tx_en | Output | |

#### TX MAC Controller

#### TX FIFO

#### CRC

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| init | Input | Initialize CRC for new frame |
| en | Input | Enable CRC for calculation |
| data_i\[7:0\] | Input | Input byte of data |
| crc_o\[31:0\] | Output | Current CRC output |

#### Rising Edge Detector

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| in | Input | Serial input |
| det | Output | Registered active high signal for rising edge detected |

### References

[Ethernet frame Wikipedia](https://en.wikipedia.org/wiki/Ethernet_frame)

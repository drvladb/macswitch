# Ethernet Switch

## Overview
This goal of this project is to build an ethernet ASIC.

This project has the following items:
1. Ethernet switch RTL
2. Ethernet switch test benches
3. A build system
4. Tools to generate MII streams and fake Ethernet frames

### Architecture
This switch design uses a store and forward design, where each frame is stored and then forwarded, in the following order (approx):
1. Frame comes in to the RX
2. The RX requests a frame to store the data, dropping the frame if no frame is available.
3. The RX saves each 4 byte segment in the frame's SRAM using the arbiter.
4. At the end the RX validates the CRC, invalidating the packet if it is wrong, and notifies the core it is done.
5. The core pushes the frame into the FIFOs of every relevant TX (one or all except one) and learns the incoming mac.
6. Each TX reads (with prefetching) data from the frame's SRAM using the arbiter.
7. When done, the TX reports that it is done.
8. Once all TXs are done with a frame, it is deallocated and freed for the next Ethernet frame.


### Functional Units
The **Core Top** orchestrates the movement of frames from being read RX to being written in the TX.

The **Arbiter** handles read and write requests from the simple dual port SRAM.

The **RX Top** receives ethernet frames from the PHY chip and provides them to the arbiter which stores them into memory.

The **TX Top** sends ethernet frames to the PHY chip and reads them from memory (controlled by the arbiter).

### Top Level Behavior

The Ethernet switch receives frames through 10 Mb/s MII interfaces, where each MAC receiver assembles incoming data into bytes and stores them in a frame buffer while checking frame length and CRC. After a complete frame passes validation, the switch learns its source MAC address and input port in a MAC address table, then looks up the destination address to select an output port. Each selected MAC transmitter reads the buffered frame, generates the required Ethernet framing and CRC, and transmits it through MII.

Unknown destinations will cause the frame to be forwarded to all ports except for the input port. An address hit means the frame is routed to the corresponding output port. MAC address `FF:FF:FF:FF:FF:FF` is reserved for broadcasting frames and should not be learned.

All modules operate from a common system clock, with the switch clock being an integer multiple of the 2.5 MHz MII clock.

<!-- TODO: include the top level diagram -->

### Key Specifications

1. Core clock rate of 100 MHz and PHY clock rate of 2.5/25 MHz [^top]
2. Data rate of 10/100 Mbps [^top]
3. Packets must be routed correctly [^top]
    1. Known destination MAC address packets must be routed to the saved destination port
    2. Unknown destination MAC address must result in flooding (Ethernet frame is routed to every port except itself) 
    3. The switch must route packets of valid (min to max) size (specified by parameter)
4. MAC address lifecycles must be properly managed [^top]
    1. MAC addresses must be learned based on the source MAC of incoming packets 
    2. MAC addresses must be evicted based on the priority table, at a timer or when full
5. Memory must be properly managed. No collisions should occur, and no reads from unfinished (still writing) packets should occur. [^top]
6. The (configurable) arbitrator must arbitrate up to N generic lines
7. The RX must recieve and hand off the packet to the core using proper handshaking
8. RX PHY interface must be able to detect SOF and EOF
9. RX must drop incoming Ethernet frames for the following:
    1. Invalid FCS (CRC) [^top]
    2. Invalid frame lengths [^top]
    3. PHY error
    4. Full memory [^top]
    5. Failure by the core to write frame works in time (overrun)
10. The TX must correctly receive and handle packets in consecutive queue 
12. The TX must transmit valid packets over the wire, including FCS (CRC)
    1. Must generate Preamble and SFD
    2. Must discard old FCS and append the newly calculated FCS
    3. Must discern minimum payload length and pad short payloads to 46 bytes
13. TX must adhere to the 96 bits of Ethernet Interframe Gap between every transmission
14. TX must correctly retrieve packets from memory
15. The TX must use proper handshaking when interacting with other modules
    1. Assert tx_en during active frames
    2. Assert tx_done for PHY handoff
16. CRC correctness while operating at maximum possible cycles per calculation

[^top]: This is a top level specification (e.g. it has an impact at the top level and is testable at the top level).

### MII/RMII
The Media-Independent Interface (MII) is a protocol agnostic signalling method commonly used to communicate ethernet packets over not ethernet (in this case regular PCB traces). MII consists of signals for both RX and TX:

- The RX signals are `rx_clk`, `rxd[3:0]`, `rx_dv`, `rx_er`, `crs`, and `col`. 
- The TX signals are `tx_clk`, `txd[3:0]`, `tx_en`, and `tx_er`.

`crs` and `col` are control signals used in half-duplex communication and are not used in this design.

For MII both `rx_clk` and `tx_clk` are 2.5/25 MHz (for 10 Mbps and 100 Mbps respectively) async [^async] clocks generated by the PHY.
`rx_dv` signals valid data in `rxd` and must be held high for the entirety of an Ethernet frame transmission. However, `rx_dv` is not required to go high immediately when the preamble bytes arrive, but anytime before the SFD byte.
`rx_er` means a PHY error has occured.

[^async]: While in reality these signals are async, we treat these signals as synchronous (as if they came from a clock divider of `clk`). An example "real" solution would be an async FIFO.


### Common Elements
Within this design, there's a few common design elements. Wherever relevant, their behaviour is further described.

1. Arbitration

   Abtitration is the process by which 1 of `k` requests is selected for processing in a given time.

2. Valid/Ready(/Done)

   Inpsired by the AXI valid ready handshake, nothing happens until `valid = 1` and `ready = 1`. See specific implementaitons for details.

## Router Operation

## MAC Address Table Operation

The `address_table` uses a simple register file for storing the entries. It uses an age out timer and LRU eviction policy for management.
Operations are single cycle and are registered the cycle after `req_valid` goes high. The inputs are arbitrated from multiple destination MAC adddress look ups.
Each entry stores a valid bit, the MAC address, the port number, and the age counter. New sources are learned and initialized with a fresh age out counter. Destination look ups returns `dst_hit`, indicating if the destination MAC
address is present in the MAC table, and `dst_port`. `req_done` assrted with low `dst_hit` indicates the destination MAC address was not in the address table and should result in an unknown unicast (flooding).

All entries with a counter value of 0 are marked invalid via the valid bit and any source learning refreshes the age out counter. All valid counters are decremented by 1 controlled by `cnt_tick` pulse generated from a counter module.

The replacement policy follows a semi-LRU policy in this order of priority:
- Free (invalid) entries
- Lowest age out counter
- Tie breakers are broken by lower entry index

## Arbiter and Memory Operation

RX writes use `w_valid` and `w_ready`; TX reads use `r_valid`, `r_ready`, and `r_done`. All signals use the core clock.

- RX/TX asserts valid when a request is available, without waiting for ready. While valid is high and ready is low, valid and the request's address, frame number, and write data must remain stable.
- A request is accepted on a rising core-clock edge with valid and ready both high. After acceptance, the requester may release or replace its request fields.
- The arbiter services one transaction at a time and asserts ready only when it can reserve service for the selected request.
- `r_done` is a one-core-cycle completion pulses sent only to the requesting port, exactly once per accepted request. `r_data` is valid alongside `r_done`.

## RX Operation

The RX is responsible for receiving inputs from the Ethernet PHY in the form of MII/RMII and packaging the Ethernet frame for routing.

The RX consists of a couple submodules: `rx_phy_interface`, `rx_controller`, and `crc`.

- `rx_phy_interface` receives the MII/RMII inputs and assembles the input data into a byte for the `rx_controller` and `crc`. It also handles frame detection by searching the input nibbles for the preamble and SFD bytes (7 bytes of 0x55 for preamble and 0xD5 for SFD).
- `rx_controller` is responsible for interfacing with the switch and keeping track of the current Ethernet frame. It handles frame allocation, memory accesses, and extracting key information like source MAC address.
- `crc` is responsible for calculating the CRC of the incoming Ethernet frame from header to FCS (Correct CRC residual should be `0x2144DF1C`).

The `rx_phy_interface` relies on a rising edge detector to generate an enable signal from `clk` and `rx_clk`. This means that if `clk` and `rx_clk` are synchronous, it will take minimal 2 `clk` cycles for combinational logic to be registered (1 cycle for enable signal `rx_tick` to be registered and 1 cycle for combinational logic to be registered).

## TX Operation

The TX is responsible for obtaining frames stored in the shared memory, packaging them for transmitting, and sending them to the PHY through MII/RMII.

The TX contains several submodules: `tx_phy_interface`, `tx_controller`, `tx_read_controller`, `tx_fifo` and `crc`.

- `tx_phy_interface` receives bytes from the tx_controller and serializes them into MII/RMII output signals synchronized to the PHY transmission clock.
- `tx_controller` manages Ethernet frame transmission, including generating the preamble (7 bytes of 0x55), SFD (0xD5), padding if necessary, and regenerated FCS. It also enforces the 96-bit interframe gap and reports transmission completion to the router.
- `tx_read_controller` retrieves 32-bit frame data from shared memory through the arbiter, buffers the returned words, and converts them into an 8-bit byte stream for the tx_controller. It excludes the stored four-byte FCS.
- `tx_fifo` stores frame descriptors containing the frame number and length received from the router, allowing frames to be queued while the transmitter is busy.
- `crc` is identical to the crc module utilized in RX operation. 

## Appendix

### Parameters

Top level paramters for synthesis-time design parametrization

| Parameter Name | Bounds | Description |
| --------- | --------- | ----------- |
| PORT_NO | `[3, 16]`, default `4` | The number of full-duplex ports to be spawned in the final design, normally dicates `[n]` |
| PORT_NO_W | `$clog2(PORT_NO)` | Bus width of `PORT_NO` |
| FRAME_NUM | `[4, 32]`, default `16` | Number of SRAM frames |
| FRAME_LEN | `[1518, 9000]`, default `1518` | Maximum size of a single frame in bytes |
| FRAME_NUM_W | `$clog2(FRAME_NUM)` | Bus width of `FRAME_NUM` |
| FRAME_LEN_W | `$clog2(FRAME_LEN + 1)` | Bus width of `FRAME_LEN` |
| MIN_LEN | `64` | Minimum size of a singe frame in bytes |
| TABLE_SIZE | default `4` | Number of entries in address table |
| MAC_MAX_CNT | default `100` | Max value for address table age out counter |
| MAC_ROLLOVER | default `100` | Rollover value for counter tick to decrement counter value |
| MAC_ROLLOVER_W |`$clog2(MAC_ROLLOVER + 1)` | Bus width of MAC_ROLLOVER |
| CRC_POLY | `0xEDB88320` | Bit reflected of IEEE 802.3 CRC polynomial `0x04C11DB7` |
| CRC_RESIDUAL | `0x2144DF1C` | Expected CRC output including FCS |
| SRAM_DEPTH | `(FRAME_LEN / 4) + 1` | Size of SRAM to hold `FRAME_LEN` |
| SRAM_ADDR_W | `$clog2(SRAM_DEPTH)` | Bus width of `SRAM_DEPTH` |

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
| \[PORT_NO\] tx_er | Output | \[TX\] PHY purposeful invalidation signal |
| \[PORT_NO\] tx_en | Output | \[TX\] Start TX transaction |
| \[FRAME_NUM\] sram_r_data\[31:0\] | Input | \[SRAM\] Read data from each frame of SRAM to the arbiter |
| \[FRAME_NUM\] sram_w_enable | Output | \[SRAM\] Write enable for each frame of SRAM |
| \[FRAME_NUM\] sram_r_enable | Output | \[SRAM\] Read enable for each frame of SRAM |
| \[FRAME_NUM\] sram_w_addr\[SRAM_ADDR_W-1:0\] | Output | \[SRAM\] Word offset within each frame of SRAM for writes |
| \[FRAME_NUM\] sram_r_addr\[SRAM_ADDR_W-1:0\] | Output | \[SRAM\] Word offset within each frame of SRAM for reads |
| \[FRAME_NUM\] sram_w_data\[31:0\] | Output | \[SRAM\] Write data from the arbiter to each frame of SRAM |

#### Core Top Level (`core_top`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| RX Controls | | |
| \[PORT_NO\] alloc | Input | Allocation request from RX controllers |
| \[PORT_NO\] alloc_ready | Output | Allocator can accept the allocate request |
| \[PORT_NO\] alloc_done | Output | Allocation complete, does not guarantee success |
| \[PORT_NO\] alloc_er | Output | Allocation failed, valid when alloc_done is high |
| \[PORT_NO\] alloc_frame_num\[FRAME_NUM_W-1:0\] | Output | Allocated frame number |
| \[PORT_NO\] frame_done | Input | Frame validation complete, does not guarantee success |
| \[PORT_NO\] frame_er | Input | Frame validation failed, valid when frame_done is high |
| \[PORT_NO\] frame_num\[FRAME_NUM_W-1:0\] | Input | Allocated frame index, when frame is done |
| \[PORT_NO\] frame_len\[FRAME_LEN_W-1:0\] | Input | Frame length excluding preamble and SFD, when frame is done |
| \[PORT_NO\] src_mac\[47:0\] | Input | Metadata for MAC learning |
| \[PORT_NO\] dst_mac\[47:0\] | Input | Metadata for MAC LUT and router |
| TX Controls | | |
| \[PORT_NO\] frame_num\[FRAME_NUM_W-1:0\] | Input | Allocated frame index, when frame is done |
| \[PORT_NO\] tx_done | Input | Frame tx complete (everything handed off to phy) |
| \[PORT_NO\] fifo_full | Input | The TX's send fifo is full, and it can not take any more reqs, this should not happen |
| \[PORT_NO\] write_fifo | Ouput | Write to TX's fifo |
| \[PORT_NO\] write_frame_len\[FRAME_LEN_W-1:0\] | Output | Frame length in memory, excluding preamble and SFD |
| \[PORT_NO\] frame_num\[FRAME_NUM_W-1:0\] | Input | Frame index to read frame from |

#### Arbiter

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| \[FRAME_NUM_W\] read | Output | SRAM read request |
| \[FRAME_NUM_W\] write | Output | SRAM write request |
| \[FRAME_NUM_W\] data_i\[31:0\] | Output | SRAM write to data |
| \[FRAME_NUM_W\] data_o\[31:0\] | Input | SRAM read from data |
| RX Writes| | |
| \[PORT_NO\] w_addr\[SRAM_ADDR_W-1:0\] | Input | Word offset within a frame for write transaction |
| \[PORT_NO\] w_data\[31:0\] | Input | 32 bit data assembled from 4 rx_bytes |
| \[PORT_NO\] w_frame\[FRAME_NUM_W-1:0\] | Input | Frame number to write to |
| \[PORT_NO\] w_valid | Input | Write request valid; held until accepted with w_ready |
| \[PORT_NO\] w_ready | Output | Arbiter can accept this port's write request |
| TX Reads | | |
| \[PORT_NO\] r_addr\[SRAM_ADDR_W-1:0\] | Input | Word offset within a frame for read |
| \[PORT_NO\] r_frame\[FRAME_NUM_W-1:0\] | Input | Frame number to read from |
| \[PORT_NO\] r_valid | Input | Read request valid; held until accepted with r_ready |
| \[PORT_NO\] r_ready | Output | Arbiter can accept this port's read request |
| \[PORT_NO\] r_done | Output | One-core-cycle pulse indicating read completion and valid r_data |
| \[PORT_NO\] r_data\[31:0\] | Output | Returned memory word, valid with r_done |

#### Memory

Simple dual port SRAM model (equivalent to FFRAM). A word is 32 bits, or 4 bytes.

<!--Read and write requests can be done at the same time, provided they are not to the same address. If they are to the same address, RAW will NOT be handled (read will get stale value). In practice, this should not happen.-->

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| w_enable | Input | Active high write enable signal |
| r_enable | Input | Active high read enable signal |
| w_addr \[SRAM_ADDR_W-1:0\] | Input | Write address |
| r_addr \[SRAM_ADDR_W-1:0\] | Input | Read address |
| w_data\[31:0\] | Input | Write data |
| r_data\[31:0\] | Output | Read data |

#### MAC Address Table

| Parameter Name | Bounds | Description |
| ------------- | ------ | ----------- |
| SIZE | `[4, 32]`, default `16` | Number of entries in the MAC table |

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low rest |
| req_valid | Input | Valid MAC table request for learning and searching from RX |
| src_port\[PORT_NO_W-1:0\] | Input | Source port number to be learned/updated |
| src_mac\[47:0\] | Input | Source MAC address to be learned/updated |
| dst_mac\[47:0\] | Input | Destination MAC address to be searched in MAC table for port number |
| req_done | Output | MAC table request done |
| dst_hit | Output | Successful MAC table hit for `dst_mac` |
| dst_port\[PORT_NO_W-1:0\] | Output | Destination port number |

#### RX Top Level

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| rx_clk | Input | MII clock, synchronous to clk|
| rxd\[3:0\] | Input | 4 bit nibble from PHY |
| rx_er | Input | Error signal from PHY |
| rx_dv | Input | Active high signal indicating rxd data valid |
| w_ready | Input | Arbiter can accept the write request |
| w_frame\[FRAME_NUM_W-1:0\] | Output | Frame number to write to |
| w_addr\[SRAM_ADDR_W-1:0\] | Output | Word offset within a frame for write transaction |
| w_data\[31:0\] | Output | 32 bit data assembled from 4 rx_bytes |
| w_valid | Output | Write request valid; held until accepted with w_ready |
| alloc_ready | Input | Allocator can accept the allocate request |
| alloc_done | Input | Allocation complete, does not guarantee success |
| alloc_er | Input | Allocation failed, valid when alloc_done is high |
| alloc_frame_num\[FRAME_NUM_W-1:0\] | Input | Allocated frame number |
| alloc_valid | Output | Allocate request valid; held until accepted with alloc_ready |
| frame_done | Output | Frame validation complete, does not guarantee success |
| frame_er | Output | Frame validation failed, valid when frame_done is high |
| frame_num\[FRAME_NUM_W-1:0\] | Output | Allocated frame index |
| frame_len\[FRAME_LEN_W-1:0\] | Output | Frame length excluding preamble and SFD |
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
| w_ready | Input | Arbiter can accept the write request |
| w_frame\[FRAME_NUM_W-1:0\] | Output | Frame number to write to |
| w_addr\[SRAM_ADDR_W-1:0\] | Output | Word offset within a frame for write transaction |
| w_data\[31:0\] | Output | 32 bit data assembled from 4 rx_bytes |
| w_valid | Output | Write request valid; held until accepted with w_ready |
| alloc_ready | Input | Allocator can accept the allocate request |
| alloc_done | Input | Allocation complete, does not guarantee success |
| alloc_er | Input | Allocation failed, valid when alloc_done is high |
| alloc_frame_num\[FRAME_NUM_W-1:0\] | Input | Allocated frame number |
| alloc_valid | Output | Allocate request valid; held until accepted with alloc_ready |
| frame_done | Output | Frame validation complete, does not guarantee success |
| frame_er | Output | Frame validation failed, valid when frame_done is high |
| frame_num\[FRAME_NUM_W-1:0\] | Output | Allocated frame index |
| frame_len\[FRAME_LEN_W-1:0\] | Output | Frame length excluding preamble and SFD |
| src_mac\[47:0\] | Output | Metadata for MAC learning |
| dst_mac\[47:0\] | Output | Metadata for MAC LUT and router |
| crc_i\[31:0\] | Input | Current CRC output |
| crc_done | Input | Current CRC calculation completed |
| crc_init | Output | Initialize CRC for new frame |
| crc_en | Output | Enable CRC calculation |

#### TX Top Level

> [!Note]
> TODO: complete rest of module ports

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| r_ready | Input | Arbiter can accept the read request |
| r_done | Input | One-core-cycle pulse indicating read completion and valid r_data |
| r_data\[31:0\] | Input | Returned memory word, captured when r_done is high |
| r_frame\[FRAME_NUM_W-1:0\] | Output | Frame number to read from |
| r_addr\[SRAM_ADDR_W-1:0\] | Output | Word offset within the frame |
| r_valid | Output | Read request valid; held until accepted with r_ready |

#### TX PHY Interface

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock used by the interface and rising-edge detector |
| n_rst | Input | Async active low reset |
| tx_clk | Input | MII clock, synchronous to clk|
| phy_byte\[7:0\] | Input | Byte obtained from PHY to be transmitted |
| phy_valid | Input | Input from transmission controller indicating transmission pulse |
| phy_last | Input | Indicates the last byte is transmitting from transmission controller |
| phy_ready | Output | Signal that PHY can take and transmit another byte |
| phy_frame_done | Output | Signal to indicate the frame is complete |
| tx_underrun | Output | Signal to indicate the PHY ran out of bytes |
| txd\[3:0\] | Output | 4 bit nibble to PHY |
| tx_er | Output | Unused signal: error testing |
| tx_en | Output | Signal indicates PHY is transmitting |

#### TX Read Controller

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| fifo_empty | Input | Communication that FIFO storage is empty |
| fifo_frame\[FRAME_NUM_W-1:0\] | Input | FIFO frame contents |
| fifo_length\[FRAME_LEN_W-1:0\] | Input | FIFO frame length descriptor |
| fifo_pop | Output | Signal to move FIFO pointer |
| r_ready | Input | Arbiter can accept the read request |
| r_done | Input | One-core-cycle pulse indicating read completion and valid r_data |
| r_data\[31:0\] | Input | Returned memory word, captured when r_done is high |
| r_frame\[FRAME_NUM_W-1:0\] | Output | Frame number to read from |
| r_addr\[SRAM_ADDR_W-1:0\] | Output | Word offset within the frame |
| r_valid | Output | Read request valid; held until accepted with r_ready |
| tx_byte\[7:0\] | Output | Byte to be processed by transmission controller |
| tx_valid | Output | Indicates the TX is retrieving words |
| tx_ready | Input | Indicates that TX is ready to receive words from memory |

#### TX FIFO

#### CRC

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| init | Input | Initialize CRC for new frame |
| en | Input | Enable CRC for calculation |
| data_i\[7:0\] | Input | Input byte of data |
| done | Output | Active high pulse indicating CRC calculation complete |
| crc_o\[31:0\] | Output | Current CRC output |

#### Rising Edge Detector

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| in | Input | Serial input |
| det | Output | Registered active high signal for rising edge detected |

#### Flex Counter

| Parmeter Name | Bounds | Description |
| ------------- | ------ | ----------- |
| Size | Any, default `8` | Width of the counter register |

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| clear | Input | Sync active high clear signal, highest priority |
| count_enable | Input | Sync active high enable counting signal |
| rollover_val\[SIZE-1:0\] | Input | Value to rollover counter back to 1 |
| count_out\[SIZE-1:0\] | Output | Counter value |
| rollover_flag | Output | Active high pulse for rollover |

### References

* [Ethernet frame Wikipedia](https://en.wikipedia.org/wiki/Ethernet_frame)
* [Valid Ready Inspiration](https://vhdlwhiz.com/how-the-axi-style-ready-valid-handshake-works/)
* PDF styling, exported using pandoc and Weasyprint, using [lostatc/markdown.css](https://github.com/lostatc/markdown.css) under MIT licence
* Import package location reference, [verificationacademy](https://verificationacademy.com/forums/t/where-is-the-right-place-to-import-a-package-content-local-or-not/42434/5)
* Verilog Single Port RAM, [ChipVerify](https://chipverify.com/verilog/verilog-single-port-ram)
* SystemVerilog Queue, [ChipVerify](https://chipverify.com/systemverilog/systemverilog-queue)
* Verilog Delay Control, [ChipVerify](https://chipverify.com/verilog/verilog-delay-control)
* SystemVerilog Forever Loop, [ChipVerify](https://chipverify.com/systemverilog/systemverilog-forever-loop)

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

At the arbiter interface, RX writes use `rx_valid` and `rx_ready`. TX reads use `tx_valid`, `tx_ready`, and `tx_done`. These connect to `w_valid`/`w_ready` on `rx_top` and `r_valid`/`r_ready`/`r_done` on `tx_top`. All signals use the core clock.

- RX/TX asserts valid when a request is available, without waiting for ready. While valid is high and ready is low, valid and the request's address, frame number, and write data must remain stable.
- A request is accepted on a rising core-clock edge with valid and ready both high. After acceptance, the requester may release or replace its request fields.
- The arbiter independently selects one TX read per SRAM frame bank, allowing reads to different banks in parallel. RX writes target their allocated banks. Each bank is owned by at most one RX writer.
- Each accepted read produces a completion for its requesting TX in the following core cycle. `tx_data` is valid alongside `tx_done` at the arbiter, these connect to `r_data` and `r_done` on `tx_top`.

## RX Operation

The RX is responsible for receiving inputs from the Ethernet PHY in the form of MII/RMII and packaging the Ethernet frame for routing.

The RX consists of a couple submodules: `rx_phy_interface`, `rx_controller`, and `crc`.

- `rx_phy_interface` receives the MII/RMII inputs and assembles the input data into a byte for the `rx_controller` and `crc`. It also handles frame detection by searching the input nibbles for the preamble and SFD bytes (7 bytes of 0x55 for preamble and 0xD5 for SFD).
- `rx_controller` is responsible for interfacing with the switch and keeping track of the current Ethernet frame. It handles frame allocation, memory accesses, and extracting key information like source MAC address.
- `crc` is responsible for calculating the CRC of the incoming Ethernet frame from header to FCS (Correct CRC residual should be `0x2144DF1C`).

The `rx_phy_interface` relies on a rising edge detector to generate an enable signal from `clk` and `rx_clk`. This means that if `clk` and `rx_clk` are synchronous, it will take minimal 2 `clk` cycles for combinational logic to be registered (1 cycle for enable signal `rx_tick` to be registered and 1 cycle for combinational logic to be registered).

## TX Operation

The TX is responsible for obtaining frames stored in the shared memory, packaging them for transmitting, and sending them to the PHY through MII/RMII.

The TX contains several submodules: `tx_phy_interface`, `tx_transmission_controller`, `tx_read_controller`, `tx_fifo` and `crc`.

- `tx_phy_interface` receives bytes from the tx_transmission_controller and serializes them into MII/RMII output signals synchronized to the PHY transmission clock.
- `tx_transmission_controller` manages Ethernet frame transmission, including generating the preamble (7 bytes of 0x55), SFD (0xD5), padding if necessary, and regenerated FCS. It also enforces the 96-bit interframe gap and reports transmission completion to the router.
- `tx_read_controller` retrieves 32-bit frame data from shared memory through the arbiter, buffers the returned words, and converts them into an 8-bit byte stream for the tx_transmission_controller. It excludes the stored four-byte FCS.
- `tx_fifo` stores frame descriptors containing the frame number and length received from the router, allowing frames to be queued while the transmitter is busy.
- `crc` is identical to the crc module utilized in RX operation. 

## Appendix

### Parameters

Top level paramters for synthesis-time design parametrization

| Parameter Name | Bounds | Description |
| --------- | --------- | ----------- |
| PORT_NO | `[3, 16]`, default `4` | Number of full-duplex ports. Size of the outer packed dimension on per-port interfaces |
| PORT_NO_W | `$clog2(PORT_NO)` | Width in bits of a port index |
| FRAME_LEN | `[1518, 9000]`, default `1518` | Maximum size of a single frame in bytes |
| FRAME_LEN_W | `$clog2(FRAME_LEN + 1)` | Width in bits of a frame length in bytes |
| MAC_W | `48` | MAC address width in bits |
| FRAME_MIN_LEN | `64` | Minimum size of a singe frame in bytes |
| FIFO_DEPTH | default `4` | Number of descriptors in each TX FIFO |
| TABLE_SIZE | default `4` | Number of entries in address table |
| MAC_MAX_CNT | default `1000` | Max value for address table age out counter |
| MAC_ROLLOVER | default `1000` | Rollover value for counter tick to decrement counter value |
| MAC_ROLLOVER_W | `$clog2(MAC_ROLLOVER + 1)` | Width in bits of the MAC age-out tick counter |
| SRAM_NUM | `[4, 32]`, default `4` | Number of SRAM frames |
| SRAM_NUM_W | `$clog2(SRAM_NUM)` | Width in bits of a frame index |
| SRAM_DEPTH | `(FRAME_LEN / 4) + 1` | Size of SRAM to hold `FRAME_LEN` |
| SRAM_ADDR_W | `$clog2(SRAM_DEPTH)` | Width in bits of a word address within a frame |
| CRC_POLY | `0xEDB88320` | Bit reflected of IEEE 802.3 CRC polynomial `0x04C11DB7` |
| CRC_RESIDUAL | `0x2144DF1C` | Expected CRC output including FCS |

### Module Definitions

#### Switch Top Level (`switch_top`)

> [!NOTE]
> Packed dimensions appear before the signal name. For example, \[N-1:0\]\[B-1:0\] a has N elements of B bits, totaling N * B bits.

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core Clock |
| n_rst | Input | Async active low reset |
| \[PORT_NO-1:0\] rx_clk | Input | \[RX\] A clock input from every port MII for RX |
| \[PORT_NO-1:0\]\[3:0\] rxd | Input | \[RX\] Recieved frame data, packet msb = lsb (rcv order) |
| \[PORT_NO-1:0\] rx_er | Input | \[RX\] Recieving packet invalidation requests |
| \[PORT_NO-1:0\] rx_dv | Input | \[RX\] Recieving packet data valid |
| \[PORT_NO-1:0\] tx_clk | Input | \[TX\] A clock input per port MII for TX (eg when the PHY expects data) |
| \[PORT_NO-1:0\]\[3:0\] txd | Output | \[TX\] Data to send as part of the packet |
| \[PORT_NO-1:0\] tx_er | Output | \[TX\] PHY purposeful invalidation signal |
| \[PORT_NO-1:0\] tx_en | Output | \[TX\] Start TX transaction |
| \[SRAM_NUM-1:0\]\[31:0\] sram_r_data | Input | \[SRAM\] Read data from each frame of SRAM to the arbiter |
| \[SRAM_NUM-1:0\] sram_w_enable | Output | \[SRAM\] Write enable for each frame of SRAM |
| \[SRAM_NUM-1:0\] sram_r_enable | Output | \[SRAM\] Read enable for each frame of SRAM |
| \[SRAM_NUM-1:0\]\[SRAM_ADDR_W-1:0\] sram_w_addr | Output | \[SRAM\] Word offset within each frame of SRAM for writes |
| \[SRAM_NUM-1:0\]\[SRAM_ADDR_W-1:0\] sram_r_addr | Output | \[SRAM\] Word offset within each frame of SRAM for reads |
| \[SRAM_NUM-1:0\]\[31:0\] sram_w_data | Output | \[SRAM\] Write data from the arbiter to each frame of SRAM |

#### Core Top Level (`core_top`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| \[PORT_NO-1:0\] alloc | Input | Allocation request from RX controllers |
| \[PORT_NO-1:0\] alloc_ready | Output | Allocator can accept the allocate request |
| \[PORT_NO-1:0\] alloc_done | Output | Allocation complete, does not guarantee success |
| \[PORT_NO-1:0\] alloc_er | Output | Allocation failed, valid when alloc_done is high |
| \[PORT_NO-1:0\]\[SRAM_NUM_W-1:0\] alloc_frame_num | Output | Allocated frame number |
| \[PORT_NO-1:0\] frame_done | Input | Frame validation complete, does not guarantee success |
| \[PORT_NO-1:0\] frame_er | Input | Frame validation failed, valid when frame_done is high |
| \[PORT_NO-1:0\]\[SRAM_NUM_W-1:0\] rx_frame_num | Input | Allocated frame index, when frame is done |
| \[PORT_NO-1:0\]\[FRAME_LEN_W-1:0\] frame_len | Input | Frame length excluding preamble and SFD, when frame is done |
| \[PORT_NO-1:0\]\[MAC_W-1:0\] src_mac | Input | Metadata for MAC learning |
| \[PORT_NO-1:0\]\[MAC_W-1:0\] dst_mac | Input | Metadata for MAC LUT and router |
| \[PORT_NO-1:0\]\[SRAM_NUM_W-1:0\] done_frame_num | Input | Allocated frame index, when frame is done |
| \[PORT_NO-1:0\] tx_done | Input | Frame tx complete (everything handed off to phy) |
| \[PORT_NO-1:0\] fifo_full | Input | The TX's send fifo is full, and it can not take any more reqs, this should not happen |
| \[PORT_NO-1:0\] write_fifo | Output | Write to TX's fifo |
| \[PORT_NO-1:0\]\[FRAME_LEN_W-1:0\] write_frame_len | Output | Frame length in memory, excluding preamble and SFD |
| \[PORT_NO-1:0\]\[SRAM_NUM_W-1:0\] write_frame_num | Output | Frame index to read frame from |

#### Allocator (`allocator`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| en | Input | Allocate one free frame |
| \[PORT_NO-1:0\]\[SRAM_NUM_W:0\] inv | Input | Per-RX invalidation: bits \[SRAM_NUM_W:1\] hold the frame index. Bit \[0\] requests invalidation |
| \[SRAM_NUM-1:0\] dealloc_k | Input | Per-frame deallocation requests from the router |
| alloc_done | Output | Allocation request processed. Success is indicated by low alloc_err |
| alloc_err | Output | Allocation failed because no free frame is available |
| \[SRAM_NUM_W-1:0\] alloc_frame | Output | Allocated frame index, valid when alloc_done is high and alloc_err is low |

#### Router (`router`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| cache_done | Input | MAC table completion input. Currently unused by the router logic |
| cache_hit | Input | Destination MAC was found in the address table |
| \[PORT_NO_W-1:0\] dest_port | Input | Destination port selected by the address table on a hit |
| \[PORT_NO_W:0\] grant | Input | Selected RX: bits \[PORT_NO_W:1\] hold the source port index. Bit \[0\] indicates a valid grant |
| \[SRAM_NUM_W-1:0\] rx_frame_num | Input | Frame index from the selected RX |
| \[FRAME_LEN_W-1:0\] frame_len | Input | Stored length of the selected frame in bytes |
| \[PORT_NO-1:0\]\[SRAM_NUM_W-1:0\] done_frame_num | Input | Completed frame index for each TX, valid with tx_done |
| \[PORT_NO-1:0\] tx_done | Input | Per-TX frame completion indication |
| \[PORT_NO-1:0\] fifo_full | Input | Per-TX descriptor FIFO full indication |
| \[PORT_NO-1:0\] write_fifo | Output | Per-TX descriptor enqueue request |
| \[PORT_NO-1:0\]\[SRAM_NUM_W-1:0\] write_frame_num | Output | Frame index to enqueue for each TX |
| \[PORT_NO-1:0\]\[FRAME_LEN_W-1:0\] write_frame_len | Output | Stored frame length to enqueue for each TX |
| \[SRAM_NUM-1:0\] dealloc_k | Output | Per-frame deallocation request when no TX needs the frame |

#### Arbiter (`arbiter`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| \[SRAM_NUM-1:0\] r_enable | Output | SRAM read request |
| \[SRAM_NUM-1:0\] w_enable | Output | SRAM write request |
| \[SRAM_NUM-1:0\]\[31:0\] w_data | Output | SRAM write to data |
| \[SRAM_NUM-1:0\]\[31:0\] r_data | Input | SRAM read from data |
| \[SRAM_NUM-1:0\]\[SRAM_ADDR_W-1:0\] w_addr | Output | Write word address within each SRAM frame bank |
| \[SRAM_NUM-1:0\]\[SRAM_ADDR_W-1:0\] r_addr | Output | Read word address within each SRAM frame bank |
| \[PORT_NO-1:0\]\[SRAM_ADDR_W-1:0\] rx_addr | Input | Word offset within a frame for write transaction |
| \[PORT_NO-1:0\]\[31:0\] rx_data | Input | 32 bit data assembled from 4 rx_bytes |
| \[PORT_NO-1:0\]\[SRAM_NUM_W-1:0\] rx_frame | Input | Frame number to write to |
| \[PORT_NO-1:0\] rx_valid | Input | Write request valid. Held until accepted with rx_ready |
| \[PORT_NO-1:0\] rx_ready | Output | Arbiter can accept this port's write request |
| \[PORT_NO-1:0\]\[SRAM_ADDR_W-1:0\] tx_addr | Input | Word offset within a frame for read |
| \[PORT_NO-1:0\]\[SRAM_NUM_W-1:0\] tx_frame | Input | Frame number to read from |
| \[PORT_NO-1:0\] tx_valid | Input | Read request valid. Held until accepted with tx_ready |
| \[PORT_NO-1:0\] tx_ready | Output | Arbiter can accept this port's read request |
| \[PORT_NO-1:0\] tx_done | Output | One-core-cycle pulse indicating read completion and valid tx_data |
| \[PORT_NO-1:0\]\[31:0\] tx_data | Output | Returned memory word, valid with tx_done |

#### Memory (`sram`)

Simple dual port SRAM model (equivalent to FFRAM). A word is 32 bits, or 4 bytes.

<!--Read and write requests can be done at the same time, provided they are not to the same address. If they are to the same address, RAW will NOT be handled (read will get stale value). In practice, this should not happen.-->

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| w_enable | Input | Active high write enable signal |
| r_enable | Input | Active high read enable signal |
| \[SRAM_ADDR_W-1:0\] w_addr | Input | Write address |
| \[SRAM_ADDR_W-1:0\] r_addr | Input | Read address |
| \[31:0\] w_data | Input | Write data |
| \[31:0\] r_data | Output | Read data |

#### MAC Address Table (`address_table`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low rest |
| req_valid | Input | Valid MAC table request for learning and searching from RX |
| \[PORT_NO_W-1:0\] src_port | Input | Source port number to be learned/updated |
| \[47:0\] src_mac | Input | Source MAC address to be learned/updated |
| \[47:0\] dst_mac | Input | Destination MAC address to be searched in MAC table for port number |
| req_done | Output | MAC table request done |
| dst_hit | Output | Successful MAC table hit for `dst_mac` |
| \[PORT_NO_W-1:0\] dst_port | Output | Destination port number |

#### RX Top Level (`rx_top`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| rx_clk | Input | MII clock, synchronous to clk |
| \[3:0\] rxd | Input | 4 bit nibble from PHY |
| rx_er | Input | Error signal from PHY |
| rx_dv | Input | Active high signal indicating rxd data valid |
| w_ready | Input | Arbiter can accept the write request |
| \[SRAM_NUM_W-1:0\] w_frame | Output | Frame number to write to |
| \[SRAM_ADDR_W-1:0\] w_addr | Output | Word offset within a frame for write transaction |
| \[31:0\] w_data | Output | 32 bit data assembled from 4 rx_bytes |
| w_valid | Output | Write request valid. Held until accepted with w_ready |
| alloc_ready | Input | Allocator can accept the allocate request |
| alloc_done | Input | Allocation complete, does not guarantee success |
| alloc_er | Input | Allocation failed, valid when alloc_done is high |
| \[SRAM_NUM_W-1:0\] alloc_frame_num | Input | Allocated frame number |
| alloc_valid | Output | Allocate request valid. Held until accepted with alloc_ready |
| frame_done | Output | Frame validation complete, does not guarantee success |
| frame_er | Output | Frame validation failed, valid when frame_done is high |
| \[SRAM_NUM_W-1:0\] frame_num | Output | Allocated frame index |
| \[FRAME_LEN_W-1:0\] frame_len | Output | Frame length excluding preamble and SFD |
| \[47:0\] src_mac | Output | Metadata for MAC learning |
| \[47:0\] dst_mac | Output | Metadata for MAC LUT and router |

#### RX PHY Interface (`rx_phy_interface`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock used by the interface and rising-edge detector |
| n_rst | Input | Async active low reset |
| rx_clk | Input | MII clock, synchronous to clk |
| \[3:0\] rxd | Input | 4 bit nibble from PHY |
| rx_er | Input | Error signal from PHY |
| rx_dv | Input | Active high signal indicating rxd data valid |
| \[7:0\] rx_byte | Output | Assmebled byte from rxd starting after preamble and SFD |
| byte_valid | Output | Indicates new valid byte in rx_byte |
| frame_start | Output | Indicates SFD detected for new frame |
| frame_end | Output | Indicates end of frame when rx_dv goes low |
| phy_er | Output | Latched rx_er to indicate PHY errors |

#### RX MAC Controller (`rx_controller`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| \[7:0\] rx_byte | Input | Assembled byte from rxd starting after preabmle and SFD |
| byte_valid | Input | Indicates new valid byte in rx_byte |
| frame_start | Input | Indicates SFD detected for new frame |
| frame_end | Input | Indicates end of frame when rx_dv goes low |
| phy_er | Input | Latched rx_er to indicate PHY errors |
| w_ready | Input | Arbiter can accept the write request |
| \[SRAM_NUM_W-1:0\] w_frame | Output | Frame number to write to |
| \[SRAM_ADDR_W-1:0\] w_addr | Output | Word offset within a frame for write transaction |
| \[31:0\] w_data | Output | 32 bit data assembled from 4 rx_bytes |
| w_valid | Output | Write request valid. Held until accepted with w_ready |
| alloc_ready | Input | Allocator can accept the allocate request |
| alloc_done | Input | Allocation complete, does not guarantee success |
| alloc_er | Input | Allocation failed, valid when alloc_done is high |
| \[SRAM_NUM_W-1:0\] alloc_frame_num | Input | Allocated frame number |
| alloc_valid | Output | Allocate request valid. Held until accepted with alloc_ready |
| frame_done | Output | Frame validation complete, does not guarantee success |
| frame_er | Output | Frame validation failed, valid when frame_done is high |
| \[SRAM_NUM_W-1:0\] frame_num | Output | Allocated frame index |
| \[FRAME_LEN_W-1:0\] frame_len | Output | Frame length excluding preamble and SFD |
| \[47:0\] src_mac | Output | Metadata for MAC learning |
| \[47:0\] dst_mac | Output | Metadata for MAC LUT and router |
| \[31:0\] crc_i | Input | Current CRC output |
| crc_done | Input | Current CRC calculation completed |
| crc_init | Output | Initialize CRC for new frame |
| crc_en | Output | Enable CRC calculation |

#### TX Top Level (`tx_top`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| tx_clk | Input | MII transmit clock from PHY, treated as synchronous to clk |
| \[3:0\] txd | Output | 4-bit transmit nibble to PHY |
| tx_en | Output | Transmit enable to PHY |
| tx_er | Output | PHY transmit error output. Tied low in the current implementation |
| write_fifo | Input | Enqueue a frame descriptor from the router when the FIFO is not full |
| \[SRAM_NUM_W-1:0\] write_frame_num | Input | Frame index to enqueue |
| \[FRAME_LEN_W-1:0\] write_frame_len | Input | Stored frame length in bytes, including FCS and excluding preamble and SFD |
| fifo_full | Output | Descriptor FIFO is full |
| r_valid | Output | Read request valid. Held until accepted with r_ready |
| r_ready | Input | Arbiter can accept the read request |
| r_done | Input | One-core-cycle pulse indicating read completion and valid r_data |
| \[SRAM_NUM_W-1:0\] r_frame | Output | Frame number to read from |
| \[SRAM_ADDR_W-1:0\] r_addr | Output | Word offset within the frame |
| \[31:0\] r_data | Input | Returned memory word, captured when r_done is high |
| tx_done | Output | Frame transmission finished or aborted. Releases the frame for this TX |
| \[SRAM_NUM_W-1:0\] tx_done_frame | Output | Frame index associated with tx_done |

#### TX PHY Interface (`tx_phy_interface`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock used by the interface and rising-edge detector |
| n_rst | Input | Async active low reset |
| tx_clk | Input | MII clock, synchronous to clk |
| \[7:0\] phy_byte | Input | Byte obtained from PHY to be transmitted |
| phy_valid | Input | Input from transmission controller indicating transmission pulse |
| phy_last | Input | Indicates the last byte is transmitting from transmission controller |
| phy_ready | Output | Signal that PHY can take and transmit another byte |
| phy_frame_done | Output | Signal to indicate the frame is complete |
| tx_underrun | Output | Signal to indicate the PHY ran out of bytes |
| \[3:0\] txd | Output | 4 bit nibble to PHY |
| tx_er | Output | Unused signal: error testing |
| tx_en | Output | Signal indicates PHY is transmitting |

#### TX Read Controller (`tx_read_controller`)

| Parameter Name | Default | Description |
| --------- | --------- | ----------- |
| FRAME_W | `SRAM_NUM_W` | Frame index width |
| LEN_W | `FRAME_LEN_W` | Stored frame length width |
| ADDR_W | `SRAM_ADDR_W` | Word address width within a frame |

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| fifo_empty | Input | Communication that FIFO storage is empty |
| \[FRAME_W-1:0\] fifo_frame | Input | FIFO frame contents |
| \[LEN_W-1:0\] fifo_length | Input | FIFO frame length descriptor |
| fifo_pop | Output | Signal to move FIFO pointer |
| r_ready | Input | Arbiter can accept the read request |
| r_done | Input | One-core-cycle pulse indicating read completion and valid r_data |
| \[31:0\] r_data | Input | Returned memory word, captured when r_done is high |
| \[FRAME_W-1:0\] r_frame | Output | Frame number to read from |
| \[ADDR_W-1:0\] r_addr | Output | Word offset within the frame |
| r_valid | Output | Read request valid. Held until accepted with r_ready |
| \[7:0\] tx_byte | Output | Byte to be processed by transmission controller |
| tx_valid | Output | Indicates the TX is retrieving words |
| tx_ready | Input | Indicates that TX is ready to receive words from memory |
| frame_start | Output | Pulse indicating a new frame descriptor has been loaded |
| frame_data_done | Output | Pulse after the last stored data byte, excluding FCS, is accepted |
| \[FRAME_W-1:0\] frame_num | Output | Current frame index sent to the transmission controller |
| tx_frame_complete | Input | Transmission controller has completed the frame and interframe gap |

#### TX Transmission Controller (`tx_transmission_controller`)

| Parameter Name | Default | Description |
| --------- | --------- | ----------- |
| FRAME_W | `SRAM_NUM_W` | Frame index width |

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| frame_start | Input | Read controller has loaded a new frame descriptor |
| \[FRAME_W-1:0\] frame_num | Input | Frame index associated with frame_start |
| \[7:0\] tx_byte | Input | Frame data byte from the read controller, excluding the stored FCS |
| tx_valid | Input | Read controller presents a valid tx_byte |
| tx_ready | Output | Controller can accept tx_byte |
| frame_data_done | Input | Read controller has handed off the final frame data byte |
| tx_frame_complete | Output | Frame processing and interframe gap are complete. Read controller may advance |
| crc_init | Output | Initialize CRC for the new frame |
| crc_en | Output | Enable CRC calculation for an accepted data byte |
| \[7:0\] crc_data_i | Output | Data byte supplied to the CRC module |
| crc_done | Input | CRC calculation for the current byte is complete |
| \[31:0\] crc_out | Input | Calculated CRC used to generate the transmitted FCS |
| \[7:0\] phy_byte | Output | Byte supplied to the PHY interface, including preamble, SFD, data, and FCS |
| phy_valid | Output | phy_byte is valid |
| phy_last | Output | phy_byte is the final FCS byte |
| phy_ready | Input | PHY interface can accept phy_byte |
| phy_frame_done | Input | PHY interface has finished transmitting the frame |
| tx_underrun | Input | PHY interface aborted the frame because no next byte was available |
| tx_done | Output | Frame transmission finished or aborted. Releases the frame for this TX |
| \[FRAME_W-1:0\] tx_done_frame | Output | Frame index associated with tx_done |

#### TX FIFO (`tx_fifo`)

| Parameter Name | Default | Description |
| --------- | --------- | ----------- |
| DEPTH | `FIFO_DEPTH` | Number of queued frame descriptors |
| FRAME_W | `SRAM_NUM_W` | Frame index width |
| LEN_W | `FRAME_LEN_W` | Stored frame length width |

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| push | Input | Enqueue frame_in and length_in when not full |
| pop | Input | Remove the oldest descriptor when not empty |
| \[FRAME_W-1:0\] frame_in | Input | Frame index to enqueue |
| \[LEN_W-1:0\] length_in | Input | Stored frame length in bytes to enqueue |
| \[FRAME_W-1:0\] frame_out | Output | Oldest queued frame index, valid when not empty |
| \[LEN_W-1:0\] length_out | Output | Oldest queued frame length, valid when not empty |
| full | Output | FIFO cannot accept another descriptor |
| empty | Output | FIFO contains no descriptors |

#### CRC (`crc`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| init | Input | Initialize CRC for new frame |
| en | Input | Enable CRC for calculation |
| \[7:0\] data_i | Input | Input byte of data |
| done | Output | Active high pulse indicating CRC calculation complete |
| \[31:0\] crc_o | Output | Current CRC output |

#### Rising Edge Detector (`rising_edge_det`)

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| in | Input | Serial input |
| det | Output | Registered active high signal for rising edge detected |

#### Generic Arbitration (`generic_arbitration`)

| Parameter Name | Default | Description |
| --------- | --------- | ----------- |
| N | `4` | Number of requesters |
| DO_NOT_RESERVE | `1'b0` | When 1, a served requester must lower its request before it can be granted again |

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| \[N-1:0\] requests | Input | One request bit per requester |
| grant_valid | Output | An eligible request has been selected |
| \[N-1:0\] grant | Output | One-hot selected requester. Meaningful only when grant_valid is high |
| \[SN-1:0\] grant_id | Output | Index of the selected requester. Meaningful only when grant_valid is high |

#### Flex Counter (`flex_counter`)

| Parameter Name | Bounds | Description |
| ------------- | ------ | ----------- |
| SIZE | Any, default `8` | Width of the counter register |

| Port Name | Direction | Description |
| --------- | --------- | ----------- |
| clk | Input | Core clock |
| n_rst | Input | Async active low reset |
| clear | Input | Sync active high clear signal, highest priority |
| count_enable | Input | Sync active high enable counting signal |
| \[SIZE-1:0\] rollover_val | Input | Value to rollover counter back to 1 |
| \[SIZE-1:0\] count_out | Output | Counter value |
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

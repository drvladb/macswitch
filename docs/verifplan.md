# Verification Plan
<!--## Template
| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| a | b | c | d | e | -->

## Top

All top level tests should be parametrizable to correspond to the parameters of `switch_top`. Due to resynthesis time, it is likely only one varient of the `switch_top` tb will shown during the CDL.

For "Criteria Number" at the top level, only directly relevant criteria is menitioned. Indirect critera may also be tested, but its exact functionality won't be verified directly. 

### Basic (will be demoed at CDL)

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `switch_top` | POR (Power-On Reset), Idle | 1 | Clocks at set speeds | Idle outputs, no metastability inside the design |
| `switch_top` | At speed switching* | 2, 3.1 | Max speed packets to one port, at speed, with prepopulated MAC table | Packets come out of the prepopulated port, at speed (equivalent to the input speed) | 
| `switch_top` | At size switching | 2, 3.3 | Packets to one port, at min and max size, with prepopulated MAC table | Packets come out of the prepopulated port, with correct size | 
| `switch_top` | At speed flood switching* | 2, 3.2, 4.1 | Max speed packets to one port, at speed | Packets flood, at speed (equivalent to the input speed) | 
| `switch_top` | MAC Invalidation (Top Level)* | 4.1, 4.2 | Enough packets to trigger evicion / enough time to run out the timer | MAC table state is valid |
| `switch_top` | System MAC Learning/"2-way exchange"* | 3.1, 4.1 | Packets to two ports | Initial packets flood, subsequent packets are directed as appropriate, MAC table populated with 2 entries. |
| `switch_top` | "n-way exchange"* | 3, 5 | Packets to n ports, each direct at another port (at random) | Initial packets flood, subsequent packets are directed as appropriate, MAC table populated with n (`n < MAX_ENTRIES`) entries. |
| `switch_top` | "excess n-way exchange"* | 5, 9.4 | Packets to n ports, each direct at another port (at random), in such a way that the memory fills up (e.g. max size, min size, min size). Prepopulated MAC table | Packets are directed as appropriate, excess packets are dropped, MAC table populated with ~n entries. |
| `switch_top` | Invalid Packets (Top Level) | 9.1, 9.2, 9.3? | Invalid Packet Stream (FCS, frame len, formatting violation, etc.) | No outputs, packets dropped. |

A * indicates that the test is also applicable at the `core_top` level.

### Advanced 

May be, but likely won't be, demoed at CDL if there is sufficient simulation and real time.

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `switch_top` | long "n-way exchange" | 3, 5 | Packets to n ports, each direct at another port (at random), for a prolonged period of time | Initial packets flood, subsequent packets are directed as appropriate, MAC table populated with n (`n < MAX_ENTRIES`) entries. Lifetime statistics about packet drop counts, % transmission, etc. |
| `switch_top` | long "excess n-way exchange" | 5, 9.4 | Packets to n ports, each direct at another port (at random), in such a way that the memory fills up (e.g. max size, min size, min size). For a longer priod of time. | Initial packets flood, subsequent packets are directed as appropriate, excess packets are dropped. MAC table populated with ~n entries. Lifetime statistics about drop counts, % transmission, etc. |
| `switch_top` | Real world exchange | * | Capture of real frames on an unmanaged switch | Correct switching outputs |

### Comparison / Extra

Will be done if time permits. The goal is to compare a cut through and store and forward switch, as well as gather statistics about real throughput, etc.

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `switch_top` | Synthetic Task Comparison | N/A | Synthetic data to cut through vs our implementation | Latency, throughput, drop %, etc. |

## Core Modules

### Core Top

Core top follows a lot the tests at the top level, with simulated TX/RX devices. To avoid duplication, they are not listed here again, and are marked with a * in the top level table.

### Router

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `router` | Known MAC routing | 3.1 | Test vector based routing with simulated MAC LUT | Correct rounting based on simulated LUT |
| `router` | Unknown MAC routing | 3.2 | Random mac with empty LUT | Flooding |
| `router` | Deallocation | 3.1, 5 | Done singals from TX | Deallocation signals from the router for the frame in question | 

### Allocator

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `allocator` | Allocation | 5 | Allocation signal, empty buffer | Frame allocated successfully | 
| `allocator` | Allocation up to full | 5 | Allocation signal x frame size, empty buffer | Buffer full | 
| `allocator` | Allocation, full | 5 | Allocation signal, full buffer | Error | 
| `allocator` | Deallocation | 5 | Deallocation signal | Frame deallocated successfully, cleared from buffer, new frame takes its place | 

### Memory Aribiter

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `aribter` | Random Arbitration | 5 | Random, configurable to number of requests at a time, to random addresses, with real memory populated with test values | Valid data with valid handshake for each request, timings for each request depending on load | 

### MAC Table

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `mac_table` | MAC Learning | 4.1 | Sequences of source MAC addresses to be learned and destination MAC addresses to be searched | MAC table should output a hit for known destination MAC addresses |
| `mac_table` | MAC Eviction | 4.2 | Enough MAC addresses to trigger eviction, or enough time | The table now misses on correctly evicated MACs |

## RX Modules

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `rx_phy_interface` | SOF Detection | 8 | Correct sequence of preabmle and SFD bytes | `frame_start` pulsed high when SFD byte is detected |
| `rx_phy_interface` | EOF Detection | 8 | Sequence of Ethernet frame bytes | `frame_end` pulsed high when `rx_dv` pulls low |
| `rx_controller` | Invalid FCS | 9.1 | Ethernet frame without valid and invalid FCS | `frame_er` should be high if the CRC residual does not match |
| `rx_controller` | Invalid Frame Length | 9.2 | Ethernet frame with varying lengths | `frame_er` should be high for frame lengths less than 64 and more than 1518 bytes |
| `rx_controller` | PHY Error | 9.3 | Ethernet frame with and without `phy_er` | `frame_er` should be high if `phy_er` is high |
| `rx_controller` | Memory Arbitration | 9.4 | RX memory transactions | `frame_er` should be high if outgoing memory request could not be fullfilled before next one |
| `rx_controller` | Memory Handshake | 7 | RX memory transaction requests | Request should only be fulfilled when both `valid` and `ready` are high |
| `rx_controller` | Allocation Handshake | 7 | RX allocation requests | Allocation should only be fulfilled when both `valid` and `ready` are high |

## TX Modules

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `tx_fifo` | FIFO Push/Pop | 10, 13 | Sequence of frame descriptors with varying frame numbers and lengths, with push and pop requests | Descriptors are output in FIFO order, with correct frame numbers and lengths |
| `tx_fifo` | FIFO Full/Empty | 10, 13 | Push descriptors until FIFO is full, attempt additional pushes, then pop until empty | `full` and `empty` asserted correctly; no accepted descriptors are lost or overwritten |
| `tx_read_controller` | Memory Read Handshaking | 5, 13 | Frame descriptor and memory reads with varying `r_ready` and `r_done` delays | `r_valid`, `r_frame`, and `r_addr` remain stable until acceptance; returned words are captured only when `r_done` is asserted |
| `tx_read_controller` | Frame Data Retrieval | 11, 13 | Frames stored across multiple 32-bit memory words, including partial final words | Correct sequence of 8-bit bytes output, excluding the original four-byte FCS |
| `tx_read_controller` | Buffering and Backpressure | 11, 13 | Continuous memory responses with varying `tx_ready`, including periods where TX cannot accept bytes | Bytes remain stable while stalled; no bytes are duplicated, skipped, or reordered; buffer occupancy remains valid |
| `tx_controller` | Preamble and SFD Generation | 11 | Valid frame descriptor and frame data | Seven `0x55` preamble bytes followed by one `0xD5` SFD before frame data |
| `tx_controller` | Frame Construction and FCS | 11 | Frame data of varying lengths with known expected CRC values | Correct frame data, padding if required, and regenerated four-byte FCS; original stored FCS is not retransmitted |
| `tx_controller` | Interframe Gap | 12 | Multiple consecutive queued frames | At least 96 bit-times between the end of one frame and the start of the next |
| `tx_controller` | Transmission Handshaking and Completion | 10, 13 | Consecutive frames with varying Read Controller and PHY Interface readiness | Data accepted only during valid/ready handshakes; `tx_done` asserted once per completed frame with the correct frame number |
| `tx_phy_interface` | MII Byte Serialization | 11 | Known 8-bit byte sequences with `phy_valid` and `tx_clk` | Correct 4-bit MII output with lower nibble transmitted first; `tx_en` asserted during transmission |
| `tx_phy_interface` | Clock Rate and Continuous Transmission | 1, 2, 11 | Continuous byte stream at 2.5 MHz and 25 MHz MII clock rates | Correct 10/100 Mbps output timing without duplicated, skipped, or corrupted nibbles |
| `tx_phy_interface` | Byte Handshaking | 13 | Bytes supplied with varying valid conditions and PHY transmission activity | `phy_ready` and byte-completion signals correctly indicate byte acceptance and transmission progress |

## Helper Modules

### CRC

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `crc` | CRC-32 Correctness | 9.1, 11 | Known byte sequences, including standard CRC test vectors and complete Ethernet frames | Correct CRC-32 result using reflected polynomial `0xEDB88320`, initial value `0xFFFFFFFF`, and final bitwise inversion |
| `crc` | Pipelined CRC Operation | 2, 11 | Continuous byte inputs at maximum supported Ethernet rate, including `init`, `en`, and readiness conditions | CRC state correctly updated for every byte, with no dropped inputs and correct completion timing |
| `crc` | CRC Initialization and Frame Independence | 9.1, 11 | Multiple consecutive frames with CRC initialization between frames | CRC resets correctly for each frame; previous frame data does not affect subsequent CRC results |

### Generic Arbitor

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `generic_arbiter` | Arbitration on one line | 6 | One request line is high | One line is served, and not reserved until 1 -> 0 -> 1 |
| `generic_arbiter` | Arbitration, n lines | 6 | N lines are high | lines are served in a selected order, and not reserved until 1 -> 0 -> 1 |
| `generic_arbiter` | Arbitration, random testing | 6 | lines are randomly high | lines are served in a selected order, and not reserved until 1 -> 0 -> 1, statistics related to selection match the seletected mode |


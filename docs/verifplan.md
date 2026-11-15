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
| `switch_top` | At speed switching | 2, 3.1 | Max speed packets to one port, at speed, with prepopulated MAC table | Packets come out of the prepopulated port, at speed (equivalent to the input speed) | 
| `switch_top` | At size switching | 2, 3.3 | Packets to one port, at min and max size, with prepopulated MAC table | Packets come out of the prepopulated port, with correct size | 
| `switch_top` | At speed flood switching | 2, 3.2, 4.1 | Max speed packets to one port, at speed | Packets flood, at speed (equivalent to the input speed) | 
| `switch_top` | MAC Invalidation (Top Level) | 4.1, 4.2 | Enough packets to trigger evicion / enough time to run out the timer | MAC table state is valid |
| `switch_top` | System MAC Learning/"2-way exchange" | 3.1, 4.1 | Packets to two ports | Initial packets flood, subsequent packets are directed as appropriate, MAC table populated with 2 entries. |
| `switch_top` | "n-way exchange" | 3, 5 | Packets to n ports, each direct at another port (at random) | Initial packets flood, subsequent packets are directed as appropriate, MAC table populated with n (`n < MAX_ENTRIES`) entries. |
| `switch_top` | "excess n-way exchange" | 5, 9.4 | Packets to n ports, each direct at another port (at random), in such a way that the memory fills up (e.g. max size, min size, min size). Prepopulated MAC table | Packets are directed as appropriate, excess packets are dropped, MAC table populated with ~n entries. |
| `switch_top` | Invalid Packets (Top Level) | 9.1, 9.2, 9.3? | Invalid Packet Stream (FCS, frame len, formatting violation, etc.) | No outputs, packets dropped. |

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

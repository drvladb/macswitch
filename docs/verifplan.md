# Verification Plan
<!--## Template
| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| a | b | c | d | e | -->

## Top

## Core Modules
| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `mac_table` | MAC Learning | 4.1 | Sequences of source MAC addresses to be learned and destination MAC addresses to be searched | MAC table should output a hit for known destination MAC addresses |
| `mac_table` | MAC Eviction | 4.2 | Enough MAC addresses to trigger eviction, or enough time | The table now misses on correctly evicated MACs |

## RX Modules
| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `rx_phy_interface` | SOF Detection | 6 | Correct sequence of preabmle and SFD bytes | `frame_start` pulsed high when SFD byte is detected |
| `rx_phy_interface` | EOF Detection | 6 | Sequence of Ethernet frame bytes | `frame_end` pulsed high when `rx_dv` pulls low |
| `rx_controller` | Invalid FCS | 7.1 | Ethernet frame without valid and invalid FCS | `frame_er` should be high if the CRC residual does not match |
| `rx_controller` | Invalid Frame Length | 7.2 | Ethernet frame with varying lengths | `frame_er` should be high for frame lengths less than 64 and more than 1518 bytes |
| `rx_controller` | PHY Error | 7.3 | Ethernet frame with and without `phy_er` | `frame_er` should be high if `phy_er` is high |
| `rx_controller` | Memory Arbitration | 7.4 | RX memory transactions | `frame_er` should be high if outgoing memory request could not be fullfilled before next one |

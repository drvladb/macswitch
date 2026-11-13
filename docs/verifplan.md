# Verification Plan

| Module Tested | Feature Tested | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------------- | --------------------- | ---------------------- |
| `rx_phy_interface` | SOF Detection | 3 | Correct sequence of preabmle and SFD bytes | `frame_start` pulsed high when SFD byte is detected |
| `rx_phy_interface` | EOF Detection | 3 | Sequence of Ethernet frame bytes | `frame_end` pulsed high when `rx_dv` pulls low |
| `rx_controller` | Invalid FCS | 4.1 | Ethernet frame without valid and invalid FCS | `frame_er` should be high and the frame should be dropped |
| `rx_controller` | Invalid Frame Length | 4.2 | Ethernet frame with varying lengths | `frame_er` should be high for frame lengths less than 64 and more than 1518 bytes |
| `rx_controller` | PHY Error | 4.3 | Ethernet frame with and without `phy_er` | `frame_er` should be high if `phy_er` is high |
| `rx_controller` | Memory Arbitration | 4.4 | RX memory transactions | `frame_er` should be high if outgoing memory request could not be fullfilled before next one, causing frame to be dropped |


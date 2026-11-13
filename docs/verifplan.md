# Verification Plan

| Module Tested | Feature Tested | Test Name | Criteria Number | Description of Inputs | Description of Outputs |
| ------------- | -------------- | --------- | --------------- | --------------------- | ---------------------- |
| `rx_phy_interface` | SOF Detection | | 3 | Correct sequence of preabmle and SFD bytes | |
| `rx_phy_interface` | EOF Detection | | 3 | `rx_dv` pulls low after frame start| |

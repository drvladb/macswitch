> [!NOTE]
> This is an archive of our original proposal. For more up to date information, visit [documentation.md](./documentation.md)

# 337 Custom CDL: Ethernet Switch

**Vladimir Bondar, Simon Xu, Hubert Yang**

## Subject

Computer networking is a particularly large field for ASIC design. Switches, routers, PHYs, and wireless modules all require some kind of ASIC to function. We propose designing an ethernet switch ASIC for our CDL.

![IEEE 802.3 Ethernet frame format](assets/IEEE-802.3-Ethernet-Frame-Format.png)

*Figure 1: Frame Format*

## High Level Operation

The Ethernet switch receives frames through 10 Mb/s MII interfaces, where each MAC receiver assembles incoming data into bytes and stores them in a frame buffer while checking frame length and CRC. After a complete frame passes validation, the switch learns its source MAC address and input port in a MAC address table, then looks up the destination address to select an output port. Each selected MAC transmitter reads the buffered frame, generates the required Ethernet framing and CRC, and transmits it through MII.

Unknown destinations will cause the frame to be forwarded to all ports except for the input port. An address hit means the frame is routed to the corresponding output port. MAC address `FF:FF:FF:FF:FF:FF` is reserved for broadcasting frames and should not be learned.

All modules operate from a common system clock, with the switch clock being an integer multiple of the 2.5 MHz MII clock.

## Division of Labor

- Switch Core, Memory, Arbiter, Allocator
- MAC RX Top Level, MAC LUT
- MAC TX Top Level, FIFO, CRC

## Requirements (Goals)

- Standalone ASIC
- Store and Forward Full Duplex Ethernet Switch
- Switches basic IEEE 802.3 packets
- 10Base-T Compatible (10Mbps)
- Takes inputs as MII and sends outputs as MII (an example MII target would be a Microchip LAN8740A)
- 4 ports
- 16 entry MAC Address Table with eviction policy
- MII clock will use the core clock with enable signal to avoid CDC
- 96 bits/12bytes inter frame gap

## Bonus (Pick 3/4)

1. RMII implementation (configurable by pin to select between MII and RMII) and configurable to N ports (maximum of 16, as a parameter to `ethernet_top_level`)
2. Basic Switch Management
   - UART controller
   - Data commands = enable port or disable port
   - Disabled port can not send packets to the switch (packets are dropped) and can not receive packets (packets to their MAC are dropped, they do not receive flooded packets)
3. Implement IEEE 802.1Q VLAN Tagging or 9Kb Data Jumbo Frames
4. Implement Hardware Diagnostic (RX/TX/CRC Errors Counters)

## Modules

### Top Level Diagram

![Switch Top Level RTL Diagram](../diagrams/switch_top.drawio.png)

*Figure 2: Switch Top Level*

### Switch Top Level

- Switch MAC Address Table
- Switch Allocator
- Switch Arbiter

### RX Top Level

- RX MII Interface
- RX Write Controller
- CRC

### TX Top Level

- TX MII Interface
- TX Read Controller
- CRC
- Output FIFOs

## Switch Operations

The switch has an allocator module that handles allocating and freeing slots, an arbiter module that handles memory requests, a MAC address table module that holds leaned mac addresses and its corresponding port number. The switch should be able to allocate a free frame upon new incoming RX frames and free a busy frame upon all successful outgoing TX frames (bitmap cleared). The switch arbiter should handle read and write requests from the RX and TX memory controllers to our memory.

## MAC RX Operations

Receives incoming data from MII interface. Strips preamble, SFD, and FCS from Ethernet frame. Calculates CRC from destination MAC to payload and validates against FCS. The RX write controller sends memory write requests to the switch arbiter and tracks its progress within a frame.

## MAC TX Operations

Sends outgoing data to the MII interface. Generates new preamble, SFD, and FCS for Ethernet frame. Calculate new CRC from destination MAC to payload (plus padding) and append to Ethernet frame as FCS. The TX read controller sends memory read requests to the switch arbiter and tracks its progress within a frame.

![MII interface](assets/MIIInterface.png)

*Figure 3: MII Interface*

## CRC Operations

The CRC module should take in streaming data from RX/TX and generate a output CRC.

## Memory Operations

We propose a “FIFO of FIFO” with flooding bitmap strategy as our memory. So we have a centralized memory with slots for frames. When new data goes through RX, an allocator allocates a free slot to that RX and it writes to it. After validating the frame, information necessary for the TX (slot index, frame length) to read the frame is sent to a small FIFO per TX port. Once all the bits in the flooding bitmap are cleared, that frame can be freed for new frames from RX. Invalid frames are freed. Although reads and writes are mutually exclusive, multiple TXs can still read the same slot, therefore we implement an arbiter to grant read access to different TXs.

## Resources

- [IEEE 802.3 CFI presentation](https://www.ieee802.org/3/cfi/1124_1/CFI_01_1124.pdf)
- [NSRC Layer 2 and VLANs lecture](https://nsrc.org/wrc/data/2010/15678359774b67528c8924a/lecture-02-wed-layer2-vlans.pdf)
- [arXiv L2 Ethernet Switch VLSI Implementation](https://arxiv.org/html/2512.10318)
- [cocotbext-eth](https://github.com/alexforencich/cocotbext-eth)

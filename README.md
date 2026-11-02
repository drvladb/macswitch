# macswitch
SystemVerilog Ethernet MAC (Layer 2) Switch

With contributions by: Vlad (drvladb), Simon (Symoon07), and Hubert (hubsyang)

## Usage
Read about what make commands there currently are:
```bash
make help
```

Setup on a local device (not `337mgXXX@ececomp`): downloads a pdk and sets up local syn

```bash
make setup_local
```

Setup on a ececomp (`337mgXXX@ececomp`): uses provided pdk and designcompiler

```bash
make setup_ececomp
```
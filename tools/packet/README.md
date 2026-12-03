# Packet tooling

Using this tool, from root directory:

generated data should be stored in projroot/tmpdata

```bash
./scripts/packettool.sh -o <op> <base url>
./scripts/packettool.sh -o im tmpdata/a # example
```

File suffix will be automatically specified, specify only the base url.

Ex: `tmpdata/a => tmpdata/a.data.json`

## Exts


## Op table

| Op class | Op | What it does |
| --------- | --------- | ----------- |
| `i` | `id` | Inspect, data JSON |
| `i` | `if` | Inspect, Frame B64 |
| `i` | `im` | Inspect, MII signals |
| `t` | `tdd` | Transform data to data, noop |
| `t` | `tdf` | Transform data to frame |
| `t` | `tdm` | Transform data (to frame) to mii signals |
| `t` | `tfd` | Transform frame to data |
| `t` | `tff` | Transform frame to frame, noop |
| `t` | `tfm` | Transform frame to mii signals |
| `t` | `tmd` | Transform mii (to a frame) to data |
| `t` | `tmf` | Transform mii to frame |
| `t` | `tmm` | Transform mii to mii signals, noop |
| `r` | `r` | Generate a full random (no config yet) set (all three formats) to base+ext |


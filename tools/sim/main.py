import random

import simpy

from tools.sim.helpers import DuplexFIFO

PORTS = 3
RNG_SEED = 1

print("MAC Switch: semitimed simulation")

env = simpy.Environment()
random.seed(RNG_SEED)

# enable two way communication (crudely equivalent to signals)
# core and arb are a, tx, rx are b
rx_pipes = { n: { "core": DuplexFIFO(env), "arb": DuplexFIFO(env) } for n in range(PORTS) }
tx_pipes = { n: { "core": DuplexFIFO(env), "arb": DuplexFIFO(env) } for n in range(PORTS) }

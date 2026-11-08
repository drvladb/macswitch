import simpy
import random
from tools.sim.helpers import DuplexFIFO

PORTS = 3
RNG_SEED = 1

print("MAC Switch: semitimed simulation")

env = simpy.Environment()
random.seed(RNG_SEED)

# enable two way communication (crudely equivalent to signals)
pipes = { n: { "core": DuplexFIFO(), "arb": DuplexFIFO() } for n in range(PORTS) }
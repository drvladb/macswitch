from simpy import Store
from simpy.core import Environment


class DuplexFIFO:

    def __init__(self, env: Environment):
        # a writes, b reads
        self.atob = Store(env)

        # b writes, a reads
        self.btoa = Store(env)

    def get_a(self):
        return { "put": self.atob.put, "get": self.btoa.get }

    def get_b(self):
        return { "put": self.btoa.put, "get": self.atob.get }

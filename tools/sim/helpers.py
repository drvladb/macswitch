from simpy import Store

class DuplexFIFO:

    def __init__(self):
        # a writes, b reads
        self.atob = Store()

        # b writes, a reads
        self.btoa = Store()

    def get_a(self):
        return { "put": self.atob.put, "get": self.btoa.get }

    def get_b(self):
        return { "put": self.btoa.put, "get": self.atob.get }
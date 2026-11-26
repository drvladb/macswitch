# for the mii format: https://en.wikipedia.org/wiki/Media-independent_interface
# for byte handling: https://peps.python.org/pep-0358/

def bytes_to_bin(b: bytes) -> str:
    return "".join(f"{k:08b}" for k in b)

def get_bit(byte: int, i: int) -> int:
    return byte >> i & 0x1

def extract_nibble(byte: int, top: bool) -> int:
    if top:
        return (byte >> 4) & 0x0F
    else:
        # bottom
        return byte & 0x0F

def frame2mii(frame: bytes) -> list[list[int]]:
    framemii: list[list[int]] = []
    for byte in frame:
        framemii.append(bits2miisignals(extract_nibble(byte, top=True)))
        framemii.append(bits2miisignals(extract_nibble(byte, top=False)))
    return framemii

# convert 4 bits to the high/low of mii wires
# format is tx_en, d0 (msb relative to frame), d1, d2, d3 (lsb relative)
# abcdef => a(0), b(1), c(2), d(3) | e(0), f (1), x (2), x (3)
# int is just a representation of the bytes
def bits2miisignals(data4bits: int) -> list[int]:
    # tx_en, d0 (msb relative to frame), d1, d2, d3 (lsb relative)
    return [1, get_bit(data4bits, 3), get_bit(data4bits, 2), get_bit(data4bits, 1), get_bit(data4bits, 0)]

def mii2frame(mii: list[list[int]]) -> bytes:
    frame: bytes = b""
    half = None
    halfset = False
    for miisignal in mii:
        bits = miisignals2bites(miisignal)
        if bits == None and bits != 0:
            # drop tx_en = 0
            continue

        if half == None: # store upper
            half = bits
        else: # lower; stitch together, and reset upper
            frame = frame + bytes([half * 2 ** 4 + bits])
            # print(miisignal, frame, bytes([bits * 2 ** 4 + half]))
            half = None
    return frame

def miisignals2bites(miisignals: list[int]) -> int | None:
    # tx_en, d0 (msb relative to frame), d1, d2, d3 (lsb relative)
    if miisignals[0] == 1:  # ignore tx_en = 0
        return sum([a * 2 ** (i) for i, a in enumerate(miisignals[1:][::-1])])

    return None

def mii_to_str(miisignals: list[list[int]]) -> str:
    return "\n".join(["".join([str(z) for z in k]) for k in miisignals])

def str_to_mii(miisignals: str) -> list[list[int]]:
    return [[int(z) for z in k] for k in miisignals.split("\n")]

# inline testing
if __name__ == "__main__":
    print("Testing frame2mii")
    print(frame2mii(bytes.fromhex("ab"))) # 10101011
    print(frame2mii(bytes.fromhex("ab01"))) # 1010101100000001
    print("Testing frame2mii")
    print(bytes_to_bin(mii2frame([[1, 1, 0, 1, 0], [1, 1, 0, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 1]])))
    print("Testing e2e")
    print(mii2frame(frame2mii(bytes.fromhex("8badf00d"))))
    print(mii2frame(frame2mii(b"ur mom is a cat")))

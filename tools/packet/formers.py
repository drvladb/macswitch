import random
import zlib

def create_fcs(data: bytes) -> bytes:
    zlib.crc32(data).to_bytes(4, 'little')

# dest and src mac should be in the AA:BB:CC:DD:EE:FF format
def data2frame(dest_mac: str, src_mac: str, data: bytes, variable_preamble: bool = False, preamble_ct: int = -1) -> bytes:
    frame = bytearray() # basically [] for bytes

    # a frame is (0-7x) Preamble 0x55, SFD 0xD5, dest, source, type (length), payload, fcs

    # preamble
    preamble_amount = 7
    if variable_preamble:
        if preamble_ct == -1:
            preamble_amount = random.randint(0, 7)
        else:
            preamble_amount = preamble_ct

    for _ in range(preamble_amount):
        frame.extend(bytes.fromhex('55'))

    # sfd
    frame.extend(bytes.fromhex('D5')) 

    # dest
    dest = bytes.fromhex(" ".join(dest_mac.split(":")))
    frame.extend(dest)

    # source
    src = bytes.fromhex(" ".join(src_mac.split(":")))
    frame.extend(src)

    # length
    dlen = len(data).to_bytes(2)
    frame.extend(dlen)

    # data
    frame.extend(data)

    # crc, ethernet poly (0x04C11DB7), implemented by zlib already
    frame.extend(create_fcs(dest + src + dlen + data))

    return bytes(frame) # convert back to regular bytes


def frame2data(frame: bytes) -> dict:
    sfd_index = -1
    for i in range(10):
        if frame[i] == 0xD5:
            sfd_index = i
            break

    if sfd_index == -1:
        raise ValueError("SFD not found")

    dest_index = sfd_index + 1
    src_index = dest_index + 6
    type_index = src_index + 6
    payload_index = type_index + 2
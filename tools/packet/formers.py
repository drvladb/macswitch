import base64
import random
import zlib


def create_fcs(data: bytes) -> bytes:
    # this operation is inspired by
    # https://stackoverflow.com/questions/59953944/how-to-get-ethernet-magical-number-0xc704dd7b-from-zlib-crc32-calculator
    # which shows a simple way to compute a crc for ethernet in python without implementing the algo itself
    # which is not hard, but this is done to verify that we match an existing impl
    return zlib.crc32(data).to_bytes(4, 'little')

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


def frame2rawdata(frame: bytes) -> dict:
    sfd_index = -1
    for i in range(10):
        if frame[i] == 0xD5:
            sfd_index = i
            break

    if sfd_index == -1:
        raise ValueError("SFD not found")

    packet_format = { "preamble": sfd_index, "sdf": 1, "dest_mac": 6, "src_mac": 6, "size": 2 }
    packet = {}
    i = 0

    for part in packet_format.items():
        packet[part[0]] = frame[i : i + part[1]]
        i += part[1]

    # add data
    data_size = int.from_bytes(packet["size"])
    packet["data"] = frame[i : i + data_size]
    i += data_size
    # add fcs
    packet["fcs"] = frame[i : i + 4]
    # do validation using fcs
    fcs_data = frame[sfd_index + 1 : sfd_index + 1 + 6 + 6 + 2 + data_size]
    computed_fcs = create_fcs(fcs_data)
    packet["valid"] = computed_fcs == packet["fcs"]
    return packet

def frame2data(frame: bytes) -> dict:
    # process to the raw output
    # {'preamble': b'UUUUUUU', 'sdf': b'\xd5', 'dest_mac': b'\xaa\xbb\xcc\xdd\xee\xff',
    # 'src_mac': b'\x00\x11"3DU', 'size': b'\x00\x10', 'data': b'testing. abcd123', 'fcs': b'\x86/\xa9\x19', 'valid': True}
    raw = frame2rawdata(frame)
    # include all data in the file format

    # dest_mac src_mac data(base64) variable_preamble preamble_ct valid
    preamble_count = len(raw["preamble"])
    var_pre = preamble_count != 7
    out = {
        "dest_mac": raw["dest_mac"].hex(":"),
        "src_mac": raw["src_mac"].hex(":"),
        "data": base64.b64encode(raw["data"]).decode("ascii"),
        "variable_preamble": var_pre,
        "preamble_ct": preamble_count if var_pre else -1,
        "valid": raw["valid"]
    }

    return out

if __name__ == "__main__":
    # some inline testing
    frame = data2frame(dest_mac="AA:BB:CC:DD:EE:FF", src_mac="00:11:22:33:44:55", data=b"testing. abcd123")
    print(frame)
    data = frame2data(frame)
    print(data)

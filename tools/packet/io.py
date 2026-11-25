def save_frame_to_file(filename: str, frame: bytes):
    with open(filename, "wb") as f:
        f.write(frame)

def save_mii_to_file(filename: str, mii: list[list[int]]):
    with open(filename, "w") as f:
        f.write('\n'.join([''.join([str(b) for b in a]) for a in mii]))


def read_frame_from_file(filename: str) -> bytes:
    r = None
    with open(filename, "rb") as f:
        r = f.read()

    return r

def read_mii_from_file(filename: str) -> list[list[int]]:
    r = None
    with open(filename, "w") as f:
        r = f.read()
    return [[int(z) for z in k.split("")] for k in r.split("\n")]

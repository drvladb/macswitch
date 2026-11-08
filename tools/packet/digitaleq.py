digital_0 = False
digital_1 = True

def byte_to_digital(byte: bytes) -> list[bool]:
    if len(byte) != 1:
        raise ValueError("Multiple or Zero Bytes Provided")
    i_byte = int.from_bytes(byte)
    digital_rep: list[bool] = [bool(bit) for bit in [(i_byte >> i) & 1 for i in reversed(range(8))]]

    return digital_rep

if __name__ == "__main__":
    print(byte_to_digital(bytes.fromhex("ab")))

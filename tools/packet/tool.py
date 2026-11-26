# uses argparse for cli input: https://docs.python.org/3/library/argparse.html
# run from root directory
import argparse
import base64
import json
import random
import string
import sys

from tools.packet.formers import data2frame, frame2data
from tools.packet.io import (
    read_frame_from_file,
    read_mii_from_file,
    save_frame_to_file,
    save_mii_to_file,
)
from tools.packet.mii import frame2mii, mii2frame, mii_to_str, str_to_mii

parser = argparse.ArgumentParser(prog='MACSwitch: Packet Tools',
    description='Deals with packet (data) representations. Current support: Frame, MII.', epilog='Have you mooed today?')

# arguments
parser.add_argument('-v', '--verbose', action='store_true', help="Verbose mode")
parser.add_argument('-o', '--operation', action='store', help='Operation {d = data, f = frame, m = mii} (i{d, f, m} = inspect file, t{d,f,m}{d,f,m} = transform file1 (type1) to file2 (type2), r = generate random d,f,m)', required=True)
# parser.add_argument('-d', '--opdata', action='store', help='Operation data')
parser.add_argument('loc1', help="File location and name, ext added automatically (eg. ./a/b/c => ./a/b/c{.mdata.json, .data.bin, .frame.bin, .mii.txt})")
# parser.add_argument('file2', help="Optional second file", nargs="?", default=None)

args = parser.parse_args()

# print(args) # Namespace(verbose=False, operation='id', file1='a', file2=None)

# do operation
op = args.operation
loc = args.loc1
# f2 = args.file2

# data is stored as b64 in the json
exts = {"d": ".data.json", "f": ".frame.txt", "m": ".mii.txt"}

def loadd(fp: str) -> str:
    with open(fp, "r") as f:
        return f.read()

def stored(fp, data):
    with open(fp, "w") as f:
        f.write(data)

# compute possible real filename
base = None
for v in exts.values():
    if v in loc:
        # remove ext
        base = loc.split(".")[:-2]
if base is None: # no ext
    base = loc

filenames = {k: f"{base}{v}" for k, v in exts.items()}

match op[0]:
    case "i":
        # inspect
        print(f"Inspecting {loc} ({op[1]} mode), generated filename: {filenames[op[1]]}")
        print("====")
        try:
            print(loadd(filenames[op[1]]))
        except FileNotFoundError:
            print(f"(!!) file {filenames[op[1]]} ({base}+ext) not found, make sure you specify the base only")
            print("====")
            sys.exit(1)
        print("====")

    case "t":
        # transform
        try:
            data = loadd(filenames[op[1]])
        except FileNotFoundError:
            print(f"{filenames[op[1]]} not found!")
            sys.exit(1)

        output: str | None = None
        match op[1:3]:
            case "dd":
                print("noop")
            case "df":
                # process data
                data = json.loads(data)
                output = base64.b64encode(data2frame(
                    dest_mac=data["dest_mac"],
                    src_mac=data["src_mac"],
                    data=base64.b64decode(data["data"]),
                    variable_preamble=data["variable_preamble"],
                    preamble_ct=data["preamble_ct"]
                )).decode("ascii")
            case "dm":
                # TODO: document format
                data = json.loads(data)
                if not data["valid"]:
                    print("THIS IS AN INVALID FRAME")
                    print("TODO: make a flag for this")
                    print("continuing...")
                frame_list = frame2mii(data2frame(
                    dest_mac=data["dest_mac"],
                    src_mac=data["src_mac"],
                    data=base64.b64decode(data["data"]),
                    variable_preamble=data["variable_preamble"],
                    preamble_ct=data["preamble_ct"]
                ))
                output = mii_to_str(frame_list)
            case "fd":
                output = json.dumps(frame2data(base64.b64decode(data)))
            case "ff":
                print("noop")
            case "fm":
                output = mii_to_str(frame2mii(base64.b64decode(data)))
            case "md":
                output = json.dumps(frame2data(mii2frame(str_to_mii(data))))
            case "mf":
                output = base64.b64encode(mii2frame(str_to_mii(data))).decode("ascii")
            case "mm":
                print("noop")

        # save at the end
        if output is not None:
            stored(filenames[op[2]], output)


    case "r":
        # generate random, f1 as a base
        # think of a better way to do this

        # generate random data and feed to to the converters
        # {'dest_mac': 'aa:bb:cc:dd:ee:ff', 'src_mac': '00:11:22:33:44:55', 'data': 'dGVzdGluZy4gYWJjZDEyMw==', 'variable_preamble': False, 'preamble_ct': -1, 'valid': True}
        # data = bytes([random.randint(0, 255) for _ in range(64)])
        data = bytes([int.from_bytes(k.encode('ascii')) for k in random.choices(string.ascii_letters, k=64)])
        data = {
            'dest_mac': bytes([random.randint(0, 255) for _ in range(6)]).hex(":"),
            'src_mac': bytes([random.randint(0, 255) for _ in range(6)]).hex(":"),
            'data': base64.b64encode(data).decode("ascii"),
            'variable_preamble': False,
            'preamble_ct': -1,
            'valid': True
        }
        frame = data2frame(
            dest_mac=data["dest_mac"],
            src_mac=data["src_mac"],
            data=base64.b64decode(data["data"]),
            variable_preamble=data["variable_preamble"],
            preamble_ct=data["preamble_ct"]
        )

        stored(filenames['d'], json.dumps(data))
        stored(filenames['f'], base64.b64encode(frame).decode('ascii'))
        stored(filenames['m'], mii_to_str(frame2mii(frame)))

    case _:
       print("Operation not found")

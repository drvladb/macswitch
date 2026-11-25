# uses argparse for cli input: https://docs.python.org/3/library/argparse.html
from tools.packet.formers import data2frame, frame2data
from tools.packet.mii import frame2mii, mii2frame
from tools.packet.io import read_frame_from_file, read_mii_from_file, save_frame_to_file, save_mii_to_file
import argparse

parser = argparse.ArgumentParser(prog='MACSwitch: Packet Tools',
    description='Deals with packet (data) representations. Current support: Frame, MII.', epilog='Have you mooed today?')

args = parser.parse_args()

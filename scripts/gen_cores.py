import pathlib
import os
import shutil
import socket
# dict of core patch functions (str -> str)
from core_patches import patches
import re

# helpers
on_ececomp = "ececomp" in socket.gethostname()

# functions

def create_core(rtldir: str, top_level_name: str, version: str, description: str, srcdeps: str, tbdeps: str, patch: str):
    # core location
    core_folder_loc = os.path.join("./rtl", rtldir, "core")
    # make sure dir exists
    if not os.path.exists(core_folder_loc):
        os.mkdir(core_folder_loc)

    # copy dummy core
    # shutil.copy("./scripts/dummy.core", os.path.join(core_folder_loc, f"{top_level_name}.core"))
    f = open("./scripts/dummy.core", "r")
    coretext = f.read()
    f.close()

    # compute syn and tb dep strings
    syn_dep_str = "\n".join([f"\t\t\t- \"{dep}\"" for dep in srcdeps.split(";")]) if not srcdeps == "none" else ""
    tb_dep_str = "\n".join([f"\t\t\t- \"{dep}\"" for dep in tbdeps.split(";")]) if not tbdeps == "none" else ""
    # do find and replace
    rep = {"AAA": vendor, "BBB": library, "CCC": top_level_name, "DDD": version, "EEE": description, 
           "FFF": tech_lib_core, "GGG": standard_cell_db, "HHH": extra_libs, "III": syn_dep_str, "JJJ": tb_dep_str} # define desired replacements here
    rep = dict((re.escape(k), v) for k, v in rep.items()) 
    pattern = re.compile("|".join(rep.keys()))
    coretext = pattern.sub(lambda m: rep[re.escape(m.group(0))], coretext)

    # apply patch, none patch just does nothing
    coretext = patches[patch](coretext)

    # write real file location
    f = open(os.path.join(core_folder_loc, f"{top_level_name}.core"), "w")
    f.write(coretext)
    f.close()


# defaults
vendor = "hsve" # hubert simon vlad enterprises, AAA
library = "macswitch" # BBB
tech_lib_core = "ece337:tech:AMI_05_LIB" # FFF
standard_cell_db = "/home/ecegrid/a/ece337/summer24-refactor/tech/ami05/osu05_stdcells.db" if on_ececomp else os.path.join(os.getcwd(), "synlib/MOSIS_SCMOS/latest/cadence/lib/ami05/lib/osu05_stdcells.v") # GGG
extra_libs = "dw_foundation.sldb" # HHH

# file values
# path in rtl (eg ./rtl/common becomes common), top level name (CCC), core version (DDD), description (EEE),
# extra syn deps (; separated, none if none), extra tb deps (; sep, none if none), patch name (none if doesn't have one)
if not os.path.isfile("./scripts/dummy.core"):
    print("== Run this the root of the project ==")
    exit(1)

# create cores
# will be stored in /rtl/<block name>/cores/
f = open("./scripts/cores.txt", "r")
cores = f.readlines()
f.close()

for core in cores:
    if core[0] == "#" or core.strip() == "":
        continue # comment

    rtldir, top_level_name, version, description, srcdep, tbdep, patch = core.strip().split(",")
    create_core(rtldir, top_level_name, version, description, srcdep, tbdep, patch)

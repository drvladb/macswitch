import os
import re
import socket

# dict of core patch functions (str -> str)
from support_patches import core_patches, tcl_patches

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
    # shutil.copy("./scripts/support/dummy.core", os.path.join(core_folder_loc, f"{top_level_name}.core"))
    f = open("./scripts/support/dummy.core", "r")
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
    coretext = core_patches[patch](coretext)

    # write real file location
    f = open(os.path.join(core_folder_loc, f"{top_level_name}.core"), "w")
    f.write(coretext)
    f.close()

# create tcl syn scripts
# TODO: separate between local yosys and/or remote tcl
def create_tcl_script(rtldir: str, top_level_name: str, syn_patch: str):
    if not on_ececomp:
        print("doing this is stupid right now")

    # script folder location
    scripts_folder_loc = os.path.join("./rtl", rtldir, "tcl")
    # make sure dir exists
    if not os.path.exists(scripts_folder_loc):
        os.mkdir(scripts_folder_loc)

    f = open("./scripts/support/dummy.tcl", "r")
    tcl_script = f.read()
    f.close()

    # run patches and write file
    tcl_script = tcl_patches[syn_patch](tcl_script)

    f = open(os.path.join(scripts_folder_loc, f"syn_{top_level_name}.tcl"), "w")
    f.write(tcl_script)
    f.close()


def create_wave_files(rtldir: str, top_level_name: str):
    # wave folder
    scripts_folder_loc = os.path.join("./rtl", rtldir, "waves")
    # make sure dir exists
    if not os.path.exists(scripts_folder_loc):
        os.mkdir(scripts_folder_loc)

    # just touch files
    f = open(os.path.join(scripts_folder_loc, f"{top_level_name}.do"), "a")  # questa waves
    f.close()

    f = open(os.path.join(scripts_folder_loc, f"{top_level_name}.gtkw"), "a")  # gtkw
    f.close()


# defaults
vendor = "hsve" # hubert simon vlad enterprises, AAA
library = "macswitch" # BBB
tech_lib_core = "ece337:tech:AMI_05_LIB" # FFF
standard_cell_db = "/home/ecegrid/a/ece337/summer24-refactor/tech/ami05/osu05_stdcells.db" if on_ececomp else os.path.join(os.getcwd(), "synlib/MOSIS_SCMOS/latest/cadence/lib/ami05/lib/osu05_stdcells.v") # GGG
extra_libs = "dw_foundation.sldb" # HHH

# file values
# path in rtl (eg ./rtl/common becomes common), top level name (CCC), core version (DDD), description (EEE),
# extra syn deps (; separated, none if none), extra tb deps (; sep, none if none), core patch name (none if doesn't have one), tcl patch name
if not os.path.isfile("./scripts/support/dummy.core"):
    print("== Run this the root of the project ==")
    exit(1)

# create cores
# will be stored in /rtl/<block name>/cores/
f = open("./scripts/modules.txt", "r")
cores = f.readlines()
f.close()

for core in cores:
    if core[0] == "#" or core.strip() == "":
        continue # comment

    rtldir, top_level_name, version, description, srcdep, tbdep, core_patch, tcl_script_patch = core.strip().split(",")
    create_core(rtldir, top_level_name, version, description, srcdep, tbdep, core_patch)
    create_tcl_script(rtldir, top_level_name, tcl_script_patch)

    # creaete the trackable files (only if they don't exist, don't overwrite)
    create_wave_files(rtldir, top_level_name)

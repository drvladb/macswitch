import subprocess
# script: synthesize all known modules
# load known modules
modules = []
DO_NOT_SYN = ["switch_pkg", "sram"]

with open("./scripts/modules.txt", "r") as f:
    r = f.readlines()
    
    for l in r:
        if l[0] == "#" or l.strip() == "":
            continue # comment or blank line
        modules.append(l.split(",")[1])

for module in modules:
    if module in DO_NOT_SYN:
        continue # not a synable module
    # syn, use Popen with buffer to make it print live
    process = subprocess.Popen(
        ["make", f"syn_{module}"],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1
    )

    for line in process.stdout:
        print(line, end="", flush=True)

    process.wait() # wait until done

    print("Syn exit code:", process.returncode)

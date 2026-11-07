if [[ "$(hostname)" == "ececomp4.ecn.purdue.edu" ]]; then
    echo "(!!) On ececomp"
fi

if [[ ! -d "./.venv" ]]; then
    echo "no venv, creating venv"
    python3 -m venv .venv
fi

source .venv/bin/activate

which python3

echo "==== (local) FuseSoC ===="

# if ! command -v fusesoc >/dev/null 2>&1; then
if [[ ! -f ".venv/bin/fusesoc" ]]; then
    echo "fusesoc is not installed, installing"
    pip3 install fusesoc
fi

echo "==== (local) Verilator ===="

which verilator
while [ ! "$?" -eq 0 ]
do
    echo "verilator not installed. Install it using a method of your choice."
    echo "Some options include: apt install verilator"
    echo "                      pacman -S verilator"
    echo "                      compile from source and add to path"
    echo "Enter to continue (once installed): "
    read
    which verilator
done

# echo "==== (local) IVerilog ===="

# which iverilog
# while [ ! "$?" -eq 0 ]
# do
#     echo "icarus verilog not installed. Install it using a method of your choice."
#     echo "Some options include: apt install iverilog"
#     echo "                      pacman -S iverilog"
#     echo "                      compile from source and add to path"
#     echo "Enter to continue (once installed): "
#     read
#     which iverilog
# done

echo "fusesoc version"
fusesoc --version

echo "==== SimPy ===="
if python3 -c "import simpy"; then
    echo "simpy (deps) installed"
else
    pip3 install -r requirements.txt
fi

echo "==== Done ===="
echo "Activate the venv using source .venv/bin/activate"

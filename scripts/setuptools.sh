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
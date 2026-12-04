#!/usr/bin/env bash
# prepare a synthesis ./build output into a saved entry in ./syn
# runs at the top level of the repo
# $1 is the name of the module
# raw build is saved at ./build/hsve_macswitch_$1_1.0.0/syn-design_compiler/
# .eda is at ./build/hsve_macswitch_rx_top_1.0.0/syn-design_compiler/hsve_macswitch_rx_top_1.0.0.eda.yml

# startup
echo "== preparing synth for $1 =="

SCRIPTS_DIR="./scripts"

BUILD_DIR="./build"
THIS_BUILD_DIR="$BUILD_DIR/hsve_macswitch_$1_1.0.0/syn-design_compiler"

# echo $THIS_BUILD_DIR
SYN_DIR="./syn"
THIS_SYN_DIR="$SYN_DIR/$1"
THIS_REPORTS_DIR="$SYN_DIR/$1/reports"

# create dirs
mkdir -p $SYN_DIR

# create dirs for this run
mkdir -p $THIS_SYN_DIR
mkdir -p $THIS_REPORTS_DIR

# handle the reports by overwriting the report dir ones
cp -r $THIS_BUILD_DIR/reports/. $THIS_REPORTS_DIR

# printing errors
echo "= errors ="
grep -iE '^(warning|error)' "$THIS_REPORTS_DIR/synth.log" || printf '\n%s\n\n' "No warnings or errors."


if grep -qF '(ELAB-974)' "$THIS_REPORTS_DIR/synth.log"; then
    echo "!!!!!The design contains a latch"
fi

if grep -qF '(OPT-150)' "$THIS_REPORTS_DIR/synth.log"; then
    echo "!!!!The design contains a combinational loop"
fi

# handle the verilog file
cp $THIS_BUILD_DIR/$1.v $THIS_SYN_DIR

# create the core to run it
cp $SCRIPTS_DIR/dummy/dsyn.core $THIS_SYN_DIR/$1_syn.core
# update the internals
sed -i "s/MOD_NAME/$1/g" $THIS_SYN_DIR/$1_syn.core

# print some data
echo "= design statistics ="
echo "Critical path: `awk '/^[ \t]*data arrival time[ \t]*[0-9]*\./ {print $4}' $THIS_REPORTS_DIR/$*.rep` ns"
echo "Total area: `awk '/^Total cell area:/ {print $4}' $THIS_REPORTS_DIR/$*.rep` um^2"
echo "Dynamic power: `awk '/^Total Dynamic Power[ \t]*=/ {print $5, $6}' $THIS_REPORTS_DIR/$*.rep`"
echo "Static power: `awk '/^Cell Leakage Power[ \t]*=/ {print $5, $6}' $THIS_REPORTS_DIR/$*.rep`"
# TODO: add more


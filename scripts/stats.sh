#!/usr/bin/env bash
echo "-=-=- Macswitch Stats -=-=-"
echo -n "Lines of .sv: "
# cat | remove empty lines | count
find rtl -name "*.sv" -type f -exec cat {} + | grep '\S' | wc -l

echo -n "Lines of tb_*.v: "
find rtl -name "tb_*.sv" -type f -exec cat {} + | grep '\S' |  wc -l
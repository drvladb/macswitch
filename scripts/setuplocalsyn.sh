# setup local synthesis
mkdir -p synlib
cd synlib

if [[ ! -d MOSIS_SCMOS ]]; then
    git clone https://github.com/stineje/MOSIS_SCMOS
fi

echo "CAPI=2:
name: "ece337:tech:AMI_05_LIB"
description: "Standard cells for the AMI_05 library"

filesets:
    rtl:
        files:
            - \"./MOSIS_SCMOS/latest/cadence/lib/ami05/lib/osu05_stdcells.v\"
        file_type: verilogSource

targets:
    default:
        filesets:
            - rtl" > ami05.core
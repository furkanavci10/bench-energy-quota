#!/bin/sh
set -eu
mkdir -p build
iverilog -g2005 -s settlement_reference_probe -o build/settle bench/settlement_reference_probe.v
vvp build/settle "+settle_case=${1:-1}"

#!/bin/bash
# Reproduce the arbiter comparison. Usage (from the project root):  bash arbiter_study/run_all.sh
# Runs: (1) unit-level traffic sweep, (2) Design Compiler area/delay, (3) 16-node chip regression.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd); export ROOT
export WORK=/tmp/arbiter_study_$USER; mkdir -p $WORK
csh -f -c "source /home/linwanyi@vlab.usc.edu/ee577b/setup_v1721.csh; bash $ROOT/arbiter_study/scripts/run_unit.sh && bash $ROOT/arbiter_study/scripts/run_synth.sh && bash $ROOT/arbiter_study/scripts/run_chip.sh"
python3 $ROOT/arbiter_study/scripts/make_summary.py
echo "Results: $ROOT/arbiter_study/results/"

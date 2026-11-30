#!/usr/bin/env bash
cd /var/tmp/l2l/perf/pg-bench-4
if [ "$3" = fix ]; then PEREGRINE=/var/tmp/pt/_build/default/bin/main.exe SUF=.fix taskset -c 2,3 bash scripts/pg4.sh $1 $2 llvm
else taskset -c 2,3 bash scripts/pg4.sh $1 $2 $3; fi

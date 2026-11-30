#!/bin/bash
# build the wip file: LLVM_sim_cases_call.v with the reserved-slot part before End CallCases
S=/home/user/certirocq/theories/CodegenLLVM/LLVM_sim_cases_call.v
D=/var/tmp/bld/CodegenLLVM/LLVM_sim_rsv.v
n=$(grep -n "^End CallCases" $S | cut -d: -f1)
{ head -n $((n-1)) $S | sed "s/^From CertiRocq.CodegenLLVM Require Flatten_sem LLVM_sim LLVM_sim_cases_read./From CertiRocq.CodegenLLVM Require Flatten_sem LLVM_sim LLVM_sim_cases_read LLVM_sim_cases_constr./"; cat /var/tmp/rsv/rsv_part.v; echo; echo "End CallCases."; } > $D
export PATH=/var/tmp/pg-opam/pg/bin:$PATH
cd /var/tmp/bld && timeout 1500 rocq compile -R /var/tmp/pg-opam/pg/lib/coq/user-contrib/CertiRocq CertiRocq -R CodegenLLVM CertiRocq.CodegenLLVM CodegenLLVM/LLVM_sim_rsv.v 2>&1 | head -${1:-40} | sed "s/line \([0-9]*\)/line \1 (part $(( n - 1 )) offset)/"

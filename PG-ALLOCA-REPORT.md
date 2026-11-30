# PG-ALLOCA: entry-block allocas in CertiRocq's LLVM back end

Status: **done**. The pipeline moves the allocas of every function's entry block to the front of
the block for every program, and the back end's correctness theorem `LambdaANF_to_LLVM_correct` is
now stated and proved for the hoisted module; `Print Assumptions` is identical to the base, no
`Admitted`, no new `Axiom`. Regression tests c17 (outside the checked fragment) and c18 (in the
fragment) fail the alloca-order check with the base plugin and pass with the branch; the LLVM test
suite and corpus pass.

Run 1 (2026-11-29 23:45 – 2026-11-30 01:35 UTC) fixed programs outside the fragment and measured
Peregrine; it could not prove the hoisting. Run 2 (relaunch, 2026-11-30 03:23 – 05:15 UTC) proved it,
following the control note ("prove that hoist_prog preserves the semantics … the top-level theorem
extended over hoist_prog; Print Assumptions unchanged").

Base: peregrine-project/certirocq `peregrine` eee949ef628d99d6debb5f49976c8e267d193c10 (unchanged at
the end of run 2). Branches of spitters/certirocq:

* `work/pg-alloca` = 7911f0b. Its tree is the two-commit series on the base
  * bb37eaa "CodegenLLVM: put entry-block allocas first, and prove the hoisted module"
  * 7d6fadf "tests/llvm: check that entry-block allocas come first"

  The force push that would have replaced the branch by these two commits was refused by this
  session's permission policy, so `work/pg-alloca` is a fast-forward of run 1's branch (d5b8ecf,
  2694504, d16459b, then 7911f0b, whose tree equals 7d6fadf). The two clean commits are in
  `wip/PG-ALLOCA/run2/pr/0001-…patch`, `0002-…patch` (`git am` on `peregrine` reproduces them; the
  tree is the same as `work/pg-alloca`).
* `work/pg-alloca-notes`: this report, `PG-ALLOCA-progress.txt`, `wip/PG-ALLOCA/`.

Control file `cloud-tasks/PG-ALLOCA.ctl`: "note: relaunch …" at every check (the instructions above).
Pushes went to the remote `spitters` (spitters/certirocq): the session's checkout of certirocq has
`origin` = peregrine-project/certirocq, to which nothing was pushed.

| task | state |
|---|---|
| 1. locate the defect | done (run 1, §1) |
| 2. fix in the code generator, proofs kept | done: every program hoisted, theorem stated for the hoisted module and proved (§2, §3) |
| 3. regression test | done: c17, c18, `check_entry_allocas.py` on every program (§4) |
| 4. measurement | run 1 (Peregrine, 24 programs × 2 inputs); run 2 changes the output only for programs in the fragment (§5) |

## 1. The defect

`theories/CodegenLLVM/LambdaANF_to_LLVM.v`, `translate_cfg`: case `Eletapp` (lines 533–534 at the
base) emits `INSTR_Alloca` of the root array and the frame struct at the head of a non-tail call's
set-up code; case `Econstr`, chunk head (lines 421–422), at the head of the check block;
`prepend_code` (line 225) conses straight-line code onto the first block of the continuation, and
`mk_fun` takes that block as the entry block. So in an entry block a call that precedes a safepoint
(an `Eprim`, or an `Eletapp`) is followed by that safepoint's allocas. If LLVM inlines the call and
the inlined body branches, the entry block is split at the call; the allocas become dynamic and stop
tail-call elimination. iflazy (LLVM back end, Lean front): `call @bn_nat_decEq`, then
`%R-21 = alloca [1 x i64]`, `%R-37 = alloca {ptr, ptr, ptr}` in the entry block of `A123`; 7.3 s,
7.8 GB peak (run 1).

Base plugin (eee949e, the switch's installed plugin), `check_entry_allocas.py`:
c17: 6 entry-block allocas after a non-alloca instruction; c18: 6 (e.g. `A201`, line 321 after the
call at line 298). Branch: 0 in every program of the suite and corpus.

## 2. The fix

* `Hoist.v` (run 1): `hoist_prog` moves the static allocas (`INSTR_Alloca t []`) of each function's
  entry block in front of its other instructions, both orders kept; other blocks unchanged.
* `toplevel.v`: `LambdaANF_to_LLVM_Wrapper` emits `hoist_prog (flatten_prog (compile_prog …))` for
  every buildable program (the "outside the fragment" message is kept as information);
  `LambdaANF_to_LLVM_Wrapper_emitted` states it (replaces run 1's `…_fragment`).
* `LambdaANF_to_LLVM_statement.v`: `emitted := hoist_prog (flatten_prog (compile_prog …))`.
* Placement: the expected form (allocas of the entry block before its first non-alloca instruction);
  no dedicated first block was needed.

Diff against the base (bb37eaa + 7d6fadf): 19 files, +3066 −265, of which
`LLVM_sim_cases_call.v` +1967 (about 450 lines moved within the file: the `orig_runs` stepping and
the memory bookkeeping lemmas now precede `callee_run`).

## 3. Proof changes

The correctness proof follows the hoisted program:

* `Hoist_flat.v` (new): `flatten_prog (hoist_prog p) = hoist_prog (flatten_prog p)`
  (`flatten_hoist_prog`, `flat_def_hoist`), `cblock_hoist` (with the type conversion).
* `Hoist_emit.v` (new): `tr_allocas_ok`: the static allocas of the first block of
  `translate_cfg env chunk e fresh` are `ssname k 1` (array) / `ssname k 2` (frame) with
  `fresh <= k`, names pairwise distinct.
* `LLVM_sim.v`: `fun_def` is `conv_def (hoist_def (flat_def (mk_fun …)))`; new `sim_entry`: the
  simulation of an entry block without its allocas (`hd_rest`), in a state where their registers hold
  reserved blocks (`rsv_inv`: allocated, non-heap, outside the caller's root slots and the frames of
  the shadow stack, pairwise disjoint, in allocation order), with the frame condition
  `keeps_stack_x` (the reserved bytes exempt) in `sim_result_x`.
* `LLVM_sim_cases_call.v`: `run_allocas`, `entry_sim` (function entry: fresh blocks give
  `rsv_inv`, and `sim_entry` gives `sim_result` for the hoisted block), `callee_run` for hoisted
  bodies; `INV_link_rsv`, `la_pre_run_rsv` (spill and link with reserved slots, general in the
  previous-frame register), `la_frame_spec_rsv`, `sim_entry_letapp`; `gc_path_rsv`,
  `sim_entry_constr_head`, `sim_entry_constr`.
* `LLVM_sim_cases_read.v`: `sim_prepend_bind_entry`, `sim_entry_proj`, `sim_entry_prim_val`,
  `sim_entry_constr_nil`, and `sim_entry_lift` for `Ecase`, `Eapp`, `Ehalt`.
* `LLVM_sim_exp.v`: `sim_exp_both` (`sim_stmt ∧ sim_entry` by one induction on `bstep_e`);
  `sim_exp` gives `LLVM_toplevel_link.entry_result`, the form `sim_exp_statement` now asks for.
* `LLVM_toplevel_link.v`: `cdefs`, `main_cdef` hoisted, `entry_result`, `main_activation` for the
  hoisted `@certirocq_main`. `LLVM_convert.v`: `convert_emitted` for the hoisted module.
* The existing theorems keep their statements except that `emitted` (and with it
  `LambdaANF_to_LLVM_correct_statement`), `fun_def`, `cdefs`, `main_cdef` and `sim_exp_statement`
  now describe the hoisted module. `LLVM_nonvacuity*.v` build unchanged.

The key point of the proof: a safepoint's root array and frame are no longer fresh at the safepoint,
so the facts the original proof drew from freshness (disjointness from the heap, the caller's root
slots, the shadow-stack frames and `thread_info`; the frame condition) come from the reservation
invariant instead, and the activation-level `keeps_stack` follows because the reserved blocks were
fresh when the activation started.

`Print Assumptions LLVM_sim_exp.LambdaANF_to_LLVM_correct`, before (installed eee949e) and after (the
branch): identical text (`diff` empty; `wip/PG-ALLOCA/print-assumptions-before.txt`,
`print-assumptions-after-run2.txt`): `Classical_Prop.classic`, `functional_extensionality_dep`,
`proof_irrelevance`, `Eqdep.Eq_rect_eq.eq_rect_eq`, `ClassicalDedekindReals.sig_forall_dec`,
`ClassicalDedekindReals.sig_not_dec`, `PrimInt63.int`, `PrimInt63.lsr`, `PrimInt63.land`,
`PrimInt63.eqb`, `PrimFloat.float`, `PrimString.string`. No `Admitted`/`admit`/`Axiom` in
`theories/CodegenLLVM` (grep).

## 4. Regression test

* `tests/llvm-corpus/check_entry_allocas.py FILE.ll…` (run 1): exit 1 if in some function an
  entry-block alloca follows a non-alloca instruction.
* `tests/llvm/run.sh`: now runs the check on every program (failure `ALLOCA-ORDER`;
  `ALLOCA_CHECK=0` skips it).
* `c17_entry_allocas.v` (run 1): PrimInt63 call before a safepoint (outside the fragment).
* `c18_entry_allocas_fragment.v` (new): two non-tail calls of `dbl` in the entry block of `loop`, in
  the fragment; 18 collections; `EXPECTED: 1`.
* Base plugin: c17 and c18 fail the check (6 out-of-place allocas each). Branch plugin:
  corpus `checked` and `O2` all pass (c07, c13, c15 XFAIL), tests `plain`, `final-gc`, `O2` all
  pass, the alloca check passes on every program (logs `wip/PG-ALLOCA/run2/suite/`). `asan` was not
  run in run 2 (the image lacks `libclang_rt.asan`; run 1 ran asan on the same emitted code for every
  program outside the fragment, see below).
* Plugin built from the branch: theories' installed `.vo` reused except `CodegenLLVM/*` (built in
  the chain), `Compiler/pipeline`, `Extraction/extraction`; `make_plugin.sh plugins/plugin`; the
  installed plugin was moved aside for the tests and restored.

## 5. Measurements

Run 2 changes the emitted code only for programs in the checked fragment: for every other program
the pipeline already emitted `hoist_prog (flatten_prog (compile_prog …))` in run 1, and still does
(the code generator is unchanged; only the selection of the pass and the proofs changed). Of
PG-BENCH-4's 48 LLVM modules, run 1 found 47 outside the fragment (identical to pg-bin + PG-BENCH-4's
`hoist_allocas.py`) and one in it (`unit` k, a constant program with no safepoint after a call).
No new timing run was made; run 1's sweep (01:14–01:24 UTC, before = pg-bin e526773, after =
Peregrine built against run 1's branch) applies:

| program | input | before ms | after ms | after/before | before peak MB | after peak MB |
|---|---|---|---|---|---|---|
| binarytrees | k | 2339.8 | 2321.1 | 0.99 | 25.0 | 25.0 |
| binarytrees | l | 404.0 | 407.6 | 1.01 | 22.7 | 22.7 |
| const_fold | k | 3745.7 | 3803.2 | 1.02 | 322.6 | 322.6 |
| const_fold | l | 1702.7 | 1703.4 | 1.00 | 299.8 | 299.8 |
| cube | k | 763.5 | 762.0 | 1.00 | 10.0 | 10.0 |
| cube | l | 35.9 | 37.1 | 1.03 | 10.0 | 10.0 |
| demo0 | k | 0.9 | 0.9 | 0.98 | 10.0 | 10.0 |
| demo0 | l | 1.3 | 1.0 | 0.79 | 10.0 | 10.0 |
| demo1 | k | 1.1 | 1.1 | 0.98 | 10.0 | 10.0 |
| demo1 | l | 0.9 | 0.9 | 1.02 | 10.0 | 9.9 |
| demo1_tc | k | 1.1 | 1.1 | 1.02 | 10.0 | 10.0 |
| demo1_tc | l | 1.1 | 1.2 | 1.09 | 10.0 | 10.0 |
| demo2 | k | 215.3 | 220.4 | 1.02 | 10.0 | 10.0 |
| demo2 | l | 132.4 | 166.6 | 1.26 | 10.0 | 10.0 |
| even | k | 10.5 | 10.4 | 0.99 | 9.9 | 10.0 |
| even | l | 5.0 | 5.1 | 1.02 | 10.0 | 10.0 |
| iflazy | k | 2049.5 | 1911.1 | 0.93 | 9.9 | 9.9 |
| iflazy | l | 6584.9 | 112.9 | 0.02 | 7631.2 | 10.0 |
| list_sum_foldl | k | 1024.6 | 1041.6 | 1.02 | 385.4 | 385.4 |
| list_sum_foldl | l | 932.9 | 934.0 | 1.00 | 385.4 | 385.3 |
| list_sum_rev | k | 1013.4 | 1070.4 | 1.06 | 385.4 | 385.4 |
| list_sum_rev | l | 938.7 | 949.7 | 1.01 | 385.3 | 385.4 |
| P1Arith | k | 10.2 | 6.5 | 0.64 | 10.0 | 10.0 |
| P1Arith | l | 9.2 | 6.2 | 0.67 | 10.0 | 10.0 |
| P1BinaryTrees | k | 116.9 | 116.4 | 1.00 | 24.5 | 24.5 |
| P1BinaryTrees | l | 123.7 | 85.1 | 0.69 | 18.4 | 18.3 |
| P1Fannkuch | k | 91.1 | 102.0 | 1.12 | 10.0 | 9.9 |
| P1Fannkuch | l | 95.4 | 101.1 | 1.06 | 10.0 | 10.0 |
| P1Quicksort | k | 29.7 | 29.7 | 1.00 | 10.0 | 10.0 |
| P1Quicksort | l | 25.5 | 25.1 | 0.99 | 10.0 | 10.0 |
| P1Sieve | k | 113.9 | 144.6 | 1.27 | 10.0 | 10.0 |
| P1Sieve | l | 88.3 | 63.0 | 0.71 | 10.0 | 10.0 |
| rbmap_beans | k | 652.0 | 628.5 | 0.96 | 116.8 | 116.8 |
| rbmap_beans | l | 455.3 | 418.4 | 0.92 | 71.9 | 71.9 |
| rbmap_mono | k | 539.1 | 551.1 | 1.02 | 116.1 | 116.1 |
| rbmap_mono | l | 366.3 | 382.4 | 1.04 | 72.4 | 72.4 |
| rbmap_raw | k | 504.5 | 515.4 | 1.02 | 116.6 | 116.6 |
| rbmap_raw | l | 359.0 | 364.9 | 1.02 | 72.7 | 72.7 |
| rbmap_std | k | 688.9 | 735.1 | 1.07 | 110.4 | 110.4 |
| rbmap_std | l | 388.9 | 366.1 | 0.94 | 72.4 | 72.3 |
| triangle_acc | k | 150.9 | 157.4 | 1.04 | 10.0 | 10.0 |
| triangle_acc | l | 14.3 | 13.9 | 0.97 | 10.0 | 9.9 |
| triangle_foldl | k | 1020.1 | 1020.2 | 1.00 | 385.3 | 385.3 |
| triangle_foldl | l | 940.9 | 934.2 | 0.99 | 385.4 | 385.3 |
| triangle_rec | k | timeout (60 s) | timeout (60 s) | | | |
| triangle_rec | l | 746.5 | 731.6 | 0.98 | 917.3 | 917.3 |
| unit | k | 1.4 | 0.9 | 0.68 | 10.0 | 9.9 |
| unit | l | 0.9 | 1.0 | 1.06 | 10.0 | 10.0 |

* geometric mean after/before, input k: 0.984 over 23 programs; without iflazy 0.987 (22); range without iflazy 0.64-1.27
* geometric mean after/before, input l: 0.810 over 24 programs; without iflazy 0.958 (23); range without iflazy 0.67-1.26


iflazy l: 6585 → 113 ms, 7631 → 10 MB (58×; against PG-BENCH-4's native Lean time 78.5 ms, 1.44×).
The other programs change within run-to-run spread.

## 6. Build times and resources

* Run 2 setup: switch `pg-opam-6329e1050a5a` (download + unpack, 5 min).
* CodegenLLVM chain (29 files) against the installed CertiRocq, clean, `make -j2`: 3 min 18 s, rc 0, from the final tree
  (base chain, run 2: 2 min 27 s). Incremental rebuilds of `LLVM_sim_cases_call.v`: about 30 s.
* Plugin: `Compiler/pipeline` + extraction + plugin, about 2 min; LLVM corpus (checked, O2) and tests
  (plain, final-gc, O2): 3.5 min.
* Largest Rocq worker: 1.27 GB (watchdog limit 11 GB / 1 h never reached).

## 7. Draft pull-request description

```
Title: CodegenLLVM: put entry-block allocas first, with the correctness proof

The LLVM back end allocates the root array and the frame struct of a GC
safepoint at the safepoint (translate_cfg, cases Eletapp and chunk-head
Econstr). When a function's entry block calls a function or a primitive
before a later safepoint, that safepoint's allocas follow the call. If
LLVM inlines the call and the inlined body branches, the entry block is
split at the call: the allocas become dynamic, are not promoted, and keep
LLVM from eliminating tail calls, so a self-tail-recursive function uses
one machine frame per iteration. Example: iflazy n := if n = 0 then 42
else iflazy (n - 1), with Nat remapped to C functions whose fast path is
inlined from bitcode: 6.6 s and 7.6 GB of stack for n = 10^8; with the
allocas first, 0.11 s and 10 MB.

Changes:

- Hoist.v: hoist_prog moves the constant-size allocas of each function's
  entry block in front of the block's other instructions, keeping their
  order; other blocks are unchanged.
- toplevel.v: the pipeline emits hoist_prog (flatten_prog (compile_prog
  ...)) for every program (LambdaANF_to_LLVM_Wrapper_emitted).
- The correctness theorem LambdaANF_to_LLVM_correct is stated for the
  hoisted module (LambdaANF_to_LLVM_statement.emitted). Proof:
  - Hoist_flat.v: hoisting commutes with flattening and with the type
    conversion; Hoist_emit.v: the shape and distinct names of the
    emitter's entry-block allocas.
  - LLVM_sim.v: sim_entry, the simulation of an entry block without its
    allocas, in a state where they have run: their registers hold
    reserved blocks (rsv_inv), and the frame condition exempts the
    reserved bytes (keeps_stack_x).
  - LLVM_sim_cases_call.v: function entry (run_allocas, entry_sim,
    callee_run); the safepoints with reserved slots (la_pre_run_rsv,
    INV_link_rsv, la_frame_spec_rsv, gc_path_rsv); sim_entry for Eletapp
    and the chunk-head Econstr.
  - LLVM_sim_cases_read.v: sim_entry for Eproj, Eprim_val, nullary
    Econstr, and for Ecase, Eapp, Ehalt from sim_stmt.
  - LLVM_sim_exp.v: sim_stmt and sim_entry by one induction.
  - LLVM_toplevel_link.v, LLVM_convert.v: the hoisted definitions and the
    activation of the hoisted main.
  Print Assumptions LambdaANF_to_LLVM_correct is unchanged; no Admitted,
  no new Axiom.
- tests: check_entry_allocas.py checks every emitted module in
  tests/llvm/run.sh (ALLOCA-ORDER); c17 (a PrimInt63 call before a
  safepoint, outside the checked fragment) and c18 (a non-tail call before
  a safepoint, in the fragment).
- plugins/manifests/plugin-manifest: Hoist.

Testing: the CodegenLLVM proofs build; tests/llvm/run.sh (plain,
final-gc, O2) and run.sh -c (checked, O2) pass, c07, c13 and c15 rejected
as expected; every emitted module has its entry-block allocas first.
Before the change c17 and c18 each have 6 entry-block allocas after a
non-alloca instruction.

Not covered: allocas in non-entry blocks (case arms, chunk heads after a
match) are unchanged and still dynamic for LLVM.
```

## 8. Remaining

* Allocas in non-entry blocks (case arms, chunk heads after a call or a match) are still dynamic for
  LLVM; a function-wide reservation (one root array of the largest size and one frame per function,
  as CertiRocq's C back end does) would make every alloca static, with the same proof structure
  (`rsv_inv` for the activation instead of the entry block).
* `work/pg-alloca` is a fast-forward of run 1's branch (force push refused); the two-commit series
  for the pull request is in `wip/PG-ALLOCA/run2/pr/`.
* asan was not run in run 2.

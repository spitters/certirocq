# PG-ALLOCA: entry-block allocas in CertiRocq's LLVM back end

Status: **partial**. The defect is fixed in the code generator for every program outside the checked
fragment of the back end's correctness theorem (in particular every Peregrine program with remapped
constants, iflazy among them); programs in the fragment are emitted unchanged, exactly as the theorem
states, so no proof had to change and `Print Assumptions` is identical. What is not done: the hoisting
is not proved, so it is not applied to programs in the fragment (§6).

Run 1, 2026-11-29 23:45 – 2026-11-30 01:35 UTC. Base: peregrine-project/certirocq `peregrine`
eee949ef628d99d6debb5f49976c8e267d193c10 (unchanged at the end); branch `work/pg-alloca` of
spitters/certirocq created from it; final branch: two commits on the base, d5b8ecf (the fix) and
2694504 (the test). Control file `cloud-tasks/PG-ALLOCA.ctl`: absent at every check
(continue). Progress log: `PG-ALLOCA-progress.txt`.

| task | state |
|---|---|
| 1. locate the defect | done: small program and iflazy (§1) |
| 2. fix in the code generator, proofs kept | done for programs outside the checked fragment; theorem, proofs and assumptions unchanged; a new lemma links the pipeline to the theorem for programs in the fragment (§2, §3); the hoisting itself is unproved (§6) |
| 3. regression test | done: `tests/llvm-corpus/c17_entry_allocas.v`, `check_entry_allocas.py`, `run.sh` hook (§4) |
| 4. measurement | done: Peregrine rebuilt against the branch; iflazy and the 24 programs of PG-BENCH-4's LLVM column that Peregrine compiles, k and l inputs (§5) |

## 1. The defect

`theories/CodegenLLVM/LambdaANF_to_LLVM.v`, `translate_cfg`:

* case `Eletapp` (lines 533–534 at the base): the setup code of a non-tail call with live variables
  starts with `INSTR_Alloca` of the root array and of the frame struct;
* case `Econstr`, chunk head (lines 421–422): the check block starts with the same two allocas;
* `prepend_code` (line 225) conses the code of a straight-line construct (`Eproj`, `Eprim`,
  `Eprim_val`, `Eletapp`, nullary `Econstr`) onto the first block of its continuation, and `mk_fun`
  (line ~575) takes the first block of `translate_cfg`'s list as the entry block.

So in an entry block a call that precedes a safepoint (an `Eprim`, or an `Eletapp` with no live
variable, which pushes no frame) is followed by that safepoint's allocas.

* Small program (`wip/PG-ALLOCA/task1/alloca3.v`, installed plugin = base): function `loop`
  (`A196`), entry block `A8`: allocas (lines 158–159 of `alloca3.prog.ll`), the call of `dbl` (line
  174), the allocas of the second safepoint (lines 179–180).
* iflazy, LLVM l (pg-bin e526773 = CertiRocq eee949e): `A123`, entry block `A6`: `call
  @bn_nat_decEq(i64, i64)` (a primitive call, no `tinfo`: an `Eprim`), then `%R-21 = alloca [1 x
  i64]`, `%R-37 = alloca {ptr, ptr, ptr}`. Reproduced: 7.33 s, 7.8 GB peak (PG-BENCH-4: 8.6 s, 7.8 GB).

In the 48 modules of §5 (pg-bin), entry-block allocas follow a call in 26: in 21 modules only after a
call of a compiled function (an `Eletapp` with no live variable), in 4 only after a primitive call
(`Eprim`: P1Sieve k and l, binarytrees l, iflazy l), in binarytrees k after both.

## 2. The fix

Files (diff against eee949e: 10 files, +349 −7):

* `theories/CodegenLLVM/Hoist.v` (new, 160 lines): `hoist_prog` moves the constant-size allocas
  (`INSTR_Alloca t []`, the only form the emitter produces) of each function's entry block in front of
  the block's other instructions, keeping both orders; other blocks are unchanged. Lemmas (all
  closed, no axiom): `hoist_code_perm` (the new code is a permutation of the old),
  `hoist_code_allocas_first`, `hoist_code_id` (code with its allocas first is unchanged),
  `hoist_prog_entry_allocas_first` (every entry block of the result satisfies `allocas_first`),
  `hoist_def_shape` (prototype, arguments, other blocks, label, phis, terminator unchanged; code
  permuted).
* `theories/CodegenLLVM/toplevel.v`: `LambdaANF_to_LLVM_Wrapper` emits `m := flatten_prog
  (compile_prog ...)` when `llvm_fragmentb cenv prog` holds and `hoist_prog m` otherwise. New lemma
  `LambdaANF_to_LLVM_Wrapper_fragment`: for a buildable program that passes the check, the emitted
  module is `flatten_prog (compile_prog ...)`, the program of the theorem
  (`LambdaANF_to_LLVM_statement.emitted`); `llvm_fragmentb_sound` and `llvm_fragment_buildable`
  discharge the theorem's hypothesis and the premise. Examples `hoist_example_before` (the emitted
  entry block of a two-call program has allocas after a call) and `hoist_example_after`.
* `theories/CodegenLLVM/LambdaANF_to_LLVM_statement.v`: the comment of `emitted` (no code change).
* `theories/_CoqProject`, `plugins/manifests/plugin-manifest`: `Hoist` added (without the manifest
  entry the plugin does not link: undefined `camlCertirocq_plugin__Hoist`).
* `LLVM_PROOF.md`: the statement section and "Changes to the emitter" say what the pipeline emits;
  "Open points" records that the hoisting is unproved.

Why this placement. The expected form (entry-block allocas before the first non-alloca
instruction) is what `hoist_prog` produces. It is not applied to programs in the fragment because the
proof does not carry over (§6): any placement that fixes the defect moves an alloca across a call,
and a "dedicated first block" holding all allocas has the same obstacle. `body_ok` excludes `Eprim`,
so every program with a primitive call (every Peregrine program with remapped constants) is outside
the fragment, and the theorem says nothing about it; its code can change without a proof obligation.
A narrower variant was considered (placing only `Eprim` calls after their continuation's allocas
inside `translate_cfg`, which is proof-neutral because the `Eprim` case is vacuous); it fixes iflazy
but not the 22 modules with a compiled-function call first, so the pass was preferred.

## 3. Proofs and assumptions

No existing proof changed; no `Admitted`, no new `Axiom` (`grep` over `Hoist.v`, `toplevel.v`).
The CodegenLLVM chain (26 files, plus `Hoist.v`) builds against the switch's installed CertiRocq in
2 min 56 s with `make -j2` (`/var/tmp/bld`).

`Print Assumptions LambdaANF_to_LLVM_correct` before (installed eee949e `.vo`) and after (branch) are
identical (`diff` empty; `wip/PG-ALLOCA/print-assumptions-before.txt`, `-after.txt`):
`Classical_Prop.classic`, `functional_extensionality_dep`, `proof_irrelevance`,
`Eqdep.Eq_rect_eq.eq_rect_eq`, `ClassicalDedekindReals.sig_forall_dec`,
`ClassicalDedekindReals.sig_not_dec`, `PrimInt63.int`, `PrimInt63.lsr`, `PrimInt63.land`,
`PrimInt63.eqb`, `PrimFloat.float`, `PrimString.string`.
`Hoist.hoist_prog_entry_allocas_first`, `hoist_def_shape`, `hoist_code_id`: closed under the global
context. `toplevel.LambdaANF_to_LLVM_Wrapper_fragment`, `hoist_example_after`: only the primitive
types (`PrimInt63.*`, `PrimFloat.float`, `PrimString.string`), through the pipeline's definitions.

A first version (commit 7a98218, since replaced by the two final commits) applied `hoist_prog` to
every program; then the theorem no longer described the emitted code of programs in the fragment.

## 4. Regression test

* `tests/llvm-corpus/c17_entry_allocas.v`: `loop` starts with a PrimInt63 addition (an `Eprim`
  call of `prim_int63_add`), then a non-tail call of `step` with `k` and `c` live; `step` allocates
  `k mod 64` cells (164 collections). Value checked by `Example prog_expected` and the `EXPECTED:`
  line.
* `tests/llvm-corpus/check_entry_allocas.py FILE.ll...`: exit 1 if in some function an entry-block
  alloca follows a non-alloca instruction; reports allocas in other blocks.
* `tests/llvm/run.sh`: runs the check on the programs in `ALLOCA_CHECK` (default `c17`); failure
  `ALLOCA-ORDER`. Not on every program: programs in the fragment keep the emitter's placement.
* Before the fix (installed plugin, eee949e): c17's module has 6 entry-block allocas out of place (2
  after the primitive call, in `loop`). After: 0; c17 plain, O2, checked, asan: ok (gc_calls=164).
* Full suite with the plugin built from the branch (first version, all programs hoisted): tests
  plain/final-gc/O2/asan and corpus checked/asan/O2 all pass (c07, c13, c15 XFAIL); final version:
  the same, all pass, c17 included (`wip/PG-ALLOCA/suite/tests-final.log`, `corpus-final.log`). (The image lacked `libclang_rt.asan`; installed `libclang-rt-18-dev`.)

## 5. Measurements

Setup: Lean v4.36.0 and the package builds of catcrypt-cloud-cache release `ccf58a0fab36` in a
worktree of lean-to-lambdabox `work/mainline` 2d1722cf (`perf/pg-bench-4`; read access added for
the Lake dependencies pure-veir, PolyFun-work, metalean, veir-catcrypt-work; VeIR patched with
pure-veir's patch; `lake build B2Suite LeanToLambdaBox...` 65 jobs, PerfPrograms4), PG-BENCH-4's
emit files (`#erase` → k, `#erase_lcnf` → l). Baseline Peregrine: release pg-bin-e526773e4ae7.
Fixed Peregrine: peregrine-tool e526773 rebuilt (`make -j2 theory`, 16 min; `dune build`) against the
switch with the branch's CertiRocq installed (CodegenLLVM, `Compiler/pipeline.vo`, extraction).
Back end: PG-BENCH-4's `scripts/pg4.sh` LLVM column (`rt/remap_big.c` as bitcode, `llvm-link-18`,
`clang-18 -O2`). Timing: PG-BENCH-4's `scripts/time.sh` (value checked against
`results/expected.txt`, peak RSS, hyperfine `-N`), CPU 0, nothing else running, timeout 60 s.

Equivalence with PG-BENCH-4's script: of the 48 modules (24 programs × k, l) the fixed Peregrine's
are byte-identical to pg-bin's output post-processed by `hoist_allocas.py`, except `unit` k, which is
in the fragment and identical to pg-bin's unprocessed output. 7 programs (deriv, list_sum_foldr,
qsort, qsort_fin, qsort_single, unionfind, unionfind_noinline) are rejected by every Peregrine as in
PG-BENCH-3/4 (unrealised `Array`/`Int` axioms).

Sweep 01:14–01:24 UTC (`wip/PG-ALLOCA/measure/`; an earlier sweep with the first version, every
program hoisted, 00:34–00:44, gave the same picture: iflazy l 6528 → 130 ms). Before = pg-bin,
after = Peregrine built against the branch; median of hyperfine's runs, peak RSS. Every value agrees
with `results/expected.txt`; triangle_rec k times out in both (as in PG-BENCH-4).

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

iflazy l: 58× faster, peak memory 7631 MB → 10 MB; against PG-BENCH-4's native Lean time (78.5 ms,
another session) 1.44× (PG-BENCH-4 with `hoist_allocas.py`: 1.57×). The other programs change within
the run-to-run spread of this machine: `unit` k, whose two modules are identical, gives 0.68; the
modules of the other programs are identical to PG-BENCH-4's `llvmh` column, so table 4 of PG-BENCH-4
applies to them.

## 6. What remains

* **Programs in the fragment** keep the emitter's placement: `alloca3.v` of §1 (no primitive) is
  emitted byte-identically by the base and the final plugin, allocas after the call included. Proving `hoist_prog` needs a variant of `sim_stmt` for code
  whose root arrays and frames were allocated at the start of the activation: `la_pre_run` and
  `la_frame_spec_holds` (`LLVM_sim_cases_call.v`) and the chunk-head case of `LLVM_sim_cases_constr.v`
  use that the slots are fresh in the state where the expression starts (for `keeps_stack_slots` and
  the frames clause of `sim_result`), and `keeps_stack` would have to exempt the activation's own
  pre-allocated slots; every construct that can precede a safepoint in an entry block (`Eproj`,
  nullary `Econstr`, `Eprim_val`, `Eletapp`) needs the variant, the terminators follow from
  `sim_stmt`. An alloca cannot be commuted with a call locally: in Vellvm's concrete memory the
  address it returns depends on what the call allocated and freed.
* Allocas in non-entry blocks (case arms, chunk heads after a match) are still dynamic for LLVM
  (`check_entry_allocas.py` reports them: 20 in c17). The measured programs did not need them moved.
* `even` on `UInt64` (PG-BENCH-4, 57×) was not examined.

## 7. Draft pull-request description

```
Title: CodegenLLVM: put entry-block allocas first outside the checked fragment

The LLVM back end allocates the root array and the frame struct of a GC
safepoint at the safepoint (`translate_cfg`, cases `Eletapp` and chunk-head
`Econstr`). When a function's entry block calls a function or a primitive
before a later safepoint, that safepoint's allocas follow the call. If LLVM
inlines the call and the inlined body branches, the entry block is split at
the call and the allocas land in a later block: they become dynamic allocas,
are not promoted, and keep LLVM from eliminating tail calls, so a
self-tail-recursive function uses one machine frame per iteration. Example:
`iflazy n := if n = 0 then 42 else iflazy (n - 1)` with `Nat` remapped to C
functions whose fast path is inlined from bitcode: 6.6 s and 7.6 GB of stack
for n = 10^8; with the allocas first, 0.11 s and 10 MB.

Changes:

- `theories/CodegenLLVM/Hoist.v` (new): `hoist_prog` moves the constant-size
  allocas of each function's entry block in front of the block's other
  instructions, keeping their order; other blocks are unchanged. Proved:
  the new entry code is a permutation of the old, the result has its
  allocas first, code already in that form is unchanged.
- `theories/CodegenLLVM/toplevel.v`: `LambdaANF_to_LLVM_Wrapper` applies
  `hoist_prog` to programs outside the checked fragment of the correctness
  theorem (`llvm_fragmentb = false`), among them every program with a
  primitive call. Programs in the fragment are emitted unchanged;
  `LambdaANF_to_LLVM_Wrapper_fragment` states that for them the emitted
  module is `flatten_prog (compile_prog ...)`, the program of
  `LambdaANF_to_LLVM_correct`.
- No proof changes. `Print Assumptions LambdaANF_to_LLVM_correct` is
  unchanged; the new lemmas use no axiom.
- `plugins/manifests/plugin-manifest`: `Hoist`.
- `LLVM_PROOF.md`: what the pipeline emits; the hoisting is an open point
  (its proof needs a variant of the simulation for root slots allocated at
  the start of the activation, since an alloca cannot be moved across a call
  locally in Vellvm's concrete memory model).
- Tests: `tests/llvm-corpus/c17_entry_allocas.v` (a PrimInt63 call before a
  safepoint in an entry block) and `check_entry_allocas.py`, run by
  `tests/llvm/run.sh` on the programs in `ALLOCA_CHECK` (default c17).

Testing: the CodegenLLVM proofs build; `tests/llvm/run.sh` plain, final-gc,
asan, O2 and `run.sh -c` checked, asan, O2 pass (c07, c13, c15 rejected as
expected). Before the change c17's module has 6 entry-block allocas out of
place; after, none.

Not covered: programs in the fragment keep the emitter's placement, so an
entry block with a non-tail call without live variables before a safepoint
still has allocas after the call there. Allocas in non-entry blocks are
unchanged.
```

## 8. Build times

* opam switch restore (release pg-opam-6329e1050a5a): 5 min; CodegenLLVM chain: 3 min (-j2);
  plugin from the branch: extraction 25 s, OCaml 4 s (installed `.vo` reused for unchanged modules);
  LLVM test suite: about 10 min; peregrine-tool theory 16 min (-j2), dune 20 s; Lean setup 6 min,
  `lake build` 2 min; PG-BENCH-4 builds (186 entries) 48 s; timed sweep 10 min.
* Largest worker seen: a rocqworker of the peregrine-tool build, 1.6 GB; no limit was reached.

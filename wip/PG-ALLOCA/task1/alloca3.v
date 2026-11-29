From CertiRocq.Plugin Require Import CertiRocq.
Fixpoint dbl (n : nat) : nat := match n with 0 => 0 | S m => S (S (dbl m)) end.
Fixpoint loop (k n : nat) : nat :=
  let a := dbl n in let b := dbl a in
  match k with 0 => Nat.add a b | S k' => loop k' (Nat.sub b a) end.
Definition prog := loop 3 1.
CertiRocq Compile LLVM prog.

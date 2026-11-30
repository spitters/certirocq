
  (* ================================================================ *)
  (** ** Safepoints with reserved slots

      The root array and the frame struct of a safepoint are allocated at
      the start of the activation (the allocas of the entry block are
      hoisted) and are bound to the safepoint's registers when the safepoint
      code runs.  The reserved bytes are allocated, outside the heap,
      outside the caller's root slots [rs] and outside the frames of the
      shadow stack from [fp]. *)

  Definition rsv_bytes (pR : ptr) (nr : nat) (pF : ptr) (a : Z) : Prop :=
    (ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat nr) \/ (ptr_to_int pF <= a < ptr_to_int pF + 24).

  Definition rsv_ok (st : state) (fp : ptr) (rs : list ptr) (pR : ptr) (nr : nat) (pF : ptr) : Prop :=
    (forall a, ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat nr ->
       exists aid, aid_at st a = Some aid /\ access_allowed (ptr_provenance pR) aid = true) /\
    (forall a, ptr_to_int pF <= a < ptr_to_int pF + 24 ->
       exists aid, aid_at st a = Some aid /\ access_allowed (ptr_provenance pF) aid = true) /\
    (forall a, rsv_bytes pR nr pF a -> ~ in_heap st a /\ ~ slot_bytes rs a) /\
    (forall frs, LLVM_sim.chain st fp frs -> forall f, In f frs ->
       forall a, LLVM_sim.frame_bytes f a -> ~ rsv_bytes pR nr pF a) /\
    (ptr_to_int pR + 8 * Z.of_nat nr <= ptr_to_int pF \/ ptr_to_int pF + 24 <= ptr_to_int pR) /\
    ptr_to_int pR + 8 * Z.of_nat nr < 2^64 /\ ptr_to_int pF + 24 <= 2^64 /\ 0 < ptr_to_int pF.

  (** [INV_link] for a frame and root slots that were allocated before:
      instead of their freshness, their disjointness from the frames of the
      old shadow stack. *)
  Lemma INV_link_rsv st st2 W fp rs vs alloc limit f e s rs1 zs1 vs1 :
    INV st fp rs vs ->
    LLVM_sim.mstep st st2 W ->
    (forall a, W a -> mutator_writes st tinfo a) ->
    field st tinfo off_alloc alloc -> field st tinfo off_limit limit ->
    field st2 tinfo off_alloc alloc ->
    field st2 tinfo off_fp f ->
    LLVM_sim.frame_fields st2 f e s fp ->
    slots_from st2 s e rs1 ->
    Forall2 (reads_word st2) rs1 zs1 ->
    Forall2 (stable_repr st) vs1 zs1 ->
    (forall a, LLVM_sim.frame_bytes f a -> alloc_nonheap st2 a /\ ~ slot_bytes (rs1 ++ rs) a) ->
    (forall a, slot_bytes rs1 a -> alloc_nonheap st2 a) ->
    (forall frs, LLVM_sim.chain st fp frs -> forall g, In g frs ->
       forall a, LLVM_sim.frame_bytes g a -> ~ slot_bytes rs1 a) ->
    INV st2 f (rs1 ++ rs) (vs1 ++ vs).
  Proof.
    intros HI Hm HW Ha Hl Ha2 Hf2 Hff Hsl Hrd Hst Hfb Hsb Hold.
    pose proof HI as (Hhi & Hok & Hmem & Hdis & Hfp & Hss & Hsk & Hroots).
    assert (HWh : forall a, W a -> in_heap st a)
      by (intros a Ha'; eapply (LLVM_sim.mutator_in_heap tinfo Htinfo_range); eauto).
    destruct (LLVM_sim.stack_ok_mstep _ _ _ _ _ Hm HWh Hss Hsk) as [Hss2 Hsk2].
    assert (Hss' : shadow_stack st2 f (rs1 ++ rs)) by (eapply LLVM_sim.shadow_stack_link; eauto).
    destruct (LLVM_sim.alloc_le_limit tinfo st alloc limit Hok Ha Hl) as [Hle Hal].
    destruct (LLVM_sim.INV_mstep_gen cenv fds heap_inv G tinfo Hmut Htinfo_range
                st st2 W fp rs vs alloc alloc limit f (rs1 ++ rs) HI Hm HW Ha Hl Ha2
                ltac:(lia) Hal eq_refl Hf2 Hss') as (H1 & H2 & H3 & H4 & _ & Hsk' & Hroots' & Hn2 & Hnob).
    split; [exact H1|split; [exact H2|split; [exact H3|split; [exact H4|split; [exact Hf2|
      split; [exact Hss'|split]]]]]].
    - destruct Hsk' as ((frs & Hc & Hfr & Hfs) & Hsl').
      destruct Hsk as ((frs0 & Hc0 & Hfr0 & _) & _).
      assert (Hfrs : frs0 = frs).
      { destruct (LLVM_sim.shadow_stack_chain st st2 fp rs frs0 Hss Hc0) as [_ Hc0'].
        { intros g Hg. eapply LLVM_sim.mstep_same_bytes_nonheap; [exact Hm|exact HWh|].
          intros a Ha'. apply (Hfr0 g Hg). exact Ha'. }
        eapply chain_det; [exact Hc0'|exact Hc]. }
      subst frs0.
      split.
      + exists (f :: frs). split.
        { destruct Hff as (Hnz & _ & _ & Hp). apply (LLVM_sim.chain_cons st2 f fp frs); auto. }
        split.
        * intros g [<-|Hg] a Ha'; [apply (Hfb a Ha')|apply (Hfr g Hg a Ha')].
        * intros g [<-|Hg] a Ha'; [apply (Hfb a Ha')|].
          intros (r & Hr & Hra). apply in_app_iff in Hr. destruct Hr as [Hr|Hr].
          -- apply (Hold frs Hc0 g Hg a Ha'). exists r. auto.
          -- apply (Hfs g Hg a Ha'). exists r. auto.
      + intros a (r & Hr & Hra). apply in_app_iff in Hr. destruct Hr as [Hr|Hr].
        * apply Hsb. exists r. auto.
        * apply Hsl'. exists r. auto.
    - apply (LLVM_sim.roots_ok_app cenv fds G tinfo st2 rs1 zs1 vs1 rs vs); [exact Hrd| |exact Hroots'].
      eapply Forall2_impl; [|exact Hst]. intros v z Hz. eapply LLVM_sim.stable_repr_mono; eauto.
      destruct Hm as (E & _). exact E.
  Qed.

  Definition la_pre_rest (env : nenv) (fresh : positive) (roots : list var) : code dtyp :=
    tl (tl (la_pre env fresh roots)).

  (** The safepoint set-up of [Eletapp] without its two allocas, the root
      array [pR] and the frame [pF] being reserved and bound to the
      safepoint's registers: the same result as [la_pre_run], with the
      reserved bytes in place of fresh ones. *)
  Lemma la_pre_run_rsv va env fresh roots SV rho sf stk st fp rs vs pR pF :
    INV st fp rs vs -> LLVM_sim.tinfo_local tinfo sf ->
    (forall r, In r roots -> SV r /\ is_fun fs r = false) -> env_rel SV rho env sf st ->
    (forall y k, env y <> ssname fresh k) -> (forall y, Flatten_sem.is_flat (env y) = false) ->
    RM.find (ssname fresh 1) (stack_vars sf) = Some (Ptr pR) ->
    RM.find (ssname fresh 2) (stack_vars sf) = Some (Ptr pF) ->
    rsv_ok st fp rs pR (length roots) pF ->
    exists st8 fF eR sR rs1 vs1 a_fp,
      orig_runs va stk G (la_pre_rest env fresh roots) st sf st8
                (upd_local_sf sf (Maps.add (ssname fresh 3) (Ptr fp) (stack_vars sf))) /\
      INV st8 fF (rs1 ++ rs) (vs1 ++ vs) /\
      LLVM_sim.frame_fields st8 fF eR sR fp /\ slots_from st8 sR eR rs1 /\
      length rs1 = length roots /\ length vs1 = length roots /\
      Forall2 (fun r v => M.get r rho = Some v) roots vs1 /\
      (forall i r, nth_error rs1 i = Some r -> exists q, ptr_off pR (8 * Z.of_nat i) q /\ ptr_to_int r = ptr_to_int q) /\
      (forall a, ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat (length roots) ->
         exists aid, aid_at st8 a = Some aid /\ access_allowed (ptr_provenance pR) aid = true) /\
      ptr_to_int pR + 8 * Z.of_nat (length roots) < 2^64 /\
      ptr_off tinfo off_fp a_fp /\
      heap_of st8 = heap_of st /\ frames_of st8 = frames_of st /\
      (forall a, aid_at st8 a = aid_at st a) /\
      (forall a, ~ rsv_bytes pR (length roots) pF a -> ~ field_addr tinfo off_fp a ->
         IntMaps.lookup a (mem_of st8) = IntMaps.lookup a (mem_of st)) /\
      (forall a, slot_bytes rs1 a \/ LLVM_sim.frame_bytes fF a -> rsv_bytes pR (length roots) pF a).
  Proof.
    intros HI Htl Hroots Henv HnR Hnf HfR HfF Hrsv.
    set (nr := length roots) in *.
    destruct Hrsv as (HaR & HaF & Hrnh & Hrfr & HRF & HRend & HFend & HFpos).
    pose proof HI as (Hhi & Hok0 & Hmem & Hdis & (a_fp & Hafp & Hrfp) & Hss & Hsk & Hroots0).
    pose proof (LLVM_sim.ptr_off_int _ _ _ Hafp) as Eafp.
    assert (Hwfp : writable_word st a_fp)
      by (pose proof Hok0 as (Hf1 & _); apply (Hf1 off_fp a_fp); [simpl; auto 6|exact Hafp]).
    assert (Hafp_h : forall a, ptr_to_int a_fp <= a < ptr_to_int a_fp + 8 -> in_heap st a).
    { intros a Ha. eapply (LLVM_sim.field_addr_in_heap tinfo Htinfo_range st off_fp); [exact Hok0|simpl; auto 6|].
      unfold field_addr. lia. }
    assert (Hafp_r : forall a, ptr_to_int a_fp <= a < ptr_to_int a_fp + 8 -> ~ rsv_bytes pR nr pF a).
    { intros a Ha Hr. apply (proj1 (Hrnh a Hr)), Hafp_h, Ha. }
    assert (HrR : forall a, ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat nr -> rsv_bytes pR nr pF a)
      by (intros a Ha; left; exact Ha).
    assert (HrF : forall a, ptr_to_int pF <= a < ptr_to_int pF + 24 -> rsv_bytes pR nr pF a)
      by (intros a Ha; right; exact Ha).
    pose proof (ptr_to_int_range pR) as HpRr. pose proof (ptr_to_int_range pF) as HpFr.
    (* 3. spill *)
    destruct (roots_vals SV rho env sf st roots Hroots Henv) as (vs1 & ws & Hws & Hvs1 & Hget1).
    assert (Hlen_ws : length ws = nr) by (symmetry; exact (Forall2_length Hws)).
    assert (Hslw : slots_ok (fun q _ => writable_word st q) pR 0 ws).
    { apply slots_ok_intro. intros k w Hk. cbn [Nat.add].
      assert (Hkl : (k < nr)%nat) by (rewrite <- Hlen_ws; apply nth_error_Some; rewrite Hk; discriminate).
      destruct (LLVM_sim.ptr_off_ex pR (8 * Z.of_nat k)) as [q Hq]; [lia|].
      exists q. split; [exact Hq|].
      pose proof (LLVM_sim.ptr_off_int _ _ _ Hq) as Eq. pose proof (LLVM_sim.ptr_off_prov _ _ _ Hq) as Pq.
      apply LLVM_sim_cases_constr.writable_word_of; [lia|]. intros b Hb. rewrite Pq. apply HaR. lia. }
    destruct (slots_ok_ptrs _ _ _ _ Hslw) as (qs & Hqs & Hlq & Wq).
    assert (Hst3 := spill_stores env (ssname fresh 1) (N.of_nat nr) 0 roots ws pR qs sf stk G
                      (fun st0 => exp_eval_local st0 sf stk G (Some dptr) _ HfR) Hws
                      ltac:(cbn [Nat.add]; change (length roots) with nr; lia) Hqs Hlq).
    destruct (stores_orig va sf stk G _ _ st Hst3) as (st3 & Hor3 & Hwp3 & Hrd3 & Haid3).
    { apply spill_ok; [apply noflat_ss|exact Hnf]. }
    { exact Wq. }
    { eapply slot_ptrs_disj, Hqs. }
    rewrite map_fst_combine in Hwp3 by exact Hlq.
    assert (HqR : forall q, In q qs -> forall a, ptr_to_int q <= a < ptr_to_int q + 8 ->
                    ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat nr).
    { intros q Hq a Ha. apply In_nth_error in Hq. destruct Hq as [k Hk].
      assert (Hkl : (k < nr)%nat) by (rewrite <- Hlen_ws, <- Hlq; apply nth_error_Some; rewrite Hk; discriminate).
      pose proof (slot_ptrs_nth _ _ _ Hqs k q Hk) as Hoq. cbn [Nat.add] in Hoq.
      rewrite (LLVM_sim.ptr_off_int _ _ _ Hoq) in Ha. lia. }
    assert (Hout3 : forall a, ~ rsv_bytes pR nr pF a -> IntMaps.lookup a (mem_of st3) = IntMaps.lookup a (mem_of st)).
    { intros a Ha. destruct Hwp3 as (_ & _ & _ & Ho & _). apply Ho. apply Forall_forall.
      intros q Hq Hqa. apply Ha, HrR, (HqR q Hq a Hqa). }
    assert (HwF : forall off q, ptr_off pF off q -> 0 <= off -> off + 8 <= 24 -> writable_word st3 q).
    { intros off q Hq H0 H1. destruct Hwp3 as (_ & _ & _ & _ & Hw & _). apply Hw.
      pose proof (LLVM_sim.ptr_off_int _ _ _ Hq) as Eq. pose proof (LLVM_sim.ptr_off_prov _ _ _ Hq) as Pq.
      apply LLVM_sim_cases_constr.writable_word_of; [lia|]. intros b Hb. rewrite Pq. apply HaF. lia. }
    (* 4. frame.end := &roots[nr] *)
    destruct (LLVM_sim.ptr_off_ex pR (8 * Z.of_nat nr)) as [eP HeP]; [lia|].
    assert (Hev4 : exp_eval st3 sf stk G (Some dptr) (gepA nr (ssname fresh 1) nr) (Ptr eP)).
    { unfold gepA, locE. eapply exp_eval_gep_arr; [lia|apply exp_eval_local, HfR|exact HeP]. }
    assert (HpF0 : ptr_off pF (8 * Z.of_nat 0) pF) by apply LLVM_sim.ptr_off_0.
    assert (HevF0 : forall st0, exp_eval st0 sf stk G (Some dptr) (gepF (ssname fresh 2) 0) (Ptr pF)).
    { intros st0. unfold gepF, locE. eapply exp_eval_gep_frame; [lia|apply exp_eval_local, HfF|exact HpF0]. }
    destruct (instr_store_ptr_aid va 0%Z _ _ eP pF st3 sf stk G Hev4 (HevF0 st3) (HwF 0 pF HpF0 ltac:(lia) ltac:(lia)))
      as (st4 & eR & Hrun4 & HreR & EeR & PeR & Hwp4 & Haid4).
    (* 5. frame.start := &roots[0] *)
    assert (HpR0 : ptr_off pR (8 * Z.of_nat 0) pR) by apply LLVM_sim.ptr_off_0.
    assert (Hev5 : exp_eval st4 sf stk G (Some dptr) (gepA nr (ssname fresh 1) 0) (Ptr pR)).
    { unfold gepA, locE. eapply exp_eval_gep_arr; [lia|apply exp_eval_local, HfR|exact HpR0]. }
    destruct (LLVM_sim.ptr_off_ex pF 8) as [pF8 HpF8]; [lia|].
    assert (HevF8 : forall st0, exp_eval st0 sf stk G (Some dptr) (gepF (ssname fresh 2) 1) (Ptr pF8)).
    { intros st0. unfold gepF, locE. eapply exp_eval_gep_frame; [lia|apply exp_eval_local, HfF|exact HpF8]. }
    assert (Hw5 : writable_word st4 pF8) by (apply Hwp4; apply (HwF 8 pF8 HpF8); lia).
    destruct (instr_store_ptr_aid va 0%Z _ _ pR pF8 st4 sf stk G Hev5 (HevF8 st4) Hw5)
      as (st5 & sR & Hrun5 & HrsR & EsR & PsR & Hwp5 & Haid5).
    pose proof (LLVM_sim.ptr_off_int _ _ _ HpF8) as EpF8.
    (* 6. prev := tinfo->fp *)
    assert (HevT : forall st0 sf0, RM.find (Name "tinfo") (stack_vars sf0) = Some (Ptr tinfo) ->
                     exp_eval st0 sf0 stk G (Some dptr) (gepT 4) (Ptr a_fp)).
    { intros st0 sf0 H. unfold gepT, locE. eapply exp_eval_gep_tinfo; [right; right; left; reflexivity|apply exp_eval_local, H|exact Hafp]. }
    pose proof Hwp4 as (Eh4 & Ef4 & _ & Hout4 & _ & Hrw4 & Hrp4).
    pose proof Hwp5 as (Eh5 & Ef5 & _ & Hout5 & _ & Hrw5 & Hrp5).
    assert (Hout5' : forall a, ~ rsv_bytes pR nr pF a -> IntMaps.lookup a (mem_of st5) = IntMaps.lookup a (mem_of st)).
    { intros a Ha. rewrite Hout5, Hout4, Hout3 by (try exact Ha; intros Hb; apply Ha, HrF;
        first [rewrite EpF8 in Hb; lia | lia]). reflexivity. }
    assert (Hrfp5 : reads_ptr st5 a_fp fp).
    { eapply reads_ptr_frame; [exact Hrfp|]. intros a Ha. apply Hout5', Hafp_r, Ha. }
    set (sf6 := upd_local_sf sf (Maps.add (ssname fresh 3) (Ptr fp) (stack_vars sf))).
    assert (Hrun6 : runs ctx (denote_instr (IId (ssname fresh 3), INSTR_Load dptr (dptr, gepT 4) [], []) va)
                      (st5, ((sf, stk), G)) (st5, ((sf6, stk), G)) tt)
      by (apply (instr_load_ptr ctx va _ _ a_fp fp); [apply HevT, Htl|exact Hrfp5]).
    assert (Hfind6 : forall r, r <> ssname fresh 3 -> RM.find r (stack_vars sf6) = RM.find r (stack_vars sf)).
    { intros r Hr. unfold sf6. rewrite stack_vars_upd, rfind_add_neq; [reflexivity|]. intros E. apply Hr. symmetry. exact E. }
    assert (Hss3 : ssname fresh 3 <> ssname fresh 2 /\ ssname fresh 3 <> ssname fresh 1).
    { split; intros E; apply ssname_inj in E; lia. }
    (* 7. frame.prev := prev *)
    destruct (LLVM_sim.ptr_off_ex pF 16) as [pF16 HpF16]; [lia|].
    pose proof (LLVM_sim.ptr_off_int _ _ _ HpF16) as EpF16.
    assert (HevF16 : forall st0, exp_eval st0 sf6 stk G (Some dptr) (gepF (ssname fresh 2) 2) (Ptr pF16)).
    { intros st0. unfold gepF, locE. eapply exp_eval_gep_frame; [lia|apply exp_eval_local|exact HpF16].
      rewrite Hfind6 by (intros E; apply (proj1 Hss3); symmetry; exact E). exact HfF. }
    assert (HevP : forall st0, exp_eval st0 sf6 stk G (Some dptr) (locE (ssname fresh 3)) (Ptr fp)).
    { intros st0. apply exp_eval_local. unfold sf6. rewrite stack_vars_upd. apply rfind_add_eq. }
    assert (Hw7 : writable_word st5 pF16).
    { apply Hwp5, Hwp4. apply (HwF 16 pF16 HpF16); lia. }
    destruct (instr_store_ptr_aid va 0%Z _ _ fp pF16 st5 sf6 stk G (HevP st5) (HevF16 st5) Hw7)
      as (st7 & prv & Hrun7 & Hrprv & Eprv & Pprv & Hwp7 & Haid7).
    assert (prv = fp).
    { apply LLVM_sim.ptr_ext; [exact Eprv|]. rewrite Pprv. symmetry. eapply reads_ptr_wild; exact Hrfp. }
    subst prv.
    pose proof Hwp7 as (Eh7 & Ef7 & _ & Hout7 & _ & Hrw7 & Hrp7).
    assert (Hout7' : forall a, ~ rsv_bytes pR nr pF a -> IntMaps.lookup a (mem_of st7) = IntMaps.lookup a (mem_of st)).
    { intros a Ha. rewrite Hout7 by (intros Hb; apply Ha, HrF; rewrite EpF16 in Hb; lia). apply Hout5', Ha. }
    assert (Haid07 : forall a, aid_at st7 a = aid_at st a).
    { intros a. rewrite Haid7, Haid5, Haid4, Haid3. reflexivity. }
    assert (Eh07 : heap_of st7 = heap_of st).
    { pose proof Hwp3 as (Eh3 & _). congruence. }
    assert (Ef07 : frames_of st7 = frames_of st).
    { pose proof Hwp3 as (_ & Ef3 & _). congruence. }
    (* the invariant before linking: only reserved bytes were written *)
    assert (HI7 : INV st7 fp rs vs).
    { apply (INV_transfer st st7 fp rs vs HI Eh07).
      - intros a Ha. apply Hout7'. intros Hr. exact (proj1 (Hrnh a Hr) Ha).
      - intros frs Hc f Hf a Ha. apply Hout7'. exact (Hrfr frs Hc f Hf a Ha).
      - intros a Ha. apply Hout7'. intros Hr. exact (proj2 (Hrnh a Hr) Ha).
      - intros a. unfold in_frames. rewrite Ef07. exact (fun H => H). }
    (* 8. tinfo->fp := frame *)
    assert (HevF : forall st0, exp_eval st0 sf6 stk G (Some dptr) (locE (ssname fresh 2)) (Ptr pF)).
    { intros st0. apply exp_eval_local. rewrite Hfind6 by (intros E; apply (proj1 Hss3); symmetry; exact E). exact HfF. }
    assert (Htl6 : RM.find (Name "tinfo") (stack_vars sf6) = Some (Ptr tinfo)) by (rewrite Hfind6 by discriminate; exact Htl).
    assert (Hw8 : writable_word st7 a_fp).
    { eapply writable_word_aid; [exact Hwfp|]. intros a _. apply Haid07. }
    destruct (instr_store_ptr_aid va 0%Z _ _ pF a_fp st7 sf6 stk G (HevF st7) (HevT st7 sf6 Htl6) Hw8)
      as (st8 & fF & Hrun8 & HrfF & EfF & PfF & Hwp8 & Haid8).
    pose proof Hwp8 as (Eh8 & Ef8 & _ & Hout8 & _ & Hrw8 & Hrp8).
    assert (Hd_afp : forall p, (forall a, ptr_to_int p <= a < ptr_to_int p + 8 -> rsv_bytes pR nr pF a) -> disj8 p a_fp).
    { intros p Hp. apply (disj8_of p a_fp (rsv_bytes pR nr pF)); [exact Hp|exact Hafp_r]. }
    assert (Hd_RF : forall p q, (forall a, ptr_to_int p <= a < ptr_to_int p + 8 -> ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat nr) ->
                                (forall a, ptr_to_int q <= a < ptr_to_int q + 8 -> ptr_to_int pF <= a < ptr_to_int pF + 24) ->
                                disj8 p q).
    { intros p q Hp Hq. apply (disj8_of p q (fun a => ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat nr)); [exact Hp|].
      intros a Ha Hb. specialize (Hq a Ha). lia. }
    (* the frame's fields *)
    assert (HreR8 : reads_ptr st8 pF eR).
    { apply Hrp8; [|apply Hd_afp; intros a Ha; apply HrF; lia].
      apply Hrp7; [|unfold disj8; lia]. apply Hrp5; [exact HreR|unfold disj8; lia]. }
    assert (HrsR8 : reads_ptr st8 pF8 sR).
    { apply Hrp8; [|apply Hd_afp; intros a Ha; apply HrF; lia]. apply Hrp7; [exact HrsR|unfold disj8; lia]. }
    assert (Hrprv8 : reads_ptr st8 pF16 fp).
    { apply Hrp8; [exact Hrprv|apply Hd_afp; intros a Ha; apply HrF; lia]. }
    assert (Hff : LLVM_sim.frame_fields st8 fF eR sR fp).
    { split; [lia|]. split.
      { eapply reads_ptr_wild'; [exact HreR8|exact EfF|exact PfF]. }
      split.
      - destruct (LLVM_sim.ptr_off_ex fF 8) as [a Ha]; [lia|]. exists a. split; [exact Ha|].
        eapply reads_ptr_wild'; [exact HrsR8| |].
        + rewrite (LLVM_sim.ptr_off_int _ _ _ Ha). lia.
        + rewrite (LLVM_sim.ptr_off_prov _ _ _ Ha). exact PfF.
      - destruct (LLVM_sim.ptr_off_ex fF 16) as [a Ha]; [lia|]. exists a. split; [exact Ha|].
        eapply reads_ptr_wild'; [exact Hrprv8| |].
        + rewrite (LLVM_sim.ptr_off_int _ _ _ Ha). lia.
        + rewrite (LLVM_sim.ptr_off_prov _ _ _ Ha). exact PfF. }
    (* the root slots *)
    pose proof (LLVM_sim.ptr_off_int _ _ _ HeP) as EeP.
    destruct (slots_build st8 nr sR eR ltac:(lia) ltac:(pose proof (ptr_to_int_range eR); lia))
      as (rs1 & Hsl & Hlrs1 & Hnth1).
    assert (Hrs1 : forall i r, nth_error rs1 i = Some r ->
                     ptr_to_int r = ptr_to_int pR + 8 * Z.of_nat i /\ ptr_provenance r = wildcard_prov).
    { intros i r H. specialize (Hnth1 i r H).
      rewrite (LLVM_sim.ptr_off_int _ _ _ Hnth1), (LLVM_sim.ptr_off_prov _ _ _ Hnth1). split; [lia|exact PsR]. }
    assert (Hrd8 : Forall2 (reads_word st8) rs1 ws).
    { apply Forall2_of_nth; [lia|]. intros i r w Hr Hw.
      assert (Hi : (i < nr)%nat) by (rewrite <- Hlrs1; apply nth_error_Some; rewrite Hr; discriminate).
      destruct (nth_error qs i) as [q|] eqn:Hq; [|apply nth_error_None in Hq; lia].
      pose proof (slot_ptrs_nth _ _ _ Hqs i q Hq) as Hoq. cbn [Nat.add] in Hoq.
      pose proof (LLVM_sim.ptr_off_int _ _ _ Hoq) as Eq.
      assert (Hrq3 := Forall_combine_nth _ _ _ _ _ _ Hrd3 Hq Hw). cbn in Hrq3.
      assert (Hqb : forall a, ptr_to_int q <= a < ptr_to_int q + 8 -> ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat nr).
      { intros a Ha. lia. }
      assert (Hrq8 : reads_word st8 q w).
      { apply Hrw8; [|apply Hd_afp; intros a Ha; apply HrR, Hqb, Ha].
        apply Hrw7; [|apply Hd_RF; [exact Hqb|intros a Ha; lia]].
        apply Hrw5; [|apply Hd_RF; [exact Hqb|intros a Ha; lia]].
        apply Hrw4; [exact Hrq3|apply Hd_RF; [exact Hqb|intros a Ha; lia]]. }
      destruct (Hrs1 i r Hr) as [Er Pr]. eapply reads_word_wild; [exact Hrq8|lia|exact Pr]. }
    (* the reserved bytes in [st8] *)
    assert (Haid08 : forall a, aid_at st8 a = aid_at st a) by (intros a; rewrite Haid8; apply Haid07).
    assert (Eh08 : heap_of st8 = heap_of st) by congruence.
    assert (Ef08 : frames_of st8 = frames_of st) by congruence.
    assert (Hrnh8 : forall a, rsv_bytes pR nr pF a -> alloc_nonheap st8 a).
    { intros a Ha. split.
      - apply allocd_aid. rewrite Haid08.
        destruct Ha as [Ha|Ha]; [destruct (HaR a Ha) as (aid & E & _)|destruct (HaF a Ha) as (aid & E & _)];
          rewrite E; discriminate.
      - rewrite (in_heap_same _ _ _ Eh08). exact (proj1 (Hrnh a Ha)). }
    assert (HslR : forall a, slot_bytes rs1 a -> ptr_to_int pR <= a < ptr_to_int pR + 8 * Z.of_nat nr).
    { intros a (r & Hr & Hra). apply In_nth_error in Hr. destruct Hr as [i Hi].
      assert (Hil : (i < nr)%nat) by (rewrite <- Hlrs1; apply nth_error_Some; rewrite Hi; discriminate).
      destruct (Hrs1 i r Hi) as [Er _]. lia. }
    assert (HfrB : forall a, LLVM_sim.frame_bytes fF a -> ptr_to_int pF <= a < ptr_to_int pF + 24).
    { intros a Ha. unfold LLVM_sim.frame_bytes in Ha. lia. }
    (* the invariant with the new frame *)
    pose proof HI7 as (_ & Hok7 & _).
    pose proof Hok7 as (_ & _ & alloc & limit & Ha7 & Hl7 & _).
    assert (Hh7 : forall a, in_heap st a -> IntMaps.lookup a (mem_of st7) = IntMaps.lookup a (mem_of st)).
    { intros a Ha. apply Hout7'. intros Hr. exact (proj1 (Hrnh a Hr) Ha). }
    assert (Hnurs7 : forall a, nursery st7 tinfo a -> nursery st tinfo a).
    { pose proof Hok0 as (_ & _ & al0 & li0 & Hal0 & Hli0 & _).
      intros a (al & li & Hal & Hli & Hr). exists al0, li0.
      assert (Hal' : field st7 tinfo off_alloc al0) by (apply (field_transfer st st7 off_alloc al0 Hok0); [simpl; auto|exact Hh7|exact Hal0]).
      assert (Hli' : field st7 tinfo off_limit li0) by (apply (field_transfer st st7 off_limit li0 Hok0); [simpl; auto|exact Hh7|exact Hli0]).
      rewrite (LLVM_sim.field_det tinfo st7 off_alloc al al0 Hal Hal') in Hr.
      rewrite (LLVM_sim.field_det tinfo st7 off_limit li li0 Hli Hli') in Hr. auto. }
    assert (Hms : LLVM_sim.mstep st7 st8 (field_addr tinfo off_fp)).
    { split; [exact Eh8|]. split; [|split].
      - intros a Hw _. apply Hout8. intros Ha. apply Hw. unfold field_addr. lia.
      - intros a _. apply Haid8.
      - exists []. split; [rewrite Ef8; symmetry; apply LLVM_sim.push_top_nil|constructor]. }
    assert (Ha8 : field st8 tinfo off_alloc alloc).
    { eapply LLVM_sim.field_frame; [exact Ha7|]. intros a Hra. apply Hout8.
      unfold off_alloc, off_fp in *. lia. }
    assert (Hfp8 : field st8 tinfo off_fp fF) by (exists a_fp; auto).
    assert (HI8 : INV st8 fF (rs1 ++ rs) (vs1 ++ vs)).
    { apply (INV_link_rsv st7 st8 (field_addr tinfo off_fp) fp rs vs alloc limit fF eR sR rs1 ws vs1
               HI7 Hms ltac:(intros a Hw; right; right; left; exact Hw) Ha7 Hl7 Ha8 Hfp8 Hff Hsl Hrd8).
      - eapply Forall2_impl; [|exact Hvs1]. intros v z Hz.
        eapply LLVM_sim.stable_repr_mono; [exact Hz| |exact Eh07|exact Hnurs7].
        intros a Ha _. apply Hh7, Ha.
      - intros a Ha. split; [apply Hrnh8, HrF, HfrB, Ha|].
        intros (r & Hr & Hra). apply in_app_iff in Hr. destruct Hr as [Hr|Hr].
        + assert (Hs : slot_bytes rs1 a) by (exists r; auto). apply HslR in Hs. apply HfrB in Ha. lia.
        + apply (proj2 (Hrnh a (HrF a (HfrB a Ha)))). exists r. auto.
      - intros a Ha. apply Hrnh8, HrR, HslR, Ha.
      - intros frs Hc g Hg a Hga Hs.
        pose proof HI as (_ & _ & _ & _ & _ & Hss0 & ((frs0 & Hc0 & Hfr0 & _) & _) & _).
        destruct (LLVM_sim.shadow_stack_chain st st7 fp rs frs0 Hss0 Hc0) as [_ Hc0'].
        { intros f Hf a' Ha'. apply Hout7'. exact (Hrfr frs0 Hc0 f Hf a' Ha'). }
        pose proof (chain_det _ _ _ _ Hc0' Hc) as <-.
        exact (Hrfr frs0 Hc0 g Hg a Hga (HrR a (HslR a Hs))). }
    (* the run of the code *)
    assert (Hor : orig_runs va stk G (la_pre_rest env fresh roots) st sf st8 sf6).
    { unfold la_pre_rest, la_pre. cbn zeta. cbn [tl].
      eapply orig_runs_app; [exact Hor3|].
      econstructor; [cbn; repeat split; apply noflat_ss|split; eexists; [exact Hev4|apply HevF0]|exact Hrun4|].
      econstructor; [cbn; repeat split; apply noflat_ss|split; eexists; [exact Hev5|apply HevF8]|exact Hrun5|].
      econstructor; [cbn; repeat split; apply noflat_ss|eexists; apply HevT, Htl|exact Hrun6|].
      econstructor; [cbn; repeat split; apply noflat_ss|split; eexists; [apply HevP|apply HevF16]|exact Hrun7|].
      econstructor; [cbn; repeat split; first [apply noflat_ss|reflexivity]|split; eexists; [apply HevF|apply HevT, Htl6]|exact Hrun8|].
      constructor. }
    exists st8, fF, eR, sR, rs1, vs1, a_fp.
    split; [exact Hor|]. split; [exact HI8|]. split; [exact Hff|]. split; [exact Hsl|].
    split; [exact Hlrs1|]. split; [rewrite <- (Forall2_length Hget1); reflexivity|]. split; [exact Hget1|].
    split.
    { intros i r Hr. destruct (Hrs1 i r Hr) as [Er _].
      assert (Hil : (i < nr)%nat) by (rewrite <- Hlrs1; apply nth_error_Some; rewrite Hr; discriminate).
      destruct (LLVM_sim.ptr_off_ex pR (8 * Z.of_nat i)) as [q Hq]; [lia|].
      exists q. split; [exact Hq|]. rewrite (LLVM_sim.ptr_off_int _ _ _ Hq). exact Er. }
    split.
    { intros a Hra. destruct (HaR a Hra) as (aid & Haid & Hacc). exists aid. split; [|exact Hacc].
      rewrite Haid08. exact Haid. }
    split; [exact HRend|]. split; [exact Hafp|]. split; [exact Eh08|]. split; [exact Ef08|].
    split; [exact Haid08|]. split.
    { intros a Hr Hw. rewrite Hout8 by (intros Ha; apply Hw; unfold field_addr; lia). apply Hout7', Hr. }
    intros a [Hs|Hs]; [apply HrR, HslR, Hs|apply HrF, HfrB, Hs].
  Qed.

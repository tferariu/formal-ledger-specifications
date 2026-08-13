{-# OPTIONS --erased-matches #-}

open import Ledger.Conway.Specification.Test.Examples.AccountSim.Validator
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Datum
import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSimOld as Abstract
import Haskell.Prelude as H
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSimProofsOld
open import Data.List.Properties
import Data.Nat.Properties as NatProp
open import Data.Maybe renaming (map to maybeMap)
open import Agda.Builtin.Sigma

open import Ledger.Prelude hiding (fromList; ε); open Computational

open import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.Equiv

module Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.EquivProofs where

open import Ledger.Conway.Specification.Test.SymbolicData AccountSimData


magic : true ≡ false → ⊥
magic ()

unAux : ∀ {l1 l2} -> auxL l1 ≡ auxL l2 -> l1 ≡ l2
unAux {[]} {[]} p = refl
unAux {(fst , snd) ∷ l1} {(fst' , snd') ∷ l2} p with (∷-injective p)
... | refl , p2 = cong ((fst , snd) ∷_) (unAux p2)

insert≡ : ∀ {pkh v l} -> (auxL (insert' pkh v l)) ≡ Abstract.insert pkh (ℤ.pos v) (auxL l)
insert≡ {pkh} {v} {[]} = refl
insert≡ {pkh} {v} {(y , z) ∷ l} with (pkh ≟ y)
insert≡ {pkh} {v} {(y , z) ∷ l} | no ¬a with pkh H.== y in eq
insert≡ {pkh} {v} {(y , z) ∷ l} | no ¬a | true rewrite (==to≡ pkh y eq) = ⊥-elim (¬a refl)
insert≡ {pkh} {v} {(y , z) ∷ l} | no ¬a | false = cong ((y H., ℤ.pos z) ∷_) (insert≡ {pkh} {v} {l})
insert≡ {pkh} {v} {(y , z) ∷ l} | yes a with pkh H.== y in eq2
insert≡ {pkh} {v} {(y , z) ∷ l} | yes a | true = refl
insert≡ {pkh} {v} {(y , z) ∷ l} | yes a | false rewrite a | n=n y = ⊥-elim (magic eq2)

rewriteInsert : ∀ {x pkh v l} -> ((auxL x) H.== Abstract.insert pkh (ℤ.pos v) (auxL l)) ≡ true -> auxL x ≡ auxL (insert' pkh v l)
rewriteInsert {x} {pkh} {v} {l} p rewrite (insert≡ {pkh} {v} {l}) = ==lto≡ (auxL x) (Abstract.insert pkh (ℤ.pos v) (auxL l)) p



n≠n+1 : ∀ (v : H.Nat) → false ≡ (v H.== (suc v))
n≠n+1 zero = refl
n≠n+1 (suc v) = n≠n+1 v


valueEquiv : ∀ {i : Input} {ctx : ScriptContext} {pkh pkh' v}
  → (i ≡ Open pkh) ⊎ (i ≡ Close pkh) ⊎ (i ≡ Transfer pkh pkh' v)
  → (newValue ctx == oldValue ctx) ≡ (Abstract.newValue (liftC i ctx) H.== Abstract.oldValue (liftC i ctx))
valueEquiv {i} {ctx} (inj₁ refl) with (oldValue ctx) | (newValue ctx)
valueEquiv {.(Open _)} {ctx} (inj₁ refl) | just oV | just nV with nV ≟ oV
valueEquiv {.(Open _)} {ctx} (inj₁ refl) | just oV | just nV | no ¬a with (nV H.== oV) in eq
valueEquiv {.(Open _)} {ctx} (inj₁ refl) | just oV | just nV | no ¬a | false = refl
valueEquiv {.(Open _)} {ctx} (inj₁ refl) | just oV | just nV | no ¬a | true = ⊥-elim (¬a (==to≡ nV oV eq))
valueEquiv {.(Open _)} {ctx} (inj₁ refl) | just oV | just nV | yes refl rewrite n=n oV = refl
valueEquiv {.(Open _)} {ctx} (inj₁ refl) | just x | nothing = refl 
valueEquiv {.(Open _)} {ctx} (inj₁ refl) | nothing | just x = refl 
valueEquiv {.(Open _)} {ctx} (inj₁ refl) | nothing | nothing = refl 
valueEquiv {i} {ctx} (inj₂ (inj₁ refl)) with (oldValue ctx) | (newValue ctx)
valueEquiv {.(Close _)} {ctx} (inj₂ (inj₁ refl)) | just oV | just nV with nV ≟ oV
valueEquiv {.(Close _)} {ctx} (inj₂ (inj₁ refl)) | just oV | just nV | no ¬a with (nV H.== oV) in eq
valueEquiv {.(Close _)} {ctx} (inj₂ (inj₁ refl)) | just oV | just nV | no ¬a | false = refl
valueEquiv {.(Close _)} {ctx} (inj₂ (inj₁ refl)) | just oV | just nV | no ¬a | true = ⊥-elim (¬a (==to≡ nV oV eq))
valueEquiv {.(Close _)} {ctx} (inj₂ (inj₁ refl)) | just oV | just nV | yes refl rewrite n=n oV = refl
valueEquiv {.(Close _)} {ctx} (inj₂ (inj₁ refl)) | just x | nothing = refl
valueEquiv {.(Close _)} {ctx} (inj₂ (inj₁ refl)) | nothing | just x = refl
valueEquiv {.(Close _)} {ctx} (inj₂ (inj₁ refl)) | nothing | nothing = refl
valueEquiv {i} {ctx} (inj₂ (inj₂ refl)) with (oldValue ctx) | (newValue ctx)
valueEquiv {.(Transfer _ _ _)} {ctx} (inj₂ (inj₂ refl)) | just oV | just nV with nV ≟ oV
valueEquiv {.(Transfer _ _ _)} {ctx} (inj₂ (inj₂ refl)) | just oV | just nV | no ¬a with (nV H.== oV) in eq
valueEquiv {.(Transfer _ _ _)} {ctx} (inj₂ (inj₂ refl)) | just oV | just nV | no ¬a | false = refl
valueEquiv {.(Transfer _ _ _)} {ctx} (inj₂ (inj₂ refl)) | just oV | just nV | no ¬a | true = ⊥-elim (¬a (==to≡ nV oV eq))
valueEquiv {.(Transfer _ _ _)} {ctx} (inj₂ (inj₂ refl)) | just oV | just nV | yes refl rewrite n=n oV = refl
valueEquiv {.(Transfer _ _ _)} {ctx} (inj₂ (inj₂ refl)) | just x | nothing = refl
valueEquiv {.(Transfer _ _ _)} {ctx} (inj₂ (inj₂ refl)) | nothing | just x = refl
valueEquiv {.(Transfer _ _ _)} {ctx} (inj₂ (inj₂ refl)) | nothing | nothing = refl



rewriteMembership : ∀ {pkh l} -> (H.not (Abstract.checkMembership (H.lookup pkh (auxL l)))) ≡ not (checkMembership (lookup' pkh l))
rewriteMembership {pkh} {[]} = refl
rewriteMembership {pkh} {(fst , snd) ∷ l} with (pkh ≟ fst)
rewriteMembership {pkh} {(fst , snd) ∷ l} | no ¬a with (pkh H.== fst) in eq
rewriteMembership {pkh} {(fst , snd) ∷ l} | no ¬a | false = rewriteMembership {pkh} {l}
rewriteMembership {pkh} {(fst , snd) ∷ l} | no ¬a | true rewrite ==to≡ pkh fst eq = ⊥-elim (¬a refl)
rewriteMembership {pkh} {(fst , snd) ∷ l} | yes a rewrite a | n=n fst = refl


ignore : ∀ (b : Bool) -> (b H.&& false) ≡ false
ignore false = refl
ignore true = refl

rewriteLabelO : ∀ {v i pkh l ctx} → (newLabel ctx == just (Always (insert' pkh v l))) ≡ ((Abstract.newDatum (liftC i ctx)) H.== (0 H., (Abstract.insert pkh (ℤ.pos v) (H.snd (liftL (Always l))))))
rewriteLabelO {v} {i} {pkh} {l} {ctx} with (newLabel ctx)
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL with (nL ≟ (Always (insert' pkh v l)))
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | no ¬a with ((H.snd (liftL nL)) H.== (Abstract.insert pkh (ℤ.pos v) (auxL l))) in eq
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | no ¬a | false rewrite ignore (liftL nL .H.fst H.== 0) = refl
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just (Always nL) | no ¬a | true = ⊥-elim (¬a (cong Always (unAux (rewriteInsert {nL} {pkh} {v} {l} eq))))
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | yes refl rewrite insert≡ {pkh} {v} {l} | l=l (Abstract.insert pkh (ℤ.pos v) (auxL l)) = refl
rewriteLabelO {v} {i} {pkh} {l} {ctx} | nothing = refl 


rewriteEmpty : ∀ {pkh l} -> Abstract.checkEmpty (H.lookup pkh (auxL l)) ≡ checkEmpty (lookup' pkh l)
rewriteEmpty {pkh} {[]} = refl
rewriteEmpty {pkh} {(fst , snd) ∷ l} with (pkh ≟ fst)
rewriteEmpty {pkh} {(fst , snd) ∷ l} | no ¬a with (pkh H.== fst) in eq
rewriteEmpty {pkh} {(fst , snd) ∷ l} | no ¬a | false = rewriteEmpty {pkh} {l}
rewriteEmpty {pkh} {(fst , snd) ∷ l} | no ¬a | true rewrite ==to≡ pkh fst eq = ⊥-elim (¬a refl)
rewriteEmpty {pkh} {(fst , snd) ∷ l} | yes refl rewrite n=n fst with (snd ≟ 0)
rewriteEmpty {pkh} {(fst , snd) ∷ l} | yes refl | no ¬a with (snd H.== 0) in eq
rewriteEmpty {pkh} {(fst , snd) ∷ l} | yes refl | no ¬a | false = refl
rewriteEmpty {pkh} {(fst , snd) ∷ l} | yes refl | no ¬a | true rewrite ==to≡ snd 0 eq = ⊥-elim (¬a refl)
rewriteEmpty {pkh} {(fst , snd) ∷ l} | yes refl | yes refl = refl 

delete≡ : ∀ {pkh l} -> (auxL (delete' pkh l)) ≡ Abstract.delete pkh (auxL l)
delete≡ {pkh} {[]} = refl
delete≡ {pkh} {(y , z) ∷ l} with (pkh ≟ y)
delete≡ {pkh} {(y , z) ∷ l} | no ¬a with pkh H.== y in eq
delete≡ {pkh} {(y , z) ∷ l} | no ¬a | true rewrite (==to≡ pkh y eq) = ⊥-elim (¬a refl)
delete≡ {pkh} {(y , z) ∷ l} | no ¬a | false = cong ((y H., ℤ.pos z) ∷_) (delete≡ {pkh} {l})
delete≡ {pkh} {(y , z) ∷ l} | yes a with pkh H.== y in eq2
delete≡ {pkh} {(y , z) ∷ l} | yes a | true = refl
delete≡ {pkh} {(y , z) ∷ l} | yes a | false rewrite a | n=n y = ⊥-elim (magic eq2)

rewriteDelete : ∀ {nL pkh l} -> ((auxL nL) H.== (Abstract.delete pkh (auxL l))) ≡ true -> (auxL nL) ≡ (auxL (delete' pkh l))
rewriteDelete {nL} {pkh} {l} p rewrite delete≡ {pkh} {l} = ==lto≡ (auxL nL) (Abstract.delete pkh (auxL l)) p

rewriteLabelC : ∀ {i pkh l ctx} → (newLabel ctx == just (Always (delete' pkh l))) ≡ ((Abstract.newDatum (liftC i ctx)) H.== (0 H., (Abstract.delete pkh  (H.snd (liftL (Always l))))))
rewriteLabelC {i} {pkh} {l} {ctx} with (newLabel ctx)
rewriteLabelC {i} {pkh} {l} {ctx} | nothing = refl
rewriteLabelC {i} {pkh} {l} {ctx} | just nL with (nL ≟ (Always (delete' pkh l)))
rewriteLabelC {i} {pkh} {l} {ctx} | just nL | no ¬a with (liftL nL .H.snd) H.== (Abstract.delete pkh (auxL l)) in eq
rewriteLabelC {i} {pkh} {l} {ctx} | just nL | no ¬a | false rewrite ignore (liftL nL .H.fst H.== 0) = refl
rewriteLabelC {i} {pkh} {l} {ctx} | just (Always nL) | no ¬a | true = ⊥-elim (¬a (cong Always (unAux (rewriteDelete {nL} {pkh} {l} eq)) ) )
rewriteLabelC {i} {pkh} {l} {ctx} | just nL | yes refl rewrite delete≡ {pkh} {l} | l=l (Abstract.delete pkh (auxL l)) = refl

≤-refl2 : ∀ {v : ℕ} → v ≤ v
≤-refl2 {zero} = z≤n
≤-refl2 {suc v} = s≤s ≤-refl2

rewriteGEQ : ∀ {v1 v2} → geq v1 v2 ≡ Abstract.geq (ℤ.pos v1) (ℤ.pos v2)
rewriteGEQ {v1} {v2} with v1 ≥? v2
rewriteGEQ {v1} {v2} | no ¬a with v1 H.>= v2 in eq
rewriteGEQ {v1} {v2} | no ¬a | false = refl
rewriteGEQ {v1} {v2} | no ¬a | true = ⊥-elim (¬a (leqNto≤N' eq))
rewriteGEQ {v1} {v2} | yes a with v1 H.>= v2 in eq
rewriteGEQ {v1} {v2} | yes a | true = refl
rewriteGEQ {v1} {v2} | yes a | false rewrite ≤NtoLeqN' a = eq

geq0 : ∀ {v : ℕ} -> Abstract.geq (ℤ.pos v) (ℤ.pos 0) ≡ true
geq0 {zero} = refl
geq0 {suc v} = refl

subMinus : ∀ {v1 v2} -> v2 ≤ v1 -> H.Internal.subNat v1 v2 ≡ ℤ.pos (v1 ∸ v2)
subMinus {zero} {zero} p = refl
subMinus {suc v1} {zero} p = refl
subMinus {suc v1} {suc v2} (s≤s p) = subMinus p

rewriteMinus : ∀ {v1 v2 : ℕ} -> v2 ≤ v1 -> (H.addInteger (ℤ.pos v1) (H.negateInteger (ℤ.pos v2))) ≡ ℤ.pos (v1 ∸ v2)
rewriteMinus {zero} {zero} p = refl
rewriteMinus {suc v1} {zero} p = cong ℤ.pos (cong suc (NatProp.+-identityʳ v1))
rewriteMinus {suc v1} {suc v2} (s≤s p) = subMinus p

rewriteCheckWithdraw : ∀ {pkh l1 l2 v c} -> (Abstract.checkWithdraw 0 (H.lookup pkh (auxL l1)) pkh (ℤ.pos v) (auxL l2) (liftC (Withdraw pkh v) c)) ≡ (checkWithdraw (lookup' pkh l1) pkh v (Always l2) c)
rewriteCheckWithdraw {pkh} {[]} {l2} {v} {c} = refl
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} with (pkh ≟ fst)
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a with pkh H.== fst in eq
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | true rewrite (==to≡ pkh fst eq) = ⊥-elim (¬a refl)
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | false = rewriteCheckWithdraw {pkh} {l} {l2} {v} {c}
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl rewrite n=n pkh | geq0 {v} | sym (rewriteGEQ {snd} {v}) with snd ≥? v
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | no ¬a = refl
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes a with newLabel c
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes a | nothing = refl
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes a | just (Always nL)
  rewrite rewriteMinus a with nL ≟ (insert' fst (snd ∸ v) l2)
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes a | just (Always nL) | no ¬a
  with ((auxL nL) H.== (Abstract.insert fst (ℤ.pos (snd ∸ v)) (auxL l2))) in eq
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes a | just (Always nL) | no ¬a | false = refl
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes a | just (Always nL) | no ¬a | true = ⊥-elim (¬a (unAux (rewriteInsert {nL} {pkh} {snd ∸ v} {l2} eq)))
rewriteCheckWithdraw {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes a | just (Always nL) | yes refl
  rewrite insert≡ {fst} {snd ∸ v} {l2} | l=l (Abstract.insert fst (ℤ.pos (snd ∸ v)) (auxL l2)) = refl


valuePlusLeft : ∀ {val : ℕ} {ctx : ScriptContext} {pkh} → ((maybeMap (_+_ val) (newValue ctx)) == oldValue ctx) ≡ (Abstract.newValue (liftC (Withdraw pkh val) ctx) H.+ (ℤ.pos val) H.== Abstract.oldValue (liftC (Withdraw pkh val) ctx))
valuePlusLeft {val} {ctx} {pkh} with (newValue ctx) | (oldValue ctx)
valuePlusLeft {val} {ctx} {pkh} | just nV | just oV with (val + nV) ≟ oV
valuePlusLeft {val} {ctx} {pkh} | just nV | just oV | no ¬a with (nV H.+ val) H.== oV in eq
valuePlusLeft {val} {ctx} {pkh} | just nV | just oV | no ¬a | false = refl
valuePlusLeft {val} {ctx} {pkh} | just nV | just oV | no ¬a | true rewrite NatProp.+-comm val nV = ⊥-elim (¬a (==to≡ (nV + val) oV eq))
valuePlusLeft {val} {ctx} {pkh} | just nV | just oV | yes refl rewrite NatProp.+-comm val nV | (n=n (nV H.+ val)) = refl 
valuePlusLeft {val} {ctx} {pkh} | just x | nothing = refl
valuePlusLeft {val} {ctx} {pkh} | nothing | just x = refl
valuePlusLeft {val} {ctx} {pkh} | nothing | nothing rewrite n=n val = refl

rewriteCheckDeposit : ∀ {pkh l1 l2 v c} -> (Abstract.checkDeposit 0 (H.lookup pkh (auxL l1)) pkh (ℤ.pos v) (auxL l2) (liftC (Deposit pkh v) c)) ≡ (checkDeposit (lookup' pkh l1) pkh v (Always l2) c)
rewriteCheckDeposit {pkh} {[]} {l2} {v} {c} = refl
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} with (pkh ≟ fst)
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a with pkh H.== fst in eq
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | false = rewriteCheckDeposit {pkh} {l} {l2} {v} {c}
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | true = ⊥-elim (¬a (==to≡ pkh fst eq))
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl rewrite n=n pkh | geq0 {v} with newLabel c
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | nothing = refl
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | just (Always nL) with nL ≟ (insert' fst (snd +ℕ v) l2)
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | just (Always nL) | no ¬a
  with (auxL nL) H.== (Abstract.insert fst (ℤ.pos (snd +ℕ v)) (auxL l2)) in eq
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | just (Always nL) | no ¬a | false = refl
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | just (Always nL) | no ¬a | true = ⊥-elim (¬a (unAux (rewriteInsert {nL} {pkh} {snd + v} {l2} eq)))
rewriteCheckDeposit {pkh} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | just (Always nL) | yes refl
  rewrite insert≡ {fst} {snd + v} {l2} | l=l (Abstract.insert fst (ℤ.pos (snd +ℕ v)) (auxL l2)) = refl

valuePlusRight : ∀ {val : ℕ} {ctx : ScriptContext} {pkh} → (newValue ctx == (maybeMap (_+_ val) (oldValue ctx))) ≡ (Abstract.newValue (liftC (Deposit pkh val) ctx) H.== Abstract.oldValue (liftC (Deposit pkh val) ctx) H.+ (ℤ.pos val)) 
valuePlusRight {val} {ctx} {pkh} with (newValue ctx) | (oldValue ctx)
valuePlusRight {val} {ctx} {pkh} | just nV | just oV with nV ≟ (val + oV)
valuePlusRight {val} {ctx} {pkh} | just nV | just oV | no ¬a with nV H.== (oV H.+ val) in eq
valuePlusRight {val} {ctx} {pkh} | just nV | just oV | no ¬a | false = refl
valuePlusRight {val} {ctx} {pkh} | just nV | just oV | no ¬a | true rewrite NatProp.+-comm val oV = ⊥-elim (¬a (==to≡ nV (oV + val) eq))
valuePlusRight {val} {ctx} {pkh} | just nV | just oV | yes refl rewrite NatProp.+-comm val oV | (n=n (oV H.+ val)) = refl 
valuePlusRight {val} {ctx} {pkh} | just x | nothing = refl 
valuePlusRight {val} {ctx} {pkh} | nothing | just x = refl 
valuePlusRight {val} {ctx} {pkh} | nothing | nothing rewrite n=n val = refl

rewrite≠ : ∀ {p1 p2 : ℕ} → (p1 H./= p2) ≡ (p1 ≠ p2)
rewrite≠ {p1} {p2} with p1 ≟ p2
rewrite≠ {p1} {p2} | no ¬a with p1 H.== p2 in eq
rewrite≠ {p1} {p2} | no ¬a | false = refl
rewrite≠ {p1} {p2} | no ¬a | true = ⊥-elim (¬a (==to≡ p1 p2 eq))
rewrite≠ {p1} {p2} | yes refl rewrite n=n p1 = refl

internalTransfer : ∀ {val vF vT from to lab ctx} -> (Abstract.geq (ℤ.pos val) (ℤ.pos 0) H.&& Abstract.geq (ℤ.pos vF) (ℤ.pos val) H.&& from H./= to H.&& Abstract.newDatum (liftC (Transfer from to val) ctx) H.== (0 H., (Abstract.insert from ((ℤ.pos vF) H.- (ℤ.pos val)) (Abstract.insert to ((ℤ.pos vT) H.+ (ℤ.pos val)) (H.snd (liftL (Always lab))))))) ≡ geq val emptyValue ∧ geq vF val ∧ (from ≠ to) ∧ (newLabel ctx == just (Always (insert' from (vF - val) (insert' to (_+_ vT val) lab))))
internalTransfer {val} {vF} {vT} {from} {to} {lab} {ctx} rewrite geq0 {val} | sym (rewriteGEQ {vF} {val}) with vF ≥? val
internalTransfer {val} {vF} {vT} {from} {to} {lab} {ctx} | no ¬a = refl
internalTransfer {val} {vF} {vT} {from} {to} {lab} {ctx} | yes a rewrite rewrite≠ {from} {to} with from ≟ to
internalTransfer {val} {vF} {vT} {from} {to} {lab} {ctx} | yes a | no ¬a rewrite sym (insert≡ {to} {vT +ℕ val} {lab}) | rewriteMinus a
  = sym (rewriteLabelO {vF ∸ val} {Transfer from to val} {from} {(insert' to (vT +ℕ val) lab)} {ctx})
internalTransfer {val} {vF} {vT} {from} {to} {lab} {ctx} | yes a | yes b = refl


subTransferFrom : ∀ {from to l1 l2 snd v c} -> Abstract.checkTransfer 0 (H.Just (ℤ.pos snd)) (H.lookup to (auxL l1)) from to (ℤ.pos v) (auxL l2) (liftC (Transfer from to v) c) ≡ checkTransfer (just snd) (lookup' to l1) from to v (Always l2) c
subTransferFrom {from} {to} {[]} {l2} {snd} {v} {c} = refl
subTransferFrom {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} with (to ≟ fst')
subTransferFrom {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | no ¬a with (to H.== fst') in eq
subTransferFrom {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | no ¬a | false = subTransferFrom {from} {to} {l1} {l2} {snd} {v} {c}
subTransferFrom {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | no ¬a | true = ⊥-elim (¬a (==to≡ to fst' eq))
subTransferFrom {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | yes refl with (to H.== fst') in eq
subTransferFrom {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | yes refl | false rewrite n=n fst' = ⊥-elim (magic eq) 
subTransferFrom {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | yes refl | true = internalTransfer {v} {snd} {snd'} {from} {to} {l2} {c} 

subTransferTo : ∀ {from to l1 l2 snd v c} -> Abstract.checkTransfer 0 (H.lookup from (auxL l1)) (H.Just (ℤ.pos snd)) from to (ℤ.pos v) (auxL l2) (liftC (Transfer from to v) c) ≡ checkTransfer (lookup' from l1) (just snd) from to v (Always l2) c
subTransferTo {from} {to} {[]} {l2} {snd} {v} {c} = refl
subTransferTo {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} with (from ≟ fst')
subTransferTo {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | no ¬a with (from H.== fst') in eq
subTransferTo {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | no ¬a | false = subTransferTo {from} {to} {l1} {l2} {snd} {v} {c}
subTransferTo {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | no ¬a | true = ⊥-elim (¬a (==to≡ from fst' eq))
subTransferTo {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | yes refl with (from H.== fst') in eq
subTransferTo {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | yes refl | false rewrite n=n fst' = ⊥-elim (magic eq) 
subTransferTo {from} {to} {(fst' , snd') ∷ l1} {l2} {snd} {v} {c} | yes refl | true = internalTransfer {v} {snd'} {snd} {from} {to} {l2} {c}

ignoreBoth : ∀ (b1 b2 : Bool) -> (b1 H.&& false) ≡ (b2 ∧ false)
ignoreBoth false false = refl
ignoreBoth false true = refl
ignoreBoth true false = refl
ignoreBoth true true = refl

rewriteCheckTransfer : ∀ {from to l1 l2 v c} -> (Abstract.checkTransfer 0 (H.lookup from (auxL l1)) (H.lookup to (auxL l1)) from to (ℤ.pos v) (auxL l2) (liftC (Transfer from to v) c)) ≡ (checkTransfer (lookup' from l1) (lookup' to l1) from to v (Always l2) c)
rewriteCheckTransfer {from} {to} {[]} {l2} {v} {c} = refl
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} with (from ≟ fst) | (to ≟ fst)
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | no ¬b with (from H.== fst) in eq1
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | no ¬b | false with (to H.== fst) in eq2
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | no ¬b | false | false = rewriteCheckTransfer {from} {to} {l} {l2} {v} {c}
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | no ¬b | false | true = ⊥-elim (¬b (==to≡ to fst eq2))
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | no ¬b | true = ⊥-elim (¬a (==to≡ from fst eq1))
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | yes a with (from H.== fst) in eq1
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | yes a | false with (to H.== fst) in eq2
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | yes refl | false | false rewrite n=n fst = ⊥-elim (magic eq2) 
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | yes a | false | true = subTransferTo {from} {to} {l} {l2} {snd} {v} {c} 
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | no ¬a | yes a | true = ⊥-elim (¬a (==to≡ from fst eq1))
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes a | no ¬a with (to H.== fst) in eq1
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes a | no ¬a | true = ⊥-elim (¬a (==to≡ to fst eq1))
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes a | no ¬a | false with (from H.== fst) in eq2
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | no ¬a | false | false rewrite n=n fst = ⊥-elim (magic eq2)
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes a | no ¬a | false | true = subTransferFrom {from} {to} {l} {l2} {snd} {v} {c} 
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes a | yes b with (from H.== fst) in eq1
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes b | false rewrite n=n from = ⊥-elim (magic eq1)
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes a | yes b | true with (to H.== fst) in eq2
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes a | yes refl | true | false rewrite n=n to = ⊥-elim (magic eq2)
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes refl | true | true with fst ≟ fst
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes refl | true | true | no ¬a = ⊥-elim (¬a refl)
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes refl | true | true | yes a with fst H.== fst in eq3
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes refl | true | true | yes a | false = ⊥-elim (magic (sym eq1))
rewriteCheckTransfer {from} {to} {(fst , snd) ∷ l} {l2} {v} {c} | yes refl | yes refl | true | true | yes a | true
  rewrite geq0 {v} = ignoreBoth (Abstract.geq (ℤ.pos snd) (ℤ.pos v)) (geq snd v)


prop : (l : Label) (i : Input) (c : ScriptContext) →
    f (liftL l) (liftI i) (liftC i c) ≡ g l i c
    
prop (Always l) i@(Open pkh) c with (continuing c)
prop (Always l) i@(Open pkh) c | false = refl
prop (Always l) i@(Open pkh) c | true with (checkSigned pkh c)
prop (Always l) i@(Open pkh) c | true | false rewrite sym (n≠n+1 pkh) = refl
prop (Always l) i@(Open pkh) c | true | true rewrite n=n pkh | rewriteMembership {pkh} {l} with lookup' pkh l
prop (Always l) i@(Open pkh) c | true | true | just x = refl
prop (Always l) i@(Open pkh) c | true | true | nothing rewrite sym (rewriteLabelO {0} {i} {pkh} {l} {c}) with (newLabel c == just (Always (insert' pkh 0 l)))
prop (Always l) i@(Open pkh) c | true | true | nothing | false = refl 
prop (Always l) i@(Open pkh) c | true | true | nothing | true = sym (valueEquiv {i} {c} {pkh} {0} {0} (inj₁ refl))
prop (Always l) i@(Close pkh) c with (continuing c)
prop (Always l) i@(Close pkh) c | false = refl
prop (Always l) i@(Close pkh) c | true with (checkSigned pkh c)
prop (Always l) i@(Close pkh) c | true | false rewrite sym (n≠n+1 pkh) = refl
prop (Always l) i@(Close pkh) c | true | true rewrite n=n pkh | rewriteEmpty {pkh} {l} with lookup' pkh l
prop (Always l) i@(Close pkh) c | true | true | nothing = refl
prop (Always l) i@(Close pkh) c | true | true | just (suc n) = refl
prop (Always l) i@(Close pkh) c | true | true | just 0 rewrite sym (rewriteLabelC {i} {pkh} {l} {c}) with (newLabel c == just (Always (delete' pkh l)))
prop (Always l) i@(Close pkh) c | true | true | just 0 | false = refl
prop (Always l) i@(Close pkh) c | true | true | just 0 | true = sym (valueEquiv {i} {c} {pkh} {0} {0} (inj₂ (inj₁ refl)))
prop (Always l) i@(Withdraw pkh v) c with (continuing c)
prop (Always l) i@(Withdraw pkh v) c | false = refl
prop (Always l) i@(Withdraw pkh v) c | true with (checkSigned pkh c)
prop (Always l) i@(Withdraw pkh v) c | true | false rewrite sym (n≠n+1 pkh) = refl
prop (Always l) i@(Withdraw pkh v) c | true | true rewrite n=n pkh | rewriteCheckWithdraw {pkh} {l} {l} {v} {c}
  with checkWithdraw (lookup' pkh l) pkh v (Always l) c
prop (Always l) i@(Withdraw pkh v) c | true | true | false = refl
prop (Always l) i@(Withdraw pkh v) c | true | true | true = sym (valuePlusLeft {pkh = pkh})
prop (Always l) i@(Deposit pkh v) c with (continuing c)
prop (Always l) i@(Deposit pkh v) c | false = refl
prop (Always l) i@(Deposit pkh v) c | true with (checkSigned pkh c)
prop (Always l) i@(Deposit pkh v) c | true | false rewrite sym (n≠n+1 pkh) = refl
prop (Always l) i@(Deposit pkh v) c | true | true rewrite n=n pkh | rewriteCheckDeposit {pkh} {l} {l} {v} {c}
   with checkDeposit (lookup' pkh l) pkh v (Always l) c
prop (Always l) i@(Deposit pkh v) c | true | true | false = refl
prop (Always l) i@(Deposit pkh v) c | true | true | true = sym (valuePlusRight {pkh = pkh})
prop (Always l) i@(Transfer from to v) c with (continuing c)
prop (Always l) i@(Transfer from to v) c | false = refl
prop (Always l) i@(Transfer from to v) c | true with (checkSigned from c)
prop (Always l) i@(Transfer from to v) c | true | false rewrite sym (n≠n+1 from) = refl
prop (Always l) i@(Transfer from to v) c | true | true rewrite n=n from | rewriteCheckTransfer {from} {to} {l} {l} {v} {c}
  with checkTransfer (lookup' from l) (lookup' to l) from to v (Always l) c
prop (Always l) i@(Transfer from to v) c | true | true | false = refl
prop (Always l) i@(Transfer from to v) c | true | true | true = sym (valueEquiv {i} {c} {from} {to} {v} (inj₂ (inj₂ refl)))
prop (Always l) Cleanup c with (continuing c)
prop (Always l) Cleanup c | true = refl
prop (Always []) Cleanup c | false = refl
prop (Always (x ∷ l)) Cleanup c | false = refl


pf : f equiv g
pf = record { l↑ = liftL ;
              i↑ = liftI ;
              c↑ = liftC ;
              g-respects-f = λ l i c → prop l i c }


[]≢insert : ∀ {pkh v l} -> ([] H.== (Abstract.insert) pkh (ℤ.pos v) (auxL l)) ≡ false
[]≢insert {l = []} = refl
[]≢insert {pkh} {l = (fst , snd) ∷ l} with (pkh H.== fst)
...| false = refl
...| true = refl

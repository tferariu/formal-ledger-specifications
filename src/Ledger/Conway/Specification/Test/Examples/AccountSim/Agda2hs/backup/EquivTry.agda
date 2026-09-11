{-# OPTIONS --erased-matches #-}

open import Ledger.Conway.Specification.Test.Examples.AccountSim.Validator
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Datum
import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSimOld as Abstract
import Haskell.Prelude as H
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSimProofsOld
open import Data.List.Properties

open import Ledger.Prelude hiding (fromList; ε); open Computational

module Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.Equiv where

open import Ledger.Conway.Specification.Test.SymbolicData AccountSimData

AbstractValidator = Abstract.Datum → Abstract.Input → Abstract.ScriptContext → Bool

f : AbstractValidator
f = Abstract.agdaValidator

RealValidator = Label → Input → ScriptContext → Bool

g : RealValidator
g = agdaValidator

record _equiv_ (f : AbstractValidator) (g : RealValidator) : Type where
  field
    l↑ : Label → Abstract.Datum
    i↑ : Input → Abstract.Input
    c↑ : Input → ScriptContext → Abstract.ScriptContext

    g-respects-f : ∀ (l : Label) (i : Input) (c : ScriptContext) → f (l↑ l) (i↑ i) (c↑ i c) ≡ g l i c


auxL : List (ℕ × ℕ) → List (ℕ H.× ℤ)
auxL [] = []
auxL ((fst , snd) ∷ xs) = (fst H., (ℤ.pos snd)) ∷ (auxL xs)

liftL : Label → Abstract.Datum
liftL (Always x) = 0 H., auxL x

liftI : Input → Abstract.Input
liftI (Open pkh) = Abstract.Open pkh
liftI (Close pkh) = Abstract.Close pkh
liftI (Withdraw pkh v) = Abstract.Withdraw pkh (ℤ.pos v)
liftI (Deposit pkh v) = Abstract.Deposit pkh (ℤ.pos v)
liftI (Transfer from to v) = Abstract.Transfer from to (ℤ.pos v)

vFromJust : Maybe ℕ → ℤ
vFromJust (just x) = ℤ.pos x
vFromJust nothing = ℤ.negsuc 1

lFromJust : Maybe Label → Abstract.Datum
lFromJust (just x) = liftL x
lFromJust nothing = 0 H., {!!} 

getPkh : Input → PubKeyHash
getPkh (Open x) = x
getPkh (Close x) = x
getPkh (Withdraw x x₁) = x
getPkh (Deposit x x₁) = x
getPkh (Transfer x x₁ x₂) = x

liftC : Label → Input → ScriptContext → Abstract.ScriptContext
liftC l i ctx = record
                        { inputVal = (vFromJust (oldValue ctx))
                        ; outputVal = (vFromJust (newValue ctx))
                        ; outputDatum = lFromJust (newLabel ctx)
                        ; signature = if checkSigned (getPkh i) ctx then (getPkh i) else (suc (getPkh i))
                        ; continues = continuing ctx
                        ; inputRef = 0
                        ; hasTokenIn = true
                        ; hasTokenOut = true
                        ; mint = ℤ.pos 0
                        ; tokAssetClass = 0
                        }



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

rewriteValueEquiv : ∀ {v1 v2 : H.Nat} -> (just v1 ≡ just v2 -> ⊥) -> false ≡ (v1 H.== v2)
rewriteValueEquiv {v1} {v2} p with (v1 H.== v2) in eq
...| false = refl
...| true rewrite (==to≡ v1 v2 eq) = ⊥-elim (p refl)


continuingEquiv : ∀ {i : Input} {ctx : ScriptContext} → continuing ctx ≡ Abstract.continuing (liftC i ctx)
continuingEquiv {i} {ctx} with (continuing ctx)
... | false = refl
... | true = refl

n≠n+1 : ∀ (v : H.Nat) → false ≡ (v H.== (suc v))
n≠n+1 zero = refl
n≠n+1 (suc v) = n≠n+1 v


valueEquiv : ∀ {i : Input} {ctx : ScriptContext} → (newValue ctx == oldValue ctx) ≡ (Abstract.newValue (liftC i ctx) H.== Abstract.oldValue (liftC i ctx))
valueEquiv {i} {ctx} with (newValue ctx)
valueEquiv {i} {ctx} | nothing with (oldValue ctx)
valueEquiv {i} {ctx} | nothing | nothing = refl
valueEquiv {i} {ctx} | nothing | just zero = refl
valueEquiv {i} {ctx} | nothing | just (suc oV) = refl
valueEquiv {i} {ctx} | just nV with (oldValue ctx)
valueEquiv {i} {ctx} | just nV | nothing = refl
valueEquiv {i} {ctx} | just nV | just oV with ((just nV) ≟ (just oV))
valueEquiv {i} {ctx} | just nV | just oV | no ¬a = rewriteValueEquiv {nV} {oV} ¬a
valueEquiv {i} {ctx} | just nV | just oV | yes refl rewrite (n=n oV) = refl



alwaysSameToken : ∀ (i : Input) (ctx : ScriptContext) → (Abstract.newToken (liftC i ctx) H.== 0) ≡ true
alwaysSameToken i ctx with (newLabel ctx) 
...| nothing = {!!} --refl
...| just (Always x) = {!!} --refl


rewriteMembership : ∀ {pkh l} -> (H.not (Abstract.checkMembership (H.lookup pkh (auxL l)))) ≡ not (checkMembership (lookup' pkh l))
rewriteMembership {pkh} {[]} = refl
rewriteMembership {pkh} {(fst , snd) ∷ l} with (pkh ≟ fst)
rewriteMembership {pkh} {(fst , snd) ∷ l} | no ¬a with (pkh H.== fst) in eq
rewriteMembership {pkh} {(fst , snd) ∷ l} | no ¬a | false = rewriteMembership {pkh} {l}
rewriteMembership {pkh} {(fst , snd) ∷ l} | no ¬a | true rewrite ==to≡ pkh fst eq = ⊥-elim (¬a refl)
rewriteMembership {pkh} {(fst , snd) ∷ l} | yes a rewrite a | n=n fst = refl

[]≢insert : ∀ {pkh v l} -> ([] H.== (Abstract.insert) pkh (ℤ.pos v) (auxL l)) ≡ false
[]≢insert {l = []} = refl
[]≢insert {pkh} {l = (fst , snd) ∷ l} with (pkh H.== fst)
...| false = refl
...| true = refl
 

rewriteLabelO : ∀ {v i pkh l ctx} → (newLabel ctx == just (Always (insert' pkh v l))) ≡ ((Abstract.newLabel (liftC i ctx)) H.== (Abstract.insert pkh (ℤ.pos v) (H.snd (liftL (Always l)))))
rewriteLabelO {v} {i} {pkh} {l} {ctx} with (newLabel ctx)
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL with (nL ≟ (Always (insert' pkh v l)))
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | no ¬a with ((H.snd (liftL nL)) H.== (Abstract.insert pkh (ℤ.pos v) (auxL l))) in eq
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | no ¬a | false = {!!} --refl
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just (Always nL) | no ¬a | true = ⊥-elim (¬a (cong Always (unAux (rewriteInsert {nL} {pkh} {v} {l} eq))))
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | yes refl rewrite insert≡ {pkh} {v} {l} | l=l (Abstract.insert pkh (ℤ.pos v) (auxL l)) = {!!} --refl
rewriteLabelO {v} {i} {pkh} {l} {ctx} | nothing rewrite []≢insert {pkh} {v} {l} = {!!} --refl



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

rewriteLabelC : ∀ {i pkh l ctx} → (newLabel ctx == just (Always (delete' pkh l))) ≡ ((Abstract.newLabel (liftC i ctx)) H.== (Abstract.delete pkh  (H.snd (liftL (Always l)))))
rewriteLabelC {i} {pkh} {l} {ctx} with (newLabel ctx)
rewriteLabelC {i} {pkh} {l} {ctx} | nothing = {!!}
rewriteLabelC {i} {pkh} {l} {ctx} | just nL = {!!}
{-with (newLabel ctx)
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL with (nL ≟ (Always (insert' pkh v l)))
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | no ¬a with ((H.snd (liftL nL)) H.== (Abstract.insert pkh (ℤ.pos v) (auxL l))) in eq
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | no ¬a | false = refl
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just (Always nL) | no ¬a | true = ⊥-elim (¬a (cong Always (unAux (rewriteInsert {nL} {pkh} {v} {l} eq))))
rewriteLabelO {v} {i} {pkh} {l} {ctx} | just nL | yes refl rewrite insert≡ {pkh} {v} {l} | l=l (Abstract.insert pkh (ℤ.pos v) (auxL l)) = refl
rewriteLabelO {v} {i} {pkh} {l} {ctx} | nothing rewrite []≢insert {pkh} {v} {l} = refl
-}

prop : (l : Label) (i : Input) (c : ScriptContext) →
    f (liftL l) (liftI i) (liftC i c) ≡ g l i c
prop (Always l) i@(Open pkh) c rewrite (alwaysSameToken i c) with (continuing c)
prop (Always l) i@(Open pkh) c | false = refl
prop (Always l) i@(Open pkh) c | true with (checkSigned pkh c)
prop (Always l) i@(Open pkh) c | true | false rewrite sym (n≠n+1 pkh) = refl
prop (Always l) i@(Open pkh) c | true | true rewrite n=n pkh | rewriteMembership {pkh} {l} with lookup' pkh l
prop (Always l) i@(Open pkh) c | true | true | just x = refl
prop (Always l) i@(Open pkh) c | true | true | nothing rewrite sym (rewriteLabelO {0} {i} {pkh} {l} {c}) with (newLabel c == just (Always (insert' pkh 0 l)))
prop (Always l) i@(Open pkh) c | true | true | nothing | false = refl
prop (Always l) i@(Open pkh) c | true | true | nothing | true = sym (valueEquiv {i} {c})
prop (Always l) i@(Close pkh) c rewrite (alwaysSameToken i c) with (continuing c)
prop (Always l) i@(Close pkh) c | false = refl
prop (Always l) i@(Close pkh) c | true with (checkSigned pkh c)
prop (Always l) i@(Close pkh) c | true | false rewrite sym (n≠n+1 pkh) = refl
prop (Always l) i@(Close pkh) c | true | true rewrite n=n pkh | rewriteEmpty {pkh} {l} with lookup' pkh l
prop (Always l) i@(Close pkh) c | true | true | nothing = refl
prop (Always l) i@(Close pkh) c | true | true | just (suc n) = refl
prop (Always l) i@(Close pkh) c | true | true | just 0 rewrite sym (rewriteLabelC {i} {pkh} {l} {c}) with (newLabel c == just (Always (delete' pkh l)))
prop (Always l) i@(Close pkh) c | true | true | just 0 | false = refl
prop (Always l) i@(Close pkh) c | true | true | just 0 | true = sym (valueEquiv {i} {c})
prop l (Withdraw x x₁) c = {!!}
prop l (Deposit x x₁) c = {!!}
prop l (Transfer x x₁ x₂) c = {!!}

ignore : ∀ (b : Bool) -> (b H.&& false) ≡ false
ignore false = refl
ignore true = refl

signedEquiv : ∀ {pkh : PubKeyHash} {i : Input} {ctx : ScriptContext} → checkSigned pkh ctx ≡ Abstract.checkSigned pkh (liftC i ctx)
signedEquiv {pkh} {i} {ctx} with (checkSigned pkh ctx)
... | false = {!!} --n≠n+1 pkh
... | true = {!!} --rewrite n=n pkh = refl



rewriteOpen : {a1 a2 a3 a4 a5 r1 r2 r3 r4 r5 : Bool} -> a1 ≡ r1 -> a2 ≡ r2 -> a3 ≡ r3 -> a4 ≡ r4 -> a5 ≡ r5 -> (a1 H.&& a2 H.&& a3 H.&& a4 H.&& a5) ≡ r1 ∧ r2 ∧ r3 ∧ r4 ∧ r5
rewriteOpen {false} {a2} {a3} {a4} {a5} refl refl refl refl refl = refl
rewriteOpen {true} {false} {a3} {a4} {a5} refl refl refl refl refl = refl
rewriteOpen {true} {true} {false} {a4} {a5} refl refl refl refl refl = refl
rewriteOpen {true} {true} {true} {false} {a5} refl refl refl refl refl = refl
rewriteOpen {true} {true} {true} {true} {false} refl refl refl refl refl = refl
rewriteOpen {true} {true} {true} {true} {true} refl refl refl refl refl = refl

{-
{-
prop (Always l) (Open pkh) c | true | true | nothing | just nl | true because proof | no ¬a = {!!}
prop (Always l) (Open pkh) c | true | true | nothing | just nl | true because proof | true because proof2 = {!!}
-}
{-(newLabel c ≟ just (Always (insert' pkh emptyValue l)))

prop (Always l) (Open pkh) c | true | true | nothing | no ¬a = {!!}
prop (Always l) (Open pkh) c | true | true | nothing | true because proof = {!!}
-}

{-with (newValue c == oldValue c)
prop (Always l) (Open pkh) c | true | true | nothing | ? | true = {!!}
prop (Always l) (Open pkh) c | true | true | nothing | ? | false = {!!}
prop (Always l) (Open pkh) c | true | true | nothing | ? = {!!} -}
-}

pf : f equiv g
pf = record { l↑ = liftL ; i↑ = liftI ; c↑ = liftC ; g-respects-f = λ l i c → prop l i c }


{-record _equiv_ (f : AbstractValidator) (g : RealValidator) : Type where
  field
    ↑ : Label → Input → ScriptContext → (Abstract.Datum × Abstract.Input × Abstract.ScriptContext)


    g-respects-f : ∀ {l i c} → g l i c ≡ f (proj₁ (↑ l i c)) (proj₁ (proj₂ (↑ l i c))) (proj₂ (proj₂ (↑ l i c)))-}







----------------


{-
n=n : ∀ (n : H.Nat) -> (n H.== n) ≡ true
n=n zero = refl
n=n (H.suc n) = n=n n

==to≡ : ∀ (a b : H.Nat) -> (a H.== b) ≡ true -> a ≡ b
==to≡ zero zero p = refl
==to≡ (H.suc a) (H.suc b) p = cong H.suc (==to≡ a b p)

==ito≡ : ∀ {a b : H.Integer} -> (a == b) ≡ true -> a ≡ b
==ito≡ = {!!}
{-
==ito≡ {(H.pos n)} {(H.pos m)} pf = cong H.+_ (==to≡ pf) --cong pos (==to≡ pf)
==ito≡ {(Hnegsuc n)} {(H.negsuc m)} pf = cong H.negsuc (==to≡ pf) -}


{-
==rto≡ : ∀ {a b : Abstract.Rational} -> (a == b) ≡ true -> a ≡ b
==tto≡ = ?-}
{-
==rto≡ {record { num = num ; den = den }} {record { num = num' ; den = den' }} pf
  rewrite ==ito≡ {num} {num'} (get pf) | ==ito≡ {den} {den'} (go (eqInteger num num') pf) = refl-}

go : ∀ (a : Bool) {b} -> (a H.&& b) ≡ true -> b ≡ true
go true {b} pf = pf

get : ∀ {a b : Bool} -> (a H.&& b) ≡ true -> a ≡ true
get {true} {true} pf = refl

{-
==pto≡ : ∀ (a b : PubKeyHash × Value) -> (a == b) ≡ true -> a ≡ b
==pto≡ (fst1 , snd1) (fst2 , snd2) pf
  rewrite (==ito≡ fst1 fst2 (get pf))
        | (==ito≡ snd1 snd2 (go (fst1 == fst2) pf)) = refl-}
        
==lto≡ : ∀ (l l' : Abstract.Label)
       -> (l H.== l') ≡ true
       -> l ≡ l' 
==lto≡ [] [] p = refl
==lto≡ (x ∷ l) (y ∷ l') p = {!!}
-}
{-record { ratio = ratio ; owner = owner } record { ratio = ratio' ; owner = owner' } pf rewrite ==rto≡ {ratio} {ratio'} (get pf) | ==to≡ {owner} {owner'} (go (ratio == ratio') pf) = refl
-}

{-
insert≡ : ∀ {x pkh v l} -> x ≡ insert' pkh v l -> (auxL x) ≡ Abstract.insert pkh (ℤ.pos v) (auxL l)

{-
insert≡ {x} {pkh} {v} {[]} p = {!!}
insert≡ {x} {pkh} {v} {(y , z) ∷ l} p with (pkh ≟ y)
insert≡ {x} {pkh} {v} {(y , z) ∷ l} p | no ¬a with pkh H.== y in eq
insert≡ {x} {pkh} {v} {(y , z) ∷ l} p | no ¬a | true rewrite (==to≡ pkh y eq) = ⊥-elim (¬a refl)
insert≡ {x} {pkh} {v} {(y , z) ∷ l} p | no ¬a | false = {!!} --cong ((y H., ℤ.pos z) ∷_) {!!}
insert≡ {x} {pkh} {v} {(y , z) ∷ l} p | yes a = {!!}-}

insert≡ {x} {pkh} {v} {[]} refl = refl
insert≡ {x} {pkh} {v} {(y , z) ∷ l} refl with (pkh ≟ y)
insert≡ {x} {pkh} {v} {(y , z) ∷ l} refl | no ¬a with pkh H.== y in eq
insert≡ {x} {pkh} {v} {(y , z) ∷ l} refl | no ¬a | true rewrite (==to≡ pkh y eq) = ⊥-elim (¬a refl)
insert≡ {x} {pkh} {v} {(y , z) ∷ l} refl | no ¬a | false = cong ((y H., ℤ.pos z) ∷_) {!!}
insert≡ {x} {pkh} {v} {(y , z) ∷ l} refl | yes a = {!!}


{-
valueEquiv {i} {ctx} | just nV | just oV | false = {!!}
valueEquiv {i} {ctx} | just nV | just oV | true = {!!}
-}
{-
-}

remove1 : ∀ {a b c d} -> a ≡ c -> b ≡ d -> (a H.&& b) ≡ c ∧ d
remove1 {false} refl refl = refl
remove1 {true} refl refl = refl

sameAnd : ∀ {b1 b2} -> (b1 ∧ b2) ≡ (b1 H.&& b2)
sameAnd = {!!}
{-
sameAnd {false} {false} = refl
sameAnd {false} {true} = refl
sameAnd {true} {false} = refl
sameAnd {true} {true} = refl
-}




{- with (newLabel c)
prop (Always l) i@(Open pkh) c | true | true | nothing | nothing rewrite []≢insert {pkh} {0} {l} = refl
prop (Always l) i@(Open pkh) c | true | true | nothing | just nL = {!!} -}

{-with (nL ≟ (Always (insert' pkh emptyValue l)))
prop (Always l) i@(Open pkh) c | true | true | nothing | just nL | no ¬a = {!!}
prop (Always l) i@(Open pkh) c | true | true | nothing | just nL | yes a = {!!}
-}

{-prop (Always l) i@(Open pkh) c | true rewrite n=n pkh = {!!}
prop (Always l) i@(Open pkh) c | false rewrite sym (n≠n+1 pkh) with (checkSigned pkh c)-}

--rewriteOpen {continuing c} refl {!signedEquiv!} {!!} {!!} (valueEquiv {i} {c})

{-
(checkSigned pkh ctx) && (not (checkMembership (lookup' pkh lab))) &&
                  (newLabel ctx == just (Always (insert' pkh emptyValue lab))) && (newValue ctx == oldValue ctx)
-}

--remove1 continuingEquiv {!!} rewrite sym (valueEquiv {Open pkh} {c})

{-with continuing c
prop (Always l) (Open pkh) c | true with (checkSigned pkh c)
prop (Always l) (Open pkh) c | true | true with (lookup' pkh l)
prop (Always l) (Open pkh) c | true | true | nothing with (newLabel c)
prop (Always l) (Open pkh) c | true | true | nothing | nothing = {!!}
prop (Always l) (Open pkh) c | true | true | nothing | just nl with (nl ≟ (Always (insert' pkh emptyValue l)))
prop (Always l) (Open pkh) c | true | true | nothing | just nl | no ¬a with ((H.snd (liftL nl)) H.== (Abstract.insert pkh (ℤ.pos 0) (auxL l))) in eq
prop (Always l) (Open pkh) c | true | true | nothing | just nl | no ¬a | false = {!!}
prop (Always l) (Open pkh) c | true | true | nothing | just (Always nl) | no ¬a | true = ⊥-elim (¬a (cong Always (unAux (rewriteInsert {nl} {pkh} {0} {l} eq))))
prop (Always l) (Open pkh) c | true | true | nothing | just nl | true because proof with (newValue c)
prop (Always l) (Open pkh) c | true | true | nothing | just nl | true because proof | nothing = {!!} 
prop (Always l) (Open pkh) c | true | true | nothing | just nl | true because proof | just nv = {!!} 

prop (Always l) (Open pkh) c | true | true | just val = {!!}
prop (Always l) (Open pkh) c | true | false = {!!}
prop (Always l) (Open pkh) c | false = {!!} -}


-}

{-# OPTIONS --erased-matches #-}

open import Ledger.Conway.Specification.Test.Examples.AccountSim.Validator
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Datum
import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSimOld as Abstract
import Haskell.Prelude as H
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSimProofsOld
open import Data.List.Properties

open import Ledger.Prelude hiding (fromList; ε); open Computational

module Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.Bad where

open import Ledger.Conway.Specification.Test.SymbolicData AccountSimData
open import Ledger.Conway.Specification.Test.LedgerImplementation SData SData
open import Ledger.Conway.Specification.Transaction using (TransactionStructure)
open TransactionStructure SVTransactionStructure
open import Ledger.Conway.Specification.Test.AbstractImplementation SData SData valContext
open import Ledger.Conway.Specification.Test.Lib SData SData valContext
open import Ledger.Conway.Specification.Script.Validation SVTransactionStructure SVAbstractFunctions
open import Data.Empty
open import Ledger.Conway.Specification.Utxo SVTransactionStructure SVAbstractFunctions
open import Ledger.Conway.Specification.Transaction
open import Ledger.Core.Specification.Epoch
open EpochStructure SVEpochStructure
open Implementation
open import Ledger.Conway.Specification.Utxo.Properties SVTransactionStructure SVAbstractFunctions
open import Ledger.Conway.Specification.Utxow.Properties SVTransactionStructure SVAbstractFunctions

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

lFromJust : Maybe Label → Label
lFromJust (just x) = x
lFromJust nothing = Always []

getPkh : Input → PubKeyHash
getPkh (Open x) = x
getPkh (Close x) = x
getPkh (Withdraw x x₁) = x
getPkh (Deposit x x₁) = x
getPkh (Transfer x x₁ x₂) = x

liftC : Input → ScriptContext → Abstract.ScriptContext
liftC i ctx = record
                        { inputVal = (vFromJust (oldValue ctx))
                        ; outputVal = (vFromJust (newValue ctx))
                        ; outputDatum = liftL (lFromJust (newLabel ctx))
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

signedEquiv : ∀ {i : Input} {ctx : ScriptContext} → checkSigned (getPkh i) ctx ≡ Abstract.checkSigned (getPkh i) (liftC i ctx)
signedEquiv {i} {ctx} with (checkSigned (getPkh i) ctx)
... | false = n≠n+1 (getPkh i)
... | true rewrite n=n (getPkh i) = refl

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
prop : (l : Label) (i : Input) (c : ScriptContext) →
    f (liftL l) (liftI i) (liftC i c) ≡ g l i c
prop l i (fst , (Rwrd x)) = ?
prop l i (fst , Mint x) = ?
prop l i (fst , Spend x) = ?
prop l i (fst , Empty) = ?
{-
prop (Always l) (Open pkh) c rewrite sym (valueEquiv {Open pkh} {c}) = {!!} --remove1 continuingEquiv {!!}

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
prop l (Close x) c = {!!}
prop l (Withdraw x x₁) c = {!!}
prop l (Deposit x x₁) c = {!!}
prop l (Transfer x x₁ x₂) c = {!!}-}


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
insert≡ {x} {pkh} {v} {(y , z) ∷ l} refl | yes a = {!!}-}

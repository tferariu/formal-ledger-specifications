{-# OPTIONS --erased-matches #-}

open import Ledger.Conway.Specification.Test.Examples.AccountSim.Validator
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Datum
import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSimLatest as Abstract
import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.Value as Abstract
import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.Lib as Abstract
import Haskell.Prelude as H
open import Data.List.Properties
import Data.Nat.Properties as NatProp
open import Data.Maybe renaming (map to maybeMap)
open import Agda.Builtin.Sigma

open import Ledger.Prelude hiding (fromList; ε); open Computational

module Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.EquivLatest where

open import Ledger.Conway.Specification.Test.SymbolicData AccountSimData

AbstractValidator = Abstract.Datum → Abstract.Redeemer
                    → Abstract.ScriptContext → Bool

f : AbstractValidator
f = Abstract.agdaValidator

RealValidator = Label → Input → ScriptContext → Bool

g : RealValidator
g = agdaValidator



record _equiv_ (f : AbstractValidator) (g : RealValidator) : Type where
  field
    l↑ : Label → Abstract.Datum
    i↑ : Input → Abstract.Redeemer
    c↑ : Input → ScriptContext → Abstract.ScriptContext

    g-respects-f : ∀ (l : Label) (i : Input) (c : ScriptContext)
                   → f (l↑ l) (i↑ i) (c↑ i c) ≡ g l i c


auxL : List (ℕ × ℕ) → Abstract.AccMap
auxL [] = []
auxL ((fst , snd) ∷ xs) = (fst H., Abstract.unMap (((zero H., zero) H., ℤ.pos snd) ∷ [])) ∷ (auxL xs)
--(fst H., (ℤ.pos snd)) ∷ (auxL xs)

liftL : Label → Abstract.Datum
liftL (Always x) = (zero H., zero) H., auxL x

{-
auxL' : List (ℕ H.× ℤ) → List (ℕ × ℕ)
auxL' [] = []
auxL' ((fst H., ℤ.pos n) ∷ xs) = (fst , n) ∷ (auxL' xs)
auxL' ((fst H., ℤ.negsuc n) ∷ xs) = (fst , {!!}) ∷ (auxL' xs)

projectL : Abstract.Label -> Label
projectL (tok H., map) = Always {!!} -}

liftI : Input → Abstract.Redeemer
liftI (Open pkh) = Abstract.Open pkh
liftI (Close pkh) = Abstract.Close pkh
liftI (Withdraw pkh v) = Abstract.Withdraw pkh (Abstract.unMap {!!}) --(ℤ.pos v)
liftI (Deposit pkh v) = Abstract.Deposit pkh {!!} --(ℤ.pos v)
liftI (Transfer from to v) = Abstract.Transfer from to {!!} --(ℤ.pos v)
liftI Cleanup = Abstract.Stop

liftValues : Input → ScriptContext → (ℤ × ℤ)
liftValues (Open pkh) ctx with (oldValue ctx) | (newValue ctx)
... | just oV | just nV = (ℤ.pos oV) , (ℤ.pos nV)
... | just x | nothing = (ℤ.negsuc 1) , (ℤ.pos 1)
... | nothing | just x = (ℤ.negsuc 1) , (ℤ.pos 1)
... | nothing | nothing = (ℤ.pos 0) , (ℤ.pos 0)
liftValues (Close pkh) ctx with (oldValue ctx) | (newValue ctx)
... | just oV | just nV = (ℤ.pos oV) , (ℤ.pos nV)
... | just x | nothing = (ℤ.negsuc 1) , (ℤ.pos 1)
... | nothing | just x = (ℤ.negsuc 1) , (ℤ.pos 1)
... | nothing | nothing = (ℤ.pos 0) , (ℤ.pos 0)
liftValues (Withdraw pkh v) ctx with (oldValue ctx) | (newValue ctx)
... | just oV | just nV = (ℤ.pos oV) , (ℤ.pos nV)
... | just x | nothing = (ℤ.negsuc 1) , (ℤ.pos 1) 
... | nothing | just x = (ℤ.negsuc 1) , (ℤ.pos 1) 
... | nothing | nothing = (ℤ.pos v) , ℤ.pos 0 
liftValues (Deposit pkh v) ctx with (oldValue ctx) | (newValue ctx)
... | just oV | just nV = (ℤ.pos oV) , (ℤ.pos nV)
... | just x | nothing = (ℤ.pos 1) , (ℤ.negsuc 1) 
... | nothing | just x = (ℤ.pos 1) , (ℤ.negsuc 1) 
... | nothing | nothing = (ℤ.pos 0) , (ℤ.pos v) 
liftValues (Transfer from to v) ctx with (oldValue ctx) | (newValue ctx)
... | just oV | just nV = (ℤ.pos oV) , (ℤ.pos nV)
... | just x | nothing = (ℤ.pos 1) , (ℤ.negsuc 1)
... | nothing | just x = (ℤ.pos 1) , (ℤ.negsuc 1)
... | nothing | nothing = (ℤ.pos 0) , (ℤ.pos 0)
liftValues Cleanup ctx with (oldValue ctx) | (newValue ctx)
... | just oV | just nV = (ℤ.pos oV) , (ℤ.pos nV)
... | just x | nothing = (ℤ.pos x) , (ℤ.pos 0)
... | nothing | just x = (ℤ.pos 0) , (ℤ.pos x)
... | nothing | nothing = (ℤ.pos 0) , (ℤ.pos 0)

liftLabel : Maybe Label → Abstract.Datum
liftLabel (just x) = liftL x
liftLabel nothing = {!!} --1 H., [] 

getPkh : Input → PubKeyHash
getPkh (Open x) = x
getPkh (Close x) = x
getPkh (Withdraw x x₁) = x
getPkh (Deposit x x₁) = x
getPkh (Transfer x x₁ x₂) = x
getPkh Cleanup = 0

liftC : Input → ScriptContext → Abstract.ScriptContext
liftC i ctx = record
                        { inputVal = {!!} --fst (liftValues i ctx) 
                        ; outputVal = {!!} --snd (liftValues i ctx) 
                        ; outputDatum = liftLabel (newLabel ctx)
                        ; signature = if checkSigned (getPkh i) ctx
                                         then (getPkh i)
                                         else (suc (getPkh i))
                        ; payments = {!!}
                        ; continues = continuing ctx
                        ; inputRef = 0
                        ; mint = if (i == Cleanup)
                                    then ℤ.negsuc 0
                                    else ℤ.pos 0
                        ; tokCurrSymbol = {!!}
                        ; validInterval = {!!}
                        }



 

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

alwaysSameToken : ∀ (i : Input) (ctx : ScriptContext) → (Abstract.newToken (liftC i ctx) H.== 0) ≡ true
alwaysSameToken i ctx with (newLabel ctx) 
...| nothing = {!!} --refl
...| just (Always x) = {!!} --refl



{-with (newValue ctx)
valueEquiv {i} {ctx} | nothing with (oldValue ctx)
valueEquiv {i} {ctx} | nothing | nothing = {!!} --refl
valueEquiv {i} {ctx} | nothing | just zero = {!!} --refl
valueEquiv {i} {ctx} | nothing | just (suc oV) = {!!} --refl
valueEquiv {i} {ctx} | just nV with (oldValue ctx)
valueEquiv {i} {ctx} | just nV | nothing = {!!} --refl
valueEquiv {i} {ctx} | just nV | just oV with ((just nV) ≟ (just oV))
valueEquiv {i} {ctx} | just nV | just oV | no ¬a = {!!} --rewriteValueEquiv {nV} {oV} ¬a
valueEquiv {i} {ctx} | just nV | just oV | yes refl rewrite (n=n oV) = {!!} --refl-}

signedEquiv : ∀ {pkh : PubKeyHash} {i : Input} {ctx : ScriptContext} → checkSigned pkh ctx ≡ Abstract.checkSigned pkh (liftC i ctx)
signedEquiv {pkh} {i} {ctx} with (checkSigned pkh ctx)
... | false = {!!} --n≠n+1 pkh
... | true = {!!} --rewrite n=n pkh = refl


-}

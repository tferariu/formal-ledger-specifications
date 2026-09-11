{-# OPTIONS --erased-matches #-}

open import Ledger.Conway.Specification.Test.Examples.AccountSim.Validator
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Datum
import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSim as Abstract
import Haskell.Prelude as H
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSimProofs
open import Data.List.Properties
import Data.Nat.Properties as NatProp
open import Data.Maybe renaming (map to maybeMap)
open import Agda.Builtin.Sigma

open import Ledger.Prelude hiding (fromList; ε); open Computational

module Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.Equiv where

open import Ledger.Conway.Specification.Test.SymbolicData AccountSimData

AbstractValidator = Abstract.Datum → Abstract.Redeemer
                    → Abstract.ScriptContext → Bool

f : AbstractValidator
f = Abstract.agdaValidator

RealValidator = Datum → Redeemer → ScriptContext → Bool

g : RealValidator
g = agdaValidator



record _equiv_ (f : AbstractValidator) (g : RealValidator) : Type where
  field
    l↑ : Datum → Abstract.Datum
    i↑ : Redeemer → Abstract.Redeemer
    c↑ : Redeemer → ScriptContext → Abstract.ScriptContext

    g-respects-f : ∀ (l : Datum) (i : Redeemer) (c : ScriptContext)
                   → f (l↑ l) (i↑ i) (c↑ i c) ≡ g l i c


auxL : List (ℕ × ℕ) → List (ℕ H.× ℤ)
auxL [] = []
auxL ((fst , snd) ∷ xs) = (fst H., (ℤ.pos snd)) ∷ (auxL xs)

liftL : Datum → Abstract.Datum
liftL (Always x) = 0 H., auxL x

liftI : Redeemer → Abstract.Redeemer
liftI (Open pkh) = Abstract.Open pkh
liftI (Close pkh) = Abstract.Close pkh
liftI (Withdraw pkh v) = Abstract.Withdraw pkh (ℤ.pos v)
liftI (Deposit pkh v) = Abstract.Deposit pkh (ℤ.pos v)
liftI (Transfer from to v) = Abstract.Transfer from to (ℤ.pos v)
liftI Stop = Abstract.Stop

liftValues : Redeemer → ScriptContext → (ℤ × ℤ)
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
liftValues Stop ctx with (oldValue ctx) | (newValue ctx)
... | just oV | just nV = (ℤ.pos oV) , (ℤ.pos nV)
... | just x | nothing = (ℤ.pos x) , (ℤ.pos 0)
... | nothing | just x = (ℤ.pos 0) , (ℤ.pos x)
... | nothing | nothing = (ℤ.pos 0) , (ℤ.pos 0)

liftDatum : Maybe Datum → Abstract.Datum
liftDatum (just x) = liftL x
liftDatum nothing = 1 H., [] 

getPkh : Redeemer → PubKeyHash
getPkh (Open x) = x
getPkh (Close x) = x
getPkh (Withdraw x x₁) = x
getPkh (Deposit x x₁) = x
getPkh (Transfer x x₁ x₂) = x
getPkh Stop = 0

liftC : Redeemer → ScriptContext → Abstract.ScriptContext
liftC i ctx = record
                        { inputVal = fst (liftValues i ctx) 
                        ; outputVal = snd (liftValues i ctx) 
                        ; outputDatum = liftDatum (newDatum ctx)
                        ; signature = if checkSigned (getPkh i) ctx
                                         then (getPkh i)
                                         else (suc (getPkh i))
                        ; continues = continuing ctx
                        ; inputRef = 0
                        ; hasTokenIn = true
                        ; hasTokenOut = if (i == Stop)
                                           then false
                                           else true
                        ; mint = if (i == Stop)
                                    then ℤ.negsuc 0
                                    else ℤ.pos 0
                        ; tokAssetClass = 0
                        }





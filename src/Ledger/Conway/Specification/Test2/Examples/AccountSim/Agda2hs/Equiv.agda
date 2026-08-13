{-# OPTIONS --erased-matches #-}

import Ledger.Conway.Specification.Test.Examples.AccountSim.Validator as Real
import Ledger.Conway.Specification.Test.Examples.AccountSim.Datum as Real
import Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSim as Abstract

open import Ledger.Prelude hiding (fromList; ε); open Computational

module Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.Equiv where

open import Ledger.Conway.Specification.Test.SymbolicData Real.AccountSimData as Real2

AbstractValidator = Abstract.Datum → Abstract.Input → Abstract.ScriptContext → Bool

f : AbstractValidator
f = Abstract.agdaValidator

RealValidator = Real.Label → Real.Input → Real2.ScriptContext → Bool

g : RealValidator
g = Real.agdaValidator

record _equiv_ (f : AbstractValidator) (g : RealValidator) : Type where
  field
    l↑ : Real.Label → Abstract.Datum
    i↑ : Real.Input → Abstract.Input
    c↑ : Real2.ScriptContext → Abstract.ScriptContext

    g-respects-f : ∀ {l i c} → f (l↑ l) (i↑ i) (c↑ c) ≡ g l i c



{--}

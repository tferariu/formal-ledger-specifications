{-# OPTIONS --safe #-}

open import Ledger.Prelude hiding (fromList; ε); open Computational
open import Ledger.Conway.Specification.Test.Examples.DEx.Datum
open import Ledger.Conway.Specification.Test.Examples.DEx.Validator
open import Ledger.Conway.Specification.Test.Prelude DExData
open import Ledger.Conway.Specification.Test.SymbolicData DExData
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
open import Data.List using (filter)
open import Ledger.Conway.Specification.Test.Examples.DEx.OffChain.Lib

import Agda.Builtin.Nat renaming (_+_ to _plus_)
import Data.Rational.Base as Q

module Ledger.Conway.Specification.Test.Examples.DEx.OffChain.Exchange where


scriptETxOut : Label → TxOut → (w : ℕ) → (v : Value) → TxOut
scriptETxOut (Always q o) (fst , txValue , snd) w v = (fst , (txValue - v) , (just (inj₁ (inj₁ (inj₁ (Always q o))))) , nothing)
 -- where
 --   val = getVal (Always l) w

--makeDepositTxOut : Label → (scriptIx : ℕ) → TxOut → (w v : ℕ) → List (ℕ × TxOut)
--makeDepositTxOut (Always l) ix (fst , txValue , snd) w v = (ix , (fst , txValue , (just (inj₁ (inj₁ (inj₁ {!!})))) , nothing)) ∷ []


makeExchangeTxOut : Label → (scriptIx : ℕ) → TxOut → (w : ℕ) → (v : Value) → List (ℕ × TxOut)
makeExchangeTxOut (Always r o) ix txo w v =
            (ix , scriptETxOut (Always r o) txo w v) ∷
            (2 , ((inj₁ (record { net = 0 ; pay = KeyHashObj o ; stake = just (KeyHashObj o) })) ,
              (ratioValue v r , nothing , nothing)))∷ []

{-(2 , ((inj₁ (record { net = tt ; pay = inj₁ w ; stake = inj₁ w })) ,
              (v , nothing , nothing))) ∷

makePayTxOut : Label → (scriptIx : ℕ) → TxOut → List (ℕ × TxOut)
makePayTxOut Holding ix txo = []
makePayTxOut (Collecting vl pkh x₂ x₃) ix txo =
            (ix , payScriptTxOut txo vl)
            ∷
             (2 , ((inj₁ (record { net = tt ; pay = inj₁ pkh ; stake = inj₁ pkh })) ,
              (vl , nothing , nothing))) ∷ []

-}


{-
 txouts = fromListIx ((tw , scriptTxOut tw w v script)
                                               ∷ (w
                                                 , ((inj₁ (record { net = tt ;
                                                                    pay = inj₁ w ;
                                                                    stake = inj₁ w }))
                                               -- , 10000000000 , nothing , nothing))
                                               , ((1000000000000 - 10000000000) - v) , nothing , nothing))
                                               ∷ [])
-}

--(Collecting v tw d [])

{-
startTxOut : Value → PlutusScript → TxOut
startTxOut v script = inj₁ (record { net = tt ;
                           pay = inj₂ (proj₁ script) ;
                           stake = inj₂ (proj₁ script) })
                           , v
                           , just (inj₁ (inj₁ (inj₁ (Always (insert' w (val - v) l))))) , nothing-}

-- txid, wallet, value at script, script index
{-
startTx : (tw w v : ℕ) → PlutusScript → Tx
startTx tw w v script = record { body = record defaultTxBody
                         { txins = Ledger.Prelude.fromList ((w , w) ∷ [])
                         ; txouts = fromListIx ((tw , scriptTxOut tw w v script)
                                               ∷ (w
                                                 , ((inj₁ (record { net = tt ;
                                                                    pay = inj₁ w ;
                                                                    stake = inj₁ w }))
                                               -- , 10000000000 , nothing , nothing))
                                               , ((1000000000000 - 10000000000) - v) , nothing , nothing))
                                               ∷ [])
                         ; txid = id
                         ; collateral = Ledger.Prelude.fromList ((w , w) ∷ [])
                         } ;
                wits = record { vkSigs = fromListᵐ ((w , (_+_ {{addValue}} w id)) ∷ []) ;
                                -- signature now is first number + txId ≡ second number
                                -- first number is needs to be the id for the script
                                scripts = ∅ ; -- Ledger.Prelude.fromList ((inj₂ script) ∷ []) ;
                                txdats = ∅ ; -- fromListᵐ ((inj₁ (inj₁ Holding) , (inj₁ (inj₁ Holding))) ∷ []) ;
                                txrdmrs = ∅ } ;
                                {-
                                  ; --  fromListᵐ (((Propose , (proj₁ script)) ,
                                                 --                inj₁ (inj₂ Pay) ,
                                                    --            (5 , w)) ∷ []) } ; -}
                isValid = true ;
                txAD = nothing }
-}

-- TODO: Add error handling


makeExchangeTx : (id : ℕ) → UTxOState → PlutusScript → (w : ℕ) → (v : Value) → Maybe Tx
makeExchangeTx id state script@(sh , _) w v = 
  let
    wutxo = getWalletUTxO w (UTxOState.utxo state)
  in
    maybe (λ { (scIn , scOut) → maybe (λ {(Always r o) →
    just (
          record { body = record defaultTxBody
                         { txins = Ledger.Prelude.fromList ((scIn ∷ []) ++ (map proj₁ wutxo))
                         ; txouts = fromListIx (makeFeeSwapTxOut wutxo v (ratioValue v r) ++ makeExchangeTxOut (Always r o) (proj₂ scIn) scOut w v )
                         ; txid = id
                         ; collateral = Ledger.Prelude.fromList (map proj₁ wutxo)
                         ; reqSigHash = Ledger.Prelude.fromList (w ∷ [])
                         } ;
                wits = record { vkSigs = fromListᵐ ((w , (_+_ {{addNat}} (getTxId wutxo) w)) ∷ []) ;
                                -- signature now is first number + txId ≡ second number
                                -- first number is needs to be the id for the script
                                scripts = Ledger.Prelude.fromList ((inj₂ script) ∷ []) ;
                                txdats = ∅ ; -- fromListᵐ ((inj₁ (inj₁ Holding) , inj₁ (inj₁ Holding)) ∷ []) ;
                                txrdmrs = fromListᵐ (((Spend , (proj₂ scIn)) ,
                                                      inj₁ (inj₂ (Exchange w v)) , -- End Slot (Propose v -- amount
                                                                       --   tw -- wallet pkh
                                                                       --   d)
                                                      ((getTxId wutxo) , w)) ∷ []) } ;
                txsize = 10 ;
                isValid = true ;
                txAD = nothing }
                )}) 
            nothing
            (getLabel scOut)})
          nothing
          (getScriptUTxO sh (UTxOState.utxo state))

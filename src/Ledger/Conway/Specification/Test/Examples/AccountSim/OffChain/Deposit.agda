{-# OPTIONS --safe #-}

open import Ledger.Prelude hiding (fromList; ε); open Computational
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Datum
open import Ledger.Conway.Specification.Test.Examples.AccountSim.Validator
open import Ledger.Conway.Specification.Test.Prelude AccountSimData
open import Ledger.Conway.Specification.Test.SymbolicData AccountSimData
open import Ledger.Conway.Specification.Test.LedgerImplementation SData SData
open import Ledger.Conway.Specification.Transaction using (TransactionStructure)
open TransactionStructure SVTransactionStructure renaming (Datum to SCDatum) hiding (Redeemer)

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
open import Ledger.Conway.Specification.Test.Examples.AccountSim.OffChain.Lib

import Agda.Builtin.Nat renaming (_+_ to _plus_)

module Ledger.Conway.Specification.Test.Examples.AccountSim.OffChain.Deposit where


scriptDTxOut : Datum → TxOut → (w : ℕ) → (v : Value) → TxOut
scriptDTxOut (Always l) (fst , txValue , snd) w v = (fst , (_+_ {{addValue}} txValue v) , (just (inj₁ (inj₁ (inj₁ (Always (insert' w (_+_ {{addValue}} val v) l)))))) , nothing)
  where
    val = getVal (Always l) w

--makeDepositTxOut : Datum → (scriptIx : ℕ) → TxOut → (w v : ℕ) → List (ℕ × TxOut)
--makeDepositTxOut (Always l) ix (fst , txValue , snd) w v = (ix , (fst , txValue , (just (inj₁ (inj₁ (inj₁ {!!})))) , nothing)) ∷ []

makeDepositTxOut : Datum → (scriptIx : ℕ) → TxOut → (w : ℕ) → (v : Value) → List (ℕ × TxOut)
makeDepositTxOut (Always l) ix txo w v =
            (ix , scriptDTxOut (Always l) txo w v)
            ∷ []

{-(2 , ((inj₁ (record { net = tt ; pay = inj₁ w ; stake = inj₁ w })) ,
              (v , nothing , nothing))) ∷-}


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


makeDepositTx : (id : ℕ) → UTxOState → PlutusScript → (w : ℕ) → (v : Value) → Maybe Tx
makeDepositTx id state script@(sh , _) w v =
  let
    wutxo = getWalletUTxO w (UTxOState.utxo state)
  in
    maybe (λ { (scIn , scOut) → maybe (λ label →
    just (
          record { body = record defaultTxBody
                         { txins = Ledger.Prelude.fromList ((scIn ∷ []) ++ (map proj₁ wutxo))
                         ; txouts = fromListIx (makeFeePaymentTxOut wutxo v ++ makeDepositTxOut label (proj₂ scIn) scOut w v )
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
                                                      inj₁ (inj₂ (Deposit w v)) , -- End Slot (Propose v -- amount
                                                                       --   tw -- wallet pkh
                                                                       --   d)
                                                      ((getTxId wutxo) , w)) ∷ []) } ;
                txsize = 10 ;
                isValid = true ;
                txAD = nothing }
                ))
            nothing
            (getDatum scOut)})
          nothing
          (getScriptUTxO sh (UTxOState.utxo state))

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

module Ledger.Conway.Specification.Test.Examples.AccountSim.OffChain.Transfer where

-- TODO: Invesitgate what is going on with vkSigs vs reqSigHash in terms of
-- transaction not failing vkSigs
-- txinfo only gets reqSigHash

makeTransferTxOut : Datum → (scriptIx from to : ℕ) → (v : Value) → TxOut → List (ℕ × TxOut)
makeTransferTxOut (Always l) ix from to v (fst , fst' , snd) =
  (ix , (fst , fst' ,  just (inj₁ (inj₁ (inj₁ (Always (insert' from (vF - v) (insert' to (_+_ {{addValue}} vT v) l)))))) , nothing)) ∷ []
  where
    vF = getVal (Always l) from
    vT = getVal (Always l) to

--(insert' from (vF - v) (insert' to ( _+_ {{addNat}} vT v) l))

--(Collecting vl pkh d (w ∷ sigs))
{-makeAddSigTxOut Holding ix w txo = []
makeAddSigTxOut (Collecting vl pkh d sigs) ix w (fst , fst₁ , snd) =
  (ix , (fst , fst₁ ,  just (inj₁ (inj₁ (inj₁ (Collecting vl pkh d (w ∷ sigs))))) , nothing)) ∷ []
-}

makeTransferTx : (id : ℕ) → UTxOState → PlutusScript → (from to : ℕ) → (v : Value) → Maybe Tx
makeTransferTx id state script@(sh , _) from to v =
  let
    wutxo = getWalletUTxO from (UTxOState.utxo state)
  in
    maybe (λ { (scIn , scOut) → maybe (λ label →
    just (
          record { body = record defaultTxBody
                         { txins = Ledger.Prelude.fromList ((scIn ∷ []) ++ (map proj₁ wutxo))
                         ; txouts = fromListIx (makeFeeTxOut wutxo ++ makeTransferTxOut label (proj₂ scIn) from to v scOut )
                         ; txid = id
                         ; collateral = Ledger.Prelude.fromList (map proj₁ wutxo)
                         ; reqSigHash = Ledger.Prelude.fromList (from ∷ [])
                         } ;
                wits = record { vkSigs = fromListᵐ ((from , (_+_ {{addNat}} (getTxId wutxo) from)) ∷ []) ;
                                -- signature now is first number + txId ≡ second number
                                -- first number is needs to be the id for the script
                                scripts = Ledger.Prelude.fromList ((inj₂ script) ∷ []) ;
                                txdats = ∅ ; -- fromListᵐ ((inj₁ (inj₁ Holding) , inj₁ (inj₁ Holding)) ∷ []) ;
                                txrdmrs = fromListᵐ (((Spend , (proj₂ scIn)) ,
                                                      inj₁ (inj₂ (Transfer from to v)) , --(Add w) 
                                                      ((getTxId wutxo) , from)) ∷ []) } ;
                txsize = 10 ;
                isValid = true ;
                txAD = nothing }
                ))
            nothing
            (getDatum scOut)})
          nothing
          (getScriptUTxO sh (UTxOState.utxo state))


{-
makeOpenTxOut' : Datum → (scriptIx w : ℕ) → TxOut → List (ℕ × TxOut)
makeOpenTxOut' (Always l) ix w (fst , fst' , snd) =
  (ix , (fst , fst' ,  just (inj₁ (inj₁ (inj₁ (Always (insert' w 0 l))))) , nothing)) ∷ [] --(Collecting vl pkh d (w ∷ sigs))
{-makeAddSigTxOut Holding ix w txo = []
makeAddSigTxOut (Collecting vl pkh d sigs) ix w (fst , fst₁ , snd) =
  (ix , (fst , fst₁ ,  just (inj₁ (inj₁ (inj₁ (Collecting vl pkh d (w ∷ sigs))))) , nothing)) ∷ []
-}
makeOpenTx' : (id : ℕ) → UTxOState → PlutusScript → (w : ℕ) → Maybe Tx
makeOpenTx' id state script@(sh , _) w =
  let
    wutxo = getWalletUTxO w (UTxOState.utxo state)
  in
    maybe (λ { (scIn , scOut) → maybe (λ label →
    just (
          record { body = record defaultTxBody
                         { txins = Ledger.Prelude.fromList ((scIn ∷ []) ++ (map proj₁ wutxo))
                         ; txouts = fromListIx (makeFeeTxOut wutxo ++ makeOpenTxOut' label (proj₂ scIn) w scOut )
                         ; txid = id
                         ; collateral = Ledger.Prelude.fromList (map proj₁ wutxo)
                         ; reqSigHash = listToSet (w ∷ [])
                         } ;
                wits = record { vkSigs = fromListᵐ ((w , (_+_ {{addValue}} (getTxId wutxo) w)) ∷ []) ;
                                -- signature now is first number + txId ≡ second number
                                -- first number is needs to be the id for the script
                                scripts = Ledger.Prelude.fromList ((inj₂ script) ∷ []) ;
                                txdats = ∅ ; -- fromListᵐ ((inj₁ (inj₁ Holding) , inj₁ (inj₁ Holding)) ∷ []) ;
                                txrdmrs = fromListᵐ (((Spend , (proj₂ scIn)) ,
                                                      inj₁ (inj₂ (Open w)) , --(Add w) 
                                                      ((getTxId wutxo) , w)) ∷ []) } ;
                isValid = true ;
                txAD = nothing }
                ))
            nothing
            (getDatum scOut)})
          nothing
          (getScriptUTxO sh (UTxOState.utxo state))
-}

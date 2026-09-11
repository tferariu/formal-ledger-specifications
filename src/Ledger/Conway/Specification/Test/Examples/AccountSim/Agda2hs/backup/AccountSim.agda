{-# OPTIONS --erased-matches #-}

module Ledger.Conway.Specification.Test.Examples.AccountSim.Agda2hs.AccountSim where

open import Haskell.Prelude

Address = Nat

PubKeyHash = Nat
Value = Integer
TxOutRef = Nat
AssetClass = Nat

Label = List (PubKeyHash × Value)


{-# COMPILE AGDA2HS Label #-}

record ScriptContext : Set where
    field
        inputVal      : Maybe Value
        outputVal     : Maybe Value
        outputLabel   : Maybe Label
        signature     : PubKeyHash
        continues     : Bool
open ScriptContext public



data Input : Set where
  Open     : PubKeyHash -> Input
  Close    : PubKeyHash -> Input
  Withdraw : PubKeyHash -> Value -> Input
  Deposit  : PubKeyHash -> Value -> Input
  Transfer : PubKeyHash -> PubKeyHash -> Value -> Input

{-# COMPILE AGDA2HS Input #-}


insert : PubKeyHash -> Value -> Label -> Label
insert pkh val [] = ((pkh , val) ∷ [])
insert pkh val ((x , y) ∷ xs) = if (pkh == x)
  then ((pkh , val) ∷ xs)
  else ((x , y) ∷ (insert pkh val xs))
  
delete : PubKeyHash -> Label -> Label
delete pkh [] = []
delete pkh ((x , y) ∷ xs) = if (pkh == x)
  then xs
  else ((x , y) ∷ (delete pkh xs))

{-# COMPILE AGDA2HS insert #-}
{-# COMPILE AGDA2HS delete #-}


newLabel : ScriptContext -> Maybe Label
newLabel ctx = outputLabel ctx

oldValue : ScriptContext -> Maybe Value
oldValue ctx = inputVal ctx

newValue : ScriptContext -> Maybe Value
newValue ctx = outputVal ctx

geq : Value -> Value -> Bool
geq val v = val >= v 

gt : Value -> Value -> Bool
gt val v = val > v

emptyValue : Value
emptyValue = 0

minValue : Value
minValue = 2

checkSigned : PubKeyHash -> ScriptContext -> Bool
checkSigned pkh ctx = pkh == signature ctx

checkMembership' : PubKeyHash -> Label -> Bool
checkMembership' pkh lab = case lookup pkh lab of λ where
  Nothing -> False
  (Just v) -> True

checkMembership : Maybe Value -> Bool
checkMembership Nothing = False
checkMembership (Just v) = True

checkEmpty : Maybe Value -> Bool
checkEmpty Nothing = False
checkEmpty (Just v) = v == emptyValue

checkWithdraw : Maybe Value -> PubKeyHash -> Value -> Label -> ScriptContext -> Bool
checkWithdraw Nothing _ _ _ _ = False
checkWithdraw (Just v) pkh val lab ctx = geq val emptyValue && geq v val && (newLabel ctx == Just (insert pkh (v - val) lab))

checkDeposit : Maybe Value -> PubKeyHash -> Value -> Label -> ScriptContext -> Bool
checkDeposit Nothing _ _ _ _ = False
checkDeposit (Just v) pkh val lab ctx = geq val emptyValue && (newLabel ctx == Just (insert pkh (v + val) lab))

checkTransfer : Maybe Value -> Maybe Value -> PubKeyHash -> PubKeyHash -> Value -> Label -> ScriptContext -> Bool
checkTransfer Nothing _ _ _ _ _ _ = False
checkTransfer (Just vF) Nothing _ _ _ _ _ = False
checkTransfer (Just vF) (Just vT) from to val lab ctx = geq val 0 && geq vF val && from /= to &&
                         newLabel ctx == Just (insert from (vF - val) (insert to (vT + val) lab))
{-
checkPayment : PubKeyHash -> Value -> ScriptContext -> Bool
checkPayment pkh v ctx = pkh == payTo ctx && v == payAmt ctx-}

{-# COMPILE AGDA2HS checkMembership #-}
{-# COMPILE AGDA2HS checkEmpty #-}
{-# COMPILE AGDA2HS checkWithdraw #-}
{-# COMPILE AGDA2HS checkDeposit #-}
{-# COMPILE AGDA2HS checkTransfer #-}
--{-# COMPILE AGDA2HS checkPayment #-}

maybeAdd : Maybe Value -> Value -> Maybe Value
maybeAdd Nothing v = Nothing
maybeAdd (Just x) v = Just (x + v)

maybeSub : Maybe Value -> Value -> Maybe Value
maybeSub Nothing v = Nothing
maybeSub (Just x) v = Just (x - v)

continuing : ScriptContext -> Bool
continuing ctx = continues ctx

agdaValidator : Label -> Input -> ScriptContext -> Bool
agdaValidator lab inp ctx = continuing ctx && (case inp of λ where

    (Open pkh) -> checkSigned pkh ctx && not (checkMembership (lookup pkh lab)) &&
                  newLabel ctx == Just (insert pkh 0 lab) && newValue ctx == oldValue ctx

    (Close pkh) -> checkSigned pkh ctx && checkEmpty (lookup pkh lab) &&
                   newLabel ctx == Just (delete pkh lab) && newValue ctx == oldValue ctx

    (Withdraw pkh val) -> checkSigned pkh ctx && checkWithdraw (lookup pkh lab) pkh val lab ctx &&
                          newValue ctx == maybeSub (oldValue ctx) val

    (Deposit pkh val) -> checkSigned pkh ctx && checkDeposit (lookup pkh lab) pkh val lab ctx &&
                         newValue ctx == maybeAdd (oldValue ctx) val

    (Transfer from to val) -> checkSigned from ctx &&
                              checkTransfer (lookup from lab) (lookup to lab) from to val lab ctx &&
                              newValue ctx == oldValue ctx )

{-# COMPILE AGDA2HS agdaValidator #-}

--use function composition?



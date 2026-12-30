-- Public calibration fixture: closed examples with proofs := rfl.
-- No native_decide, no simp, no open quantified goals, no imports.

-- Bounded addition: sum > 255 returns none, otherwise some sum.
def boundedAdd (a b : Nat) : Option Nat :=
  if a + b > 255 then none else some (a + b)

-- Rollback transition: rejected debit returns (false, old balance),
-- accepted debit returns (true, balance - amount).
def rollbackDebit (balance amount : Nat) : Bool × Nat :=
  if amount > balance then (false, balance) else (true, balance - amount)

namespace Storage

-- Small in-memory store: a list of (key, value) pairs.
def readByKey (store : List (Nat × Nat)) (key : Nat) : Option Nat :=
  match store with
  | [] => none
  | (k, v) :: rest =>
    if k = key then some v else readByKey rest key

end Storage

namespace Access

-- Access calls Storage with an allow Boolean.
def read (store : List (Nat × Nat)) (key : Nat) (allow : Bool) : Option Nat :=
  if allow then Storage.readByKey store key else none

end Access

-- Closed examples via rfl.

-- Bounded addition: 2 + 3 yields some 5; 255 + 1 yields none.
example : boundedAdd 2 3 = some 5 := rfl
example : boundedAdd 255 1 = none := rfl

-- Rollback transition: rejected debit returns (false, old balance);
-- accepted debit returns (true, balance - amount).
example : rollbackDebit 100 30 = (true, 70) := rfl
example : rollbackDebit 100 150 = (false, 100) := rfl

-- Storage read-by-key: present, absent.
example : Storage.readByKey [(1, 10), (2, 20)] 2 = some 20 := rfl
example : Storage.readByKey [(1, 10), (2, 20)] 3 = none := rfl

-- Access: allowed present, denied.
example : Access.read [(1, 10), (2, 20)] 1 true = some 10 := rfl
example : Access.read [(1, 10), (2, 20)] 1 false = none := rfl

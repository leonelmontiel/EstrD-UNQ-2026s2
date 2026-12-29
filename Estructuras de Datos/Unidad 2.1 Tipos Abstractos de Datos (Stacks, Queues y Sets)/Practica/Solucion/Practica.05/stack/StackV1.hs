module StackV1
    (Stack, emptyS, isEmptyS, push, top, pop, lenS)
  where

{-  INV.REP: Sea (S xs n)
     - n representa la cantidad de elementos de xs
-}
data Stack a = S [a] Int

                                -- S representa la cantidad de elementos apilados en el Stack
emptyS :: Stack a               -- O(1)
isEmptyS :: Stack a -> Bool     -- O(1)
push :: a -> Stack a -> Stack a -- O(1)
top :: Stack a -> a             -- O(1) PARCIAL
pop :: Stack a -> Stack a       -- O(1) PARCIAL
lenS :: Stack a -> Int          -- O(1)

emptyS = S [] 0

isEmptyS (S _ n) = n == 0

push x (S xs n) = S (x:xs) (n + 1)

top (S xs n) = head xs

pop (S xs n) = S (tail xs) (n - 1)

lenS (S _ n) = n
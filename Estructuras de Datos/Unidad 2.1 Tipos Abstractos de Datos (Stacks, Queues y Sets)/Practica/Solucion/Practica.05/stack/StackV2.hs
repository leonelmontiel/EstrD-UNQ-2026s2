module StackV2
    (Stack, emptyS, isEmptyS, push, top, pop, lenS) where

data Stack a = S [a] -- LIFO

                                -- S representa la cantidad de elementos apilados en el Stack
emptyS :: Stack a               -- O(1)
isEmptyS :: Stack a -> Bool     -- O(1)
push :: a -> Stack a -> Stack a -- O(1)
top :: Stack a -> a             -- O(1) PARCIAL
pop :: Stack a -> Stack a       -- O(1) PARCIAL
lenS :: Stack a -> Int          -- O(S)

emptyS = S []

isEmptyS (S xs) = null xs

push x (S xs) = S (x:xs)

top (S xs) = head xs

pop (S xs) = S (tail xs)

lenS (S xs) = length xs
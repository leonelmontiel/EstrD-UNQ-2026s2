module QueueV1
    (Queue, emptyQ, isEmptyQ, enqueue, firstQ, dequeue)
  where

{-  obs: Sea (Q xs)
        - Los elementos se agregan al final de xs
        - Los elementos se sacan por delante de xs
-}
data Queue a = Q [a]

                                   -- Q representa la longitud de la Queue
emptyQ :: Queue a                  -- O(1)
isEmptyQ :: Queue a -> Bool        -- O(1)
enqueue :: a -> Queue a -> Queue a -- O(Q)
firstQ :: Queue a -> a             -- O(1) PARCIAL
dequeue :: Queue a -> Queue a      -- O(1) PARCIAL

emptyQ = Q []

isEmptyQ (Q xs) = null xs

enqueue x (Q xs) = Q (xs ++ [x])

firstQ (Q xs) = head xs

dequeue (Q xs) = Q (tail xs)
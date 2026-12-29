module QueueV2
    (Queue, emptyQ, isEmptyQ, enqueue, firstQ, dequeue)
  where

{-  obs: Sea (Q xs)
        - Los elementos se agregan por delante de xs
        - Los elementos se sacan por el final de xs
-}
data Queue a = Q [a]

                                   -- Q representa la longitud de la Queue
emptyQ :: Queue a                  -- O(1)
isEmptyQ :: Queue a -> Bool        -- O(1)
enqueue :: a -> Queue a -> Queue a -- O(1)
firstQ :: Queue a -> a             -- O(Q) PARCIAL
dequeue :: Queue a -> Queue a      -- O(Q) PARCIAL

emptyQ = Q []

isEmptyQ (Q xs) = null xs

enqueue x (Q xs) = Q (x:xs)

firstQ (Q xs) = if null xs 
                  then error "La Queue esta vacia"
                  else last xs 

dequeue (Q xs) = Q (init xs)
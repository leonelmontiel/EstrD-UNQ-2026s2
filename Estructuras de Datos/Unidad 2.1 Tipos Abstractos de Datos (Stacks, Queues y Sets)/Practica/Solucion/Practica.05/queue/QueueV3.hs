module QueueV3
    (Queue, emptyQ, isEmptyQ, enqueue, firstQ, dequeue)
  where

{-  INV.REP: Sea (Q fs bs)
        - Si fs se encuentra vacía entonces la Queue está vacía
    OBS: 
        - Los elementos se quitan a traves de fs
        - Los elementos se agregan a traves de bs
-}
data Queue a = Q [a] [a]

                                   -- Q representa la longitud de la Queue
emptyQ :: Queue a                  -- O(1)
isEmptyQ :: Queue a -> Bool        -- O(1)
enqueue :: a -> Queue a -> Queue a -- O(1)
firstQ :: Queue a -> a             -- O(1) PARCIAL
dequeue :: Queue a -> Queue a      -- O(Q) PARCIAL

emptyQ = Q [] []

isEmptyQ (Q fs _) = null fs

enqueue x (Q fs bs) = if null fs
                        then Q [x] []
                        else Q fs (x:bs)

firstQ (Q fs _) = head fs

dequeue (Q fs bs) = let fs' = tail fs
                     in if null fs' then Q (reverse bs) []
                                    else Q fs' bs
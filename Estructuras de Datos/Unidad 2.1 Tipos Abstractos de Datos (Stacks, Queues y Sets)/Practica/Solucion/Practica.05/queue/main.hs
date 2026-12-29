-- import QueueV1
-- import QueueV2
import QueueV3
-- (Queue, emptyQ, isEmptyQ, enqueue, firstQ, dequeue)
-- COSTOS USANDO QueueV1

-- Q representa la cantidad de elementos de la Queue

queue1 :: Queue Int
queue1 = enqueue 1 (enqueue 2 (enqueue 3 emptyQ))

queue2 :: Queue Int
queue2 = enqueue (-2) (enqueue (-1) (enqueue 0 emptyQ))

{-  COSTOS:
     - isEmptyQ: O(1)
     - dequeue: O(1)
     - recursion: * Q
    PEOR CASO: = O(Q)
-}
lengthQ :: Queue a -> Int
lengthQ q = if isEmptyQ q 
              then 0
              else 1 + lengthQ (dequeue q)

{-  COSTOS:
     - isEmptyQ: O(1)
     - firstQ: O(1)
     - dequeue: O(1)
     - recursion: * Q
    PEOR CASO: O(Q)
-}
queueToList :: Queue a -> [a]
queueToList q = if isEmptyQ q 
                  then []
                  else firstQ q : queueToList (dequeue q)

{-  COSTOS:
     - isEmptyQ: O(1)
     - firstQ: O(1)
     - enqueue: O(Q)
     - dequeue: O(1)
     - recursion: * Q
    PEOR CASO: Q * Q = O(Q^2)
-}
unionQ :: Queue a -> Queue a -> Queue a
unionQ q1 q2 = if isEmptyQ q2
                 then q1 
                 else unionQ (enqueue (firstQ q2) q1) (dequeue q2)
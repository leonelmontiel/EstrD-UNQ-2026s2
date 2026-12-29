import PriorityQueueV2
-- (PriorityQueue, emptyPQ, isEmptyPQ, insertPQ, findMinPQ, deleteMinPQ)

-- n representa la cant de elems de la lista
-- Q representa la cant de elems de la Priority Queue

{-  COSTOS:
     - listToHeap: O(Q * n)
     - heapToList O(Q)
    PEOR CASO: O(Q * n) + Q = O(Q * n)
-}
heapSort :: Ord a => [a] -> [a]
heapSort xs = heapToList (listToHeap xs)

{-  COSTOS:
     - emptyPQ: O(1)
     - insertPQ: O(Q)
     - recursion: n veces
    PEOR CASO: O(Q * n)
-}
listToHeap :: Ord a => [a] -> PriorityQueue a
listToHeap []     = emptyPQ
listToHeap (x:xs) = insertPQ x (listToHeap xs) 

{-  COSTOS:
     - isEmptyPQ: O(1)
     - findMinPQ: O(1)
     - deleteMinPQ: O(1)
     - recursion: Q veces
    PEOR CASO: O(Q)
-}
heapToList :: Ord a => PriorityQueue a -> [a]
heapToList pq = if isEmptyPQ pq 
                  then []
                  else findMinPQ pq : heapToList (deleteMinPQ pq) 
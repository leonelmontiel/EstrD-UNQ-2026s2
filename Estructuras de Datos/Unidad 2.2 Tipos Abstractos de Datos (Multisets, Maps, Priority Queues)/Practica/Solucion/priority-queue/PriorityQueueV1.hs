module PriorityQueueV1
    (PriorityQueue, emptyPQ, isEmptyPQ, insertPQ, findMinPQ, deleteMinPQ)
  where

{-  obs:
     - Los elementos están ordenados de menor a mayor
-}
data PriorityQueue a = PQ [a]
                                                             -- Q representa la cant de elems de la Priority Queue
emptyPQ :: PriorityQueue a                                   -- O(1)
isEmptyPQ :: PriorityQueue a -> Bool                         -- O(1)
insertPQ :: Ord a => a -> PriorityQueue a -> PriorityQueue a -- O(Q)
findMinPQ :: Ord a => PriorityQueue a -> a                   -- O(1) PARCIAL
deleteMinPQ :: Ord a => PriorityQueue a -> PriorityQueue a   -- O(1) PARCIAL

emptyPQ = PQ []

isEmptyPQ (PQ xs) = null xs

insertPQ y (PQ xs) = PQ (insert y xs)

insert :: Ord a => a -> [a] -> [a] -- O(n) siendo n la cant de elems de la Lista
insert y []     = [y]
insert y (x:xs) = if y < x then y : x : xs
                           else x : insert y xs

findMinPQ (PQ xs) = head xs

deleteMinPQ (PQ xs) = PQ (tail xs)
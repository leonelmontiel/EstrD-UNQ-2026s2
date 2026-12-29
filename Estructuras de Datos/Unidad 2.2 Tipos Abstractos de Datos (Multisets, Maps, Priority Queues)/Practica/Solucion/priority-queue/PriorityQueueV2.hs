module PriorityQueueV2
    (PriorityQueue, emptyPQ, isEmptyPQ, insertPQ, findMinPQ, deleteMinPQ)
  where

data PriorityQueue a = PQ [a]
                                                             -- Q representa la cant de elems de la Priority Queue
emptyPQ :: PriorityQueue a                                   -- O(1)
isEmptyPQ :: PriorityQueue a -> Bool                         -- O(1)
insertPQ :: Ord a => a -> PriorityQueue a -> PriorityQueue a -- O(1)
findMinPQ :: Ord a => PriorityQueue a -> a                   -- O(Q) PARCIAL
deleteMinPQ :: Ord a => PriorityQueue a -> PriorityQueue a   -- O(Q) PARCIAL

emptyPQ = PQ []

isEmptyPQ (PQ xs) = null xs

insertPQ x (PQ xs) = PQ (x:xs)

findMinPQ (PQ xs) = minimum xs

deleteMinPQ (PQ xs) = PQ (deleteMin (minimum xs) xs)

deleteMin :: Ord a => a -> [a] -> [a] -- O(n)
deleteMin x []     = []
deleteMin x (y:ys) = if x == y
                        then ys
                        else y : deleteMin x ys
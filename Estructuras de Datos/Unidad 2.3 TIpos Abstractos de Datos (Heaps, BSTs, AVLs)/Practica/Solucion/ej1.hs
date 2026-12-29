-- n representa la cantidad de elementos de la lista
-- Q representa la longitud de la cola

{-  COSTOS:
     - pqToList O(n log n)
     - addAll O(n log n)
    COSTO FINAL: O(n log n + n log n) = O(n log n)
-}
heapSort :: Ord a => [a] -> [a] 
heapSort xs = pqToList (addAll xs)

{-  COSTOS: 
     - isEmptyPQ O(1)
     - findMinPQ O(1)
     - deleteMinPQ O(log Q)
     - pqToList * n 
    COSTO FINAL: (log Q * n) = O(n log Q) = O(n log n)
    JUSTIFICACION: Q comienza en n y decrece hasta 0, por lo tanto Q = n
-}
pqToList :: Ord a => PriorityQueue a -> [a]
pqToList pq = if isEmptyPQ pq
                then []
                else findMinPQ pq : pqToList (deleteMinPQ pq)

{-  COSTOS:
     - emptyPQ O(1)
     - insertPQ O(log Q)
     - addAll * n
    COSTO FINAL: (log Q * n) = O(n log Q) = O(n log n)
    JUSTIFICACION: Q crece de 0 hasta n, por lo tanto Q = n
-}
addAll :: Ord a => [a] -> PriorityQueue a 
addAll []     = emptyPQ
addAll (x:xs) = insertPQ x (addAll xs)
import PriorityQueue

{- Ejercicio 2
Implementar la funci n heapSort :: Ord a => [a]-> [a], que dada una lista la ordena de menor a mayor utilizando una Priority Queue como estructura auxiliar. CuÆl es su costo?
OBSERVACI N: el nombre heapSort se debe a una implementaci n particular de las Priority Queues basada en una estructura concreta llamada Heap, que serÆ trabajada en la siguiente prÆctica.-}

heapSort :: Ord a => [a]-> [a]
{- dada una lista la ordena de menor a mayor utilizando una Priority Queue como estructura auxiliar. -}
heapSort xs = pqToList (listToPQ xs)
{- siendo n la cantidad de elementos de la lista,
pqToList y listToPQ -> O(n)
Se realizan esas dos operaciones sencuencialmente, así que su costo es O(n) + O(n) => O(n) -}

listToPQ :: Ord a => [a] -> PriorityQueue a
listToPQ [] = emptyPQ
listToPQ (x:xs) = insertPQ x (listToPQ xs)
{- siendo n la cantidad de elementos de la lista,
emptyPQ, insertPQ -> O(1)
se recorren los n elementos de la lista para insertar cada uno en una PQ.
Esto tiene un costo LINEAL. -}

pqToList :: Ord a => PriorityQueue a -> [a]
pqToList pq = 
    if isEmptyPQ pq
    then []
    else (findMinPQ pq) : pqToList (deleteMinPQ pq)
{- siendo n el tamaño de la priority queue,
isEmptyPQ, findMinPQ, deleteMinPQ, (:), [] -> O(1) 
Se recorren los n elementos de la PQ para transformarla en una lista. Su costo es (O(1) + O(1) + O(1)  O(1)) * O(n) -> O(1) * O(n) => O(n)-}
{- 1. Priority Queue (cola de prioridad)
Ejercicio 1
La siguiente interfaz representa colas de prioridad, llamadas priority queue, en inglés. La misma posee operaciones para insertar elementos, y obtener y borrar el mínimo elemento de la estructura.
Implementarla usando listas, e indicando el costo de cada operación. -}

module PriorityQueue (PriorityQueue, emptyPQ, isEmptyPQ, insertPQ, findMinPQ, deleteMinPQ) where
data PriorityQueue a = PQ [a] deriving Show

pq0 = emptyPQ
pq1 = insertPQ 3 pq0
pq2 = insertPQ 1 pq1
pq3 = insertPQ 5 pq2

emptyPQ :: PriorityQueue a
-- Proposito: devuelve una priority queue vacía.
emptyPQ = PQ []
{- solo se retorna una lista vacía, su costo es O(1) -}

isEmptyPQ :: PriorityQueue a-> Bool
-- Proposito: indica si la priority queue está vacía.
isEmptyPQ (PQ xs) = null xs
{- siendo n la cantidad de elementos de la lista,
null -> O(1)
se verifica si la lista está vacía, su costo es O(1) -}

insertPQ :: Ord a => a-> PriorityQueue a-> PriorityQueue a
-- Proposito: inserta un elemento en la priority queue.
insertPQ x (PQ xs) =  PQ (listaConPrioridad x xs)
{- siendo n el tamaño de la PQ, se delega el reordenamiento de la lista de menor a mayor a listaConPropridad que tiene un costo LINEAL. -}

listaConPrioridad :: Ord a => a -> [a] -> [a]
listaConPrioridad x [] = [x]
listaConPrioridad x (y:ys) = 
    if x < y
    then x : (y:ys)
    else y : listaConPrioridad x ys
{- siendo n la cantidad de elementos de la lista,
(<), (:) -> O(1) 
en el peor caso se recorren los n elementos para colocar el elemento deseado en la prioridad correcta de menor a mayor. Esto tiene un costo O(n). -}

-- insertPQ :: Ord a => a-> PriorityQueue a-> PriorityQueue a
-- insertPQ x (PQ xs) = PQ (x:xs)
{- siendo n la cantidad de elementos de la lista,
(:) -> O(1)
se inserta un elemento al principio de la lista y se devuelve la cola de prioridad, su costo es O(1) -}

findMinPQ :: Ord a => PriorityQueue a-> a
{- Propósito: devuelve el elemento más prioriotario (el mínimo) de la priority queue.
Precondición: parcial en caso de priority queue vacía. -}
findMinPQ (PQ []) = error "la cola no puede ser vacía"
findMinPQ (PQ xs) = head xs
-- como la PQ ya está ordeanada de menor a mayor, solo debe retornar el primer elemento, siendo su costo O(1)

-- findMinPQ :: Ord a => PriorityQueue a-> a
{- findMinPQ (PQ []) = error "la cola no puede ser vacía"
findMinPQ (PQ xs) = minimum xs -}
{- siendo n la cantidad de elementos de la lista,
minimum -> O(n)
en el peor caso recorre los n elementos hasta encontrar el elemento más chico. Por ende su costo es O(n). -}

deleteMinPQ :: Ord a => PriorityQueue a-> PriorityQueue a
{- Propósito: devuelve una priority queue sin el elemento mÆs prioritario (el mínimo).
Precondición: parcial en caso de priority queue vacía. -}
deleteMinPQ (PQ []) = error "la cola no puede ser vacía"
deleteMinPQ (PQ xs) = PQ (tail xs)
-- como la PQ ya está ordeanada de menor a mayor, solo debe retornar la cola sin el primer elemento, siendo su costo O(1)

{- deleteMinPQ :: Ord a => PriorityQueue a-> PriorityQueue a
deleteMinPQ (PQ []) = error "la cola no puede ser vacía"
deleteMinPQ (PQ xs) = PQ (deleteMin xs (minimum xs)) -}
{- siendo n la cantidad de elementos de la pq,
deleteMin y minimun -> O(n)
al mismo tiempo se realizan las dos operaciones lineales, por ende su costo es O(n) + O(n) => O(n) -}

deleteMin :: Ord a => [a] -> a -> [a]
deleteMin [] _ = []
deleteMin (x:xs) e = 
    if x == e
    then xs
    else x : deleteMin xs e
{- siendo n la cantidad de elementos de la lista,
(:), (==), [] -> O(1)
dado el elemento mínimo, en el peor caso, se recorre los n elementos hasta encontrarlo y quitarlo de la lista, o devuelve lista vacía si no está.
Su costo es (O(1) + O(1)) * O(n) => O(n) -}

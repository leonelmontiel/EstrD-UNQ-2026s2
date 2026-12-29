{- Modelo de parcial: TADs clásicos.
   Las explicaciones de invariantes y costos están en "Modelo parcial TADs.md".
-}

-- Stack: la cabeza de la lista representa el tope.
data Stack a = S [a] deriving (Show, Eq)

emptyS :: Stack a
emptyS = S []

isEmptyS :: Stack a -> Bool
isEmptyS (S xs) = null xs

push :: a -> Stack a -> Stack a
push x (S xs) = S (x:xs)

top :: Stack a -> a
top (S []) = error "top: Stack vacío"
top (S (x:_)) = x

pop :: Stack a -> Stack a
pop (S []) = error "pop: Stack vacío"
pop (S (_:xs)) = S xs

-- Queue: los elementos se quitan de frente y se agregan en atras (invertido).
-- Invariante: frente vacio implica atras vacio.
data Queue a = Q [a] [a] deriving (Show, Eq)

emptyQ :: Queue a
emptyQ = Q [] []

isEmptyQ :: Queue a -> Bool
isEmptyQ (Q frente _) = null frente

enqueue :: a -> Queue a -> Queue a
enqueue x (Q [] _) = Q [x] []
enqueue x (Q frente atras) = Q frente (x:atras)

firstQ :: Queue a -> a
firstQ (Q [] _) = error "firstQ: Queue vacia"
firstQ (Q (x:_) _) = x

dequeue :: Queue a -> Queue a
dequeue (Q [] _) = error "dequeue: Queue vacia"
dequeue (Q [_] atras) = Q (reverse atras) []
dequeue (Q (_:frente) atras) = Q frente atras
{- Siendo Q la cantidad de elementos:
- Cuando queda algún elemento en frente, dequeue cuesta O(1).
- Cuando frente queda vacía, reverse recorre atras y cuesta O(Q).
Cada elemento pasa una sola vez de atras a frente, por lo que dequeue cuesta
O(1) amortizado. -}

-- Set: la lista no contiene elementos repetidos.
data Set a = Set [a] deriving (Show, Eq)

emptySet :: Set a
emptySet = Set []

belongsS :: Eq a => a -> Set a -> Bool
belongsS x (Set xs) = elem x xs
{- Siendo S la cantidad de elementos del Set:
- elem puede recorrer la lista completa -> O(S). -}

addS :: Eq a => a -> Set a -> Set a
addS x (Set xs) =
    if elem x xs
        then Set xs
        else Set (x:xs)
{- elem recorre hasta S elementos y (:) cuesta O(1) -> O(S). -}

removeS :: Eq a => a -> Set a -> Set a
removeS x (Set xs) = Set (removeFromList x xs)

removeFromList :: Eq a => a -> [a] -> [a]
removeFromList _ [] = []
removeFromList x (y:ys) =
    if x == y
        then ys
        else y : removeFromList x ys

unionS :: Eq a => Set a -> Set a -> Set a
unionS (Set xs) set = addAllToSet xs set

addAllToSet :: Eq a => [a] -> Set a -> Set a
addAllToSet [] set = set
addAllToSet (x:xs) set =
    addAllToSet xs (addS x set)
{- Siendo S y T los tamaños de los Sets:
- Se insertan los T elementos de una lista en un Set cuyo tamaño crece desde S.
- Cada addS puede recorrer hasta S+T elementos.
Peor caso: O(T * (S + T)). -}

differenceS :: Eq a => Set a -> Set a -> Set a
differenceS (Set xs) set = Set (keepNotIn xs set)

keepNotIn :: Eq a => [a] -> Set a -> [a]
keepNotIn [] _ = []
keepNotIn (x:xs) (Set ys) =
    if elem x ys
        then keepNotIn xs (Set ys)
        else x : keepNotIn xs (Set ys)

-- Map: no hay claves repetidas.
data Map k v = M [(k, v)] deriving (Show, Eq)

emptyM :: Map k v
emptyM = M []

assocM :: Eq k => k -> v -> Map k v -> Map k v
assocM key value (M asociaciones) =
    M (associate key value asociaciones)

associate :: Eq k => k -> v -> [(k, v)] -> [(k, v)]
associate key value [] = [(key, value)]
associate key value ((keyActual, valueActual):resto) =
    if key == keyActual
        then (keyActual, value):resto
        else (keyActual, valueActual) : associate key value resto
{- Se recorren hasta K asociaciones para hallar la clave o llegar al final.
assocM cuesta O(K), y conserva una sola asociación por clave. -}

lookupM :: Eq k => k -> Map k v -> Maybe v
lookupM key (M asociaciones) = lookupIn key asociaciones

lookupIn :: Eq k => k -> [(k, v)] -> Maybe v
lookupIn _ [] = Nothing
lookupIn key ((keyActual, value):resto) =
    if key == keyActual
        then Just value
        else lookupIn key resto
{- lookupM puede recorrer las K asociaciones -> O(K). -}

deleteM :: Eq k => k -> Map k v -> Map k v
deleteM key (M asociaciones) = M (deleteKey key asociaciones)

deleteKey :: Eq k => k -> [(k, v)] -> [(k, v)]
deleteKey _ [] = []
deleteKey key ((keyActual, value):resto) =
    if key == keyActual
        then resto
        else (keyActual, value) : deleteKey key resto

keysM :: Map k v -> [k]
keysM (M asociaciones) = keysFrom asociaciones

keysFrom :: [(k, v)] -> [k]
keysFrom [] = []
keysFrom ((key, _):resto) = key : keysFrom resto

-- MultiSet: el Map guarda únicamente elementos con cantidad positiva.
data MultiSet a = MS (Map a Int) deriving (Show, Eq)

emptyMS :: MultiSet a
emptyMS = MS emptyM

addMS :: Eq a => a -> MultiSet a -> MultiSet a
addMS x (MS m) =
    case lookupM x m of
        Nothing -> MS (assocM x 1 m)
        Just n -> MS (assocM x (n + 1) m)
{- lookupM y assocM cuestan O(M) cada una -> O(M). -}

occurrencesMS :: Eq a => a -> MultiSet a -> Int
occurrencesMS x (MS m) =
    case lookupM x m of
        Nothing -> 0
        Just n -> n
{- lookupM recorre hasta M claves -> O(M). -}

multiSetToList :: MultiSet a -> [(a, Int)]
multiSetToList (MS (M asociaciones)) = asociaciones

unionMS :: Eq a => MultiSet a -> MultiSet a -> MultiSet a
unionMS (MS (M as)) (MS m) = MS (sumCounts as m)

sumCounts :: Eq a => [(a, Int)] -> Map a Int -> Map a Int
sumCounts [] m = m
sumCounts ((x, n):xs) m =
    let cantidadNueva =
            case lookupM x m of
                Nothing -> n
                Just cantidad -> n + cantidad
    in sumCounts xs (assocM x cantidadNueva m)
{- Para cada clave de la primera lista se hace lookupM y assocM.
Si M1 y M2 son las cantidades de claves distintas de los Maps de entrada,
el peor caso es O(M1 * (M1 + M2)). -}

intersectionMS :: Eq a => MultiSet a -> MultiSet a -> MultiSet a
intersectionMS (MS (M as)) (MS m) = MS (intersectCounts as m)

intersectCounts :: Eq a => [(a, Int)] -> Map a Int -> Map a Int
intersectCounts [] _ = emptyM
intersectCounts ((x, n):xs) m =
    case lookupM x m of
        Nothing -> intersectCounts xs m
        Just cantidad ->
            assocM x (min n cantidad) (intersectCounts xs m)
{- Por cada clave de la primera lista, lookupM puede recorrer M2 claves.
Las asociaciones del resultado también recorren la lista resultante.
El peor caso es O(M1 * (M1 + M2)). -}

-- Min-heap leftist.
data Heap a
    = EmptyH
    | NodeH Int a (Heap a) (Heap a)
    deriving (Show, Eq)

-- El rango guardado es 1 + rango del hijo derecho.
rankH :: Heap a -> Int
rankH EmptyH = 0
rankH (NodeH rank _ _ _) = rank

emptyH :: Heap a
emptyH = EmptyH

makeNodeH :: a -> Heap a -> Heap a -> Heap a
makeNodeH x izq der =
    -- El hijo de mayor rango queda a la izquierda; el rango se calcula con el derecho.
    if rankH izq >= rankH der
        then NodeH (1 + rankH der) x izq der
        else NodeH (1 + rankH izq) x der izq

mergeH :: Ord a => Heap a -> Heap a -> Heap a
mergeH heap1 heap2 =
    case (heap1, heap2) of
        (EmptyH, heap) -> heap
        (heap, EmptyH) -> heap
        (NodeH _ x izq1 der1, NodeH _ y izq2 der2) ->
            if x <= y
                then makeNodeH x izq1 (mergeH der1 heap2)
                else makeNodeH y izq2 (mergeH heap1 der2)
{- En un heap leftist, el camino derecho tiene longitud O(log H).
mergeH recorre parte de esos caminos y cuesta O(log H). -}

insertH :: Ord a => a -> Heap a -> Heap a
insertH x heap = mergeH (NodeH 1 x EmptyH EmptyH) heap
{- insertH hace un merge con un heap de un elemento -> O(log H). -}

findMinH :: Heap a -> a
findMinH EmptyH = error "findMinH: Heap vacio"
findMinH (NodeH _ x _ _) = x
{- El mínimo está en la raíz -> O(1). -}

deleteMinH :: Ord a => Heap a -> Heap a
deleteMinH EmptyH = error "deleteMinH: Heap vacio"
deleteMinH (NodeH _ _ izq der) = mergeH izq der
{- Se hace un merge de los hijos -> O(log H). -}

-- La Priority Queue es el TAD; Heap es su representación en este ejercicio.
newtype PriorityQueue a = PQ (Heap a) deriving (Show, Eq)

emptyPQ :: PriorityQueue a
emptyPQ = PQ emptyH

isEmptyPQ :: PriorityQueue a -> Bool
isEmptyPQ (PQ heap) =
    case heap of
        EmptyH -> True
        _ -> False

insertPQ :: Ord a => a -> PriorityQueue a -> PriorityQueue a
insertPQ x (PQ heap) = PQ (insertH x heap)

findMinPQ :: PriorityQueue a -> a
findMinPQ (PQ heap) = findMinH heap

deleteMinPQ :: Ord a => PriorityQueue a -> PriorityQueue a
deleteMinPQ (PQ heap) = PQ (deleteMinH heap)

pqToList :: Ord a => PriorityQueue a -> [a]
pqToList pq =
    if isEmptyPQ pq
        then []
        else findMinPQ pq : pqToList (deleteMinPQ pq)
{- Se borra un elemento en cada llamada. Si hay H elementos, el costo es
O(log H + log (H-1) + ... + log 1) = O(H log H). -}

-- Chequeos sencillos para ejecutar con runghc Modelo-TADs.hs.
main :: IO ()
main =
    if and
        [ top (push 3 (push 2 emptyS)) == 3
        , firstQ (dequeue (enqueue 2 (enqueue 1 emptyQ))) == 2
        , belongsS 2 (addS 2 (addS 1 emptySet))
        , lookupM "a" (assocM "a" 4 emptyM) == Just 4
        , occurrencesMS 2 (addMS 2 (addMS 2 emptyMS)) == 2
        , occurrencesMS 1
            (unionMS (addMS 1 emptyMS) (addMS 1 (addMS 2 emptyMS))) == 2
        , occurrencesMS 2
            (unionMS (addMS 1 emptyMS) (addMS 1 (addMS 2 emptyMS))) == 1
        , pqToList (foldr insertPQ emptyPQ [7, 3, 9, 1, 5]) == [1, 3, 5, 7, 9]
        ]
        then putStrLn "Pruebas basicas: OK"
        else error "Fallo una prueba del modelo"

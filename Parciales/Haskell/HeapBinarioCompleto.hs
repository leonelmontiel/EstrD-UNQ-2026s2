{- Heap binario completo implementado con un arbol persistente.
   Cada nodo guarda el tamaño de su subarbol para encontrar el siguiente lugar
   disponible sin recorrer todos los elementos.
-}

data BinaryHeap a
    = EmptyBH
    | NodeBH a Int (BinaryHeap a) (BinaryHeap a)
    deriving (Show, Eq)
    -- valor, cantidad de nodos, hijo izquierdo, hijo derecho

sizeBH :: BinaryHeap a -> Int
sizeBH EmptyBH = 0
sizeBH (NodeBH _ n _ _) = n

isEmptyBH :: BinaryHeap a -> Bool
isEmptyBH EmptyBH = True
isEmptyBH _ = False

-- Devuelve el camino desde la raiz hasta la posicion n, contando la raiz
-- como posicion 1. False indica izquierda y True indica derecha.
pathTo :: Int -> [Bool]
pathTo n =
    if n > 0
        then pathFrom n []
        else error "pathTo: la posicion debe ser positiva"

pathFrom :: Int -> [Bool] -> [Bool]
pathFrom 1 path = path
pathFrom n path =
    pathFrom (div n 2) ((mod n 2 == 1):path)

insertBH :: Ord a => a -> BinaryHeap a -> BinaryHeap a
insertBH x EmptyBH = NodeBH x 1 EmptyBH EmptyBH
insertBH x heap =
    insertAtPath (pathTo (sizeBH heap + 1)) x heap

-- Inserta en la posicion vacia y hace subir el valor si tiene mayor prioridad.
insertAtPath :: Ord a => [Bool] -> a -> BinaryHeap a -> BinaryHeap a
insertAtPath [] x EmptyBH = NodeBH x 1 EmptyBH EmptyBH
insertAtPath [] _ _ = error "insertAtPath: la posicion ya esta ocupada"
insertAtPath (False:resto) x (NodeBH y n izq der) =
    let izqNuevo = insertAtPath resto x izq
    in case izqNuevo of
        EmptyBH -> error "insertAtPath: no se pudo insertar a la izquierda"
        NodeBH z nIzq izqIzq izqDer ->
            if z < y
                then NodeBH z (n + 1) (NodeBH y nIzq izqIzq izqDer) der
                else NodeBH y (n + 1) izqNuevo der
insertAtPath (True:resto) x (NodeBH y n izq der) =
    let derNuevo = insertAtPath resto x der
    in case derNuevo of
        EmptyBH -> error "insertAtPath: no se pudo insertar a la derecha"
        NodeBH z nDer derIzq derDer ->
            if z < y
                then NodeBH z (n + 1) izq (NodeBH y nDer derIzq derDer)
                else NodeBH y (n + 1) izq derNuevo
insertAtPath _ _ EmptyBH =
    error "insertAtPath: camino invalido"

findMinBH :: BinaryHeap a -> a
findMinBH EmptyBH = error "findMinBH: Heap vacio"
findMinBH (NodeBH x _ _ _) = x

deleteMinBH :: Ord a => BinaryHeap a -> BinaryHeap a
deleteMinBH EmptyBH = error "deleteMinBH: Heap vacio"
deleteMinBH (NodeBH _ 1 EmptyBH EmptyBH) = EmptyBH
deleteMinBH heap =
    let ultimaPosicion = sizeBH heap
        (ultimo, heapSinUltimo) =
            removeAtPath (pathTo ultimaPosicion) heap
    in replaceRootBH ultimo heapSinUltimo

-- Quita el nodo de la posicion indicada. Se usa para extraer la ultima hoja.
removeAtPath :: [Bool] -> BinaryHeap a -> (a, BinaryHeap a)
removeAtPath [] (NodeBH x _ EmptyBH EmptyBH) = (x, EmptyBH)
removeAtPath [] EmptyBH =
    error "removeAtPath: el Heap esta vacio"
removeAtPath [] _ =
    error "removeAtPath: la posicion no es una hoja"
removeAtPath (False:resto) (NodeBH x n izq der) =
    let (quitado, izqNuevo) = removeAtPath resto izq
    in (quitado, NodeBH x (n - 1) izqNuevo der)
removeAtPath (True:resto) (NodeBH x n izq der) =
    let (quitado, derNuevo) = removeAtPath resto der
    in (quitado, NodeBH x (n - 1) izq derNuevo)
removeAtPath _ EmptyBH =
    error "removeAtPath: camino invalido"

replaceRootBH :: Ord a => a -> BinaryHeap a -> BinaryHeap a
replaceRootBH _ EmptyBH =
    error "replaceRootBH: no se puede reemplazar una raiz vacia"
replaceRootBH x (NodeBH _ n izq der) =
    siftDownBH (NodeBH x n izq der)

-- Repara el orden de Heap bajando la raiz hasta su posicion correcta.
siftDownBH :: Ord a => BinaryHeap a -> BinaryHeap a
siftDownBH EmptyBH = EmptyBH
siftDownBH (NodeBH x n izq der) =
    case (izq, der) of
        (EmptyBH, EmptyBH) -> NodeBH x n EmptyBH EmptyBH
        (NodeBH y nIzq izqIzq izqDer, EmptyBH) ->
            if y < x
                then NodeBH y n (siftDownBH (NodeBH x nIzq izqIzq izqDer)) EmptyBH
                else NodeBH x n izq der
        (NodeBH y nIzq izqIzq izqDer, NodeBH z nDer derIzq derDer) ->
            if y <= z
                then
                    if y < x
                        then NodeBH y n
                            (siftDownBH (NodeBH x nIzq izqIzq izqDer))
                            der
                        else NodeBH x n izq der
                else
                    if z < x
                        then NodeBH z n izq
                            (siftDownBH (NodeBH x nDer derIzq derDer))
                        else NodeBH x n izq der
        (EmptyBH, NodeBH _ _ _ _) ->
            error "siftDownBH: la forma no es un arbol completo"

heapToListBH :: Ord a => BinaryHeap a -> [a]
heapToListBH heap =
    if isEmptyBH heap
        then []
        else findMinBH heap : heapToListBH (deleteMinBH heap)

fromListBH :: Ord a => [a] -> BinaryHeap a
fromListBH xs = addAllBH xs EmptyBH

addAllBH :: Ord a => [a] -> BinaryHeap a -> BinaryHeap a
addAllBH [] heap = heap
addAllBH (x:xs) heap = addAllBH xs (insertBH x heap)

-- Valida tamaño, forma completa y orden de min-heap.
isValidBH :: Ord a => BinaryHeap a -> Bool
isValidBH heap = validateAt 1 (sizeBH heap) heap

isValidUntilEmptyBH :: Ord a => BinaryHeap a -> Bool
isValidUntilEmptyBH EmptyBH = True
isValidUntilEmptyBH heap =
    isValidBH heap && isValidUntilEmptyBH (deleteMinBH heap)

validateAt :: Ord a => Int -> Int -> BinaryHeap a -> Bool
validateAt posicion total EmptyBH = posicion > total
validateAt posicion total (NodeBH x n izq der) =
    posicion <= total
        && n == 1 + sizeBH izq + sizeBH der
        && rootIsAtLeast x izq
        && rootIsAtLeast x der
        && validateAt (2 * posicion) total izq
        && validateAt (2 * posicion + 1) total der

rootIsAtLeast :: Ord a => a -> BinaryHeap a -> Bool
rootIsAtLeast _ EmptyBH = True
rootIsAtLeast x (NodeBH y _ _ _) = x <= y

main :: IO ()
main =
    let heap = fromListBH [7, 3, 9, 1, 5]
        heapConRepetidos = fromListBH [4, 1, 4, 0]
        heapGrande = fromListBH [1..100]
    in if and
        [ heapToListBH heap == [1, 3, 5, 7, 9]
        , heapToListBH (deleteMinBH heap) == [3, 5, 7, 9]
        , heapToListBH heapConRepetidos == [0, 1, 4, 4]
        , isValidBH heap
        , isValidBH (deleteMinBH heap)
        , isValidBH heapConRepetidos
        , isValidBH heapGrande
        , heapToListBH heapGrande == [1..100]
        , isValidUntilEmptyBH heapGrande
        ]
        then putStrLn "Pruebas del heap binario completo: OK"
        else error "Fallo una prueba del heap binario completo"

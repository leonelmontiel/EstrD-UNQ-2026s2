{- Un árbol BST almacena elementos sin repetir. Para cada nodo, todos los elementos del subárbol izquierdo son menores que el elemento del nodo, y todos los del subárbol derecho son mayores. -}

data BST a = EmptyB | NodeB a (BST a) (BST a) deriving (Show, Eq)

{- Un AVL es un BST que además mantiene balanceada la altura y guarda en cada nodo su altura (altura del árbol vacío: 0; altura de una hoja: 1). -}

data AVL a = EmptyA | NodeA a Int (AVL a) (AVL a) deriving (Show, Eq)

toListBST :: BST a -> [a]
-- devuelve los elementos en orden creciente.
toListBST EmptyB = []
toListBST (NodeB x bsti bstd) =
    toListBST bsti ++ (x : toListBST bstd)
{- Siendo n la cantidad de nodos del árbol BST:
- [] y (:) -> O(1)
- (++) -> O(n_i), siendo n_i la cantidad de nodos del subárbol izquierdo,
  porque recorre la lista que se genera para ese subárbol.
La función se llama recursivamente para ambos subárboles. En el peor caso,
el árbol está cargado hacia la izquierda:
T(n) = T(n-1) + O(n) => O(n^2). -}

esBST     :: Ord a => BST a -> Bool
-- verifica la propiedad de búsqueda en todo el árbol. No alcanza con comparar cada nodo únicamente con sus hijos.
esBST EmptyB = True
esBST (NodeB x bsti bstd) = 
    izqMasChicosQue x bsti && derMasGrandesQue x bstd && esBST bsti && esBST bstd
{- Siendo n la cantidad de nodos del árbol BST:
- izqMasChicosQue y derMasGrandesQue recorren los subárboles -> O(n)
- (&&) y las comparaciones -> O(1)
Además, esBST se llama recursivamente para ambos subárboles.
En el peor caso, el árbol está cargado hacia un lado:
T(n) = T(n-1) + O(n) => O(n^2). -}

izqMasChicosQue :: Ord a => a -> BST a -> Bool
izqMasChicosQue _ EmptyB = True
izqMasChicosQue x (NodeB y bsti bstd) =
    y < x && izqMasChicosQue x bsti && izqMasChicosQue x bstd
{- Siendo n la cantidad de nodos del árbol recibido:
- (<) y (&&) -> O(1)
Se hace recursión sobre ambos subárboles para comparar cada nodo con el valor
dado por parámetro. Se visita cada nodo una vez:
T(n) = T(n_i) + T(n_d) + O(1) => O(n). -}

derMasGrandesQue :: Ord a => a -> BST a -> Bool
derMasGrandesQue _ EmptyB = True
derMasGrandesQue x (NodeB y bsti bstd) =
    y > x && derMasGrandesQue x bsti && derMasGrandesQue x bstd
{- Siendo n la cantidad de nodos del árbol recibido:
- (>) y (&&) -> O(1)
Se hace recursión sobre ambos subárboles para comparar cada nodo con el valor
dado por parámetro. Se visita cada nodo una vez:
T(n) = T(n_i) + T(n_d) + O(1) => O(n). -}

esAVL     :: Ord a => AVL a -> Bool
-- verifica la propiedad BST, el balance AVL y que cada altura guardada sea correcta.
esAVL arbol = fst (esAVLConAltura Nothing Nothing arbol)

esAVLConAltura :: Ord a => Maybe a -> Maybe a -> AVL a -> (Bool, Int)
esAVLConAltura _ _ EmptyA = (True, 0)
esAVLConAltura limiteInferior limiteSuperior (NodeA x alturaGuardada avli avld) =
    let (izqEsAVL, alturaIzq) =
            esAVLConAltura limiteInferior (Just x) avli
        (derEsAVL, alturaDer) =
            esAVLConAltura (Just x) limiteSuperior avld
        cumpleLimiteInferior =
            case limiteInferior of
                Nothing -> True
                Just minimo -> minimo < x
        cumpleLimiteSuperior =
            case limiteSuperior of
                Nothing -> True
                Just maximo -> x < maximo
        alturaCalculada = 1 + max alturaIzq alturaDer
        balanceado = abs (alturaIzq - alturaDer) <= 1
        alturaCorrecta = alturaGuardada == alturaCalculada
    in (izqEsAVL && derEsAVL
        && cumpleLimiteInferior && cumpleLimiteSuperior
        && balanceado && alturaCorrecta,
        alturaCalculada)
{- Siendo n la cantidad de nodos del árbol AVL:
- esAVLConAltura recorre cada nodo una sola vez -> O(n)
- las comparaciones, max, abs y las operaciones con tuplas -> O(1)
Se recorren todos los nodos para verificar el orden BST, el balance y las alturas guardadas. Su costo es: O(n) * O(1) => O(n). -}

belongsBST :: Ord a => a -> BST a -> Bool
belongsBST _ EmptyB = False
belongsBST x (NodeB y bsti bstd) =
    if x == y
        then True
        else if x < y
            then belongsBST x bsti
            else belongsBST x bstd
{- Siendo n la cantidad de nodos del árbol BST:
- (<) y (==) -> O(1)
En cada llamada se continúa por una sola rama del árbol. En el peor caso, el BST está cargado hacia un lado:
T(n) = T(n-1) + O(1) => O(n).
Si el árbol está balanceado, su altura es O(log n) y ese es el costo. -}

insertBST :: Ord a => a -> BST a -> BST a
insertBST x EmptyB = NodeB x EmptyB EmptyB
insertBST x (NodeB y bsti bstd) =
    if x == y
        then NodeB y bsti bstd
        else if x < y
            then NodeB y (insertBST x bsti) bstd
            else NodeB y bsti (insertBST x bstd)
{- Siendo n la cantidad de nodos del árbol BST:
- (<) y (==) -> O(1)
En cada llamada se continúa por una sola rama del árbol. En el peor caso, el BST está cargado hacia un lado:
T(n) = T(n-1) + O(1) => O(n).
Si el árbol está balanceado, su altura es O(log n) y ese es el costo. -}

deleteBST :: Ord a => a -> BST a -> BST a
deleteBST _ EmptyB = EmptyB
deleteBST x (NodeB y bsti bstd) =
    if x < y
        then NodeB y (deleteBST x bsti) bstd
        else if x > y
            then NodeB y bsti (deleteBST x bstd)
            else unirBST bsti bstd

unirBST :: BST a -> BST a -> BST a
unirBST EmptyB bstd = bstd
unirBST bsti EmptyB = bsti
unirBST bsti bstd =
    let (minimo, bstdSinMinimo) = splitMinBST bstd
    in NodeB minimo bsti bstdSinMinimo

splitMinBST :: BST a -> (a, BST a)
splitMinBST (NodeB x EmptyB bstd) = (x, bstd)
splitMinBST (NodeB x bsti bstd) =
    let (minimo, bstiSinMinimo) = splitMinBST bsti
    in (minimo, NodeB x bstiSinMinimo bstd)
splitMinBST EmptyB = error "splitMinBST: el árbol está vacío"
{- belongsBST, insertBST, deleteBST y splitMinBST recorren como máximo un camino del árbol. En el peor caso, ese camino tiene n nodos: O(n).
Si el BST está balanceado, su altura es O(log n) y ese es el costo.
unirBST usa splitMinBST una sola vez, por lo que tiene el mismo costo. -}

{- En deleteBST:
- Si el nodo no tiene hijos, unirBST devuelve EmptyB.
- Si tiene un solo hijo, unirBST devuelve ese subárbol.
- Si tiene dos hijos, se reemplaza el nodo por el mínimo del subárbol derecho.
Así se mantiene el orden BST. -}

belongsAVL :: Ord a => a -> AVL a -> Bool
belongsAVL _ EmptyA = False
belongsAVL x (NodeA y _ avli avld) =
    if x == y
        then True
        else if x < y
            then belongsAVL x avli
            else belongsAVL x avld

alturaAVL :: AVL a -> Int
alturaAVL EmptyA = 0
alturaAVL (NodeA _ altura _ _) = altura

crearNodoAVL :: a -> AVL a -> AVL a -> AVL a
crearNodoAVL x avli avld =
    NodeA x (1 + max (alturaAVL avli) (alturaAVL avld)) avli avld

factorBalance :: AVL a -> Int
factorBalance EmptyA = 0
factorBalance (NodeA _ _ avli avld) =
    alturaAVL avli - alturaAVL avld

rotarDerecha :: AVL a -> AVL a
rotarDerecha (NodeA x _ (NodeA y _ a b) c) =
    crearNodoAVL y a (crearNodoAVL x b c)
rotarDerecha arbol = arbol

rotarIzquierda :: AVL a -> AVL a
rotarIzquierda (NodeA x _ a (NodeA y _ b c)) =
    crearNodoAVL y (crearNodoAVL x a b) c
rotarIzquierda arbol = arbol

rebalancear :: AVL a -> AVL a
rebalancear EmptyA = EmptyA
rebalancear (NodeA x _ avli avld) =
    let nodo = crearNodoAVL x avli avld
        factor = factorBalance nodo
    in if factor > 1
        then
            if factorBalance avli >= 0
                then rotarDerecha nodo
                else rotarDerecha (crearNodoAVL x (rotarIzquierda avli) avld)
        else if factor < -1
            then
                if factorBalance avld <= 0
                    then rotarIzquierda nodo
                    else rotarIzquierda (crearNodoAVL x avli (rotarDerecha avld))
            else nodo
{- alturaAVL, crearNodoAVL, factorBalance y cada rotación -> O(1).
rebalancear elige y realiza como máximo dos rotaciones -> O(1). -}

insertAVL :: Ord a => a -> AVL a -> AVL a
insertAVL x EmptyA = crearNodoAVL x EmptyA EmptyA
insertAVL x (NodeA y altura avli avld) =
    if x == y
        then NodeA y altura avli avld
        else if x < y
            then rebalancear (crearNodoAVL y (insertAVL x avli) avld)
            else rebalancear (crearNodoAVL y avli (insertAVL x avld))

splitMinAVL :: AVL a -> (a, AVL a)
splitMinAVL (NodeA x _ EmptyA avld) = (x, avld)
splitMinAVL (NodeA x _ avli avld) =
    let (minimo, avliSinMinimo) = splitMinAVL avli
    in (minimo, rebalancear (crearNodoAVL x avliSinMinimo avld))
splitMinAVL EmptyA = error "splitMinAVL: el árbol está vacío"

deleteAVL :: Ord a => a -> AVL a -> AVL a
deleteAVL _ EmptyA = EmptyA
deleteAVL x (NodeA y _ avli avld) =
    if x < y
        then rebalancear (crearNodoAVL y (deleteAVL x avli) avld)
        else if x > y
            then rebalancear (crearNodoAVL y avli (deleteAVL x avld))
            else
                case (avli, avld) of
                    (EmptyA, _) -> avld
                    (_, EmptyA) -> avli
                    _ ->
                        let (sucesor, avldSinMinimo) = splitMinAVL avld
                        in rebalancear (crearNodoAVL sucesor avli avldSinMinimo)
{- Siendo n la cantidad de nodos del AVL:
- belongsAVL, insertAVL, deleteAVL y splitMinAVL recorren como máximo un camino.
- alturaAVL, crearNodoAVL y rebalancear -> O(1) en cada nodo del camino.
Como un AVL tiene altura O(log n), el costo de estas operaciones es O(log n). -}

{- Ejercicio de rotaciones:
- LL: insertar 30, 20, 10. En 30, el factor queda +2 y el hijo izquierdo tiene
  factor +1. Se aplica una rotación derecha.
- RR: insertar 10, 20, 30. En 10, el factor queda -2 y el hijo derecho tiene
  factor -1. Se aplica una rotación izquierda.
- LR: insertar 30, 10, 20. En 30, el factor queda +2 y el hijo izquierdo tiene
  factor -1. Se rota a la izquierda el hijo y luego a la derecha 30.
- RL: insertar 10, 30, 20. En 10, el factor queda -2 y el hijo derecho tiene
  factor +1. Se rota a la derecha el hijo y luego a la izquierda 10.
En los cuatro casos, el árbol final tiene raíz 20, hijo izquierdo 10 e hijo
derecho 30. -}

ejemploLL :: AVL Int
ejemploLL = insertAVL 10 (insertAVL 20 (insertAVL 30 EmptyA))

ejemploRR :: AVL Int
ejemploRR = insertAVL 30 (insertAVL 20 (insertAVL 10 EmptyA))

ejemploLR :: AVL Int
ejemploLR = insertAVL 20 (insertAVL 10 (insertAVL 30 EmptyA))

ejemploRL :: AVL Int
ejemploRL = insertAVL 20 (insertAVL 30 (insertAVL 10 EmptyA))

arbolAntesDeBorrar :: AVL Int
arbolAntesDeBorrar =
    insertAVL 50
        (insertAVL 40
            (insertAVL 30
                (insertAVL 20
                    (insertAVL 10 EmptyA))))

arbolDespuesDeBorrar :: AVL Int
arbolDespuesDeBorrar = deleteAVL 10 arbolAntesDeBorrar
{- Al borrar 10, el nodo 20 queda con factor -2 y su hijo derecho 40 con factor
0. Corresponde una rotación izquierda simple (caso RR). -}

{- En el peor caso, las operaciones de búsqueda, inserción y eliminación en un
BST cuestan O(n), porque el árbol puede estar cargado hacia un lado.
En un AVL, las mismas operaciones cuestan O(log n), porque se mantiene
balanceado. -}

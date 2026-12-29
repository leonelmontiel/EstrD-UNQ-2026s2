{- Modelo de parcial integrador: Maybe, arboles y TADs.

   Temas: tipos algebraicos, listas y recursion estructural, Maybe,
   arboles binarios, BST, AVL, Stack, Queue, Set, Map, MultiSet y Priority Queue.

   Ejercicio 1: definir tipos algebraicos y resolver consultas seguras sobre
   listas usando Maybe. Explicar como se distingue un resultado ausente de
   un error o de una estructura vacia.
   Ejercicio 2: recorrer y actualizar arboles usando caminos. Calcular el
   maximo de un arbol vacio o no vacio sin usar errores.
   Ejercicio 3: implementar un BST sin elementos repetidos y preservar su
   invariante en busqueda, insercion y eliminacion.
   Ejercicio 4: implementar Stack, Queue, Set, Map y MultiSet. Enunciar los
   invariantes de representacion y analizar los costos.
   Ejercicio 5: implementar un AVL, preservando el orden, balance y alturas.
   Ejercicio 6: implementar una Priority Queue con un min-heap leftist,
   justificar su invariante y analizar sus costos.
   Ejercicio 7: implementar un TAD de dominio, Refugio Veterinario, como
   usuario de los TADs anteriores. Resolver altas, consultas, turnos,
   casos urgentes e insumos, y analizar sus costos.

   Las resoluciones, invariantes y costos estan junto a cada ejercicio.
   En el ejercicio 7 se explicita que operaciones corresponden al modo
   implementador y cuales al modo usuario.
-}

-- Ejercicio 1: tipos algebraicos, listas y Maybe.

data Estado = Pendiente | EnProceso | Resuelto
    deriving (Eq, Show)

data Ficha = Ficha Int String Estado
    deriving (Eq, Show)

atMayLista :: Int -> [a] -> Maybe a
atMayLista indice lista =
    if indice < 0
        then Nothing
        else buscar indice lista

buscar :: Int -> [a] -> Maybe a
buscar _ [] = Nothing
buscar 0 (x:_) = Just x
buscar indice (_:resto) = buscar (indice - 1) resto
{- Siendo n la longitud de la lista:
- buscar recorre como maximo n elementos y cada paso cuesta O(1).
El costo de atMayLista es O(n). -}

{- Maybe representa que una consulta puede no encontrar un resultado:
Nothing indica que no hay elemento para devolver; Just x indica que se
encontro x. No se usa un valor especial como -1, que podria ser un dato valido.
-}

-- Ejercicio 2: arboles binarios y caminos.

data Arbol a = Vacio | Nodo a (Arbol a) (Arbol a)
    deriving (Eq, Show)

data Direccion = Izq | Der
    deriving (Eq, Show)

caminoEn :: [Direccion] -> Arbol a -> Maybe a
caminoEn _ Vacio = Nothing
caminoEn [] (Nodo valor _ _) = Just valor
caminoEn (Izq:direcciones) (Nodo _ izquierdo _) =
    caminoEn direcciones izquierdo
caminoEn (Der:direcciones) (Nodo _ _ derecho) =
    caminoEn direcciones derecho
{- Siendo k la cantidad de direcciones del camino:
- Se sigue una sola rama y cada paso cuesta O(1).
El costo es O(k). Si el camino no existe, se devuelve Nothing. -}

actualizarEn :: [Direccion] -> a -> Arbol a -> Maybe (Arbol a)
actualizarEn _ _ Vacio = Nothing
actualizarEn [] nuevo (Nodo _ izquierdo derecho) =
    Just (Nodo nuevo izquierdo derecho)
actualizarEn (Izq:direcciones) nuevo (Nodo valor izquierdo derecho) =
    case actualizarEn direcciones nuevo izquierdo of
        Nothing -> Nothing
        Just izquierdoNuevo -> Just (Nodo valor izquierdoNuevo derecho)
actualizarEn (Der:direcciones) nuevo (Nodo valor izquierdo derecho) =
    case actualizarEn direcciones nuevo derecho of
        Nothing -> Nothing
        Just derechoNuevo -> Just (Nodo valor izquierdo derechoNuevo)
{- Siendo k la cantidad de direcciones del camino:
- Se recorren k nodos para encontrar la posicion y se reconstruyen esos mismos
  nodos, sin modificar el arbol original.
El costo es O(k). Si el camino no existe, no se actualiza ningun nodo y se
devuelve Nothing. -}

cantidadNodos :: Arbol a -> Int
cantidadNodos Vacio = 0
cantidadNodos (Nodo _ izquierdo derecho) =
    1 + cantidadNodos izquierdo + cantidadNodos derecho
{- Siendo n la cantidad de nodos del arbol:
- Se visita cada nodo una vez y el trabajo de cada nodo es O(1).
El costo es O(n). -}

maximoArbol :: Arbol Int -> Maybe Int
maximoArbol Vacio = Nothing
maximoArbol (Nodo valor izquierdo derecho) =
    elegirMayor (Just valor)
        (elegirMayor (maximoArbol izquierdo) (maximoArbol derecho))
{- Siendo n la cantidad de nodos del arbol:
- Se visita cada nodo una vez y elegirMayor cuesta O(1).
El costo es O(n). En el arbol vacio se devuelve Nothing. -}

elegirMayor :: Maybe Int -> Maybe Int -> Maybe Int
elegirMayor Nothing resultado = resultado
elegirMayor resultado Nothing = resultado
elegirMayor (Just primero) (Just segundo) =
    if primero >= segundo
        then Just primero
        else Just segundo
{- Compara a lo sumo dos valores, por lo que cuesta O(1). -}

-- Ejercicio 3: BST sin repetidos.
-- INV.REP: en cada nodo, los valores del subarbol izquierdo son menores que
-- el valor del nodo y los del subarbol derecho son mayores.

data BST a = VacioB | NodoB a (BST a) (BST a)
    deriving (Eq, Show)

perteneceBST :: Ord a => a -> BST a -> Bool
perteneceBST _ VacioB = False
perteneceBST buscado (NodoB valor izquierdo derecho) =
    if buscado == valor
        then True
        else if buscado < valor
            then perteneceBST buscado izquierdo
            else perteneceBST buscado derecho
{- Siendo n la cantidad de nodos y h la altura:
- Se sigue una sola rama, por lo que cuesta O(h).
En el peor caso el arbol esta cargado hacia un lado y h = n: O(n).
Si esta balanceado, h = O(log n). -}

insertarBST :: Ord a => a -> BST a -> BST a
insertarBST valor VacioB = NodoB valor VacioB VacioB
insertarBST valor (NodoB actual izquierdo derecho) =
    if valor == actual
        then NodoB actual izquierdo derecho
        else if valor < actual
            then NodoB actual (insertarBST valor izquierdo) derecho
            else NodoB actual izquierdo (insertarBST valor derecho)
{- Se recorre una sola rama y se reconstruye el camino hasta el lugar de
insercion. Cuesta O(h): O(n) en el peor caso y O(log n) si esta balanceado.
Si el elemento ya estaba, el arbol queda igual. -}

eliminarBST :: Ord a => a -> BST a -> BST a
eliminarBST _ VacioB = VacioB
eliminarBST buscado (NodoB valor izquierdo derecho) =
    if buscado < valor
        then NodoB valor (eliminarBST buscado izquierdo) derecho
        else if buscado > valor
            then NodoB valor izquierdo (eliminarBST buscado derecho)
            else unirBST izquierdo derecho

unirBST :: BST a -> BST a -> BST a
unirBST VacioB derecho = derecho
unirBST izquierdo VacioB = izquierdo
unirBST izquierdo derecho =
    let (minimo, derechoSinMinimo) = sacarMinimoBST derecho
    in NodoB minimo izquierdo derechoSinMinimo

sacarMinimoBST :: BST a -> (a, BST a)
sacarMinimoBST (NodoB valor VacioB derecho) = (valor, derecho)
sacarMinimoBST (NodoB valor izquierdo derecho) =
    let (minimo, izquierdoSinMinimo) = sacarMinimoBST izquierdo
    in (minimo, NodoB valor izquierdoSinMinimo derecho)
sacarMinimoBST VacioB = error "sacarMinimoBST: el arbol esta vacio"
{- eliminarBST y sacarMinimoBST recorren como maximo una rama del arbol y
cuestan O(h). En el peor caso O(n); si el arbol esta balanceado O(log n).
Al eliminar un nodo con dos hijos, el minimo del derecho reemplaza al nodo,
preservando el orden BST. -}

-- AVL.
-- INV.REP: es un BST, la diferencia entre las alturas de los hijos de cada
-- nodo es como maximo uno y cada nodo guarda su altura correcta.
-- La altura del arbol vacio es 0 y la de una hoja es 1.

data AVL a = VacioA | NodoA a Int (AVL a) (AVL a)
    deriving (Eq, Show)

alturaAVL :: AVL a -> Int
alturaAVL VacioA = 0
alturaAVL (NodoA _ altura _ _) = altura

crearNodoAVL :: a -> AVL a -> AVL a -> AVL a
crearNodoAVL valor izquierdo derecho =
    NodoA valor (1 + max (alturaAVL izquierdo) (alturaAVL derecho))
        izquierdo derecho

factorBalance :: AVL a -> Int
factorBalance VacioA = 0
factorBalance (NodoA _ _ izquierdo derecho) =
    alturaAVL izquierdo - alturaAVL derecho

rotarDerecha :: AVL a -> AVL a
rotarDerecha (NodoA valor _ (NodoA valorIzq _ subIzq subMedio) derecho) =
    crearNodoAVL valorIzq subIzq
        (crearNodoAVL valor subMedio derecho)
rotarDerecha arbol = arbol

rotarIzquierda :: AVL a -> AVL a
rotarIzquierda (NodoA valor _ izquierdo (NodoA valorDer _ subMedio subDer)) =
    crearNodoAVL valorDer
        (crearNodoAVL valor izquierdo subMedio) subDer
rotarIzquierda arbol = arbol

rebalancear :: AVL a -> AVL a
rebalancear VacioA = VacioA
rebalancear (NodoA valor _ izquierdo derecho) =
    let nodo = crearNodoAVL valor izquierdo derecho
        factor = factorBalance nodo
    in if factor > 1
        then
            if factorBalance izquierdo >= 0
                then rotarDerecha nodo
                else rotarDerecha
                    (crearNodoAVL valor (rotarIzquierda izquierdo) derecho)
        else if factor < -1
            then
                if factorBalance derecho <= 0
                    then rotarIzquierda nodo
                    else rotarIzquierda
                        (crearNodoAVL valor izquierdo (rotarDerecha derecho))
            else nodo

perteneceAVL :: Ord a => a -> AVL a -> Bool
perteneceAVL _ VacioA = False
perteneceAVL buscado (NodoA valor _ izquierdo derecho) =
    if buscado == valor
        then True
        else if buscado < valor
            then perteneceAVL buscado izquierdo
            else perteneceAVL buscado derecho

insertarAVL :: Ord a => a -> AVL a -> AVL a
insertarAVL valor VacioA = crearNodoAVL valor VacioA VacioA
insertarAVL valor (NodoA actual altura izquierdo derecho) =
    if valor == actual
        then NodoA actual altura izquierdo derecho
        else if valor < actual
            then rebalancear
                (crearNodoAVL actual (insertarAVL valor izquierdo) derecho)
            else rebalancear
                (crearNodoAVL actual izquierdo (insertarAVL valor derecho))

sacarMinimoAVL :: AVL a -> (a, AVL a)
sacarMinimoAVL (NodoA valor _ VacioA derecho) = (valor, derecho)
sacarMinimoAVL (NodoA valor _ izquierdo derecho) =
    let (minimo, izquierdoSinMinimo) = sacarMinimoAVL izquierdo
    in (minimo, rebalancear
        (crearNodoAVL valor izquierdoSinMinimo derecho))
sacarMinimoAVL VacioA = error "sacarMinimoAVL: el arbol esta vacio"

eliminarAVL :: Ord a => a -> AVL a -> AVL a
eliminarAVL _ VacioA = VacioA
eliminarAVL buscado (NodoA valor _ izquierdo derecho) =
    if buscado < valor
        then rebalancear
            (crearNodoAVL valor (eliminarAVL buscado izquierdo) derecho)
        else if buscado > valor
            then rebalancear
                (crearNodoAVL valor izquierdo (eliminarAVL buscado derecho))
            else
                case (izquierdo, derecho) of
                    (VacioA, _) -> derecho
                    (_, VacioA) -> izquierdo
                    _ ->
                        let (sucesor, derechoSinMinimo) =
                                sacarMinimoAVL derecho
                        in rebalancear
                            (crearNodoAVL sucesor izquierdo derechoSinMinimo)

esAVL :: Ord a => AVL a -> Bool
esAVL arbol = fst (esAVLDesde Nothing Nothing arbol)

esAVLDesde :: Ord a => Maybe a -> Maybe a -> AVL a -> (Bool, Int)
esAVLDesde _ _ VacioA = (True, 0)
esAVLDesde limiteInferior limiteSuperior
    (NodoA valor alturaGuardada izquierdo derecho) =
        let (izquierdoValido, alturaIzq) =
                esAVLDesde limiteInferior (Just valor) izquierdo
            (derechoValido, alturaDer) =
                esAVLDesde (Just valor) limiteSuperior derecho
            cumpleLimiteInferior =
                case limiteInferior of
                    Nothing -> True
                    Just minimo -> minimo < valor
            cumpleLimiteSuperior =
                case limiteSuperior of
                    Nothing -> True
                    Just maximo -> valor < maximo
            alturaCalculada = 1 + max alturaIzq alturaDer
            balanceado = abs (alturaIzq - alturaDer) <= 1
            alturaCorrecta = alturaGuardada == alturaCalculada
        in (izquierdoValido && derechoValido
            && cumpleLimiteInferior && cumpleLimiteSuperior
            && balanceado && alturaCorrecta, alturaCalculada)
{- Siendo n la cantidad de nodos del AVL:
- buscar, insertar y eliminar recorren un camino de altura O(log n).
- rebalancear y las rotaciones cuestan O(1) en cada nodo del camino.
Las operaciones principales cuestan O(log n). esAVL recorre cada nodo una vez
y cuesta O(n); tambien verifica en un recorrido el orden BST, el balance y las
alturas guardadas. -}

-- Stack con lista.
-- INV.REP: la cabeza de la lista es el tope.

data Stack a = Stack [a]
    deriving (Eq, Show)

emptyS :: Stack a
emptyS = Stack []

isEmptyS :: Stack a -> Bool
isEmptyS (Stack elementos) = null elementos

pushS :: a -> Stack a -> Stack a
pushS elemento (Stack elementos) = Stack (elemento:elementos)

topS :: Stack a -> a
topS (Stack []) = error "topS: Stack vacio"
topS (Stack (elemento:_)) = elemento

popS :: Stack a -> Stack a
popS (Stack []) = error "popS: Stack vacio"
popS (Stack (_:elementos)) = Stack elementos
{- emptyS, isEmptyS, pushS, topS y popS cuestan O(1).
topS y popS son parciales: se usan con un Stack no vacio. -}

-- Queue con dos listas.
-- INV.REP: frente esta en orden de salida; atras esta invertida.
-- Si frente esta vacia, atras tambien esta vacia.

data Queue a = Queue [a] [a]
    deriving (Eq, Show)

emptyQ :: Queue a
emptyQ = Queue [] []

isEmptyQ :: Queue a -> Bool
isEmptyQ (Queue frente _) = null frente

enqueue :: a -> Queue a -> Queue a
enqueue elemento (Queue [] _) = Queue [elemento] []
enqueue elemento (Queue frente atras) =
    Queue frente (elemento:atras)

firstQ :: Queue a -> a
firstQ (Queue [] _) = error "firstQ: Queue vacia"
firstQ (Queue (elemento:_) _) = elemento

dequeue :: Queue a -> Queue a
dequeue (Queue [] _) = error "dequeue: Queue vacia"
dequeue (Queue [_] atras) = Queue (reverse atras) []
dequeue (Queue (_:frente) atras) = Queue frente atras

toListQ :: Queue a -> [a]
toListQ (Queue frente atras) = frente ++ reverse atras
{- enqueue, isEmptyQ y firstQ cuestan O(1).
dequeue cuesta O(1) mientras quede algo en frente. Cuando hay que invertir
atras, cuesta O(q) en el peor caso, siendo q la cantidad de elementos.
Amortizado cuesta O(1), porque cada elemento pasa de atras a frente una vez.
firstQ y dequeue son parciales: se usan con una Queue no vacia.
toListQ recorre todos los elementos y cuesta O(q). -}

-- Set representado por lista sin repetidos.
-- INV.REP: la lista no contiene elementos repetidos.

data Set a = Set [a]
    deriving (Eq, Show)

emptySet :: Set a
emptySet = Set []

perteneceS :: Eq a => a -> Set a -> Bool
perteneceS elemento (Set elementos) = elem elemento elementos

agregarS :: Eq a => a -> Set a -> Set a
agregarS elemento (Set elementos) =
    if elem elemento elementos
        then Set elementos
        else Set (elemento:elementos)

eliminarS :: Eq a => a -> Set a -> Set a
eliminarS elemento (Set elementos) =
    Set (sacarDeLista elemento elementos)

sacarDeLista :: Eq a => a -> [a] -> [a]
sacarDeLista _ [] = []
sacarDeLista elemento (actual:resto) =
    if elemento == actual
        then resto
        else actual : sacarDeLista elemento resto

unionS :: Eq a => Set a -> Set a -> Set a
unionS (Set elementos) conjunto = agregarTodos elementos conjunto

differenceS :: Eq a => Set a -> Set a -> Set a
differenceS (Set elementos) (Set prohibidos) =
    Set (quitarPresentes elementos prohibidos)

quitarPresentes :: Eq a => [a] -> [a] -> [a]
quitarPresentes [] _ = []
quitarPresentes (elemento:resto) prohibidos =
    if elem elemento prohibidos
        then quitarPresentes resto prohibidos
        else elemento : quitarPresentes resto prohibidos

agregarTodos :: Eq a => [a] -> Set a -> Set a
agregarTodos [] conjunto = conjunto
agregarTodos (elemento:resto) conjunto =
    agregarTodos resto (agregarS elemento conjunto)
{- Siendo s el tamano del Set:
- perteneceS, agregarS y eliminarS cuestan O(s).
- Si los tamanos de entrada son s y t, unionS cuesta O(s * (s + t)).
- differenceS cuesta O(s * t).
La representacion por lista no tiene elementos repetidos y agregarS conserva
ese invariante al verificar pertenencia antes de insertar. -}

-- Map representado por lista de pares sin claves repetidas.
-- INV.REP: cada clave aparece como maximo una vez.

data Map k v = Map [(k, v)]
    deriving (Eq, Show)

emptyM :: Map k v
emptyM = Map []

assocM :: Eq k => k -> v -> Map k v -> Map k v
assocM clave valor (Map asociaciones) =
    Map (asociar clave valor asociaciones)

asociar :: Eq k => k -> v -> [(k, v)] -> [(k, v)]
asociar clave valor [] = [(clave, valor)]
asociar clave valor ((claveActual, valorActual):resto) =
    if clave == claveActual
        then (clave, valor):resto
        else (claveActual, valorActual) : asociar clave valor resto

lookupM :: Eq k => k -> Map k v -> Maybe v
lookupM clave (Map asociaciones) = buscarAsociacion clave asociaciones

buscarAsociacion :: Eq k => k -> [(k, v)] -> Maybe v
buscarAsociacion _ [] = Nothing
buscarAsociacion clave ((claveActual, valor):resto) =
    if clave == claveActual
        then Just valor
        else buscarAsociacion clave resto

deleteM :: Eq k => k -> Map k v -> Map k v
deleteM clave (Map asociaciones) =
    Map (borrarAsociacion clave asociaciones)

borrarAsociacion :: Eq k => k -> [(k, v)] -> [(k, v)]
borrarAsociacion _ [] = []
borrarAsociacion clave ((claveActual, valor):resto) =
    if clave == claveActual
        then resto
        else (claveActual, valor) : borrarAsociacion clave resto
{- Con k asociaciones, assocM, lookupM y deleteM cuestan O(k).
assocM reemplaza el valor existente en vez de agregar la clave por segunda vez.
lookupM devuelve Nothing si la clave no esta y Just valor si esta. -}

-- MultiSet implementado con un Map de cantidades positivas.
-- INV.REP: cada elemento esta una sola vez y su cantidad es mayor que cero.

data MultiSet a = MultiSet (Map a Int)
    deriving (Eq, Show)

emptyMS :: MultiSet a
emptyMS = MultiSet emptyM

addMS :: Eq a => a -> MultiSet a -> MultiSet a
addMS elemento (MultiSet cantidades) =
    case lookupM elemento cantidades of
        Nothing -> MultiSet (assocM elemento 1 cantidades)
        Just cantidad ->
            MultiSet (assocM elemento (cantidad + 1) cantidades)

occurrencesMS :: Eq a => a -> MultiSet a -> Int
occurrencesMS elemento (MultiSet cantidades) =
    case lookupM elemento cantidades of
        Nothing -> 0
        Just cantidad -> cantidad

unionMS :: Eq a => MultiSet a -> MultiSet a -> MultiSet a
unionMS (MultiSet (Map cantidades1)) (MultiSet cantidades2) =
    MultiSet (sumarCantidades cantidades1 cantidades2)

sumarCantidades :: Eq a => [(a, Int)] -> Map a Int -> Map a Int
sumarCantidades [] cantidades = cantidades
sumarCantidades ((elemento, cantidad):resto) cantidades =
    let nuevaCantidad =
            case lookupM elemento cantidades of
                Nothing -> cantidad
                Just cantidadActual -> cantidad + cantidadActual
    in sumarCantidades resto (assocM elemento nuevaCantidad cantidades)

intersectionMS :: Eq a => MultiSet a -> MultiSet a -> MultiSet a
intersectionMS (MultiSet (Map cantidades1)) (MultiSet cantidades2) =
    MultiSet (intersectarCantidades cantidades1 cantidades2)

intersectarCantidades :: Eq a => [(a, Int)] -> Map a Int -> Map a Int
intersectarCantidades [] _ = emptyM
intersectarCantidades ((elemento, cantidad):resto) cantidades =
    case lookupM elemento cantidades of
        Nothing -> intersectarCantidades resto cantidades
        Just cantidadActual ->
            assocM elemento (min cantidad cantidadActual)
                (intersectarCantidades resto cantidades)
{- Con m elementos distintos, addMS y occurrencesMS cuestan O(m).
- La union de dos MultiSets con m1 y m2 claves cuesta O(m1 * (m1 + m2)).
- La interseccion de dos MultiSets con m1 y m2 claves cuesta
  O(m1 * (m1 + m2)).
No se guardan cantidades cero: equivalen a que el elemento no pertenece
al MultiSet. -}

-- Heap min-heap leftist y Priority Queue.
-- INV.REP Heap:
-- 1. La prioridad del padre es menor o igual que la de sus hijos.
-- 2. El rango izquierdo es mayor o igual que el rango derecho.
-- 3. El rango de un nodo es 1 + el rango de su hijo derecho.

data Heap a
    = EmptyH
    | NodeH Int a (Heap a) (Heap a)
    deriving (Eq, Show)

rankH :: Heap a -> Int
rankH EmptyH = 0
rankH (NodeH rango _ _ _) = rango

makeNodeH :: a -> Heap a -> Heap a -> Heap a
makeNodeH valor izquierdo derecho =
    if rankH izquierdo >= rankH derecho
        then NodeH (1 + rankH derecho) valor izquierdo derecho
        else NodeH (1 + rankH izquierdo) valor derecho izquierdo

mergeH :: Ord a => Heap a -> Heap a -> Heap a
mergeH EmptyH heap = heap
mergeH heap EmptyH = heap
mergeH (NodeH _ valor1 izquierdo1 derecho1)
       (NodeH _ valor2 izquierdo2 derecho2) =
    if valor1 <= valor2
        then makeNodeH valor1 izquierdo1
            (mergeH derecho1 (makeNodeH valor2 izquierdo2 derecho2))
        else makeNodeH valor2 izquierdo2
            (mergeH (makeNodeH valor1 izquierdo1 derecho1) derecho2)

insertH :: Ord a => a -> Heap a -> Heap a
insertH valor heap =
    mergeH (NodeH 1 valor EmptyH EmptyH) heap

findMinH :: Heap a -> a
findMinH EmptyH = error "findMinH: Heap vacio"
findMinH (NodeH _ valor _ _) = valor

deleteMinH :: Ord a => Heap a -> Heap a
deleteMinH EmptyH = error "deleteMinH: Heap vacio"
deleteMinH (NodeH _ _ izquierdo derecho) =
    mergeH izquierdo derecho
{- El rango de un nodo se calcula a partir del rango del hijo derecho. makeNodeH
ordena los hijos segun sus rangos para preservar la propiedad leftist.
En un heap con h elementos, el camino derecho tiene longitud O(log h).
mergeH, insertH y deleteMinH cuestan O(log h); findMinH cuesta O(1).
findMinH y deleteMinH son parciales: se usan con un Heap no vacio. -}

newtype PriorityQueue a = PQ (Heap a)
    deriving (Eq, Show)

emptyPQ :: PriorityQueue a
emptyPQ = PQ EmptyH

isEmptyPQ :: PriorityQueue a -> Bool
isEmptyPQ (PQ EmptyH) = True
isEmptyPQ (PQ _) = False

insertPQ :: Ord a => a -> PriorityQueue a -> PriorityQueue a
insertPQ valor (PQ heap) = PQ (insertH valor heap)

findMinPQ :: PriorityQueue a -> a
findMinPQ (PQ heap) = findMinH heap

deleteMinPQ :: Ord a => PriorityQueue a -> PriorityQueue a
deleteMinPQ (PQ heap) = PQ (deleteMinH heap)
{- Priority Queue es el TAD: especifica insertar, consultar y borrar el
elemento de menor prioridad. Heap es la representacion elegida.
insertPQ y deleteMinPQ cuestan O(log h); findMinPQ cuesta O(1). -}

pqToList :: Ord a => PriorityQueue a -> [a]
pqToList pq =
    if isEmptyPQ pq
        then []
        else findMinPQ pq : pqToList (deleteMinPQ pq)
{- Siendo h la cantidad de elementos de la Priority Queue:
- Se borra un elemento en cada llamada y cada borrado cuesta O(log h).
El costo total es O(h log h). -}

{- Ejercicio 7: Refugio Veterinario.

ENUNCIADO
Un refugio registra animales identificados por un codigo, un nombre y una
especie. Solo admite especies habilitadas al crear el refugio. Cada especie
tiene su propia fila de espera. Tambien se pueden programar casos clinicos,
que se atienden por urgencia (1 es la mas urgente; ante empate, va primero el
codigo menor). El refugio lleva el stock de insumos y un historial de los
ultimos movimientos.

7.a Modo implementador: se dispone de las implementaciones de AVL, Map, Queue,
Set, MultiSet, PriorityQueue y Stack resueltas en los ejercicios anteriores.
Definir la representacion de Refugio y su invariante, el tipo de caso clinico
y el tipo de movimiento.

7.b Modo usuario: implementar crearRefugio, registrarAnimal, estaRegistrado,
consultarAnimal, codigosEnEspera, siguienteEnEspera, programarCaso,
atenderCasoMasUrgente, reponerInsumo, stockDe y ultimoMovimiento. Resolver
estas operaciones usando unicamente las interfaces de los TADs clasicos: no
acceder a sus representaciones. Informar costos.

RESOLUCION
-}

data Animal = Animal
    { codigoAnimal :: Int
    , nombreAnimal :: String
    , especieAnimal :: String
    } deriving (Eq, Show)

data CasoClinico = CasoClinico Int Int
    deriving (Eq, Ord, Show)

data Movimiento
    = AltaAnimal Int
    | CasoProgramado Int
    | CasoAtendido Int
    | InsumoRepuesto String
    deriving (Eq, Show)

-- INV.REP: el AVL contiene exactamente los codigos de animales del Map.
-- Cada animal aparece una sola vez en la fila de espera de su especie.
-- Las especies de las filas pertenecen al Set de especies habilitadas.
-- Cada caso de la Priority Queue corresponde a un animal registrado.
-- El MultiSet solo representa cantidades positivas de insumos.
data Refugio = Refugio
    (Map Int Animal)
    (Map String (Queue Int))
    (Set String)
    (MultiSet String)
    (PriorityQueue CasoClinico)
    (AVL Int)
    (Stack Movimiento)
    deriving (Eq, Show)

crearRefugio :: [String] -> [(String, Int)] -> Refugio
crearRefugio especies insumos =
    Refugio emptyM emptyM (agregarTodos especies emptySet)
        (cargarInsumos insumos emptyMS) emptyPQ VacioA emptyS
{- Si hay E especies y N unidades de insumo en total, agregarTodos cuesta
O(E^2) con Set por lista y cargarInsumos cuesta O(N * S), donde S es la
cantidad de insumos distintos. -}

cargarInsumos :: [(String, Int)] -> MultiSet String -> MultiSet String
cargarInsumos [] stock = stock
cargarInsumos ((insumo, cantidad):resto) stock =
    cargarInsumos resto (cargarCantidad cantidad insumo stock)

cargarCantidad :: Int -> String -> MultiSet String -> MultiSet String
cargarCantidad cantidad insumo stock =
    if cantidad <= 0
        then stock
        else cargarCantidad (cantidad - 1) insumo (addMS insumo stock)

registrarAnimal :: Animal -> Int -> Refugio -> Maybe Refugio
registrarAnimal animal urgencia
    (Refugio animales filas especies stock casos codigos historial) =
        if perteneceAVL (codigoAnimal animal) codigos
            then Nothing
            else if not (perteneceS (especieAnimal animal) especies)
                then Nothing
                else if urgencia < 1 || urgencia > 5
                    then Nothing
                    else
                        let especie = especieAnimal animal
                            filaActual =
                                case lookupM especie filas of
                                    Nothing -> emptyQ
                                    Just fila -> fila
                            filaNueva =
                                enqueue (codigoAnimal animal) filaActual
                            caso =
                                CasoClinico urgencia (codigoAnimal animal)
                        in Just
                            (Refugio
                                (assocM (codigoAnimal animal) animal animales)
                                (assocM especie filaNueva filas)
                                especies
                                stock
                                (insertPQ caso casos)
                                (insertarAVL (codigoAnimal animal) codigos)
                                (pushS
                                    (AltaAnimal (codigoAnimal animal))
                                    historial))
{- Si hay A animales, F especies con fila y C casos:
- perteneceAVL e insertarAVL cuestan O(log A).
- lookupM y assocM sobre filas cuestan O(F).
- assocM sobre animales cuesta O(A).
- enqueue y pushS cuestan O(1); insertPQ cuesta O(log C).
El costo total es O(A + F + log C). Se rechazan codigos repetidos, especies
no habilitadas y urgencias fuera del rango 1..5. -}

consultarAnimal :: Int -> Refugio -> Maybe Animal
consultarAnimal codigo (Refugio animales _ _ _ _ _ _) =
    lookupM codigo animales
{- lookupM en el Map de A animales cuesta O(A), con su representacion actual
por lista de asociaciones. -}

estaRegistrado :: Int -> Refugio -> Bool
estaRegistrado codigo (Refugio _ _ _ _ _ codigos _) =
    perteneceAVL codigo codigos
{- El indice AVL permite consultar si un codigo esta registrado en O(log A). -}

codigosEnEspera :: String -> Refugio -> [Int]
codigosEnEspera especie (Refugio _ filas _ _ _ _ _) =
    case lookupM especie filas of
        Nothing -> []
        Just fila -> toListQ fila
{- lookupM cuesta O(F) y toListQ cuesta O(Q), donde Q es la cantidad de
animales en espera para esa especie. El costo total es O(F + Q). -}

siguienteEnEspera :: String -> Refugio -> Maybe (Int, Refugio)
siguienteEnEspera especie
    (Refugio animales filas especies stock casos codigos historial) =
        case lookupM especie filas of
            Nothing -> Nothing
            Just fila ->
                if isEmptyQ fila
                    then Nothing
                    else
                        let codigo = firstQ fila
                            filaNueva = dequeue fila
                        in Just
                            ( codigo
                            , Refugio animales
                                (assocM especie filaNueva filas)
                                especies stock casos codigos historial
                            )
{- lookupM y assocM cuestan O(F); firstQ e isEmptyQ cuestan O(1), y dequeue
cuesta O(1) amortizado. Costo total amortizado: O(F). El animal sigue
registrado; solo se lo quita de la fila. -}

programarCaso :: CasoClinico -> Refugio -> Maybe Refugio
programarCaso (CasoClinico urgencia codigo)
    (Refugio animales filas especies stock casos codigos historial) =
        if urgencia < 1 || urgencia > 5
            then Nothing
            else
                case lookupM codigo animales of
                    Nothing -> Nothing
                    Just _ ->
                        Just
                            (Refugio animales filas especies stock
                                (insertPQ (CasoClinico urgencia codigo) casos)
                                codigos
                                (pushS (CasoProgramado codigo) historial))
{- lookupM cuesta O(A), insertPQ O(log C) y pushS O(1): O(A + log C). -}

atenderCasoMasUrgente :: Refugio -> Maybe (CasoClinico, Refugio)
atenderCasoMasUrgente
    (Refugio animales filas especies stock casos codigos historial) =
        if isEmptyPQ casos
            then Nothing
            else
                let caso = findMinPQ casos
                in case caso of
                    CasoClinico _ codigo ->
                        Just
                            ( caso
                            , Refugio animales filas especies stock
                                (deleteMinPQ casos)
                                codigos
                                (pushS (CasoAtendido codigo) historial)
                            )
{- isEmptyPQ, findMinPQ y pushS cuestan O(1); deleteMinPQ cuesta O(log C).
Costo total: O(log C). -}

reponerInsumo :: String -> Refugio -> Refugio
reponerInsumo insumo
    (Refugio animales filas especies stock casos codigos historial) =
        Refugio animales filas especies (addMS insumo stock) casos codigos
            (pushS (InsumoRepuesto insumo) historial)
{- addMS cuesta O(S), donde S es la cantidad de insumos distintos, porque
MultiSet esta implementado sobre Map por lista. pushS cuesta O(1). -}

stockDe :: String -> Refugio -> Int
stockDe insumo (Refugio _ _ _ stock _ _ _) =
    occurrencesMS insumo stock
{- occurrencesMS cuesta O(S), siendo S la cantidad de insumos distintos. -}

ultimoMovimiento :: Refugio -> Maybe Movimiento
ultimoMovimiento (Refugio _ _ _ _ _ _ historial) =
    if isEmptyS historial
        then Nothing
        else Just (topS historial)
{- isEmptyS y topS cuestan O(1). Se consulta el Stack solo despues de
verificar que no esta vacio. -}

-- Ejemplos y pruebas del modo usuario.
animalLuna :: Animal
animalLuna = Animal 10 "Luna" "perro"

animalMichi :: Animal
animalMichi = Animal 20 "Michi" "gato"

pruebasRefugio :: Bool
pruebasRefugio =
    case registrarAnimal animalLuna 2 refugioVacio of
        Nothing -> False
        Just refugioConLuna -> pruebasConLuna refugioConLuna

refugioVacio :: Refugio
refugioVacio =
    crearRefugio ["perro", "gato"] [("vendas", 3), ("suero", 1)]

pruebasConLuna :: Refugio -> Bool
pruebasConLuna refugioConLuna =
    case registrarAnimal animalMichi 4 refugioConLuna of
        Nothing -> False
        Just refugio ->
            consultarAnimal 10 refugio == Just animalLuna
            && estaRegistrado 20 refugio
            && codigosEnEspera "perro" refugio == [10]
            && stockDe "vendas" refugio == 3
            && casoMasUrgenteEsLuna refugio
            && rechazaEspecieNoHabilitada refugio
            && rechazaAnimalDuplicado refugio
            && rechazaUrgenciaInvalida refugio
            && siguienteEsLuna refugio
            && reponerActualizaStock refugio
            && noAtiendeSiNoHayCasos

casoMasUrgenteEsLuna :: Refugio -> Bool
casoMasUrgenteEsLuna refugio =
    case atenderCasoMasUrgente refugio of
        Just (CasoClinico _ codigo, _) -> codigo == 10
        Nothing -> False

rechazaEspecieNoHabilitada :: Refugio -> Bool
rechazaEspecieNoHabilitada refugio =
    case registrarAnimal (Animal 30 "Pipo" "ave") 3 refugio of
        Nothing -> True
        Just _ -> False

rechazaAnimalDuplicado :: Refugio -> Bool
rechazaAnimalDuplicado refugio =
    case registrarAnimal animalLuna 1 refugio of
        Nothing -> True
        Just _ -> False

rechazaUrgenciaInvalida :: Refugio -> Bool
rechazaUrgenciaInvalida refugio =
    case registrarAnimal (Animal 30 "Pipo" "perro") 0 refugio of
        Nothing -> True
        Just _ -> False

siguienteEsLuna :: Refugio -> Bool
siguienteEsLuna refugio =
    case siguienteEnEspera "perro" refugio of
        Just (codigo, refugioActualizado) ->
            codigo == 10
            && null (codigosEnEspera "perro" refugioActualizado)
            && estaRegistrado codigo refugioActualizado
        Nothing -> False

reponerActualizaStock :: Refugio -> Bool
reponerActualizaStock refugio =
    let actualizado = reponerInsumo "gasas" refugio
    in stockDe "gasas" actualizado == 1
        && ultimoMovimiento actualizado == Just (InsumoRepuesto "gasas")

noAtiendeSiNoHayCasos :: Bool
noAtiendeSiNoHayCasos =
    case atenderCasoMasUrgente (crearRefugio [] []) of
        Nothing -> True
        Just _ -> False

{- Las listas de espera y los casos clinicos son estructuras distintas:
retirar un codigo de una fila no cancela automaticamente sus casos clinicos.
Esta decision permite atender por urgencia sin reconstruir la Queue de una
especie. -}

main :: IO ()
main =
    if pruebasRefugio
        then putStrLn "Pruebas del refugio: OK"
        else error "Fallo una prueba del refugio"
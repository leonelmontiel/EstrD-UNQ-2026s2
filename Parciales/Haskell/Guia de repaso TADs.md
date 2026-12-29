# Guía rápida: TADs y árboles

Resumen para consultar mientras practicás. Las complejidades dependen de la
representación elegida; acá se indican las de las implementaciones del modelo.

## Antes de resolver

1. Identificá qué representa la estructura y qué promete cada operación.
2. Escribí el invariante que deben conservar las operaciones.
3. Considerá vacío, elemento ausente, repetidos y operaciones parciales.

## TADs clásicos

| Estructura | Idea e invariante principal | Costos de esta implementación |
|---|---|---|
| **Stack** | LIFO: sale primero el último que entró. Lista con el tope en la cabeza. | Vacío, `isEmptyS`, `push`, `top`, `pop`: `O(1)` |
| **Queue** | FIFO: sale primero el primero que entró. Dos listas: `frente` normal y `atras` invertida. Si `frente` está vacía, `atras` también. | Vacío, `isEmptyQ`, `enqueue`, `firstQ`: `O(1)`; `dequeue`: `O(Q)` peor caso, `O(1)` amortizado |
| **Set** | No contiene repetidos. La inserción comprueba pertenencia antes de agregar. | Vacío: `O(1)`; buscar, agregar, borrar: `O(S)` con lista |
| **Map** | Cada clave aparece una sola vez. Asociar una clave existente reemplaza su valor. `lookup` usa `Maybe`. | Vacío: `O(1)`; asociar, buscar, borrar: `O(K)` con lista; claves: `O(K)` |
| **MultiSet** | Map de elemento a cantidad positiva. Agregar incrementa; unión suma cantidades; intersección toma el mínimo. | Vacío: `O(1)`; contar/agregar: `O(M)` con Map-lista |

`top`, `pop`, `firstQ`, `dequeue`, `findMinPQ` y `deleteMinPQ` requieren que la
estructura no esté vacía; son operaciones parciales.

`Q`, `S`, `K` y `M` son los tamaños de Queue, Set, Map y MultiSet. En la Queue
de dos listas, invertir `atras` puede hacer que un `dequeue` individual cueste
`O(Q)`, pero cada elemento se invierte como máximo una vez: por eso el costo
amortizado es `O(1)`. En cambio, encolar con `xs ++ [x]` cuesta `O(Q)`.

Para un Set con lista, la unión implementada insertando un conjunto en el otro
cuesta hasta `O(T * (S + T))`; la diferencia cuesta `O(S * T)`. Para un
MultiSet con Map-lista, unión e intersección pueden costar
`O(M1 * (M1 + M2))`.

### Operaciones centrales en Haskell

Estos fragmentos muestran la representación y las operaciones típicas. Las
funciones auxiliares y las pruebas están en
[Modelo-TADs.hs](./Modelo-TADs.hs).

#### Stack

La cabeza de la lista es el tope: agregar y quitar se hacen al principio.

```haskell
data Stack a = S [a]

emptyS :: Stack a
emptyS = S []

isEmptyS :: Stack a -> Bool
isEmptyS (S xs) = null xs

push :: a -> Stack a -> Stack a
push x (S xs) = S (x:xs)

top :: Stack a -> a
top (S []) = error "top: Stack vacio"
top (S (x:_)) = x

pop :: Stack a -> Stack a
pop (S []) = error "pop: Stack vacio"
pop (S (_:xs)) = S xs
```

`top` y `pop` requieren un Stack no vacío; sus operaciones cuestan `O(1)`.

#### Queue

`atras` se guarda al revés para encolar con `(:)`. Cuando se termina `frente`,
se invierte `atras` para preparar la siguiente tanda:

```haskell
data Queue a = Q [a] [a]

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
```

#### Set

Antes de insertar, comprobá que el elemento todavía no esté:

```haskell
data Set a = Set [a]

emptySet :: Set a
emptySet = Set []

belongsS :: Eq a => a -> Set a -> Bool
belongsS x (Set xs) = elem x xs

addS :: Eq a => a -> Set a -> Set a
addS x (Set xs) =
    if elem x xs
        then Set xs
        else Set (x:xs)

unionS :: Eq a => Set a -> Set a -> Set a
unionS (Set xs) set = addAllToSet xs set

addAllToSet :: Eq a => [a] -> Set a -> Set a
addAllToSet [] set = set
addAllToSet (x:xs) set =
    addAllToSet xs (addS x set)

differenceS :: Eq a => Set a -> Set a -> Set a
differenceS (Set xs) set = Set (keepNotIn xs set)

keepNotIn :: Eq a => [a] -> Set a -> [a]
keepNotIn [] _ = []
keepNotIn (x:xs) (Set ys) =
    if elem x ys
        then keepNotIn xs (Set ys)
        else x : keepNotIn xs (Set ys)

removeS :: Eq a => a -> Set a -> Set a
removeS x (Set xs) = Set (removeFromList x xs)

removeFromList :: Eq a => a -> [a] -> [a]
removeFromList _ [] = []
removeFromList x (y:ys) =
    if x == y
        then ys
        else y : removeFromList x ys
```

Así la lista conserva el invariante de no tener duplicados.

#### Map

`assocM` reemplaza el valor de una clave existente. Si no la encuentra,
agrega un nuevo par:

```haskell
data Map k v = M [(k, v)]

emptyM :: Map k v
emptyM = M []

assocM :: Eq k => k -> v -> Map k v -> Map k v
assocM k v (M kvs) = M (asociar k v kvs)

asociar :: Eq k => k -> v -> [(k, v)] -> [(k, v)]
asociar k v [] = [(k, v)]
asociar k v ((kActual, vActual):resto) =
    if k == kActual
        then (kActual, v):resto
        else (kActual, vActual) : asociar k v resto

lookupM :: Eq k => k -> Map k v -> Maybe v
lookupM k (M []) = Nothing
lookupM k (M ((kActual, v):resto)) =
    if k == kActual
        then Just v
        else lookupM k (M resto)

deleteM :: Eq k => k -> Map k v -> Map k v
deleteM k (M kvs) = M (borrar k kvs)

borrar :: Eq k => k -> [(k, v)] -> [(k, v)]
borrar _ [] = []
borrar k ((kActual, v):resto) =
    if k == kActual
        then resto
        else (kActual, v) : borrar k resto
```

`Nothing` representa que la clave no está; `Just valor`, que sí está.

#### MultiSet

El Map interno contiene una clave por elemento y su cantidad positiva:

```haskell
data MultiSet a = MS (Map a Int)

emptyMS :: MultiSet a
emptyMS = MS emptyM

addMS :: Eq a => a -> MultiSet a -> MultiSet a
addMS x (MS m) =
    case lookupM x m of
        Nothing -> MS (assocM x 1 m)
        Just n -> MS (assocM x (n + 1) m)

occurrencesMS :: Eq a => a -> MultiSet a -> Int
occurrencesMS x (MS m) =
    case lookupM x m of
        Nothing -> 0
        Just n -> n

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

intersectionMS :: Eq a => MultiSet a -> MultiSet a -> MultiSet a
intersectionMS (MS (M as)) (MS m) =
    MS (intersectCounts as m)

intersectCounts :: Eq a => [(a, Int)] -> Map a Int -> Map a Int
intersectCounts [] _ = emptyM
intersectCounts ((x, n):xs) m =
    case lookupM x m of
        Nothing -> intersectCounts xs m
        Just cantidad ->
            assocM x (min n cantidad) (intersectCounts xs m)
```

Unión suma las cantidades; intersección conserva el mínimo. No se guardan
cantidades `0`: equivalen a que el elemento no pertenece al MultiSet.

## Priority Queue y Heap

### Diferencia entre ambos

- **Priority Queue:** el TAD; permite insertar, consultar el elemento más
  prioritario y quitarlo.
- **Heap:** una posible estructura para implementar ese TAD.

En un **min-heap**, cada padre es menor o igual que sus hijos. Por eso el mínimo
está en la raíz y consultarlo cuesta `O(1)`. El Heap no queda totalmente
ordenado como un BST: no hay orden entre hermanos y buscar un valor cualquiera
puede costar `O(H)`. Se permiten repetidos.

```text
      2
     / \
    5   4
   / \   \
  8   7   9
```

### Heap binario completo

Además de la propiedad de prioridad, su forma es completa: los niveles se
llenan de arriba hacia abajo y de izquierda a derecha.

- **Insertar:** poner el nuevo elemento en el próximo lugar libre y hacerlo
  subir (`sift up`) mientras sea menor que su padre.
- **Borrar el mínimo:** guardar la raíz, mover a la raíz el último elemento y
  hacerlo bajar (`sift down`) intercambiándolo con el menor de sus hijos.
- **Consultar mínimo:** leer la raíz.

Insertar y borrar recorren como máximo la altura `O(log H)`; consultar el
mínimo cuesta `O(1)`. Construirlo con inserciones sucesivas cuesta
`O(H log H)`; el algoritmo bottom-up `heapify` puede costar `O(H)`.

En Haskell se puede representar el heap completo como un árbol que guarda el
tamaño de cada subárbol. Ese tamaño permite encontrar el siguiente lugar libre
siguiendo el camino del índice, sin usar arreglos mutables. La implementación
está en [HeapBinarioCompleto.hs](./HeapBinarioCompleto.hs): `insertBH` agrega y
repara el orden al volver de la recursión; `deleteMinBH` quita la última hoja,
la pone en la raíz y llama a `siftDownBH`.

Las operaciones de la interfaz son:

```haskell
data BinaryHeap a
    = EmptyBH
    | NodeBH a Int (BinaryHeap a) (BinaryHeap a)

sizeBH :: BinaryHeap a -> Int
sizeBH EmptyBH = 0
sizeBH (NodeBH _ n _ _) = n

insertBH :: Ord a => a -> BinaryHeap a -> BinaryHeap a
insertBH x EmptyBH = NodeBH x 1 EmptyBH EmptyBH
insertBH x heap =
    insertAtPath (pathTo (sizeBH heap + 1)) x heap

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
```

`insertAtPath`, `removeAtPath` y `siftDownBH` realizan el recorrido y
reconstruyen los nodos afectados; sus definiciones están en el archivo
enlazado. La forma completa se conserva usando el índice siguiente al tamaño
actual para insertar y quitando el nodo del último índice al borrar.

### Heap leftist

Esta es la variante usada por el [modelo](./Modelo-TADs.hs). Cada nodo guarda
un rango:

- Heap vacío: rango `0`.
- Nodo: `1 + rango del hijo derecho`.
- Invariante leftist: rango izquierdo `>=` rango derecho.
- Invariante de prioridad: padre `<=` hijos.

La propiedad leftist mantiene corto el camino derecho (`O(log H)`), que es por
donde avanza `mergeH`.

1. `makeNodeH` deja a la izquierda el hijo de mayor rango y actualiza el rango.
2. `mergeH` compara las raíces, conserva la menor y mezcla recursivamente el
   otro Heap con su hijo derecho.
3. `insertH` mezcla el Heap existente con un nodo nuevo.
4. `findMinH` devuelve la raíz.
5. `deleteMinH` mezcla los dos hijos de la raíz.

| Operación leftist | Costo |
|---|---:|
| `emptyH`, `findMinH` | `O(1)` |
| `mergeH`, `insertH`, `deleteMinH` | `O(log H)` |

La Priority Queue respaldada por ese Heap hereda los costos: `insertPQ` y
`deleteMinPQ` `O(log H)`; `findMinPQ` e `isEmptyPQ` `O(1)`.

Estas son las operaciones centrales del Heap leftist:

```haskell
data Heap a
    = EmptyH
    | NodeH Int a (Heap a) (Heap a)

rankH :: Heap a -> Int
rankH EmptyH = 0
rankH (NodeH rank _ _ _) = rank

emptyH :: Heap a
emptyH = EmptyH

makeNodeH :: a -> Heap a -> Heap a -> Heap a
makeNodeH x izq der =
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

insertH :: Ord a => a -> Heap a -> Heap a
insertH x heap = mergeH (NodeH 1 x EmptyH EmptyH) heap

findMinH :: Heap a -> a
findMinH EmptyH = error "findMinH: Heap vacio"
findMinH (NodeH _ x _ _) = x

deleteMinH :: Ord a => Heap a -> Heap a
deleteMinH EmptyH = error "deleteMinH: Heap vacio"
deleteMinH (NodeH _ _ izq der) = mergeH izq der
```

`mergeH` conserva la raíz menor y mezcla por la rama derecha; `makeNodeH`
mantiene la propiedad leftist al reconstruir. El código completo está en
[Modelo-TADs.hs](./Modelo-TADs.hs). Para el rango y una traza explicada,
consultá las [respuestas del modelo](./Solucion%20modelo%20parcial%20TADs.md).

La Priority Queue envuelve las operaciones del Heap:

```haskell
newtype PriorityQueue a = PQ (Heap a)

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
```

**No mezclar variantes:** un heap binario completo mantiene la forma completa;
un leftist mantiene la condición de rangos y permite `merge` eficiente.

## DFS y BFS en árboles

Son recorridos generales de árboles, no operaciones propias de la Priority
Queue. En el Heap se usan para recorrer o mostrar todos los nodos; para obtener
el mínimo basta con mirar la raíz.

Con este árbol:

```text
      1
     / \
    3   5
   / \
  7   9
```

- **DFS preorden:** raíz, izquierda, derecha → `1, 3, 7, 9, 5`.
- **DFS inorden:** izquierda, raíz, derecha → `7, 3, 9, 1, 5`.
- **DFS postorden:** izquierda, derecha, raíz → `7, 9, 3, 5, 1`.
- **BFS:** por niveles, de izquierda a derecha → `1, 3, 5, 7, 9`.

El recorrido inorden **no ordena un Heap** (en un BST sí entrega los elementos
en orden). DFS y BFS recorren todos los nodos: `O(H)` tiempo. DFS usa una pila
recursiva proporcional a la altura; BFS usa una Queue y espacio proporcional
al ancho máximo. En un Heap completo guardado en un arreglo, el orden del
arreglo ya es BFS.

## BST y AVL

- **BST:** para cada nodo, todo el subárbol izquierdo es menor y todo el
  derecho mayor. Buscar, insertar y borrar cuestan `O(h)`: peor caso `O(n)`;
  si está balanceado, `O(log n)`.
- **AVL:** BST que mantiene balanceada la altura. Buscar, insertar y borrar
  cuestan `O(log n)`.
- Para validar un BST, comparar cada nodo solo con sus hijos no alcanza: hay
  que respetar los límites heredados de todos los ancestros.
- En una rotación AVL, recalculá primero la altura del nodo que queda abajo.
  Los cuatro casos son LL (rotación derecha), RR (izquierda), LR (izquierda en
  el hijo y derecha en el nodo) y RL (derecha en el hijo e izquierda en el
  nodo).

La búsqueda e inserción BST siguen una sola rama:

```haskell
data BST a = EmptyB | NodeB a (BST a) (BST a)

belongsBST :: Ord a => a -> BST a -> Bool
belongsBST _ EmptyB = False
belongsBST x (NodeB y izq der) =
    if x == y
        then True
        else if x < y
            then belongsBST x izq
            else belongsBST x der

insertBST :: Ord a => a -> BST a -> BST a
insertBST x EmptyB = NodeB x EmptyB EmptyB
insertBST x (NodeB y izq der) =
    if x == y
        then NodeB y izq der
        else if x < y
            then NodeB y (insertBST x izq) der
            else NodeB y izq (insertBST x der)

deleteBST :: Ord a => a -> BST a -> BST a
deleteBST _ EmptyB = EmptyB
deleteBST x (NodeB y izq der) =
    if x < y
        then NodeB y (deleteBST x izq) der
        else if x > y
            then NodeB y izq (deleteBST x der)
            else unirBST izq der

unirBST :: BST a -> BST a -> BST a
unirBST EmptyB der = der
unirBST izq EmptyB = izq
unirBST izq der =
    let (minimo, derSinMinimo) = splitMinBST der
    in NodeB minimo izq derSinMinimo

splitMinBST :: BST a -> (a, BST a)
splitMinBST EmptyB = error "splitMinBST: arbol vacio"
splitMinBST (NodeB x EmptyB der) = (x, der)
splitMinBST (NodeB x izq der) =
    let (minimo, izqSinMinimo) = splitMinBST izq
    in (minimo, NodeB x izqSinMinimo der)
```

En un AVL se busca igual que en un BST. Al insertar, además se recalculan
alturas y se rebalancea cada nodo del camino de vuelta:

```haskell
data AVL a = EmptyA | NodeA a Int (AVL a) (AVL a)

belongsAVL :: Ord a => a -> AVL a -> Bool
belongsAVL _ EmptyA = False
belongsAVL x (NodeA y _ izq der) =
    if x == y
        then True
        else if x < y
            then belongsAVL x izq
            else belongsAVL x der

insertAVL :: Ord a => a -> AVL a -> AVL a
insertAVL x EmptyA = crearNodoAVL x EmptyA EmptyA
insertAVL x (NodeA y altura izq der) =
    if x == y
        then NodeA y altura izq der
        else if x < y
            then rebalancear (crearNodoAVL y (insertAVL x izq) der)
            else rebalancear (crearNodoAVL y izq (insertAVL x der))
```

`crearNodoAVL` calcula la altura y `rebalancear` aplica las rotaciones; sus
definiciones completas están en [BST-AVL.hs](./BST-AVL.hs). Material para practicar:
[modelo](./Modelo%20BST%20y%20AVL.md) y
[guía de rotaciones](./Guia%20rotaciones%20AVL.md).

## Material de este repaso

- [Modelo de parcial](./Modelo%20parcial%20TADs.md)
- [Solución Haskell de los TADs y Heap leftist](./Modelo-TADs.hs)
- [Implementación Haskell del Heap binario completo](./HeapBinarioCompleto.hs)
- [Respuestas escritas y trazas](./Solucion%20modelo%20parcial%20TADs.md)

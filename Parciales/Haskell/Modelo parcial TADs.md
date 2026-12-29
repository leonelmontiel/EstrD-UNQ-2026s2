# Modelo de parcial: TADs clásicos

**Estructuras de Datos — Haskell**  
**Duración sugerida:** 2 horas  
**Puntaje total:** 100 puntos

## Convenciones

- En las explicaciones de costo, `S`, `Q`, `K`, `M` y `H` representan,
  respectivamente, la cantidad de elementos del Stack, Queue, Set, Map/MultiSet
  y Heap/Priority Queue.
- Se considera que comparar dos elementos cuesta `O(1)`.
- `top`, `pop`, `firstQ`, `dequeue`, `findMinPQ` y `deleteMinPQ` son parciales:
  se usan únicamente con estructuras no vacías.
- Para Queue se usa una representación con dos listas y costo amortizado.
- Para Heap se usa un **min-heap leftist**. No es la única implementación de
  Heap, pero el enunciado fija esta variante para que las invariantes y los
  costos no queden ambiguos.

## Ejercicio 1 — Stack y Queue (20 puntos)

1. Implemente un Stack con una lista, donde la cabeza representa el tope.
   Incluya las operaciones de la interfaz.
2. Implemente una Queue con dos listas: `frente` y `atras`. Los elementos de
   `atras` se guardan en orden inverso al de llegada.
3. Enuncie el invariante de representación de Queue y explique por qué
   `dequeue` puede costar `O(Q)` en el peor caso, aunque su costo amortizado sea
   `O(1)`.

```haskell
emptyS  :: Stack a
isEmptyS :: Stack a -> Bool
push    :: a -> Stack a -> Stack a
top     :: Stack a -> a
pop     :: Stack a -> Stack a

emptyQ  :: Queue a
isEmptyQ :: Queue a -> Bool
enqueue :: a -> Queue a -> Queue a
firstQ  :: Queue a -> a
dequeue :: Queue a -> Queue a
```

## Ejercicio 2 — Set (15 puntos)

Implemente un Set representado por una lista sin repetidos. Defina pertenencia,
inserción, eliminación, unión y diferencia. Insertar un elemento que ya está
presente no debe modificar el conjunto.

```haskell
emptySet   :: Set a
belongsS   :: Eq a => a -> Set a -> Bool
addS       :: Eq a => a -> Set a -> Set a
removeS    :: Eq a => a -> Set a -> Set a
unionS     :: Eq a => Set a -> Set a -> Set a
differenceS :: Eq a => Set a -> Set a -> Set a
```

Indique el costo de `belongsS`, `addS` y `unionS` en función de los tamaños de
los conjuntos de entrada.

## Ejercicio 3 — Map y MultiSet (25 puntos)

Un Map se representa como una lista de pares sin claves repetidas. `assocM`
debe reemplazar la asociación anterior cuando la clave ya existía. Use
`Maybe` para distinguir entre clave ausente y clave asociada a un valor.

```haskell
emptyM  :: Map k v
assocM  :: Eq k => k -> v -> Map k v -> Map k v
lookupM :: Eq k => k -> Map k v -> Maybe v
deleteM :: Eq k => k -> Map k v -> Map k v
keysM   :: Map k v -> [k]
```

Implemente un MultiSet usando un Map de elementos a cantidades. El Map no debe
guardar cantidades cero: agregar incrementa la cantidad, la unión suma
ocurrencias y la intersección toma el mínimo.

```haskell
emptyMS          :: MultiSet a
addMS            :: Eq a => a -> MultiSet a -> MultiSet a
occurrencesMS    :: Eq a => a -> MultiSet a -> Int
unionMS          :: Eq a => MultiSet a -> MultiSet a -> MultiSet a
intersectionMS   :: Eq a => MultiSet a -> MultiSet a -> MultiSet a
multiSetToList   :: MultiSet a -> [(a, Int)]
```

Explique cómo se preserva el invariante de claves únicas al asociar una clave,
y por qué el MultiSet no necesita almacenar elementos cuya cantidad sea cero.

## Ejercicio 4 — Heap y Priority Queue (25 puntos)

Un min-heap leftist almacena el mínimo en la raíz y cumple:

1. **Orden de heap:** el valor de cada nodo es menor o igual que los valores de
   sus hijos.
2. **Propiedad leftist:** el rango del hijo izquierdo es mayor o igual que el
   rango del hijo derecho. El rango de un árbol vacío es `0`; el rango de un
   nodo es `1 + rango(hijo derecho)`.

Se representa así:

```haskell
data Heap a
    = EmptyH
    | NodeH Int a (Heap a) (Heap a)
```

1. Implemente rango, creación de nodos, `mergeH`, inserción, mínimo y borrado
   del mínimo.
2. Defina una Priority Queue como un TAD respaldado por ese Heap e implemente
   su interfaz.
3. Justifique por qué `findMinPQ` cuesta `O(1)` y `insertPQ` y `deleteMinPQ`
   cuestan `O(log H)`.
4. Explique en una frase la diferencia entre el TAD Priority Queue y la
   estructura Heap.

La [guía de repaso](./Guia%20de%20repaso%20TADs.md) explica cómo se mantienen
las invariantes y cómo se hace el merge paso a paso.

```haskell
emptyPQ     :: PriorityQueue a
isEmptyPQ   :: PriorityQueue a -> Bool
insertPQ    :: Ord a => a -> PriorityQueue a -> PriorityQueue a
findMinPQ   :: Ord a => PriorityQueue a -> a
deleteMinPQ :: Ord a => PriorityQueue a -> PriorityQueue a
```

## Ejercicio 5 — Trazas y análisis de costos (15 puntos)

1. Partiendo de un Heap vacío, inserte `7, 3, 9, 1, 5`. Dibuje el heap después
   de cada inserción y después de borrar dos veces el mínimo. (6 puntos)
2. Para cada estructura del parcial, indique el costo de las operaciones
   implementadas y si se trata de peor caso o de costo amortizado. No asuma que
   dos implementaciones distintas del mismo TAD tienen los mismos costos.
   (6 puntos)
3. En `pqToList`, se consulta el mínimo y se lo borra repetidamente hasta vaciar
   la Priority Queue. Si ambas operaciones cuestan `O(log H)` salvo la consulta
   del mínimo que cuesta `O(1)`, indique el costo total para `H` elementos.
   (3 puntos)

## Solución

Intentá resolver primero sin mirar el código. Después compará con
[la solución completa en Haskell](./Modelo-TADs.hs) y las
[respuestas escritas y trazas](./Solucion%20modelo%20parcial%20TADs.md).

## Para repasar

La [guía rápida de TADs](./Guia%20de%20repaso%20TADs.md) resume ideas,
invariantes, recorridos y costos. Para BST y AVL, seguí con el
[modelo de BST y AVL](./Modelo%20BST%20y%20AVL.md) y la
[guía de rotaciones AVL](./Guia%20rotaciones%20AVL.md).

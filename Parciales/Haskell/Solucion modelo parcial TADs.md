# Respuestas y trazas: modelo de parcial de TADs

La implementación está en [Modelo-TADs.hs](./Modelo-TADs.hs). Esta hoja
completa las explicaciones y la traza pedida en el enunciado.

## Ejercicio 1 — Stack y Queue

En el Stack, la cabeza de la lista es el tope: `push` agrega con `(:)`, `top`
consulta la cabeza y `pop` devuelve la cola de la lista. Son operaciones
`O(1)`; `top` y `pop` requieren un Stack no vacío.

En la Queue, `frente` está en orden de salida y `atras` en orden inverso de
llegada. Si `frente` está vacía, la Queue también está vacía. Cuando se encola
el primer elemento, se pone en `frente`; los siguientes se agregan a `atras`.
Al desencolar el último elemento de `frente`, se invierte `atras` para crear el
nuevo frente.

- `enqueue`, `firstQ`, `isEmptyQ`: `O(1)`.
- `dequeue`: peor caso `O(Q)` si invierte `atras`; amortizado `O(1)`, porque
  cada elemento se invierte como máximo una vez durante su vida en la Queue.

## Ejercicio 2 — Set

La lista del Set no tiene repetidos. `addS` comprueba pertenencia antes de
agregar, `removeS` saca el elemento si existe, y la unión agrega los elementos
de uno de los Sets al otro. La diferencia conserva los elementos del primero
que no pertenecen al segundo.

Si los tamaños de entrada son `S` y `T`:

- `belongsS`, `addS`, `removeS`: `O(S)`.
- `unionS`: `O(T * (S + T))` en el peor caso, porque agrega uno por uno los
  `T` elementos y la lista resultante puede crecer hasta `S + T`.
- `differenceS`: `O(S * T)`, porque por cada elemento del primero se busca en
  la lista del segundo.

## Ejercicio 3 — Map y MultiSet

`assocM` recorre el Map buscando la clave. Si la encuentra, reemplaza su valor;
si no, agrega un nuevo par. Así, la clave aparece una sola vez. `lookupM`
devuelve `Nothing` si no existe y `Just valor` si existe. `deleteM` elimina la
asociación si la encuentra.

Con `K` asociaciones, `assocM`, `lookupM` y `deleteM` cuestan `O(K)`; obtener
las claves cuesta `O(K)`.

El MultiSet usa ese Map con cantidades positivas. `addMS` asigna `1` a una
clave nueva o incrementa la cantidad existente. La unión suma cantidades y la
intersección conserva el mínimo. Una clave con cantidad cero representa
ausencia, así que no se almacena.

Si los dos Maps tienen `M1` y `M2` claves:

- `occurrencesMS`, `addMS`: `O(M)` con un Map de lista.
- `unionMS`, `intersectionMS`: `O(M1 * (M1 + M2))` en el peor caso para la
  implementación dada; por cada clave se hacen búsquedas y, según el caso,
  asociaciones en listas.

## Ejercicio 4 — Heap y Priority Queue

Un min-heap impone una regla local: cada padre es menor o igual que sus hijos.
Por eso el mínimo está en la raíz, pero los hermanos no tienen por qué estar
ordenados entre sí. No es un BST y no permite buscar cualquier elemento
descendiendo por una sola rama.

La Priority Queue es la interfaz de insertar, consultar y quitar el elemento
más prioritario; el Heap es la representación usada para implementar esa
interfaz. En este modelo se eligió un Heap leftist. Cada nodo guarda un rango:
vacío tiene rango `0` y un nodo tiene rango `1 + rango del hijo derecho`.
Además de la regla de min-heap, el rango izquierdo debe ser mayor o igual que
el derecho.

### Merge, paso a paso

Para mezclar:

```text
Heap A       Heap B
  3            5
 / \          /
7   9        8
```

1. Se comparan las raíces. `3` es menor, así que seguirá siendo la raíz.
2. Se mezcla el Heap del hijo derecho de `3` (raíz `9`) con el Heap B (raíz
   `5`).
3. `5` es menor que `9`, así que queda como raíz de esa mezcla.
4. Al reconstruir cada nodo, `makeNodeH` intercambia los hijos si hace falta
   para que el izquierdo tenga rango al menos igual al derecho, y actualiza el
   rango del nodo.

El resultado es:

```text
    3
   / \
  5   7
 / \
8   9
```

Al volver al nodo `3`, `makeNodeH` pone a la izquierda el subheap de rango
mayor (el que tiene raíz `5`).

- `findMinH`: `O(1)`, el mínimo está en la raíz.
- `mergeH`: `O(log H)`, recorre los caminos derechos, que tienen longitud
  logarítmica por la propiedad leftist.
- `insertH`: `O(log H)`, mezcla el heap con uno de un elemento.
- `deleteMinH`: `O(log H)`, mezcla los hijos de la raíz.

La **Priority Queue** es el TAD: especifica insertar, consultar y borrar el
elemento de mayor prioridad (en este parcial, el mínimo). El **Heap** es una
representación que permite implementar esa interfaz eficientemente.

Para comparar el leftist heap con un heap binario completo y ver cómo se
mantienen las invariantes, consultá la sección de Heap de la
[guía de repaso](./Guia%20de%20repaso%20TADs.md).

## Ejercicio 5 — Trazas y análisis de costos

Con la convención del código, un hijo izquierdo de igual rango que el derecho
se conserva como izquierdo. Los estados de insertar `7, 3, 9, 1, 5` son:

```text
Vacío:
  vacío

Después de insertar 7:
  7

Después de insertar 3:
  3
 /
7

Después de insertar 9:
  3
 / \
7   9

Después de insertar 1:
    1
   /
  3
 / \
7   9

Después de insertar 5:
    1
   / \
  3   5
 / \
7   9
```

Después de borrar el mínimo (1):

```text
  3
 / \
7   5
   /
  9
```

Después de borrar el mínimo otra vez (3):

```text
  5
 / \
9   7
```

La prioridad solo obliga a que cada padre sea menor o igual que sus hijos; no
ordena entre hermanos ni entre subárboles como un BST. Por eso las formas de
heap pueden variar entre implementaciones válidas.

Resumen de costos de las implementaciones del parcial:

| TAD / operación | Costo |
|---|---:|
| Stack: vacío, consulta, inserción y borrado en el tope | `O(1)` |
| Queue: encolar y consultar frente | `O(1)` |
| Queue: desencolar | `O(Q)` peor caso; `O(1)` amortizado |
| Set con lista: pertenencia, agregar y borrar | `O(S)` |
| Set con lista: unión | `O(T * (S + T))` peor caso |
| Map con lista: asociar, buscar y borrar | `O(K)` |
| MultiSet con Map-lista: contar y agregar | `O(M)` |
| MultiSet con Map-lista: unir/intersectar | `O(M1 * (M1 + M2))` peor caso |
| Heap leftist: mínimo | `O(1)` |
| Heap leftist: merge, insertar y borrar mínimo | `O(log H)` |

Para listar una Priority Queue de `H` elementos, el mínimo se consulta en
`O(1)` y se borra en `O(log H)` en cada iteración. El costo total es
`O(H log H)`.

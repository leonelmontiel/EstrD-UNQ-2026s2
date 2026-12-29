# Solución: modelo de parcial integrador de TADs en C++

La implementación completa, autocontenida y con pruebas está en [ModeloParcialTADs.cpp](./ModeloParcialTADs.cpp). Compila con:

```text
g++ -std=c++11 -Wall -Wextra -pedantic ModeloParcialTADs.cpp -o modelo
```

## Representaciones e invariantes

- **Stack:** encabezado con cantidad y puntero al tope. Cada `pushS` crea un nodo; `popS` lo desconecta, lo libera y devuelve su elemento.
- **Queue:** encabezado con cantidad, primero y último. Encolar enlaza después del último. Al desencolar el último elemento, primero y último quedan en `nullptr`.
- **Set:** lista sin duplicados. La cantidad coincide con el número de nodos alcanzables desde el primero.
- **Map:** lista de asociaciones con claves únicas. `assocM` actualiza la asociación existente; solo agrega un nodo si la clave no estaba.
- **MultiSet:** posee un `Map`; cada entrada guarda una cantidad positiva. `addMS` incrementa esa cantidad.
- **Min-Heap:** arreglo dinámico con la propiedad `elementos[(i-1)/2] <= elementos[i]` para todo índice hijo `i > 0`. El mínimo queda en `elementos[0]`.
- **BST:** los valores del subárbol izquierdo son menores que la raíz y los del derecho son mayores; ambos subárboles también cumplen la propiedad.

Las estructuras opacas se manipulan a través de su interfaz. Las funciones de destrucción liberan primero los nodos/arreglos que poseen y luego el encabezado. Los resultados de `unionS`, `unionMS` e `intersectionMS` son copias nuevas: no comparten nodos con las entradas y no las modifican.

## Decisiones de implementación

### Stack y Queue

Las operaciones de ambos TADs recorren cero nodos: `pushS`, `topS`, `popS`, `Enqueue`, `firstQ` y `Dequeue` cuestan `O(1)`. La destrucción recorre y libera todos los nodos, por lo que cuesta `O(n)`.

La Queue necesita mantener tanto `primero` como `ultimo` para poder encolar en `O(1)`. Al quitar el último nodo, también se actualiza `ultimo`; si se olvidara, quedaría un puntero colgante.

### Set, Map y MultiSet

Con listas simplemente enlazadas, buscar una clave o elemento cuesta `O(n)`. Por eso:

- `belongsS`, `AddS`, `RemoveS`, `assocM`, `lookupM`, `deleteM`, `addMS` y `occurrencesMS` cuestan `O(n)` en el peor caso.
- `unionS` copia el primer Set y agrega los elementos del segundo, evitando duplicados. En la implementación directa su peor caso es `O((S+T)^2)`.
- `unionMS` e `intersectionMS` hacen búsquedas y asociaciones en listas. Para tamaños `M1` y `M2`, su peor caso es `O((M1+M2)^2)`.
- Las funciones `destroy...` recorren sus estructuras y cuestan `O(n)`.

### Min-Heap y Priority Queue

La Priority Queue define la interfaz de consultar y eliminar el elemento más prioritario; el min-Heap es la representación usada para implementar esa interfaz.

- `findMin`: `O(1)`.
- `InsertH` y `DeleteMin`: `O(log n)` por el camino de flotado o hundido. Si `InsertH` necesita redimensionar, esa inserción puntual cuesta `O(n)`; al duplicar capacidad, el costo amortizado de inserción sigue siendo `O(log n)`.
- `crearHeap`: `O(n)` con el algoritmo de hundir desde el último nodo interno.
- `destroyHeap`: `O(c)` por liberar el arreglo de capacidad `c` y `O(1)` por el encabezado.

En un Heap solo se impone el orden entre padres e hijos. Los hermanos no quedan necesariamente ordenados. En un BST, en cambio, todos los valores de la izquierda son menores y todos los de la derecha mayores; por eso el recorrido inorden produce valores crecientes.

### BST y AVL

Sea `n` la cantidad de nodos y `h` la altura:

- `insertT` y `belongsT`: `O(h)`. Si el BST se degenera, `h = n` y el peor caso es `O(n)`; en un árbol balanceado, `h = O(log n)`.
- `inOrder`: `O(n)` tiempo y `O(h)` espacio de pila.
- `breadthFirst`: `O(n)` tiempo y hasta `O(n)` espacio auxiliar.
- `esAVL`: `O(n)` tiempo y `O(h)` espacio de pila. El auxiliar devuelve `-1` cuando encuentra un nodo desbalanceado; así no se recalculan alturas y cada nodo se visita una sola vez.
- `destroyT`: `O(n)` tiempo y `O(h)` espacio de pila.

## Compilación y pruebas

El `main` de [ModeloParcialTADs.cpp](./ModeloParcialTADs.cpp) prueba duplicados, actualizaciones, estructuras vacías, redimensionamiento del Heap, construcción desde arreglo, recorridos del árbol y liberación de las estructuras. Si todas las aserciones se cumplen, imprime `Todas las pruebas pasaron.`.

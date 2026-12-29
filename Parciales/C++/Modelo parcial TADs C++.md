# Modelo de parcial integrador: TADs en C++

**Duración sugerida:** 3 horas  
**Puntaje total:** 10 puntos

El parcial integra TADs clásicos con los temas de C++ vistos en la cursada: representación e interfaz, punteros, memoria dinámica, arreglos, listas enlazadas, recursión y árboles.

## Contexto y convenciones

Se administran identificadores enteros de solicitudes. Se pide trabajar con `Stack`, `Queue`, `Set`, `Map`, `MultiSet`, una Priority Queue implementada con un min-Heap y árboles binarios de búsqueda.

- No se permite usar contenedores de la biblioteca estándar como `vector`, `list`, `map`, `set` o `priority_queue`. Se deben usar las representaciones indicadas, punteros y memoria dinámica.
- Las estructuras lineales tienen un encabezado propio, creado con `new`; por lo tanto, vacío se representa con un encabezado cuya lista está vacía. El árbol vacío se representa con `nullptr`.
- Cada estructura es propietaria de sus nodos y debe ofrecer una operación para liberar toda su memoria.
- Las operaciones parciales sobre una estructura vacía deben informar el error, por ejemplo lanzando `runtime_error`.
- Las claves del `Map` y los elementos del `Set` y el `MultiSet` son enteros. El `Map` asocia una clave a un valor entero.
- En el `Set` y en el árbol no se almacenan duplicados. Asociar una clave ya existente en el `Map` reemplaza su valor.
- El `MultiSet` guarda cantidades estrictamente positivas. Su unión suma cantidades y su intersección conserva el mínimo.
- El Heap es un min-Heap: el elemento de menor prioridad es el menor entero.

Los encabezados de los TADs pueden declararse con tipos opacos, como en la cursada:

```cpp
struct SetSt;
typedef SetSt* Set;
```

La representación concreta debe quedar en el `.cpp`, separada de la interfaz del `.h`. Para practicar en un único archivo, la solución incluye ambas partes juntas.

## Ejercicio 1 — Stack y Queue enlazadas (1.5 puntos)

Representar ambas estructuras con nodos enlazados:

```cpp
struct NodoInt {
    int elem;
    NodoInt* sig;
};
```

Implementar:

```cpp
Stack emptyStack();
void pushS(int x, Stack s);
int topS(Stack s);
int popS(Stack s);
void destroyStack(Stack s);

Queue emptyQ();
void Enqueue(int x, Queue q);
int firstQ(Queue q);
void Dequeue(Queue q);
void destroyQ(Queue q);
```

`popS` devuelve y elimina el tope. `Dequeue` elimina el primero, que puede consultarse previamente con `firstQ`. Mantener los invariantes de cantidad y, en la Queue, de primero y último. Liberar correctamente tanto el nodo como el encabezado.

## Ejercicio 2 — Set, Map y MultiSet (2.5 puntos)

Implementar un `Set` con una lista simplemente enlazada y las operaciones:

```cpp
Set emptyS();
bool belongsS(int x, Set s);
void AddS(int x, Set s);
void RemoveS(int x, Set s);
Set unionS(Set s1, Set s2);
void destroyS(Set s);
```

`AddS` no debe insertar duplicados. `unionS` debe devolver un Set nuevo sin modificar ni consumir los parámetros.

Implementar un `Map` con una lista de asociaciones y estas operaciones:

```cpp
Map emptyM();
void assocM(int clave, int valor, Map m);
bool lookupM(int clave, Map m, int* resultado);
void deleteM(int clave, Map m);
void destroyM(Map m);
```

`lookupM` devuelve `true` y escribe el valor en `*resultado` si la clave existe; si no existe, devuelve `false`. Se garantiza que `resultado` no es `nullptr`.

Representar el `MultiSet` usando un `Map` de elemento a cantidad. Implementar:

```cpp
MultiSet emptyMS();
void addMS(int x, MultiSet ms);
int occurrencesMS(int x, MultiSet ms);
MultiSet unionMS(MultiSet a, MultiSet b);
MultiSet intersectionMS(MultiSet a, MultiSet b);
void destroyMS(MultiSet ms);
```

La unión y la intersección deben devolver estructuras nuevas e independientes de sus argumentos.

## Ejercicio 3 — Priority Queue con min-Heap (2.5 puntos)

Implementar un Heap binario en un arreglo dinámico:

```cpp
struct HeapSt {
    int cantidad;
    int capacidad;
    int* elementos;
};
```

El arreglo usa índices desde `0`. Los hijos de la posición `i` están en `2*i+1` y `2*i+2`; su padre está en `(i-1)/2`.

Implementar:

```cpp
BinHeap emptyHeap();
BinHeap crearHeap(const int* elementos, int cantidad);
bool isEmptyHeap(BinHeap h);
int findMin(BinHeap h);
void InsertH(int x, BinHeap h);
void DeleteMin(BinHeap h);
void destroyHeap(BinHeap h);
```

`crearHeap` debe construir el Heap desde un arreglo usando el método de hundir desde los nodos internos, no insertando cada elemento de a uno. `InsertH` debe duplicar la capacidad cuando el arreglo se llena. `findMin` y `DeleteMin` son parciales si el Heap está vacío.

## Ejercicio 4 — BST, recorridos y balance AVL (2 puntos)

Representar un árbol con nodos que guardan un entero y dos punteros. Implementar:

```cpp
Tree insertT(Tree t, int x);
bool belongsT(Tree t, int x);
void inOrder(Tree t, ostream& out);
void breadthFirst(Tree t, ostream& out);
bool esAVL(Tree t);
void destroyT(Tree t);
```

- `insertT` conserva el invariante de BST e ignora valores repetidos.
- `inOrder` imprime los elementos en orden creciente.
- `breadthFirst` imprime por niveles, usando una Queue auxiliar de punteros a nodos. Esa Queue es propietaria de sus nodos auxiliares, no del árbol.
- El árbol recibido por `esAVL` fue creado con `insertT`. La función debe verificar en una sola recorrida que en cada nodo la diferencia de alturas de sus dos hijos es como máximo uno.

No se pide implementar inserción AVL ni rotaciones; sí reconocer y verificar su invariante de balance.

## Ejercicio 5 — Análisis y memoria (1.5 puntos)

Indicar:

1. Los costos temporales de las operaciones implementadas, distinguiendo el peor caso cuando corresponda.
2. Qué memoria libera cada operación `destroy...` y quién es dueño de los nodos.
3. Por qué `unionS`, `unionMS` e `intersectionMS` no deben devolver un alias a una de sus entradas.
4. Qué diferencia hay entre el Heap y el BST, y por qué el recorrido inorden ordena un BST pero no un Heap.

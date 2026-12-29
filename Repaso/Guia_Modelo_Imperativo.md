# Guía de patrones para el modelo imperativo

Guía de repaso en C++ basada en las clases y prácticas disponibles de TADs,
punteros, arrays, listas y árboles. Es un mapa de técnicas frecuentes, no una
predicción de todos los enunciados posibles. En cada ejercicio mandan la
interfaz, las precondiciones y los costos que indique el enunciado.

## 1. Método para encarar cualquier ejercicio

1. **Identificá tu rol.**
   - *Usuario de un TAD*: resolvé el problema usando solo su interfaz; no
     accedas a sus campos internos.
   - *Implementador*: podés recorrer y modificar la representación, pero tenés
     que preservar sus invariantes.
2. **Separá el contrato de la implementación.** Anotá propósito, parámetros,
   resultado, precondiciones, efectos y casos de error.
3. **Elegí y escribí la representación.** Definí qué significa cada campo y
   qué representa una estructura vacía.
4. **Escribí los invariantes antes de los mutadores.** El constructor los debe
   establecer; cada operación debe preservarlos.
5. **Resolvé primero los casos borde:** estructura vacía, un solo elemento,
   primer/último elemento, clave ausente, capacidad llena y puntero nulo.
6. **Dibujá los punteros antes de cambiar enlaces.** Para borrar, guardá los
   nodos que vas a necesitar antes de liberar memoria.
7. **Calculá los costos por separado:** tiempo, memoria auxiliar (stack) y
   cambios en memoria dinámica (heap).
8. **Probá una secuencia corta** que recorra los casos borde y vuelva a
   comprobar los invariantes.

### Esqueleto de un TAD

La interfaz declara el tipo opaco y sus operaciones; la representación queda
en el `.cpp`. Así el usuario depende del contrato, no de los campos.

```cpp
// Lista.h
struct ListaSt;
typedef ListaSt* Lista;

Lista crearLista();
void agregar(int x, Lista xs);
void destruirLista(Lista xs);
```

```cpp
// Lista.cpp
struct Nodo {
    int elem;
    Nodo* sig;
};

struct ListaSt {
    int cantidad;
    Nodo* primero;
    Nodo* ultimo;
};
```

No dupliques en el `.h` la definición interna si el tipo debe ser opaco. En
cambio, si el ejercicio entrega explícitamente la representación, respetala.

## 2. Punteros, memoria y costos

- Una variable local y un parámetro ocupan espacio en el *stack*. Un puntero
  local también es una variable del stack; el objeto obtenido con `new` vive
  en el *heap*.
- Pasar un puntero por valor copia la dirección. Cambiar `p->campo` modifica el
  mismo objeto y el cambio persiste; hacer `p = otro` solo cambia la copia
  local del puntero.
- Un `struct` pasado por valor se copia. Si se quiere modificar el estado
  compartido de un TAD, suele pasarse su puntero.
- `new T` se libera con `delete`; `new T[n]`, con `delete[]`.
- No devuelvas la dirección de una variable local: deja de existir al retornar.
- Después de `delete`, no leas ni recorras ese objeto. Antes de borrar un nodo,
  guardá su siguiente si vas a necesitarlo.
- Definí quién es dueño de cada objeto. Borrar un array de punteros no borra
  automáticamente los objetos apuntados; liberá cada objeto solo si el TAD es
  su dueño. No borres dos veces una misma dirección.

**Costos.** Sea `n` el tamaño de la estructura:

- Tiempo: contá comparaciones y pasos del peor caso. Un recorrido simple es
  `O(n)`; dos recorridos secuenciales siguen siendo `O(n)`; un recorrido
  completo dentro de otro suele ser `O(n²)`.
- Memoria auxiliar: variables locales constantes dan `O(1)`. La recursión
  agrega un frame por llamada: `O(h)` en árboles de altura `h`, `O(n)` si el
  árbol degenera.
- Memoria dinámica: contá lo que se reserva y lo que se libera. Una lista
  activa de `n` nodos ocupa `O(n)`; borrar un nodo libera `O(1)`; destruirla
  libera `O(n)`.
- Componé costos según la estructura concreta: buscar en una lista cuesta
  `O(n)`; buscar en un BST cuesta `O(h)`, no siempre `O(log n)`.
- En un ciclo que repite `n` veces una operación `O(f(n))`, multiplicá:
  `O(n * f(n))`. En secuencia, sumá y luego absorbé el término menor.

### Cómo redactar costos en el examen

Usá esta receta, en este orden:

1. **Nombrá los tamaños relevantes.** Ejemplo: `n` = nodos de la lista,
   `h` = altura del árbol, `k` = elementos del conjunto.
2. **Descomponé la función** en recorridos, operaciones de TAD y estructuras
   creadas. No supongas que una operación abstracta es constante: mirá su
   interfaz/implementación.
3. **Contá el peor caso**, salvo que pidan promedio o amortizado. Un recorrido
   completo da `O(n)`; un recorrido de `n` pasos que en cada paso busca en una
   lista de hasta `n` elementos da `O(n²)`.
4. **Escribí por separado** costo operacional, memoria estática/auxiliar y
   memoria dinámica. Sumá secuencias, multiplicá repeticiones y simplificá.
5. Si la función usa TADs como usuario, sustituí cada operación por el costo
   especificado en su interfaz y componé esos costos.

Plantilla breve para entregar:

```text
Sea n la cantidad de ... La función recorre ... una vez y cada iteración hace
..., cuyo costo es ... Por lo tanto, el costo operacional en el peor caso es
O(...).
Memoria estática/auxiliar: usa ... variables / ... llamadas recursivas, luego
O(...).
Memoria dinámica: crea ... nodos/elementos que permanecen en la estructura,
luego O(...). No reserva memoria dinámica / libera ... [si corresponde].
```

Ejemplos de redacción:

- Búsqueda en lista: “En el peor caso visita los `n` nodos. Costo operacional
  `O(n)`. Usa un puntero auxiliar, memoria estática `O(1)`. No reserva memoria
  dinámica, `O(1)` adicional.”
- Recorrido recursivo de árbol: “Visita los `n` nodos una vez: operacional
  `O(n)`. La pila tiene una llamada por nivel: memoria estática `O(h)`.
  No crea nodos: memoria dinámica adicional `O(1)`.”
- Copia de lista: “Visita `n` nodos y crea un nodo por elemento: operacional
  `O(n)`, memoria estática `O(1)` si es iterativa y memoria dinámica
  `O(n)` para la copia.”

No mezcles **memoria dinámica total resultante** con **memoria auxiliar**:
una operación que devuelve una lista de `n` elementos puede tener `O(n)` de
heap de salida aunque use solo `O(1)` de auxiliares. Si el curso separa
memoria estática como variables/stack y dinámica como heap, indicá esas
categorías con ese sentido.

### Cómo redactar invariantes

Un invariante describe condiciones que deben ser ciertas **antes y después de
cada operación pública** para toda representación válida. Para redactarlo:

1. Enumerá los campos y qué representa cada uno.
2. Escribí qué valores tienen en el caso vacío.
3. Relacioná contadores, nodos, extremos e índices.
4. Agregá las propiedades de orden/unicidad y los enlaces entre referencias.
5. Comprobá que el constructor los establece y que cada mutador los preserva.

Plantilla copiable:

```text
Invariante de representación:
- ... representa ...
- La estructura está vacía sii ...
- Si no está vacía, ...
- cantidad coincide con ... y todos los ... son alcanzables desde ...
- Para cada ... se cumple ...
```

Ejemplo para una lista simplemente enlazada:

```text
- cantidad == 0 sii primero == nullptr y ultimo == nullptr.
- Si cantidad > 0, primero y ultimo no son nulos y ultimo->sig == nullptr.
- Desde primero se alcanzan exactamente cantidad nodos; el último alcanzado
  es ultimo.
```

Ejemplo para un índice secundario: “Cada clave del mapa de personas referencia
una persona existente; cada persona figura exactamente en los conjuntos de
sectores a los que está asignada. Ambos índices representan la misma relación.”
No pongas como invariante una regla del usuario (por ejemplo, “el nombre no
está repetido” si eso es solo una precondición) ni una propiedad que no depende
de la representación.

## 3. Ciclos, recursión, registros y arrays

### Ciclos y recursión

En un ciclo, identificá qué parte ya procesaste y qué acumula el resultado.
Por ejemplo, para sumar un intervalo, `i` marca el próximo número y `total`
contiene la suma anterior a `i`. Asegurá que cada vuelta avance y que la
condición termine.

Para una recursión:

1. Definí un caso base que no haga otra llamada.
2. En el caso general, reducí el problema (por ejemplo, `n` pasa a `n-1` o se
   consume un carácter).
3. Decidí si combinás el resultado al volver o antes de llamar. Eso determina
   el orden de impresión.

Patrones que aparecen en la práctica:

```cpp
// n >= 0
int factorial(int n) {
    int resultado = 1;
    for (int i = 2; i <= n; i++) resultado *= i;
    return resultado;
}

// n <= m
int sumaDesdeHasta(int n, int m) {
    if (n == m) return n;
    return n + sumaDesdeHasta(n + 1, m);
}
```

La versión iterativa de una tarea de `n` pasos suele usar `O(n)` tiempo y
`O(1)` memoria auxiliar. La recursiva suele mantener el mismo tiempo, pero
agrega `O(n)` frames de stack. Para imprimir de `n` a 0, imprimí antes de la
llamada recursiva; para imprimir de 0 a `n`, imprimí al volver.

Para recorrer un string, usá índices desde 0 y límites estrictos:

```cpp
int i = 0;
while (i < s.size() && s[i] != buscado) i++;
bool aparece = i < s.size();
```

Pertenencia termina al encontrar o agotar el string; apariciones recorre todo
y cuenta coincidencias. Ambos cuestan `O(L)` para longitud `L`. En un string
estilo C (`char[]`) el fin se detecta con `'\0'`; `std::string` ofrece
`size()`.

### Registros

Para un `struct` sencillo, el constructor inicializa cada campo, los
observadores devuelven un campo y los transformadores cambian o construyen un
registro nuevo según el contrato. En pares, por ejemplo, `swap` intercambia
campos; en fracciones, multiplicar es multiplicar numeradores y
denominadores. Anotá precondiciones como denominador distinto de cero.

Para simplificar fracciones, el patrón es calcular el MCD con Euclides y
dividir numerador y denominador por él; tratá el signo de manera consistente.
Para sumar, usá denominador común. No dividas por cero ni confundas el campo
`denominador` con el resultado de la división.

Un registro pasado por valor se copia. Un registro pasado por puntero permite
mutar el objeto original. No supongas que una asignación a una copia cambia
la variable del llamador.

### Array de tamaño fijo

El acceso por índice es `O(1)`; recorrer o buscar es `O(n)`. Revisá siempre
`0 <= i < cantidad` antes de acceder. No confundas el índice con la cantidad:
el último índice ocupado es `cantidad - 1`.

Para una función que filtra un array y debe devolver un array de tamaño exacto,
un patrón seguro es:

1. Primer recorrido: contar cuántos elementos cumplen.
2. Reservar un resultado de ese tamaño.
3. Segundo recorrido: copiar los elementos que cumplen.

El tiempo es `O(n)`, la memoria dinámica del resultado `O(k)` (si `k` es la
cantidad seleccionada) y la memoria auxiliar `O(1)`.

Ejemplo típico: obtener los **máximos prefijos**. Mantener el máximo visto y
agregar `x` al resultado solamente si `x` es mayor que ese máximo. El material
de parciales incluye el caso “ascendente”.

### ArrayList con capacidad

Representación típica: `cantidad`, `capacidad`, `elementos`.

```text
0 <= cantidad <= capacidad
los elementos válidos están en [0, cantidad)
```

- `get/set`: `O(1)`.
- Búsqueda: `O(n)`.
- Agregar al final: si hay lugar, `O(1)`; si está lleno, reservar un array
  mayor, copiar los `cantidad` elementos válidos, liberar el viejo y agregar.
  Esa inserción puede costar `O(n)` en el peor caso; duplicar la capacidad da
  `O(1)` amortizado por inserción.
- Quitar el último: `O(1)`. Quitar por índice requiere desplazar elementos:
  `O(n)`.
- Al reducir la capacidad, decidí explícitamente qué pasa si queda por debajo
  de `cantidad`: rechazarlo o truncar la lista y actualizar `cantidad`.

Para redimensionar, no copies elementos no inicializados: copiá los que están
en el rango válido. El array se libera con `delete[]`.

Esqueleto de redimensión y agregado automático (ejemplo con enteros):

```cpp
struct ArrayList {
    int cantidad;
    int capacidad;
    int* elementos;
};

// Precondición: nuevaCapacidad >= cantidad.
void redimensionar(ArrayList* xs, int nuevaCapacidad) {
    int* nuevos = nuevaCapacidad == 0 ? nullptr : new int[nuevaCapacidad];
    for (int i = 0; i < xs->cantidad; i++)
        nuevos[i] = xs->elementos[i];

    delete[] xs->elementos;
    xs->elementos = nuevos;
    xs->capacidad = nuevaCapacidad;
}

void agregarAlFinal(ArrayList* xs, int x) {
    if (xs->cantidad == xs->capacidad) {
        int nuevaCapacidad = xs->capacidad == 0 ? 1 : 2 * xs->capacidad;
        redimensionar(xs, nuevaCapacidad);
    }
    xs->elementos[xs->cantidad] = x;
    xs->cantidad++;
}
```

El orden importa: reservar el array nuevo, copiar los `cantidad` elementos,
liberar el anterior y actualizar el puntero/capacidad. La copia ocurre antes
del `delete[]` porque los datos todavía están en el array viejo. Redimensionar
cuesta `O(cantidad)` tiempo y durante la copia hay ambos arrays vivos
(`O(capacidad nueva)` de memoria dinámica); al terminar, queda uno solo.
Agregar sin redimensionar cuesta `O(1)`; con duplicación, agregar al final
cuesta `O(1)` amortizado y `O(n)` en el peor caso individual.

### TADs compuestos y propiedad

Si un catálogo guarda un array de juegos y cada posición tiene un `Juego*`,
distinguí dos recursos: el array de nodos y los objetos `Juego`.

- Al crecer, copiá los punteros al array nuevo; no clones los juegos. Liberá
  el array viejo con `delete[]`.
- Si el catálogo es dueño de los juegos, su destructor recorre `cantidad`,
  destruye cada juego, libera el array y finalmente el catálogo.
- Si solo recibe punteros prestados, destruye el array pero no los juegos.

Esta decisión debe aparecer en el contrato/invariante. Es la misma pregunta
para entrenadores con arrays de Pokémon, tableros con celdas y cualquier TAD
que almacene punteros a otros TADs.

### Matrices

Se puede usar un único array dinámico y traducir `(fila, columna)` a una
posición lineal. Si se guarda por filas:

```text
indice = fila * cantidadColumnas + columna
```

La clase de Gobstones disponible usa otro orden:
`fila + columna * cantidadFilas`. Cualquiera sirve si se usa consistentemente
al inicializar, leer y modificar. Validá ambos límites de la coordenada.

## 4. Listas enlazadas

### Lista simplemente enlazada

Nodo: dato y `sig`. La lista puede guardar `cantidad`, `primero` y, si se quiere
agregar al final en `O(1)`, `ultimo`.

Invariantes usuales:

- Vacía: `cantidad == 0`, `primero == nullptr` y `ultimo == nullptr`.
- No vacía: `primero` y `ultimo` no nulos, `ultimo->sig == nullptr`.
- Desde `primero` se alcanzan exactamente `cantidad` nodos y el último es
  `ultimo`.

Patrones:

| Operación | Idea | Costo con `primero` y `ultimo` |
|---|---|---:|
| Crear vacía | inicializar cantidad en 0 y ambos punteros en nulo | `O(1)` |
| Agregar al principio | nuevo apunta al viejo primero; actualizar primero; si estaba vacía, también último | `O(1)` |
| Agregar al final | último apunta al nuevo; actualizar último; caso vacío actualiza ambos | `O(1)` |
| Quitar primero | guardar viejo primero; avanzar primero; si queda vacía, último nulo; borrar viejo | `O(1)` |
| Buscar / pertenece | avanzar hasta encontrar o llegar a nulo | `O(n)` |
| Longitud | devolver contador mantenido | `O(1)` |
| Destruir | guardar siguiente, borrar actual y avanzar | `O(n)` |

Para quitar un valor arbitrario, mantené `anterior` y `actual`. Al encontrarlo:

1. Si `anterior` es nulo, actualizá `primero`; si no, enlazá
   `anterior->sig = actual->sig`.
2. Si `actual == ultimo`, actualizá `ultimo = anterior`.
3. Decrementá la cantidad y borrá `actual`.

Si no aparece, no modifiques nada. Probá explícitamente quitar el primero, el
último, el único y un valor ausente.

Esqueleto iterativo (eliminación de la primera ocurrencia):

```cpp
struct Nodo {
    int elem;
    Nodo* sig;
};
struct Lista {
    int cantidad;
    Nodo* primero;
    Nodo* ultimo;
};

void agregarAlFinal(Lista* l, int x) {
    Nodo* n = new Nodo{x, nullptr};
    if (l->ultimo == nullptr) l->primero = n;
    else l->ultimo->sig = n;
    l->ultimo = n;
    l->cantidad++;
}

bool pertenece(Lista* l, int x) {
    Nodo* act = l->primero;
    while (act != nullptr && act->elem != x) act = act->sig;
    return act != nullptr;
}

// Quita la primera ocurrencia de x; devuelve false si no está.
bool quitar(Lista* l, int x) {
    Nodo* anterior = nullptr;
    Nodo* actual = l->primero;
    while (actual != nullptr && actual->elem != x) {
        anterior = actual;
        actual = actual->sig;
    }
    if (actual == nullptr) return false;

    if (anterior == nullptr) l->primero = actual->sig;
    else anterior->sig = actual->sig;
    if (actual == l->ultimo) l->ultimo = anterior;
    delete actual;
    l->cantidad--;
    return true;
}
```

`anterior` comienza en `nullptr` porque todavía no se avanzó desde el primer
nodo. Si el valor buscado está en el primero, sigue siendo nulo: no hay nodo
anterior cuyo enlace se pueda cambiar, así que hay que mover `primero` al
siguiente. Si el nodo está más adelante, `anterior->sig` lo saltea. Al quitar
el último, también se mueve `ultimo` a `anterior`; esto cubre que la lista
quede vacía cuando se quitó su único nodo.

Agregado al final usa `new Nodo{x, nullptr}`; si estaba vacía, actualizá
`primero`, si no, enlazá `ultimo->sig`; después actualizá `ultimo` y
`cantidad`. Destructor de la lista:

```cpp
void destruir(Lista* l) {
    Nodo* act = l->primero;
    while (act != nullptr) {
        Nodo* sig = act->sig;
        delete act;
        act = sig;
    }
    delete l;
}
```

Ese `delete l` corresponde a un handle creado dinámicamente por el constructor;
si `Lista` fuera una variable local, liberá los nodos pero no el propio handle.
Tras destruir, el puntero del llamador queda inválido; no lo uses de nuevo.

### Recorridos, copia y reversa

- Iterador: guarda un puntero al nodo actual. Inicia en `primero`, avanza por
  `sig` y termina en nulo. El iterador no debe liberar la lista. Si se borra
  su nodo actual, queda invalidado.
- `toArray`: recorrer una vez y copiar a posiciones `0..n-1`; `O(n)` tiempo y
  `O(n)` memoria dinámica del resultado.
- `fromArray`: crear nodos en orden usando un puntero al último para que cada
  inserción sea `O(1)`; total `O(n)`.
- `copy`: si se agrega al final sin puntero `ultimo`, puede ser `O(n²)`; con
  `ultimo`, es `O(n)`.
- `reverse` in-place: llevar `anterior`, `actual`, `siguiente`; guardar el
  siguiente, invertir el enlace, avanzar. Al final, el viejo primero es el
  nuevo último y el último `anterior` es el nuevo primero. Tiempo `O(n)`,
  auxiliar `O(1)`, sin crear nodos.
- `append`/merge puede ser `O(1)` si ambas listas guardan primero, último y
  cantidad: enlazá los extremos y transferí los nodos. Tratá por separado las
  listas vacías. Si la segunda se consume, liberá su encabezado, no sus nodos
  transferidos.

### Pila, cola y conjunto con nodos

- **Pila (LIFO):** apilar y desapilar en el mismo extremo; `O(1)`.
- **Cola (FIFO):** guardar primero y último; encolar al final y desencolar del
  principio, ambos `O(1)`. Al quitar el único nodo, ambos punteros vuelven a
  nulo.
- **Merge de colas:** con extremos, enlazar `ultimo1->sig = primero2`, sumar
  cantidades y transferir nodos en `O(1)`, atendiendo los casos vacíos.
- **Set como lista sin repetidos:** buscar antes de agregar; pertenencia,
  inserción y borrado son `O(n)` si no hay índice auxiliar.

### Ronda circular simple

Representación mínima: `Ronda { Nodo* actual; int cantidad; }`; el nodo guarda
`elem` y `sig`. Vacía: `cantidad == 0` y `actual == nullptr`. No vacía: el
recorrido desde `actual` vuelve a `actual` tras exactamente `cantidad` pasos.

```cpp
struct NodoR {
    int elem;
    NodoR* sig;
};
struct Ronda {
    NodoR* actual;
    int cantidad;
};

void agregarDespues(Ronda* r, int x) {
    NodoR* n = new NodoR{x, nullptr};
    if (r->actual == nullptr) {
        n->sig = n;
        r->actual = n;
    } else {
        n->sig = r->actual->sig;
        r->actual->sig = n;
        r->actual = n;
    }
    r->cantidad++;
}

void quitarActual(Ronda* r) {
    // Precondición: r->cantidad > 0.
    if (r->cantidad == 1) {
        delete r->actual;
        r->actual = nullptr;
    } else {
        NodoR* anterior = r->actual;
        while (anterior->sig != r->actual) anterior = anterior->sig;
        NodoR* viejo = r->actual;
        anterior->sig = viejo->sig;
        r->actual = anterior;
        delete viejo;
    }
    r->cantidad--;
}
```

El recorrido para localizar el anterior cuesta `O(n)` porque la ronda simple
no tiene enlace inverso; agregar después de `actual` y quitar con un puntero al
anterior disponible son `O(1)`. La regla de dónde queda `actual` tras borrar
depende del contrato.

### Ronda circular doble

Cada nodo tiene `next` y `prev`, y cada enlace debe ser recíproco:
`x->next->prev == x` y `x->prev->next == x`. En una ronda de un nodo, ambos
enlaces apuntan al mismo nodo; una ronda vacía tiene `current == nullptr`.

- Insertar después de `current`: enlazar el nuevo entre `current` y su
  siguiente, actualizando los dos sentidos; luego hacerlo `current`.
- Quitar `current`: si es el único, dejar la ronda vacía. Si no, conectar
  previo con siguiente y dejar `current` en el previo (según el contrato del
  ejercicio).
- Mover `k` lugares: seguir `next` si `k > 0`, `prev` si `k < 0`; costo
  `O(|k|)`.
- Medir longitud: recorrer hasta volver al nodo inicial; no se busca `nullptr`
  en una estructura circular.

Esqueleto para insertar después de `actual` y quitarlo (en la baja, el cursor
queda en el anterior):

```cpp
struct NodoD {
    int elem;
    NodoD* sig;
    NodoD* ant;
};
struct RondaD {
    NodoD* actual;
    int cantidad;
};

void insertarDespues(RondaD* r, int x) {
    NodoD* n = new NodoD{x, r->actual->sig, r->actual};
    r->actual->sig->ant = n;
    r->actual->sig = n;
    r->actual = n;
    r->cantidad++;
}

void quitarActual(RondaD* r) {
    // Precondición: r->cantidad > 0.
    NodoD* viejo = r->actual;
    if (r->cantidad == 1) {
        r->actual = nullptr;
    } else {
        viejo->ant->sig = viejo->sig;
        viejo->sig->ant = viejo->ant;
        r->actual = viejo->ant;
    }
    delete viejo;
    r->cantidad--;
}
```

La inserción requiere una ronda no vacía; para insertar en una ronda vacía,
creá un nodo cuyos dos enlaces se apunten a sí mismo. Ambas operaciones
requieren `O(1)` tiempo y crean/liberan un nodo (`O(1)` de memoria dinámica).

No confundas esta ronda doble con `RondaMate`: esa representación es una lista
circular simple que además mantiene punteros de rol (`cebador`,
`ultimoQueTomo`) y contador. Si se borra uno de esos nodos, hay que actualizar
los punteros especiales antes de liberarlo.

### Cursor y marcas

Una cola de reproducción puede guardar `primero`, `ultimo`, `actual` y un
array de marcas `Nodo*`.

- Mover `actual` no mueve los nodos ni las marcas.
- Una marca no nula debe seguir apuntando a un nodo alcanzable desde
  `primero`. Si se borra ese nodo, hay que invalidar o actualizar las marcas
  que lo referencian.
- Para un array de `MAXMARCAS` marcas, los índices válidos son
  `0 <= k < MAXMARCAS` (no `k <= MAXMARCAS`).
- Contar elementos posteriores a `actual` es un recorrido desde
  `actual->next` hasta `nullptr`; requiere que `actual` exista o que el caso
  vacío se resuelva primero.

## 5. Árboles binarios

Representación típica:

```cpp
struct NodoT {
    int valor;
    NodoT* izq;
    NodoT* der;
};
typedef NodoT* Tree;
```

Árbol vacío: `nullptr`. Constructor: reservar un nodo y guardar el valor y las
raíces de los subárboles. Si el TAD es propietario, cada nodo se libera una
sola vez.

### Recursión estructural

Para una función que calcula un resultado, el patrón es:

```text
si árbol vacío: devolver el caso base
si no:
    resolver con valor de raíz y resultados de izq y der
```

Ejemplos:

```cpp
int sizeT(Tree t) {
    if (t == nullptr) return 0;
    return 1 + sizeT(t->izq) + sizeT(t->der);
}
```

- suma: base `0`; combinar `valor + suma(izq) + suma(der)`.
- tamaño: base `0`; combinar `1 + tamaño(izq) + tamaño(der)`.
- pertenencia: base falso; revisar raíz o buscar en los hijos.
- apariciones: sumar la coincidencia de la raíz y los resultados de ambos
  subárboles.
- altura: base `0` si altura se mide en nodos vacíos; si no,
  `1 + max(altura(izq), altura(der))`. Indicá la convención.
- hoja: ambos hijos vacíos.
- modificar todos los valores: si no es vacío, cambiar raíz y recursar en
  ambos hijos.
- liberar: liberar izquierdo, derecho y recién después la raíz (postorden).

Un recorrido que visita todos los nodos suele costar `O(n)` tiempo. La
recursión usa `O(h)` memoria auxiliar, con `h` altura del árbol. Crear la
respuesta también puede ocupar memoria dinámica proporcional al resultado.
Evitá concatenar repetidamente listas con costo lineal: un acumulador o una
lista con agregado eficiente evita el `O(n²)`.

### DFS y BFS

- **DFS/profundidad:** procesar raíz e hijos recursivamente, o usar una pila.
  La pila explícita guarda los nodos pendientes; si se quiere priorizar
  izquierda, se apila primero derecha y después izquierda.
- **BFS/ancho:** usar una cola de árboles pendientes. Encolar la raíz si no es
  vacía; desencolar, procesar y encolar hijos no vacíos (izquierdo y luego
  derecho). Tiempo `O(n)`; memoria auxiliar `O(w)`, donde `w` es el ancho máximo
  del árbol.
- `levelN`: bajar un nivel en cada llamada; en nivel 0 devolver/procesar la
  raíz. También puede hacerse BFS llevando junto a cada árbol su nivel.

En un recorrido iterativo, no encoles subárboles vacíos si la interfaz de la
cola de árboles no los admite.

Esqueleto recursivo para DFS preorden y BFS por niveles. `procesar(valor)` es
un marcador para la acción que pida el ejercicio: por ejemplo, imprimir el
valor, sumarlo a un acumulador o comprobar una condición. En DFS se aplica al
nodo actual antes de bajar a sus hijos (raíz-izquierda-derecha); en BFS se
aplica al nodo que sale de la cola (nivel por nivel). Para BFS se usa
`std::queue`; en el parcial se puede reemplazar por el TAD `Queue` visto en
clase.

```cpp
void dfsPreorden(Tree t) {
    if (t == nullptr) return;
    procesar(t->valor); // Acción sobre este nodo al visitarlo en DFS.
    dfsPreorden(t->izq);
    dfsPreorden(t->der);
}

void bfs(Tree raiz) {
    if (raiz == nullptr) return;
    std::queue<Tree> pendientes;
    pendientes.push(raiz);
    while (!pendientes.empty()) {
        Tree t = pendientes.front();
        pendientes.pop();
        procesar(t->valor); // Acción sobre este nodo al retirarlo de la cola.
        if (t->izq != nullptr) pendientes.push(t->izq);
        if (t->der != nullptr) pendientes.push(t->der);
    }
}
```

DFS visita cada nodo una vez: operacional `O(n)`, stack `O(h)`. BFS también
es `O(n)` operacional y usa `O(w)` memoria auxiliar para la cola, donde `w`
es el ancho máximo. Inorden procesa izquierda-raíz-derecha; postorden procesa
izquierda-derecha-raíz. Elegí el orden según lo que pide el resultado.

## 6. BST y AVL

Un **BST** mantiene, para cada nodo, claves menores en el subárbol izquierdo y
mayores en el derecho (si no se permiten duplicados). Operaciones:

- Buscar: comparar con la raíz y seguir **una sola rama**.
- Insertar: seguir la rama determinada por comparaciones hasta encontrar un
  vacío.
- Mínimo/máximo: seguir todo a la izquierda/derecha.
- Borrar:
  1. Hoja: reemplazar por vacío.
  2. Un hijo: reemplazar el nodo por ese hijo.
  3. Dos hijos: subir el mínimo del derecho o el máximo del izquierdo; después
     borrar ese reemplazo de su posición original.
- Predecesor menor que `x`: al encontrar un nodo `< x`, guardarlo como
  candidato e ir a la derecha; si es `>= x`, ir a la izquierda. Sucesor mayor
  es simétrico.

Esqueletos para buscar e insertar en un BST de enteros sin duplicados. Como
insertar puede cambiar la raíz, asigná el resultado: `raiz = insertar(raiz,x)`.

```cpp
bool perteneceBST(Tree t, int x) {
    if (t == nullptr) return false;
    if (x == t->valor) return true;
    if (x < t->valor) return perteneceBST(t->izq, x);
    return perteneceBST(t->der, x);
}

Tree insertarBST(Tree t, int x) {
    if (t == nullptr) return new NodoT{x, nullptr, nullptr};
    if (x < t->valor) t->izq = insertarBST(t->izq, x);
    else if (x > t->valor) t->der = insertarBST(t->der, x);
    return t;
}
```

Ambas operaciones cuestan `O(h)` tiempo y `O(h)` memoria auxiliar por
recursión; `h` puede ser `n` si el BST está degenerado. Insertar crea un nodo
si la clave no existía (`O(1)` de memoria dinámica adicional).

Esqueleto de borrado para un BST de enteros sin duplicados. La función devuelve
la nueva raíz porque el nodo eliminado podría ser la raíz del árbol o de un
subárbol:

```cpp
Tree borrar(Tree t, int x) {
    if (t == nullptr) return nullptr;
    if (x < t->valor) {
        t->izq = borrar(t->izq, x);
    } else if (x > t->valor) {
        t->der = borrar(t->der, x);
    } else if (t->izq == nullptr || t->der == nullptr) {
        Tree hijo = (t->izq != nullptr) ? t->izq : t->der;
        delete t;
        return hijo;
    } else {
        Tree sucesor = t->der;
        while (sucesor->izq != nullptr) sucesor = sucesor->izq;
        t->valor = sucesor->valor;
        t->der = borrar(t->der, sucesor->valor);
    }
    return t;
}
```

Si el nodo guarda más datos además de la clave, al reemplazarlo hay que copiar
el registro completo que corresponde, no solo el entero.

El costo de estas operaciones es `O(h)`: `O(log n)` si el árbol está
balanceado, pero `O(n)` en el peor caso de un BST degenerado. No afirmes
`O(log n)` sin la hipótesis de balance.

Para validar que un árbol es BST, una opción clara es llevar límites inferiores
y superiores permitidos durante una sola recursión (`O(n)`). Una solución que
calcula mínimos/máximos repetidamente puede costar `O(n²)`.

### AVL: concepto y operaciones

Un AVL es un BST que además mantiene, en **cada nodo**, un factor de balance
entre `-1` y `1`, calculado como
`altura(izq) - altura(der)`. Las rotaciones restauran esa condición después
de insertar o borrar. La altura queda `O(log n)`, por lo que búsqueda,
inserción y borrado cuestan `O(log n)` en el peor caso. Un nodo debe guardar
su altura (o factor de balance); estos metadatos también forman parte del
invariante: la altura almacenada coincide con `1 + max(alturas de hijos)`.

En las inserciones/bajas, primero se modifica recursivamente el subárbol,
después se actualiza la altura y finalmente se rebalancea al volver por el
camino. Los cuatro casos se reconocen así:

| Desbalance | Condición del hijo pesado | Corrección |
|---|---|---|
| izquierda-izquierda (LL) | hijo izquierdo con balance `>= 0` | rotación derecha |
| izquierda-derecha (LR) | hijo izquierdo con balance `< 0` | izquierda sobre hijo, luego derecha |
| derecha-derecha (RR) | hijo derecho con balance `<= 0` | rotación izquierda |
| derecha-izquierda (RL) | hijo derecho con balance `> 0` | derecha sobre hijo, luego izquierda |

Esqueleto de las rotaciones y rebalanceo. `TreeAVL` usa la misma forma de nodo
que el BST, con un campo adicional `altura`:

```cpp
struct NodoAVL {
    int valor;
    int altura;
    NodoAVL* izq;
    NodoAVL* der;
};
typedef NodoAVL* TreeAVL;

int altura(TreeAVL t) { return t == nullptr ? 0 : t->altura; }
int balance(TreeAVL t) {
    return t == nullptr ? 0 : altura(t->izq) - altura(t->der);
}
void actualizarAltura(TreeAVL t) {
    t->altura = 1 + std::max(altura(t->izq), altura(t->der));
}

TreeAVL rotarDerecha(TreeAVL y) {
    TreeAVL x = y->izq;
    TreeAVL medio = x->der;
    x->der = y;
    y->izq = medio;
    actualizarAltura(y);
    actualizarAltura(x);
    return x;
}

TreeAVL rotarIzquierda(TreeAVL x) {
    TreeAVL y = x->der;
    TreeAVL medio = y->izq;
    y->izq = x;
    x->der = medio;
    actualizarAltura(x);
    actualizarAltura(y);
    return y;
}

TreeAVL rebalancear(TreeAVL t) {
    if (t == nullptr) return nullptr;
    actualizarAltura(t);
    int b = balance(t);
    if (b > 1) {
        if (balance(t->izq) < 0) t->izq = rotarIzquierda(t->izq);
        return rotarDerecha(t);
    }
    if (b < -1) {
        if (balance(t->der) > 0) t->der = rotarDerecha(t->der);
        return rotarIzquierda(t);
    }
    return t;
}
```

En una rotación, primero cambiá los enlaces y luego recalculá la altura del
nodo que quedó abajo y después la del que quedó arriba. La búsqueda AVL es la
misma que en BST. La inserción y borrado deben devolver la nueva raíz del
subárbol, igual que las versiones BST:

```cpp
TreeAVL insertarAVL(TreeAVL t, int x) {
    if (t == nullptr) return new NodoAVL{x, 1, nullptr, nullptr};
    if (x < t->valor) t->izq = insertarAVL(t->izq, x);
    else if (x > t->valor) t->der = insertarAVL(t->der, x);
    else return t;
    return rebalancear(t);
}

bool perteneceAVL(TreeAVL t, int x) {
    if (t == nullptr) return false;
    if (x == t->valor) return true;
    if (x < t->valor) return perteneceAVL(t->izq, x);
    return perteneceAVL(t->der, x);
}

TreeAVL minimoAVL(TreeAVL t) {
    while (t->izq != nullptr) t = t->izq;
    return t;
}

TreeAVL borrarAVL(TreeAVL t, int x) {
    if (t == nullptr) return nullptr;
    if (x < t->valor) t->izq = borrarAVL(t->izq, x);
    else if (x > t->valor) t->der = borrarAVL(t->der, x);
    else if (t->izq == nullptr || t->der == nullptr) {
        TreeAVL hijo = (t->izq != nullptr) ? t->izq : t->der;
        delete t;
        return hijo;
    } else {
        TreeAVL sucesor = minimoAVL(t->der);
        t->valor = sucesor->valor;
        t->der = borrarAVL(t->der, sucesor->valor);
    }
    return rebalancear(t);
}
```

Actualizá la raíz tras cada operación: `raiz = insertarAVL(raiz,x)` o
`raiz = borrarAVL(raiz,x)`. Cada operación sigue un camino de altura
`O(log n)` y hace trabajo constante por nivel: tiempo `O(log n)`, memoria
auxiliar `O(log n)`. Insertar crea a lo sumo un nodo; borrar libera a lo sumo
uno, así que el cambio de memoria dinámica es `O(1)`.

## 7. Heaps y colas de prioridad

Una **min-heap** cumple:

1. Es completa: todos los niveles salvo el último están completos, y el último
   se llena de izquierda a derecha.
2. Cada padre es menor o igual que sus hijos; por eso la raíz es el mínimo.

La heap **no** es un BST: no exige que todos los elementos de la izquierda
sean menores que todos los de la derecha.

Con array indexado desde 1:

```text
padre(i) = i / 2
hijoIzq(i) = 2*i
hijoDer(i) = 2*i + 1
```

Con índice desde 0 cambian las fórmulas: padre `(i-1)/2`, hijos `2*i+1` y
`2*i+2`. No mezcles convenciones. En la variante de la teoría, `elems[0]`
puede ser un centinela; `curSize` cuenta los elementos desde la posición 1.

- `findMin`: leer la raíz, `O(1)`.
- Insertar: poner al final para conservar completitud; flotar mientras sea
  menor que el padre. `O(log n)`.
- Borrar mínimo: guardar raíz; mover el último a la raíz; disminuir tamaño;
  hundir intercambiando con el hijo menor mientras lo viole. `O(log n)`.
- Una cola de prioridad implementada como heap da `O(log n)` para insertar y
  borrar mínimo, `O(1)` para consultar mínimo. HeapSort con `n` inserciones y
  `n` borrados mínimos cuesta `O(n log n)` y `O(n)` de memoria dinámica para
  la heap/salida. HeapSort in-place, si entra en el temario, puede usar
  `O(1)` de memoria auxiliar.
- Construir la heap desde un array mediante hundimiento desde los padres
  internos cuesta `O(n)`; insertar los `n` elementos de a uno cuesta
  `O(n log n)`.

Si el array subyacente puede redimensionarse, una operación de inserción justo
cuando está lleno puede copiar `O(n)` elementos; con duplicación de capacidad
el costo total amortizado de insertar en la heap es `O(log n)`: flotar cuesta
`O(log n)` por inserción, y el crecimiento del array cuesta `O(1)` amortizado.
La razón del último costo es que, al duplicar capacidad, las copias acumuladas
en muchas inserciones forman una serie geométrica (`1 + 2 + 4 + ... < 2n`),
así que el trabajo de copiado repartido entre esas inserciones es constante
por inserción. Una inserción particular que justo redimensiona aún puede
costar `O(n)`.

Esqueleto de min-heap en array **indexado desde 1**. Se supone que hay espacio
disponible y que `n` es la cantidad actual. `int& n` significa que `n` se pasa
por referencia: la función recibe el contador original, no una copia, y al
incrementarlo/decrementarlo modifica la variable del llamador. Sin `&`, la
función modificaría solo una copia del contador.

```cpp
void insertarHeap(int H[], int& n, int x) {
    int i = ++n;
    while (i > 1 && x < H[i / 2]) {
        H[i] = H[i / 2];
        i /= 2;
    }
    H[i] = x;
}

int minimoHeap(const int H[]) { return H[1]; } // precondición: heap no vacía

void hundir(int H[], int n, int i) {
    while (2 * i <= n) {
        int hijo = 2 * i;
        if (hijo + 1 <= n && H[hijo + 1] < H[hijo]) hijo++;
        if (H[i] <= H[hijo]) break;
        int tmp = H[i];
        H[i] = H[hijo];
        H[hijo] = tmp;
        i = hijo;
    }
}

int borrarMinimo(int H[], int& n) {
    int minimo = H[1]; // precondición: n > 0
    H[1] = H[n--];
    if (n > 0) hundir(H, n, 1);
    return minimo;
}
```

`insertarHeap` agrega `x` al final lógico (posición `n+1`) para mantener la
forma completa. Luego lo compara con su padre; mientras `x` sea menor, baja
el padre una posición y sube hacia la raíz. Al encontrar un padre menor o
igual, o llegar a la raíz, guarda `x` en el hueco. Así conserva el orden de
min-heap. El ciclo sube como máximo la altura del árbol: `O(log n)` tiempo,
`O(1)` memoria auxiliar. No cambia la capacidad del array fijo.
Por ejemplo, al insertar `4` en `[2, 5, 7, 9]`, se agrega al final, se desplaza
`9` hacia abajo, luego `5`, y se coloca `4` debajo de `2`; queda
`[2, 4, 7, 9, 5]`.

La prioridad queue es una envoltura de estas operaciones: `insertPQ(x,pq)`
invoca insertar; `maxPQ` o `minPQ` consulta la raíz según el orden elegido;
`deleteMaxPQ` o `deleteMinPQ` invoca borrar-raíz. En una PQ implementada con
min-heap, `borrarMinimo` es precisamente el algoritmo interno que implementa
`deleteMinPQ`: reemplaza la raíz por el último elemento y lo hunde. La
diferencia es de interfaz: `borrarMinimo` acá además devuelve el mínimo y
modifica el array/contador; un TAD puede devolver una nueva PQ y exponer la
consulta del mínimo en una operación aparte. En una max-heap se usa el
equivalente `borrarMaximo`. No mezcles heap mínimo y máximo: en max-heap
invertí las comparaciones. Cada operación cuesta `O(log n)`, consultar la raíz
`O(1)`; con array dinámico, considerar aparte el posible redimensionamiento.

## 8. Maps, multisets y análisis de TADs

- **Map:** asocia clave con valor. `lookup`, asociar y borrar dependen de la
  representación; en una lista suelen costar `O(n)`, en un BST balanceado
  `O(log k)`. Definí qué pasa al asociar una clave ya existente (reemplazar o
  rechazar).
- **Set:** como Map de elemento a presencia, o lista sin repetidos.
- **Multiset:** guarda elemento y cantidad de ocurrencias; agregar incrementa
  una cuenta. Es natural representarlo como `Map elemento cantidad`.
- **Priority Queue:** permite insertar y acceder/eliminar al más prioritario;
  una min-heap es una representación usual.
- **Mapas paralelos/índices:** si la misma relación se guarda de dos maneras,
  el invariante debe expresar la consistencia en ambos sentidos. Cada alta,
  baja o modificación debe actualizar todos los índices.

Costos típicos para elegir representación:

| Representación | Insertar | Consultar mínimo | Borrar mínimo |
|---|---:|---:|---:|
| Cola de prioridad como lista desordenada | `O(1)` | `O(n)` | `O(n)` |
| Cola de prioridad como lista ordenada | `O(n)` | `O(1)` | `O(1)` |
| Cola de prioridad como heap | `O(log n)` | `O(1)` | `O(log n)` |

Elegí según las operaciones frecuentes del ejercicio. Si casi nunca se consulta
el mínimo, ordenar en cada inserción puede ser un costo innecesario.

Para analizar una función que usa TADs:

1. Escribí el costo de cada operación usada según la implementación elegida.
2. Sumá llamadas secuenciales.
3. Multiplicá el costo repetido por iteraciones.
4. Cambiá variables locales por el tamaño real del dato (por ejemplo, una
   búsqueda `O(k)` dentro de un ciclo de `n` elementos da `O(n*k)`).
5. Simplificá el término dominante.

Una operación abstracta no tiene costo “por nombre”: depende de su
representación.

### Esqueletos funcionales: Set, Map, multiset y Priority Queue

En la práctica 8 suelen pedir **dos roles distintos**: implementar un TAD
manteniendo sus invariantes, o resolver una función como usuario usando solo
su interfaz. Estos esqueletos son del segundo tipo; ajustá los nombres a la
interfaz provista.

```haskell
-- Set con interfaz emptyS, addS, belongsS, unionS
pertenecen :: Ord a => [a] -> Set a -> [a]
pertenecen [] _ = []
pertenecen (x:xs) s
  | belongsS x s = x : pertenecen xs s
  | otherwise    = pertenecen xs s

setDesdeLista :: Ord a => [a] -> Set a
setDesdeLista = foldr addS emptyS

-- Map con lookupM :: Ord k => k -> Map k v -> Maybe v
buscarValores :: Ord k => [k] -> Map k v -> [v]
buscarValores [] _ = []
buscarValores (k:ks) m =
  case lookupM k m of
    Nothing -> buscarValores ks m
    Just v  -> v : buscarValores ks m

insertarPar :: Ord k => k -> v -> Map k v -> Map k v
insertarPar k v m = assocM k v m -- crea o reemplaza según el contrato

-- Multiset representado como Map elemento cantidad
agregarUno :: Ord a => a -> Map a Int -> Map a Int
agregarUno x m =
  case lookupM x m of
    Nothing -> assocM x 1 m
    Just n  -> assocM x (n + 1) m

quitarUno :: Ord a => a -> Map a Int -> Map a Int
quitarUno x m =
  case lookupM x m of
    Nothing -> m
    Just 1  -> deleteM x m
    Just n  -> assocM x (n - 1) m

-- Max-PQ: extraer elementos en orden de prioridad
elementosDecrecientes :: Ord a => PriorityQueue a -> [a]
elementosDecrecientes pq
  | isEmptyPQ pq = []
  | otherwise    = maxPQ pq : elementosDecrecientes (deleteMaxPQ pq)
```

Puntos a cuidar:

- Para actualizar una clave en un `Map`, definí si `assocM` reemplaza el valor;
  no supongas que inserta una segunda copia.
- `lookupM` devuelve `Maybe`: contemplá `Nothing` y `Just valor`; no extraigas
  un valor inexistente.
- Un multiset **sí** permite repeticiones, pero las representa con una cuenta
  positiva por clave. Agregar incrementa; quitar una ocurrencia decrementa y
  borra la clave cuando llega a cero.
- Para un set de lista sin repetidos, `addS` primero busca: cuesta `O(k)`.
  Si se permiten duplicados internamente, agregar puede ser `O(1)`, pero
  consultas posteriores pueden empeorar.
- En una prioridad queue, decidí si el máximo o el mínimo tiene prioridad y
  usá operaciones compatibles con esa decisión.
- Componé costos según las llamadas. Por ejemplo, procesar `N` magos con una
  búsqueda `O(log M)` por mago da `O(N log M)`; unir para cada uno un set de
  hasta `H` hechizos con `unionS` de costo `O(H log H)` puede dar
  `O(N * (log M + H log H))`.

Si te piden **implementar** la representación, escribí primero el invariante
y después cada operación:

```text
Map como BST: claves ordenadas por la propiedad BST; cada clave aparece una
sola vez y su valor es el asociado.
Set como lista: no hay dos elementos iguales.
Multiset como Map a cantidad: cada clave aparece una vez y su cantidad > 0.
Max-heap: forma completa y cada padre >= sus hijos.
```

Implementá `empty` con la representación vacía; `lookup` con búsqueda;
`insert/assoc` con actualización del nodo/entrada existente o inserción nueva;
`delete` eliminando y reparando enlaces; y `union` recorriendo una estructura y
agregando respetando la semántica. No copies implementaciones internas de un
TAD del que el enunciado solo te permite ser usuario.

## 9. Invariantes y errores típicos

Un invariante debe hablar de la representación interna, no repetir una
propiedad que ya garantiza el TAD subyacente ni una regla de negocio externa.
Preguntate:

- ¿Qué significa vacío?
- ¿Cómo se relacionan contadores y nodos/arreglos?
- ¿Los extremos y enlaces son coherentes?
- ¿Los punteros auxiliares pertenecen a la estructura?
- ¿Hay duplicados prohibidos?
- ¿Si guardo dos índices, son consistentes?

Errores que conviene buscar en la revisión final:

- Usar `||` donde la búsqueda debe parar al encontrar **o** al agotar el
  recorrido; normalmente la continuación combina “quedan elementos” **y** “no
  encontré el buscado” con `&&`.
- Desreferenciar primero y validar después.
- Olvidar el caso vacío/un nodo al actualizar primero, último o `current`.
- Dejar `ultimoQueTomo`, un iterador o una marca apuntando a un nodo borrado.
- Borrar antes de guardar el siguiente.
- En arrays, permitir `i == capacidad` o no actualizar cantidad/capacidad.
- Llamar `delete` en memoria creada con `new[]`.
- Liberar un objeto apuntado que el TAD no posee.
- Usar la ronda/lista después de su destructor; un puntero pasado por valor no
  queda automáticamente en `nullptr`.
- En BFS, usar una pila por error; en heap, hundir comparando con el hijo
  mayor en una min-heap.
- Confundir una lista circular (se detiene al volver al inicio) con una lista
  lineal (se detiene en `nullptr`).

## 10. Checklist para entregar

- ¿La firma coincide exactamente con la interfaz?
- ¿El algoritmo respeta precondiciones y modifica el objeto correcto?
- ¿Hay caso vacío, uno y varios?
- ¿Después de cada mutación se conserva cada invariante?
- ¿Todos los `new` tienen dueño y camino de liberación?
- ¿El análisis de tiempo corresponde a la representación y al peor caso?
- ¿Separé memoria auxiliar del espacio dinámico ocupado/liberado?
- ¿Probé valores repetidos, ausentes, extremos y transiciones a/desde vacío?
- ¿El `main` no usa la estructura después de destruirla?

## 11. Si el examen incluye Haskell

En Haskell no manipulás punteros ni usás `new/delete`: las estructuras son
inmutables y las operaciones construyen un valor nuevo, frecuentemente
compartiendo partes del anterior. El análisis sigue contando recorridos y
operaciones de TAD; además, indicá el costo del resultado/lista que construís.
Respetá la barrera de abstracción igual que en C++: si recibís un `Set`, usá
su interfaz, no supongas que internamente es una lista o un árbol.

### Recursión sobre listas y árboles

Plantilla para procesar una lista:

```haskell
f :: [a] -> r
f []     = casoBase
f (x:xs) = combinar x (f xs)
```

Plantilla para árbol binario:

```haskell
data Tree a = EmptyT | NodeT a (Tree a) (Tree a)

sizeT :: Tree a -> Int
sizeT EmptyT          = 0
sizeT (NodeT _ i d)   = 1 + sizeT i + sizeT d
```

Recorridos de profundidad que construyen listas:

```haskell
preorden :: Tree a -> [a]
preorden t = preordenAc t []

preordenAc :: Tree a -> [a] -> [a]
preordenAc EmptyT acc          = acc
preordenAc (NodeT x i d) acc   = x : preordenAc i (preordenAc d acc)

inorden :: Tree a -> [a]
inorden t = inordenAc t []

inordenAc :: Tree a -> [a] -> [a]
inordenAc EmptyT acc          = acc
inordenAc (NodeT x i d) acc   = inordenAc i (x : inordenAc d acc)

postorden :: Tree a -> [a]
postorden t = postordenAc t []

postordenAc :: Tree a -> [a] -> [a]
postordenAc EmptyT acc          = acc
postordenAc (NodeT x i d) acc   = postordenAc i (postordenAc d (x:acc))

bfs :: Tree a -> [a]
bfs EmptyT = []
bfs t      = bfsCola (enqueueQ t emptyQ)

bfsCola :: Queue (Tree a) -> [a]
bfsCola q
  | isEmptyQ q = []
  | otherwise  =
      case firstQ q of
        EmptyT -> bfsCola (dequeueQ q)
        NodeT x i d ->
          x : bfsCola (encolarHijo d (encolarHijo i (dequeueQ q)))

encolarHijo :: Tree a -> Queue (Tree a) -> Queue (Tree a)
encolarHijo EmptyT q = q
encolarHijo t q      = enqueueQ t q
```

El acumulador evita concatenaciones costosas de listas; cada recorrido visita
`n` nodos y construye `n` conses, por lo que cuesta `O(n)`. Las versiones con
`++` también pueden ser correctas, pero hay que sumar el costo de recorrer el
lado izquierdo de cada concatenación.
El BFS usa la cola de dos listas; procesa por niveles en `O(n)` amortizado y
requiere `O(w)` elementos pendientes, siendo `w` el ancho máximo.

`map`/`filter` sobre una lista de longitud `n` suelen costar `O(n)` más el
costo de la función aplicada por elemento; `elem` y `length` cuestan `O(n)`;
`head`/`tail` sobre lista no vacía, `(:)`, pattern matching del primer
constructor y tuplas cuestan `O(1)`; `xs ++ ys` recorre la primera lista y
cuesta `O(length xs)`. Si se llama a `length` dentro de cada paso recursivo,
se puede convertir un algoritmo lineal en cuadrático.

Para justificar costos, nombrá el tamaño (`n` lista, `h` árbol, `k` claves),
indicá cuántas veces se aplica cada operación y reemplazá por el costo de su
interfaz. Ejemplo: `N` búsquedas en un Map con `M` claves, cada una `O(log M)`,
dan `O(N log M)`. Dos recorridos secuenciales de la misma lista dan
`O(n) + O(n) = O(n)`.

### TADs clásicos en Haskell

Las operaciones parciales (`top`, `firstQ`, `findMinPQ`, `pop`) tienen como
precondición que la estructura no esté vacía. Si la interfaz permite una
respuesta opcional, se puede devolver `Maybe`; no cambies la firma del TAD.

**Pila (LIFO):** apilar y desapilar por la cabeza de la lista.

```haskell
data Stack a = Stk [a] Int

emptyStk :: Stack a
emptyStk = Stk [] 0

push :: a -> Stack a -> Stack a
push x (Stk xs n) = Stk (x:xs) (n+1)

isEmptyStk :: Stack a -> Bool
isEmptyStk (Stk _ n) = n == 0

top :: Stack a -> a
top (Stk (x:_) _) = x
top (Stk [] _)    = error "pila vacia"

pop :: Stack a -> Stack a
pop (Stk (_:xs) n) = Stk xs (n-1)
pop (Stk [] _)     = error "pila vacia"
```

Invariante: el contador es la longitud de la lista. `push`, `top` y `pop`
cuestan `O(1)`.

**Cola (FIFO):** una lista en orden de llegada es simple, pero `enqueue`
usando `xs ++ [x]` cuesta `O(n)`. Para operaciones amortizadas eficientes,
guardar una lista del frente y otra del fondo invertida:

```haskell
data Queue a = Q [a] [a] -- frente, fondo invertido

emptyQ :: Queue a
emptyQ = Q [] []

normalizar :: [a] -> [a] -> Queue a
normalizar [] [] = Q [] []
normalizar [] fondo = Q (reverse fondo) []
normalizar frente fondo = Q frente fondo

enqueueQ :: a -> Queue a -> Queue a
enqueueQ x (Q [] []) = Q [x] []
enqueueQ x (Q frente fondo) = Q frente (x:fondo)

firstQ :: Queue a -> a
firstQ (Q (x:_) _) = x
firstQ (Q [] _)    = error "cola vacia"

dequeueQ :: Queue a -> Queue a
dequeueQ (Q (_:frente) fondo) = normalizar frente fondo
dequeueQ (Q [] [])            = error "cola vacia"

isEmptyQ :: Queue a -> Bool
isEmptyQ (Q frente _) = null frente
```

Invariante: si `frente` es vacía, la cola completa es vacía. El frente está en
orden FIFO y el fondo en orden inverso; al agotarse el frente, `normalizar`
invierte el fondo. Encolar cuesta `O(1)`; desencolar cuesta `O(1)` amortizado
(una llamada puede invertir `n` elementos). Cada elemento pasa del fondo al
frente a lo sumo una vez, por eso el trabajo total de muchas operaciones es
lineal. La precondición de `dequeueQ` excluye `Q [] []`.

**Set y Map:** las complejidades dependen de la representación. Con lista:

```haskell
data Set a = Set [a] -- representación sin repetidos

belongsS :: Eq a => a -> Set a -> Bool
belongsS x (Set xs) = elem x xs

addS :: Eq a => a -> Set a -> Set a
addS x (Set xs)
  | elem x xs = Set xs
  | otherwise = Set (x:xs)

removeS :: Eq a => a -> Set a -> Set a
removeS x (Set xs) = Set (filter (/= x) xs)

unionS :: Eq a => Set a -> Set a -> Set a
unionS (Set xs) s = foldr addS s xs

data Map k v = Map [(k,v)] -- representación con claves únicas

lookupM :: Eq k => k -> Map k v -> Maybe v
lookupM _ (Map []) = Nothing
lookupM k (Map ((k',v):kvs))
  | k == k'   = Just v
  | otherwise = lookupM k (Map kvs)

assocM :: Eq k => k -> v -> Map k v -> Map k v
assocM k v (Map []) = Map [(k,v)]
assocM k v (Map ((k',v'):kvs))
  | k == k'   = Map ((k,v):kvs)
  | otherwise = let Map resto = assocM k v (Map kvs)
                in Map ((k',v'):resto)

deleteM :: Eq k => k -> Map k v -> Map k v
deleteM k (Map kvs) = Map (filter (\(k',_) -> k /= k') kvs)

keysM :: Map k v -> [k]
keysM (Map kvs) = map fst kvs
```

En esas representaciones, pertenencia y consulta cuestan `O(n)`; agregar al
Set cuesta `O(n)` por la búsqueda de duplicados; asociar/reemplazar en el Map
cuesta `O(k)`. Un Set/Map como BST balanceado puede ofrecer `O(log n)`; el Map
AVL se detalla más abajo.

**Multiset:** suele representarse como `Map elemento cantidad`; cada clave
aparece una sola vez y su contador es positivo. `add` consulta la cuenta y la
incrementa; quitar una ocurrencia decrementa y borra la clave al llegar a
cero. La cantidad total de ocurrencias es la suma de las cuentas, no la
cantidad de claves distintas.

```haskell
addMS :: Ord a => a -> Map a Int -> Map a Int
addMS x m =
  case lookupM x m of
    Nothing -> assocM x 1 m
    Just n  -> assocM x (n+1) m

occurrencesMS :: Ord a => a -> Map a Int -> Int
occurrencesMS x m =
  case lookupM x m of
    Nothing -> 0
    Just n  -> n
```

Este esqueleto supone que la interfaz de Map usa `Ord`; si usa una lista con
comparación por igualdad, la restricción podría ser `Eq`.

**Priority Queue:** hay más de una implementación válida; elegí según las
operaciones frecuentes:

| Representación | `insertPQ` | `findMinPQ` | `deleteMinPQ` |
|---|---:|---:|---:|
| Lista sin ordenar | `O(1)` | `O(q)` | `O(q)` |
| Lista ordenada | `O(q)` | `O(1)` | `O(1)` |
| Heap | `O(log q)` | `O(1)` | `O(log q)` |

Esqueleto de PQ con lista ordenada de menor a mayor:

```haskell
data PriorityQueue a = PQ [a]

emptyPQ :: PriorityQueue a
emptyPQ = PQ []

isEmptyPQ :: PriorityQueue a -> Bool
isEmptyPQ (PQ xs) = null xs

insertPQ :: Ord a => a -> PriorityQueue a -> PriorityQueue a
insertPQ x (PQ xs) = PQ (insertarOrdenado x xs)

insertarOrdenado :: Ord a => a -> [a] -> [a]
insertarOrdenado x [] = [x]
insertarOrdenado x ys@(y:resto)
  | x <= y    = x:ys
  | otherwise = y:insertarOrdenado x resto

findMinPQ :: PriorityQueue a -> a
findMinPQ (PQ (x:_)) = x
findMinPQ (PQ [])    = error "priority queue vacia"

deleteMinPQ :: PriorityQueue a -> PriorityQueue a
deleteMinPQ (PQ (_:xs)) = PQ xs
deleteMinPQ (PQ [])     = error "priority queue vacia"
```

En esta representación, `insertPQ` cuesta `O(q)` y consultar/borrar el mínimo
`O(1)`. La versión con lista desordenada invierte el compromiso: inserción
`O(1)`, pero encontrar y borrar el mínimo cuesta `O(q)`.

Con una PQ basada en heap, `heapSort` inserta los `n` elementos y luego los
extrae en orden: `O(n log n)`. No confundas `deleteMinPQ` con una consulta:
devuelve la estructura sin el mínimo; `findMinPQ` consulta el mínimo sin
quitarlo.

```haskell
heapSort :: Ord a => [a] -> [a]
heapSort xs = pqToList (foldr insertPQ emptyPQ xs)

pqToList :: Ord a => PriorityQueue a -> [a]
pqToList pq
  | isEmptyPQ pq = []
  | otherwise    = findMinPQ pq : pqToList (deleteMinPQ pq)
```

El costo `O(n log n)` asume que la PQ usa heap. Con la implementación de lista
ordenada o desordenada, el costo de `heapSort` cambia según la tabla.

### BST, Heap y AVL en Haskell

**BST.** El patrón de búsqueda compara con la raíz y continúa por una sola
rama. La inserción reconstruye los nodos del camino hacia la raíz:

```haskell
data Tree a = EmptyT | NodeT a (Tree a) (Tree a)

belongsBST :: Ord a => a -> Tree a -> Bool
belongsBST _ EmptyT = False
belongsBST x (NodeT y izq der)
  | x == y    = True
  | x < y     = belongsBST x izq
  | otherwise = belongsBST x der

insertBST :: Ord a => a -> Tree a -> Tree a
insertBST x EmptyT = NodeT x EmptyT EmptyT
insertBST x (NodeT y izq der)
  | x == y    = NodeT y izq der
  | x < y     = NodeT y (insertBST x izq) der
  | otherwise = NodeT y izq (insertBST x der)
```

Para borrar un nodo con dos hijos, se lo reemplaza por el máximo del izquierdo
(o mínimo del derecho) y se quita ese reemplazo de su subárbol original:

```haskell
deleteBST :: Ord a => a -> Tree a -> Tree a
deleteBST _ EmptyT = EmptyT
deleteBST x (NodeT y izq der)
  | x < y     = NodeT y (deleteBST x izq) der
  | x > y     = NodeT y izq (deleteBST x der)
  | otherwise = rearmarBST izq der

rearmarBST :: Tree a -> Tree a -> Tree a
rearmarBST EmptyT der = der
rearmarBST izq der =
  let (m, izq') = splitMaxBST izq
  in NodeT m izq' der

splitMaxBST :: Tree a -> (a, Tree a)
splitMaxBST (NodeT x izq EmptyT) = (x, izq)
splitMaxBST (NodeT x izq der) =
  let (m, der') = splitMaxBST der
  in (m, NodeT x izq der')
```

Predecesor y sucesor recorren una sola rama y guardan el mejor candidato:

```haskell
maximoMenorA :: Ord a => a -> Tree a -> Maybe a
maximoMenorA _ EmptyT = Nothing
maximoMenorA x (NodeT y izq der)
  | x <= y    = maximoMenorA x izq
  | otherwise =
      case maximoMenorA x der of
        Nothing -> Just y
        mejor   -> mejor

minimoMayorA :: Ord a => a -> Tree a -> Maybe a
minimoMayorA _ EmptyT = Nothing
minimoMayorA x (NodeT y izq der)
  | x >= y    = minimoMayorA x der
  | otherwise =
      case minimoMayorA x izq of
        Nothing -> Just y
        mejor   -> mejor
```

`splitMaxBST` tiene precondición de árbol no vacío. Si la altura es `h`,
buscar/insertar/borrar cuestan `O(h)`: son `O(log n)` si el árbol está
balanceado, pero `O(n)` en el peor caso degenerado. `balanceado` que recalcula
la altura en cada nodo puede costar `O(n²)`; no atribuyas `O(log n)` al BST
solo por ser un BST.

Una validación de BST puede revisar límites heredados en una sola pasada:

```haskell
esBST :: Ord a => Tree a -> Bool
esBST = validar Nothing Nothing

validar :: Ord a => Maybe a -> Maybe a -> Tree a -> Bool
validar _ _ EmptyT = True
validar inferior superior (NodeT x izq der) =
  mayorQue inferior x && menorQue superior x
    && validar inferior (Just x) izq
    && validar (Just x) superior der

mayorQue :: Ord a => Maybe a -> a -> Bool
mayorQue Nothing  _ = True
mayorQue (Just n) x = n < x

menorQue :: Ord a => Maybe a -> a -> Bool
menorQue Nothing  _ = True
menorQue (Just n) x = x < n
```

Esta versión cuesta `O(n)`; calcular el mínimo/máximo de los subárboles en
cada nodo puede costar `O(n²)`. La función sencilla de balanceo que recalcula
alturas es:

```haskell
heightT :: Tree a -> Int
heightT EmptyT          = 0
heightT (NodeT _ izq der) = 1 + max (heightT izq) (heightT der)

balanceado :: Tree a -> Bool
balanceado EmptyT = True
balanceado (NodeT _ izq der) =
  abs (heightT izq - heightT der) <= 1
    && balanceado izq
    && balanceado der
```

Como `heightT` vuelve a recorrer subárboles en cada nodo, este `balanceado`
cuesta `O(n²)` en el peor caso. No es lo mismo que un AVL, que mantiene
alturas para que insertar/borrar rebalanceando cueste `O(log n)`.

**Heap.** Es una forma completa con la propiedad de orden padre-hijo (min-heap:
padre `<=` hijos; max-heap: padre `>=` hijos). No impone el orden global de
un BST. En las prácticas de Haskell, Heap aparece principalmente como
representación/costos de una Priority Queue; si el enunciado da `insertPQ`,
`findMinPQ` y `deleteMinPQ`, usá esa interfaz y contá `O(log q)`, `O(1)` y
`O(log q)` respectivamente para la heap. Al borrar la raíz, se mueve el último
elemento a la raíz y se hunde intercambiándolo con el hijo de prioridad
correcta.

**AVL.** Es un BST donde cada nodo mantiene diferencia de alturas de sus hijos
como máximo 1. Para implementarlo funcionalmente, cada nodo guarda también la
altura; al volver de una inserción/borrado se reconstruye el nodo con altura
actualizada y se rebalancea. Los cuatro patrones son LL (rotación derecha),
LR (izquierda en el hijo y luego derecha), RR (izquierda) y RL (derecha en el
hijo y luego izquierda). Una rotación reconstruye los nodos afectados y sus
alturas; no muta enlaces. La búsqueda sigue siendo la de BST, y las
operaciones cuestan `O(log n)` porque el AVL garantiza esa altura.

Esqueleto funcional del balanceo e inserción. `mkAVL` recalcula la altura al
reconstruir un nodo; no reutilices una altura vieja después de cambiar hijos:

```haskell
data AVL a = EmptyA | NodeA a Int (AVL a) (AVL a)

heightA :: AVL a -> Int
heightA EmptyA             = 0
heightA (NodeA _ h _ _)    = h

mkAVL :: a -> AVL a -> AVL a -> AVL a
mkAVL x izq der = NodeA x (1 + max (heightA izq) (heightA der)) izq der

bfAVL :: AVL a -> Int
bfAVL EmptyA              = 0
bfAVL (NodeA _ _ izq der) = heightA izq - heightA der

rotateRightA :: AVL a -> AVL a
rotateRightA (NodeA y _ (NodeA x _ a b) c) = mkAVL x a (mkAVL y b c)
rotateRightA t = t -- solo el caso con hijo izquierdo se usa para rotar

rotateLeftA :: AVL a -> AVL a
rotateLeftA (NodeA x _ a (NodeA y _ b c)) = mkAVL y (mkAVL x a b) c
rotateLeftA t = t -- solo el caso con hijo derecho se usa para rotar

rebalanceA :: AVL a -> AVL a
rebalanceA EmptyA = EmptyA
rebalanceA (NodeA x _ izq der)
  | b > 1 && bfAVL izq >= 0 = rotateRightA n
  | b > 1                  = rotateRightA (mkAVL x (rotateLeftA izq) der)
  | b < -1 && bfAVL der <= 0 = rotateLeftA n
  | b < -1                  = rotateLeftA (mkAVL x izq (rotateRightA der))
  | otherwise               = n
  where
    n = mkAVL x izq der
    b = bfAVL n

insertAVL :: Ord a => a -> AVL a -> AVL a
insertAVL x EmptyA = mkAVL x EmptyA EmptyA
insertAVL x (NodeA y _ izq der)
  | x == y    = mkAVL y izq der
  | x < y     = rebalanceA (mkAVL y (insertAVL x izq) der)
  | otherwise = rebalanceA (mkAVL y izq (insertAVL x der))
```

En cada nivel se hace trabajo constante; inserción y búsqueda son `O(log n)`.
Por ser inmutable, inserción crea los nodos del camino y los de las rotaciones
(`O(log n)` nodos nuevos en total), mientras comparte los subárboles no
modificados. Para borrar se recorre el camino, se reemplaza por el sucesor o
predecesor cuando hay dos hijos y se rebalancea al volver.

El material del curso incluye un `Map` AVL completo con `assocM`, `lookupM`,
`deleteM`, `rebalance`, `rotateL` y `rotateR`; consultalo como patrón de borrado
y actualización de valores. Un Map de lista tiene otros costos: no mezcles la
interfaz abstracta con una representación concreta.

### Implementar un TAD funcional

Representación con contador:

```haskell
data MiLista a = L [a] Int
-- Invariante: el contador es la longitud de la lista almacenada.
-- Invariante: los elementos aparecen en el mismo orden que en la lista.

vacia :: MiLista a
vacia = L [] 0

agregarFrente :: a -> MiLista a -> MiLista a
agregarFrente x (L xs n) = L (x:xs) (n+1)

longitud :: MiLista a -> Int
longitud (L _ n) = n
```

Al mantener un contador o más de un índice, actualizalos en **todas** las
operaciones que cambian la estructura. En una cola con dos listas `frente` y
`fondo`, por ejemplo, el invariante típico es: si `frente` está vacía, la cola
debe estar vacía; al agotarse `frente`, se invierte `fondo` para restaurarlo.
Encolar puede ser `O(1)` y desencolar `O(1)` amortizado, aunque una inversión
individual cueste `O(n)`.

### Ejercicios de usuario con TADs

Dividí en subtareas con propósito, tipo, precondiciones y costo. Un patrón
recurrente es recorrer una lista de identificadores y consultar cada uno en un
TAD:

```haskell
resultados :: [Clave] -> Map Clave Valor -> [Valor]
resultados [] _ = []
resultados (k:ks) m =
  case lookupM k m of
    Nothing -> resultados ks m
    Just v  -> v : resultados ks m
```

Si `lookupM` cuesta `O(log K)` y la lista tiene `N` claves, el costo es
`O(N log K)`. Si además hacés una búsqueda lineal `O(N)` por cada clave, el
resultado puede ser `O(N²)`. Una subtarea evita duplicar lógica, pero no
reduce automáticamente el costo: contá cuántas veces se invoca.

### TADs con varios índices (práctica 8)

En representaciones como una nave, organizador, escuela de magia o RAList, una
misma información puede estar indexada en varios sentidos (por ejemplo,
`Map Sector (Set Tripulante)` y una `PriorityQueue Tripulante`; o `Map Int a`
y `Heap a`). Antes de programar:

1. Escribí qué información representa cada campo.
2. Especificá la relación que debe ser cierta entre ellos en ambos sentidos.
3. En alta/baja/cambio, actualizá todos los índices afectados.
4. En una modificación de prioridad, quitá la versión vieja y agregá la
   actualizada si el TAD no ofrece una operación de cambio.
5. Si un elemento aparece en varios grupos, evitá contarlo dos veces al
   construir un resultado; usá Set o una marca/mapa según la interfaz.
6. Calculá el costo de cada operación usada y multiplicá por la cantidad de
   elementos que se procesan.

En una RAList (`Map índice elemento` más `Heap elemento`), el invariante exige
que el mapa tenga exactamente los índices válidos y que la heap contenga los
mismos elementos para responder mínimo eficientemente. `set`, `remove` y
`addAt` deben reparar ambos componentes; una estrategia sencilla puede
recorrer/reconstruir, pero verificá la eficiencia exigida por el enunciado.

Para un multiset, definí si la representación permite repeticiones literales o
guarda `elemento -> cantidad`; no mezcles cardinalidad (claves distintas) con
cantidad total de ocurrencias. Para un Map, usá `Maybe` al consultar una clave
posiblemente ausente. Para una PriorityQueue, usá la operación de prioridad
correcta (`maxPQ/deleteMaxPQ` o `minPQ/deleteMinPQ`).

## Material consultado

- Teoría: [Clase 6](<../../EstrD-UNQ-2026s2/Teoría/Clase.06.Tipos abstractos II_ Multisets, Maps y Priority Queues.pdf>), [Clase 7](<../../EstrD-UNQ-2026s2/Teoría/Clase.07.Tipos abstractos III_ Heaps, BSTs y AVLs.pdf>), [Clase 8](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.4 Repaso 2/Clase/Clase.08.Repaso 2.pdf>), [código Haskell de Clase 8](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.4 Repaso 2/Clase/Clase.08.hs>), [Clase 9](<../../EstrD-UNQ-2026s2/Teoría/Clase.09.Modelo Imperativo.pdf>), [Clase 10](<../../EstrD-UNQ-2026s2/Teoría/Clase.10.Punteros y arrays.pdf>), [Clase 11](<../../EstrD-UNQ-2026s2/Teoría/Clase.11.Linked lists y árboles en imperativo.pdf>), [costos](<../../EstrD-UNQ-2026s2/Teoría/Costos.pdf>) e [invariantes](<../../EstrD-UNQ-2026s2/Teoría/Invariantes.pdf>).
- Prácticas: [6](<../../EstrD-UNQ-2026s2/Prácticas/Practica_6_tipos_abstractos_2.pdf>), [7](<../../EstrD-UNQ-2026s2/Prácticas/Practica_7_heaps_bsts.pdf>), [8.1 Nave](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.4 Repaso 2/Practica/Practica_8.1_(Nave).pdf>), [8.2 RAList](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.4 Repaso 2/Practica/Practica_8.2_(RAList).pdf>), [8.3 Organizador](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.4 Repaso 2/Practica/Practica_8.3_(Autores).pdf>), [8.4 Escuela de Magia](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.4 Repaso 2/Practica/Practica_8.4_(Magos).pdf>), [8.5 Enterprise](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.4 Repaso 2/Practica/Practica_8.5_(Enterprise).pdf>), [9](<../../EstrD-UNQ-2026s2/Prácticas/Practica_9_modelo_imperativo.pdf>), [10](<../../EstrD-UNQ-2026s2/Prácticas/Practica_10_punteros_arrays.pdf>) y [11](<../../EstrD-UNQ-2026s2/Prácticas/Practica_11_linked_lists_y_arboles_en_imperativo.pdf>).
- Ejemplos C++: [ColaReproduccion](<../../EstrD-UNQ-2026s2/C/ColaReproduccion/ColaReproduccion.cpp>), [ListaFiguritas](<../../EstrD-UNQ-2026s2/C/Figuritas/ListaFiguritas.cpp>), [RondaMate](<../../EstrD-UNQ-2026s2/C/RondaMate/RondaMate.cpp>), [catálogo con array dinámico](<../../EstrD-UNQ-2026s2/C/02-catalogo-estructura.cpp>) y [ejemplo de tablero](<../../EstrD-UNQ-2026s2/C/Clase10/Tablero.cpp>).
- También revisé las consignas de [LinkedList](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Parciales/C++/linkedList/LinkedList.pdf>) y [Ronda](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Parciales/C++/ronda/Ronda.pdf>) del material complementario.
- Ejemplos Haskell: [Stack](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.1 Tipos Abstractos de Datos (Stacks, Queues y Sets)/Practica/Solucion/Practica.05/stack/StackV1.hs>), [Queue simple](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.1 Tipos Abstractos de Datos (Stacks, Queues y Sets)/Practica/Solucion/Practica.05/queue/QueueV1.hs>), [Queue de dos listas](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.1 Tipos Abstractos de Datos (Stacks, Queues y Sets)/Practica/Solucion/Practica.05/queue/QueueV3.hs>), [PQ ordenada](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.2 Tipos Abstractos de Datos (Multisets, Maps, Priority Queues)/Practica/Solucion/priority-queue/PriorityQueueV1.hs>), [PQ desordenada](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.2 Tipos Abstractos de Datos (Multisets, Maps, Priority Queues)/Practica/Solucion/priority-queue/PriorityQueueV2.hs>), [BST](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.3 TIpos Abstractos de Datos (Heaps, BSTs, AVLs)/Practica/Solucion/BST.hs>) y [Map AVL](<../../EstrD-UNQ-2026s2/Estructuras de Datos/Unidad 2.3 TIpos Abstractos de Datos (Heaps, BSTs, AVLs)/Practica/Solucion/Map.hs>).

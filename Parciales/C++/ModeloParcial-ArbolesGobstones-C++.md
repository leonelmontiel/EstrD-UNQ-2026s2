# Modelo de parcial: arboles de celdas Gobstones en C++

**Duracion sugerida:** 2 horas  
**Puntaje total:** 10 puntos

## Contexto

Un arbol representa celdas de un tablero de Gobstones. Cada celda almacena la cantidad de bolitas verdes y rojas. Desde la raiz se puede llegar a otras celdas siguiendo direcciones izquierda o derecha.

Se usan las siguientes representaciones:

```cpp
struct Celda {
    int verdes;
    int rojas;
};

struct NodoArbol {
    Celda celda;
    NodoArbol* izq;
    NodoArbol* der;
};
typedef NodoArbol* Arbol;

enum Direccion { IZQ, DER };

struct NodoDir {
    Direccion dir;
    NodoDir* sig;
};
typedef NodoDir* Camino;
```

- Un arbol vacio y un camino vacio se representan con `nullptr`.
- El primer nodo de un `Camino` indica la primera direccion a seguir desde la raiz.
- Las cantidades de bolitas son mayores o iguales a cero.
- Salvo que se indique lo contrario, los caminos recibidos por las funciones existen en el arbol.
- No se permite usar contenedores de la biblioteca estandar (`vector`, `list`, etc.). Se deben usar las estructuras dadas, punteros y memoria dinamica.

Arbol de ejemplo:

```text
                  (2 verdes, 1 roja)
                   /               \
         (4 verdes, 6 rojas)     (0 verdes, 7 rojas)
              /         \                   \
   (1 verde, 0 rojas) (3 verdes, 5 rojas) (2 verdes, 4 rojas)
```

En las funciones que eligen entre celdas con la misma cantidad de rojas, se debe elegir la primera encontrada en recorrido raiz-izquierda-derecha. Para el camino mas largo, en caso de empate entre subarboles, se debe elegir el izquierdo.

## Ejercicio 1 — Operaciones sobre celdas (1 punto)

Implementar:

```cpp
int cantRojas(Celda c);
void vaciar(Celda* c);
```

`cantRojas` devuelve la cantidad de bolitas rojas. `vaciar` deja la celda sin bolitas de ninguno de los dos colores. Se garantiza que `c` no es `nullptr`.

## Ejercicio 2 — Recorridos por un camino (3 puntos)

Implementar recursivamente:

```cpp
bool existeCamino(Camino camino, Arbol a);
int rojasEnCamino(Camino camino, Arbol a);
void vaciarCeldaEn(Camino camino, Arbol a);
```

- `existeCamino` devuelve `true` si el camino termina en un nodo existente. El camino vacio existe si y solo si el arbol no esta vacio.
- `rojasEnCamino` devuelve la cantidad de bolitas rojas de la celda al final del camino.
- `vaciarCeldaEn` vacia la celda al final del camino, sin modificar la estructura del arbol.

`rojasEnCamino` y `vaciarCeldaEn` reciben caminos validos. `existeCamino` debe funcionar tambien con caminos invalidos.

## Ejercicio 3 — Consultas sobre el arbol (2 puntos)

Implementar:

```cpp
Celda* celdaConMasRojas(Arbol a);
```

Debe devolver un puntero a la celda del arbol con mayor cantidad de bolitas rojas. No debe crear una copia de la celda ni modificar el arbol. Se garantiza que `a` no es vacio. En caso de empate, respetar el orden raiz-izquierda-derecha indicado arriba.

## Ejercicio 4 — Camino mas largo (2.5 puntos)

Implementar:

```cpp
struct ResultadoCamino {
    int longitud;
    Camino camino;
};

Camino caminoMasLargo(Arbol a);
ResultadoCamino caminoMasLargoAux(Arbol a);
```

`caminoMasLargo` devuelve una lista nueva con las direcciones desde la raiz hasta una hoja mas lejana. Para un arbol vacio o un arbol cuya raiz es una hoja, devuelve un camino vacio.

La funcion auxiliar debe calcular en una sola recorrida la longitud del camino y el camino mismo. La longitud se mide en cantidad de direcciones: una hoja tiene longitud `0`; para un subarbol vacio se puede usar longitud `-1`.

La lista devuelta por `caminoMasLargo` es propiedad de quien llama a la funcion. Indicar como se libera correctamente. La implementacion debe evitar dejar listas auxiliares sin liberar al descartar el camino mas corto.

## Ejercicio 5 — Varios caminos y analisis (1.5 puntos)

Implementar:

```cpp
void vaciarCeldas(Camino caminos[], int cantidad, Arbol a);
```

La funcion debe vaciar la celda al final de cada camino del arreglo. Se garantiza que todos los caminos son validos. No debe modificar ni liberar las listas de caminos.

Indicar el costo temporal de `existeCamino`, `vaciarCeldaEn`, `celdaConMasRojas`, `caminoMasLargo` y `vaciarCeldas`. Expresar el costo de `vaciarCeldas` en funcion de `cantidad` y de la suma total de direcciones de los caminos del arreglo.

# Modelo de parcial resuelto: Videoclub en C++

**Duración sugerida:** 2 horas  
**Puntaje total:** 10 puntos

## Contexto y convenciones

Un videoclub administra un catálogo de películas. Una película tiene un
identificador entero positivo y un título. Una persona puede tener prestada
como máximo una copia de cada película; no se permite prestar una película que
no esté en el catálogo o que ya tenga un préstamo activo. Al devolverla, se
registra su identificador en un historial ordenado desde la devolución más
antigua hasta la más reciente.

Se pide implementar el TAD `Videoclub` con:

- Un array dinámico para el catálogo.
- Una lista simplemente enlazada para los préstamos activos.
- Una lista doblemente enlazada para el historial de devoluciones.
- Operaciones para copiar el historial a un array del usuario, en ambos
  sentidos.

No se permite usar templates ni contenedores de la biblioteca estándar. Se
puede usar `string`. Usar `new`/`delete` y `new[]`/`delete[]` de manera
correspondiente. Los errores de precondición se informan por `cerr` y se
termina con `exit(EXIT_FAILURE)`. Las situaciones normales en las que una
operación no puede realizarse se informan con `false`.

## Ejercicio 1 — Interfaz y representación (2 puntos)

Defina el tipo opaco `Videoclub` y su representación. Enuncie invariantes de
representación que cubran:

- La relación entre cantidad y capacidad del catálogo.
- La cantidad y unicidad de identificadores en el catálogo.
- La cantidad y propiedad de nodos en ambas listas.
- Los extremos y enlaces anterior/siguiente de la lista doble.
- La ausencia de préstamos para películas que no estén en el catálogo.

## Ejercicio 2 — Catálogo en un array dinámico (2 puntos)

Implemente:

```cpp
Videoclub crearVideoclub(int capacidadInicial);
bool agregarPelicula(Videoclub v, int id, const string& titulo);
bool consultarPelicula(Videoclub v, int id, Pelicula* resultado);
bool eliminarPelicula(Videoclub v, int id);
int cantidadPeliculas(Videoclub v);
```

El catálogo debe crecer duplicando su capacidad cuando se llena. Al eliminar
una película, compacte el array para que no queden huecos. No se puede eliminar
una película que tenga un préstamo activo.

## Ejercicio 3 — Préstamos en una lista simple (2 puntos)

Implemente:

```cpp
bool prestarPelicula(Videoclub v, int id, int idSocio);
bool devolverPelicula(Videoclub v, int id);
int cantidadPrestamos(Videoclub v);
```

La lista guarda el identificador de la película y el del socio. Al devolver,
elimine el nodo correspondiente de la lista simple y registre la devolución
en el historial. No se conoce de antemano la posición del nodo a eliminar.

## Ejercicio 4 — Historial en una lista doble (2 puntos)

Implemente:

```cpp
int cantidadDevoluciones(Videoclub v);
int copiarHistorialDevoluciones(
    Videoclub v, int* destino, int capacidad);
int copiarHistorialDevolucionesInverso(
    Videoclub v, int* destino, int capacidad);
```

El historial debe conservar referencias al primer y al último nodo. Las
operaciones de copia no transfieren ownership: el array de destino pertenece
al usuario.

## Ejercicio 5 — Cliente, memoria y costos (2 puntos)

Escriba un cliente que cree un videoclub, agregue películas, consulte,
preste, devuelva, copie el historial en los dos sentidos y destruya la
estructura. No acceda directamente a la representación.

Analice el costo operacional, de stack y de heap de las operaciones. Para el
análisis use:

- `m`: cantidad de películas en el catálogo.
- `p`: cantidad de préstamos activos.
- `h`: cantidad de devoluciones registradas.
- `c`: capacidad del array.

## Solución

La implementación completa, incluyendo invariantes, costos y un `main` con
pruebas ejecutables, está en [ModeloParcial-Videoclub.cpp](./ModeloParcial-Videoclub.cpp).
Compilación desde la raíz del repositorio:

```text
g++ -std=c++11 -Wall -Wextra -pedantic "Parciales/C++/ModeloParcial-Videoclub.cpp" -o videoclub
```

## Adaptación funcional en Haskell

La versión Haskell está en
[ModeloParcial-Videoclub.hs](../Haskell/ModeloParcial-Videoclub.hs) e incluye
las pruebas ejecutables. En vez de simular un array mutable, el catálogo se
define como un TAD funcional representado por una lista; esa diferencia queda
reflejada en sus costos. El historial conserva primero la devolución más
reciente, por lo que consultarlo en orden antiguo-a-nuevo requiere invertirlo.
Las consultas y operaciones que pueden no tener resultado usan `Maybe`.

Para ejecutarla desde la raíz del repositorio:

```text
runghc "Parciales/Haskell/ModeloParcial-Videoclub.hs"
```

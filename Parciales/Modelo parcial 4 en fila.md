# Modelo de parcial: Cuatro en fila

**Estructuras de Datos — Haskell y C++**  
**Duración sugerida:** 2 horas  
**Puntaje total:** 100 puntos

## Contexto y convenciones

Se quiere modelar una partida de Cuatro en fila para dos jugadores: `Rojo` y
`Amarillo`. El tablero tiene `F` filas y `C` columnas, con `F >= 4` y `C >= 4`.
Las filas y columnas se numeran desde `0`: la fila `0` es la inferior y la
columna `0` es la de la izquierda. Las fichas caen por gravedad y se apilan en
la columna elegida.

La partida comienza con Rojo. Los jugadores alternan turnos. Gana quien forma
cuatro o más fichas propias contiguas en horizontal, vertical o diagonal. Si se
llena el tablero sin ganador, la partida termina en empate.

En Haskell, represente cada columna como una pila cuyo tope es la ficha más
reciente. En C++, puede usar un arreglo dinámico para el tablero, almacenando
las celdas por fila. No se permite usar contenedores de la biblioteca estándar
como `vector`, `list` o `map`.

## Ejercicio 1 — Modelo e invariantes (15 puntos)

Defina los tipos necesarios para representar jugadores, resultado y partida.
Enuncie al menos estos invariantes:

- Las dimensiones son mayores o iguales a cuatro.
- Cada columna tiene como máximo `F` fichas, y estas ocupan las filas desde la
  inferior sin huecos.
- La cantidad de fichas coincide con la cantidad de jugadas válidas.
- En una partida en curso, el turno corresponde al siguiente jugador.
- Una partida terminada no admite nuevas jugadas.

## Ejercicio 2 — Consultas del tablero (15 puntos)

Implemente:

1. Una consulta de ficha en `(fila, columna)`. Debe distinguir una celda vacía
   o una coordenada fuera del tablero de una celda ocupada.
2. Una consulta de las columnas cuyo tope pertenece a un jugador dado. Devuelva
   sus índices en orden creciente; las columnas vacías no se incluyen.

En C++, para la primera consulta puede usar una operación que devuelve `false`
si la celda está vacía y recibe la ficha mediante un parámetro de salida.

## Ejercicio 3 — Jugar una ficha (25 puntos)

Implemente una operación que recibe una columna y modifica/produce una partida:

- Rechaza una columna fuera del tablero.
- Rechaza una columna llena.
- Rechaza cualquier jugada después del fin de la partida.
- Coloca la ficha del jugador del turno en la primera celda libre desde abajo.
- Actualiza el resultado y el turno.

En Haskell, represente los errores con `Either`. En C++, informe errores con
excepciones estándar.

## Ejercicio 4 — Detección del ganador (25 puntos)

Después de cada jugada, determine si la ficha recién colocada forma una línea
de al menos cuatro fichas propias contiguas. Analice las direcciones
horizontal, vertical y las dos diagonales.

No alcanza con buscar cuatro fichas en cualquier lugar del tablero: deben
pertenecer a una misma línea y ser contiguas. Justifique por qué basta con
revisar las líneas que pasan por la última ficha.

## Ejercicio 5 — Costos y pruebas (20 puntos)

1. Analice los costos de creación, consulta de ficha, jugada y detección de
   ganador en las representaciones elegidas. Use `F` y `C` para expresar los
   costos.
2. Escriba pruebas para una victoria horizontal, una vertical y una diagonal,
   para empate, y para columna llena y coordenadas inválidas.
3. Explique qué diferencia hay entre una celda vacía y una partida empatada.

## Soluciones de referencia

- [Implementación y pruebas en Haskell](./Haskell/4-en-fila.hs)
- [Implementación y pruebas en C++](./C++/4-en-fila.cpp)

Para compilar la versión C++:

```text
g++ -std=c++11 -Wall -Wextra -pedantic "Parciales/C++/4-en-fila.cpp" -o cuatro-en-fila
```

Ambos archivos incluyen pruebas ejecutables. Desde la raíz del repositorio,
Haskell se corre con `runghc "Parciales/Haskell/4-en-fila.hs"`; en C++, el
programa imprime un mensaje si pasan todas las aserciones.

## Claves de resolución

- Solo se revisan las cuatro direcciones que pasan por la última ficha. Una
  jugada no altera las demás líneas; por lo tanto, cualquier victoria nueva
  tiene que incluir esa ficha.
- En cada dirección se cuentan fichas iguales y contiguas hacia ambos lados.
  La ficha recién puesta cuenta como una: hay victoria si el total es al menos
  cuatro.
- Una celda vacía es parte de una partida en curso; un empate es un estado
  terminal que solo se alcanza cuando se ocuparon todas las celdas y no hubo
  ganador.
- Haskell representa cada columna como una lista-pila y devuelve una partida
  nueva. C++ representa las celdas en un arreglo dinámico y modifica la
  partida; su destructor libera tanto el arreglo como el encabezado.

Costos para las implementaciones de referencia:

| Operación | Haskell | C++ |
|---|---:|---:|
| Crear una partida | `O(C)` | `O(F*C)` por inicializar las celdas |
| Consultar una celda | `O(F+C)` | `O(1)` |
| Obtener columnas por ficha superior | `O(C)` | `O(F*C)` |
| Jugar, incluyendo revisar si ganó | `O((F+C)^2)` | `O(F+C)` |
| Memoria del tablero | `O(C + jugadas)` | `O(F*C)` |

En Haskell, acceder a una columna y a una fila recorre listas; la detección de
victoria realiza varias consultas de celda, de ahí el costo cuadrático. En C++,
la consulta de una celda es constante por el arreglo, pero la búsqueda del
primer lugar libre de una columna puede recorrer hasta `F` celdas.

# Glosario y repaso para el cuestionario teórico

Documento de estudio basado en las clases 1 a 11 disponibles en el workspace.
Cada unidad tiene definiciones breves y 10 preguntas modelo con respuestas
cortas, para practicar el formato de los cuestionarios de la cursada. Las
preguntas son originales para este repaso; no son transcripciones de
cuestionarios anteriores.

## Clase 1 — Tipos algebraicos

### Glosario

- **Dato:** unidad de información que se puede distinguir y manipular.
- **Tipo:** clasificación de expresiones que limita qué valores y operaciones
  son válidos.
- **Función:** transformación que recibe argumentos y produce un resultado.
- **Tipo algebraico:** tipo nuevo definido con `data` mediante constructores.
- **Constructor:** forma de construir un valor de un tipo; sus argumentos
  guardan los datos asociados.
- **Tipo enumerativo:** tipo con alternativas sin campos, como
  `data Dia = Lun | Mar`.
- **Producto/registro:** un valor agrupa varios campos a la vez. Todos están
  presentes en cada instancia.
- **Suma/variante:** un valor pertenece a una de varias alternativas, que
  pueden llevar datos distintos.
- **Pattern matching:** descomposición de un valor por su constructor; el orden
  de las ecuaciones puede afectar qué caso se ejecuta.
- **Tupla:** producto predefinido de una cantidad fija de componentes.
- **Polimorfismo paramétrico:** una función o tipo trabaja con tipos distintos
  sin depender de cuál sea el tipo concreto.
- **Sinónimo de tipo:** nombre alternativo para un tipo existente; no crea un
  tipo nuevo.
- **Función parcial:** función que no tiene resultado válido para toda entrada;
  debe documentarse su precondición o contemplarse el caso faltante.
- **Modelo denotacional/funcional:** describe resultados a partir de valores;
  una función no cambia por sí misma un estado externo.
- **Modelo destructivo/imperativo:** ejecuta comandos que modifican un estado.

### Preguntas modelo

1. **¿Qué diferencia hay entre dato y tipo?** Un dato es un valor; el tipo
   clasifica expresiones y restringe las operaciones válidas.
2. **¿Qué define un tipo algebraico?** Sus constructores y los argumentos que
   cada constructor puede contener.
3. **¿Cuál es la diferencia entre suma y producto?** La suma representa una
   alternativa; el producto reúne varios componentes simultáneamente.
4. **¿Para qué sirve un constructor?** Para crear valores de un tipo y
   distinguir sus variantes.
5. **¿Qué hace pattern matching?** Selecciona una forma del valor y permite
   acceder a sus componentes.
6. **¿Por qué importa el orden de las ecuaciones?** Se prueban en orden; una
   ecuación general antes de una específica puede ocultarla.
7. **¿Un sinónimo crea un tipo incompatible?** No, solo da otro nombre al mismo
   tipo.
8. **¿Qué aporta el polimorfismo paramétrico?** Permite reutilizar una
   definición para distintos tipos sin conocerlos internamente.
9. **¿Qué significa que una función sea parcial?** Que hay entradas para las
   que no está definida o requiere una precondición.
10. **¿En qué se diferencian los modelos funcional e imperativo?** El funcional
    produce valores; el imperativo cambia el estado mediante comandos.

## Clase 2 — Listas y recursión estructural

### Glosario

- **Lista:** secuencia recursiva; una lista es vacía (`[]`) o un elemento
  seguido del resto (`x:xs`).
- **Cabeza (`head`):** primer elemento; requiere una lista no vacía.
- **Cola (`tail`):** lista sin el primer elemento; requiere una lista no vacía.
- **Recursión estructural:** resuelve el caso vacío y combina el primer
  elemento con el resultado recursivo sobre el resto.
- **Caso base:** caso que termina la recursión sin volver a llamarse.
- **Caso recursivo:** reduce el problema, por ejemplo, pasando de `x:xs` a
  `xs`.
- **Recursión numérica:** suele reducir un número hasta llegar a cero; hay que
  contemplar el dominio, en particular entradas negativas.
- **Terminación:** propiedad de que las llamadas sucesivas se acercan al caso
  base.
- **Costo de lista:** `head`, `tail` y `(:)` son `O(1)`; buscar, contar o
  recorrer son generalmente `O(n)`. `xs ++ ys` cuesta `O(length xs)`.
- **Recursión anidada:** una operación lineal dentro de cada paso de un
  recorrido lineal puede producir `O(n²)`.

### Preguntas modelo

1. **¿Cuáles son los constructores de una lista?** La lista vacía `[]` y el
   constructor `(:)`, que agrega una cabeza a una cola.
2. **¿Qué representa `x:xs`?** Una lista cuyo primer elemento es `x` y cuyo
   resto es `xs`.
3. **¿Cuál es el caso base típico al recorrer listas?** La lista vacía.
4. **¿Qué debe pasar en cada llamada recursiva?** El problema debe reducirse,
   normalmente consumiendo un elemento.
5. **¿Por qué hay que revisar listas vacías antes de usar `head` o `tail`?**
   Porque ambas operaciones son parciales en la lista vacía.
6. **¿Cuánto cuesta `x:xs`?** `O(1)`, porque agrega un constructor al frente.
7. **¿Cuánto cuesta `xs ++ ys`?** `O(length xs)`; recorre la primera lista.
8. **¿Cuánto cuestan `length` y una búsqueda completa?** `O(n)`.
9. **¿Qué riesgo tiene una recursión numérica sobre un entero negativo?** Si
   el argumento no se acerca al caso base, puede no terminar.
10. **¿Qué costo puede tener una búsqueda lineal dentro de cada paso de un
    recorrido?** `O(n²)` en el peor caso.

## Clase 3 — Tipos recursivos y árboles

### Glosario

- **Tipo recursivo:** tipo cuya definición usa el propio tipo como parte de un
  constructor.
- **Tipo recursivo lineal:** cada paso recursivo contiene, como máximo, una
  parte recursiva principal; las listas son el ejemplo clásico.
- **Árbol binario:** estructura recursiva vacía o con una raíz y dos
  subárboles.
- **Hoja:** nodo sin hijos.
- **Recursión estructural sobre árbol:** caso vacío más caso nodo que combina
  resultados de los subárboles.
- **Altura:** longitud de un camino más largo desde el nodo hasta una hoja;
  aclarar si se cuenta en aristas o nodos.
- **Tamaño:** cantidad total de nodos.
- **Preorden/inorden/postorden:** orden de visita raíz-izquierda-derecha,
  izquierda-raíz-derecha y izquierda-derecha-raíz, respectivamente.
- **Árbol como estructura y árbol como datos:** se puede recorrer la forma del
  árbol o procesar los valores almacenados en sus nodos.

### Preguntas modelo

1. **¿Qué hace recursivo a un tipo?** Que alguno de sus constructores contiene
   valores del mismo tipo.
2. **¿Cuál es el caso base típico de un árbol binario?** El árbol vacío.
3. **¿Qué representa un nodo de árbol binario?** Un valor y dos subárboles:
   izquierdo y derecho.
4. **¿Cómo se calcula el tamaño?** `0` para vacío y `1 + tamaño(izq) +
   tamaño(der)` para un nodo.
5. **¿Cómo se calcula la altura?** Con la convención elegida para vacío y
   luego `1 + max(altura(izq), altura(der))`.
6. **¿Qué condición caracteriza una hoja?** Ambos hijos son vacíos.
7. **¿En qué orden visita preorden?** Raíz, subárbol izquierdo, subárbol
   derecho.
8. **¿En qué orden visita inorden?** Subárbol izquierdo, raíz, subárbol
   derecho.
9. **¿Cuánto cuesta un recorrido que visita cada nodo una vez?** `O(n)` tiempo.
10. **¿Qué debe combinar el caso recursivo de un árbol?** El valor de la raíz
    con el resultado obtenido para cada subárbol pertinente.

## Clase 4 — Repaso 1

Esta clase integra tipos algebraicos, listas, recursión numérica y estructural,
y árboles. El foco es reconocer el caso base adecuado, reducir correctamente
el problema y analizar las llamadas recursivas.

### Preguntas modelo

1. **¿Cómo se justifica que una recursión termine?** Se identifica una medida
   que disminuye hasta un caso base.
2. **¿Qué debe devolver el caso vacío al sumar una lista?** `0`, el neutro de
   la suma.
3. **¿Qué debe devolver el caso vacío al concatenar listas?** La lista que se
   concatena con ella.
4. **¿Qué estructura de resultado conviene para contar apariciones?** Un
   entero, sumando la coincidencia actual y el conteo del resto.
5. **¿Qué patrón se usa para transformar cada elemento?** Un caso base vacío
   y, en el caso recursivo, transformar la cabeza y continuar con la cola.
6. **¿Qué diferencia hay entre recursar sobre una lista y sobre un árbol?**
   La lista tiene un resto recursivo; el árbol suele tener dos subproblemas.
7. **¿Cómo se combinan los resultados de dos subárboles?** Según el propósito:
   se suman, comparan, concatenan o usan en otra operación.
8. **¿Cómo se detecta una hoja en pattern matching?** El nodo tiene ambos
   subárboles vacíos.
9. **¿Dos recorridos secuenciales de una lista cambian el orden asintótico?**
   No; `O(n)+O(n)` se simplifica a `O(n)`.
10. **¿Qué señal alerta sobre un costo cuadrático?** Un recorrido completo o
    búsqueda lineal repetido dentro de otro recorrido de tamaño `n`.

## Clase 5 — TADs: Stack, Queue y Set

### Glosario

- **TAD (Tipo Abstracto de Datos):** tipo definido por su comportamiento
  observable, independiente de cómo se representa.
- **Interfaz:** operaciones públicas, sus tipos, precondiciones y efectos.
- **Implementación:** representación interna y algoritmos que realizan la
  interfaz.
- **Barrera de abstracción:** límite que impide al usuario depender de los
  detalles internos.
- **Diseñador/implementador/usuario:** roles que definen la interfaz, realizan
  la representación o usan solo las operaciones públicas.
- **Invariante de representación:** condición que toda representación válida
  debe cumplir antes y después de cada operación.
- **Stack/pila:** TAD LIFO; el último elemento agregado sale primero.
- **Queue/cola:** TAD FIFO; el primer elemento agregado sale primero.
- **Set/conjunto:** colección sin elementos repetidos; interesa pertenencia,
  no posición.
- **Complejidad operacional:** cantidad de trabajo según el tamaño de la
  estructura y su representación.

### Preguntas modelo

1. **¿Qué define a un TAD?** Su interfaz y comportamiento, no su
   representación concreta.
2. **¿Puede haber varias implementaciones del mismo TAD?** Sí, si todas
   respetan la interfaz y el contrato.
3. **¿Qué puede hacer el usuario de un TAD?** Usar únicamente las operaciones
   públicas de la interfaz.
4. **¿Qué describe un invariante de representación?** Las relaciones que
   deben cumplir los campos internos para representar un valor válido.
5. **¿Qué significa LIFO?** Last In, First Out: sale primero el último que
   entró.
6. **¿Qué significa FIFO?** First In, First Out: sale primero el primero que
   entró.
7. **¿Qué distingue un Set de una lista común?** El Set no admite duplicados
   observables y no promete posición.
8. **¿Las operaciones de un TAD tienen costo fijo por su nombre?** No; el
   costo depende de la representación.
9. **¿Para qué se define una precondición?** Para precisar qué entradas hacen
   válida una operación, como consultar el tope de una pila no vacía.
10. **¿Qué significa que dos implementaciones sean intercambiables?** Que un
    usuario correcto no necesita cambiar si el contrato se mantiene.

## Clase 6 — Multisets, Maps y Priority Queues

### Glosario

- **Map/diccionario:** asocia claves únicas con valores; consultar una clave
  puede producir “no existe”.
- **Clave/valor:** identificador usado para buscar y dato asociado a esa clave.
- **Dominio:** conjunto de claves presentes en el Map.
- **Multiset/bag:** permite que un elemento aparezca más de una vez; se puede
  representar guardando elemento y cantidad.
- **Ocurrencia:** una aparición de un elemento en un multiset.
- **Priority Queue:** permite consultar/eliminar el elemento prioritario; el
  contrato define si es mínimo o máximo.
- **Representación ordenada/desordenada:** compromete los costos de insertar,
  consultar y borrar la prioridad.
- **Cardinalidad de multiset:** distinguir cantidad de elementos distintos de
  cantidad total de ocurrencias.

### Preguntas modelo

1. **¿Qué almacena un Map?** Asociaciones de clave a valor, con claves únicas.
2. **¿Qué representa `lookup` cuando la clave no está?** Un resultado de
   ausencia, frecuentemente `Nothing`.
3. **¿Qué es el dominio de un Map?** El conjunto de claves asociadas.
4. **¿En qué se diferencia Set de Multiset?** El Multiset conserva cuántas
   veces aparece cada elemento; el Set solo presencia/ausencia.
5. **¿Cómo se implementa un Multiset con Map?** Como `elemento -> cantidad`.
6. **¿Qué representa la prioridad en una PQ?** Qué elemento debe ser consultado
   o eliminado primero, según el contrato.
7. **¿Qué costo tiene insertar en una PQ de lista desordenada?** Puede ser
   `O(1)`, pero encontrar el mínimo cuesta `O(n)`.
8. **¿Qué costo tiene insertar en una PQ de lista ordenada?** `O(n)`; el
   mínimo queda accesible en `O(1)`.
9. **¿Cómo se actualiza una clave ya existente al asociar en un Map?** Según
   el contrato, normalmente se reemplaza su valor sin duplicar la clave.
10. **¿Qué tamaños se usan al analizar Map y Multiset?** Claves distintas
    para Map y, según la operación, claves distintas u ocurrencias para
    Multiset.

## Clase 7 — Heaps, BSTs y AVLs

### Glosario

- **Árbol lleno/completo (heap):** todos los niveles salvo, eventualmente, el
  último están completos; el último se ocupa de izquierda a derecha.
- **Heap/min-heap:** árbol completo donde cada padre es menor o igual que sus
  hijos; la raíz es el mínimo.
- **BST:** árbol binario de búsqueda: claves menores a la izquierda y mayores
  a la derecha, según la política de duplicados.
- **Altura `h`:** longitud del camino más largo; las búsquedas BST cuestan
  `O(h)`.
- **Árbol degenerado:** BST con forma similar a una lista; `h` puede ser `n`.
- **AVL:** BST que mantiene la diferencia de alturas de hijos en valor
  absoluto menor o igual que uno.
- **Factor de balance:** altura del hijo izquierdo menos altura del derecho.
- **Rotaciones LL/LR/RR/RL:** reestructuraciones locales para restaurar el
  balance AVL.
- **Flotar/hundir:** reparar el orden heap después de insertar o borrar la
  raíz.

### Preguntas modelo

1. **¿Qué orden garantiza un BST?** En cada nodo, menores a la izquierda y
   mayores a la derecha si no se admiten duplicados.
2. **¿Por qué una búsqueda BST visita una rama?** La comparación con la raíz
   descarta una de las dos ramas.
3. **¿Cuánto cuestan búsqueda, inserción y borrado en un BST?** `O(h)`; pueden
   ser `O(n)` si está degenerado.
4. **¿Qué casos tiene el borrado BST?** Hoja, un hijo o dos hijos; en el último
   se reemplaza por sucesor o predecesor y se elimina su posición original.
5. **¿Qué agrega AVL a BST?** Mantiene balance en todos los nodos y garantiza
   altura `O(log n)`.
6. **¿Cómo se calcula el factor de balance?** Altura izquierda menos altura
   derecha.
7. **¿Qué hace una rotación?** Cambia localmente la estructura y conserva el
   orden BST para recuperar el balance.
8. **¿Qué propiedad ordena una min-heap?** Cada padre es menor o igual que sus
   hijos; no ordena globalmente los subárboles como un BST.
9. **¿Cómo se inserta en heap?** En la primera posición libre y luego se flota
   hasta restablecer el orden.
10. **¿Cómo se borra el mínimo de una heap?** Se reemplaza la raíz por el
    último elemento y se hunde comparándolo con el hijo menor.

## Clase 8 — Repaso 2 e integración de TADs

### Glosario

- **Usuario de TAD:** resuelve una función usando la interfaz disponible, sin
  inspeccionar la representación.
- **Composición de TADs:** representación que usa otros TADs, como Map de Set
  o Map junto con Priority Queue.
- **Índices redundantes:** dos estructuras conservan la misma relación para
  responder consultas diferentes; deben mantenerse consistentes.
- **Actualización atómica del invariante:** cada alta, baja o cambio debe
  reflejarse en todos los índices pertinentes.
- **Costo compuesto:** costo de cada operación se multiplica por cuántas veces
  se ejecuta y se suma a las demás.
- **`Maybe`:** representa valor presente (`Just x`) o ausencia (`Nothing`).
- **Abstracción modular:** el cliente depende de los contratos de los TADs
  componentes, no de sus implementaciones.

### Preguntas modelo

1. **¿Qué diferencia hay entre implementar y usar un TAD?** Implementar
   permite trabajar con la representación; usar obliga a respetar la interfaz.
2. **¿Por qué un TAD puede usar otro TAD en su representación?** Para reutilizar
   sus operaciones y propiedades.
3. **¿Qué debe expresar el invariante de dos índices?** Que ambos describen
   coherentemente la misma relación.
4. **¿Qué riesgo hay al actualizar solo un índice?** La representación deja
   de cumplir el invariante y las consultas pueden contradecirse.
5. **¿Qué significa `Nothing` en una consulta de Map?** Que la clave no está
   asociada.
6. **¿Cómo se calcula `n` búsquedas de costo `O(log m)`?** `O(n log m)`.
7. **¿Cómo se calcula un recorrido de `n` elementos con una búsqueda lineal
   por elemento?** `O(n²)`.
8. **¿Por qué no se puede asumir que `union` cuesta `O(1)`?** Porque depende de
   la representación y de la cantidad de elementos procesados.
9. **¿Qué se hace al cambiar la prioridad de un elemento si la PQ no tiene
   operación de actualización?** Se elimina la versión vieja y se inserta la
   nueva, manteniendo los demás índices.
10. **¿Las implementaciones internas de los TADs son visibles al usuario?**
    No; solo las operaciones exportadas por la interfaz.

## Clase 9 — Modelo imperativo

### Glosario

- **Estado:** conjunto de valores almacenados en las variables/memoria en un
  momento dado.
- **Comando:** instrucción que puede cambiar el estado.
- **Procedimiento/función con efectos:** operación que, además de devolver un
  resultado, modifica un objeto accesible.
- **Variable:** nombre asociado a una ubicación/valor durante la ejecución.
- **Frame de activación:** espacio de una llamada a función; llamadas
  recursivas mantienen frames anidados.
- **Memoria estática/automática:** espacio de variables locales y parámetros
  durante sus vidas.
- **Recursión e iteración:** la recursión agrega frames por llamada; un ciclo
  puede resolver el mismo recorrido con espacio auxiliar constante.
- **`struct`:** agrupa campos bajo un tipo compuesto.
- **String estilo C:** secuencia de caracteres terminada por `'\0'`.
- **TAD en módulos:** interfaz declarada aparte de la implementación, por
  ejemplo en `.h` y `.cpp`.

### Preguntas modelo

1. **¿Qué cambia en el modelo imperativo al ejecutar un comando?** Puede cambiar
   el estado de la memoria.
2. **¿Qué diferencia hay con una función denotacional pura?** La pura describe
   un resultado; el comando puede tener efectos persistentes.
3. **¿Qué contiene un frame de activación?** Información local de una llamada,
   como parámetros y variables.
4. **¿Cuántos frames usa una recursión de profundidad `n`?** `O(n)` en el peor
   caso.
5. **¿Cuánta memoria auxiliar puede usar un ciclo con variables constantes?**
   `O(1)`.
6. **¿Qué ocurre al pasar un entero por valor y modificar el parámetro?** Se
   modifica la copia local, no la variable del llamador.
7. **¿Para qué sirve `struct`?** Para agrupar datos relacionados en campos.
8. **¿Cómo se detecta el final de un string C?** Con el carácter `'\0'`.
9. **¿Qué separa la interfaz de la implementación de un TAD?** El contrato
   público de los detalles internos.
10. **¿Cuándo importa analizar la memoria de bajo nivel?** Al usar punteros,
    arrays, strings o administración dinámica.

## Clase 10 — Punteros y arrays

### Glosario

- **Dirección:** ubicación de una variable u objeto en memoria.
- **Puntero:** valor que almacena una dirección.
- **Operador `&`:** obtiene la dirección de una variable.
- **Operador `*`:** desreferencia un puntero para acceder al objeto apuntado.
- **`nullptr`:** puntero que no apunta a un objeto válido.
- **Memoria dinámica:** memoria solicitada durante la ejecución y liberada
  explícitamente en C++.
- **`new`/`delete`:** reservan y liberan un objeto individual.
- **`new[]`/`delete[]`:** reservan y liberan un array dinámico.
- **Memory leak:** memoria reservada que deja de poder liberarse.
- **Dangling pointer:** puntero que conserva una dirección de un objeto ya
  destruido.
- **Array/capacidad/cantidad:** espacio contiguo, tamaño reservado y cantidad
  de elementos válidos.
- **Redimensión:** reservar otro array, copiar datos válidos, liberar el viejo
  y actualizar puntero y capacidad.

### Preguntas modelo

1. **¿Qué guarda un puntero?** Una dirección de memoria.
2. **¿Qué expresa `&x`?** La dirección de `x`.
3. **¿Qué expresa `*p`?** El objeto apuntado por `p`; requiere un puntero válido.
4. **¿Qué significa `nullptr`?** Que el puntero no referencia un objeto.
5. **¿Con qué se libera `new T`?** Con `delete`.
6. **¿Con qué se libera `new T[n]`?** Con `delete[]`.
7. **¿Qué es un memory leak?** Una reserva dinámica que queda sin liberar y sin
   referencia útil para recuperarla.
8. **¿Qué es un dangling pointer?** Un puntero a un objeto cuya vida ya terminó.
9. **¿Qué índices son válidos en un array de cantidad `n`?** De `0` a `n-1`.
10. **¿Qué elementos se copian al redimensionar un ArrayList?** Solo los
    `cantidad` elementos válidos, no toda la capacidad no inicializada.

## Clase 11 — Linked lists, árboles y heaps en imperativo

### Glosario

- **Nodo:** registro que contiene un dato y uno o más enlaces a otros nodos.
- **Linked list:** secuencia de nodos conectados por punteros; no requiere
  memoria contigua.
- **Primero/último:** punteros a extremos; el último suele enlazar a `nullptr`
  en una lista lineal.
- **Iterador:** objeto que recorre una estructura mediante operaciones de
  inicio, consulta y avance sin exponer más representación de la necesaria.
- **Árbol con punteros:** nodo con valor y enlaces a subárboles; el vacío puede
  representarse con `nullptr`.
- **Liberación postorden:** destruir primero los subárboles y luego el nodo
  raíz.
- **DFS:** recorrido en profundidad, normalmente con recursión o pila.
- **BFS:** recorrido por niveles, usando una cola.
- **Heap binaria en array:** árbol completo guardado por niveles en un array;
  con índices desde 1, hijos de `i` en `2i` y `2i+1`.
- **Invariante de enlaces:** los punteros, extremos y contadores deben
  describir exactamente los nodos alcanzables.

### Preguntas modelo

1. **¿Cómo se representa una lista vacía con punteros?** Usualmente con
   `primero == nullptr` y, si existe, `ultimo == nullptr`.
2. **¿Qué invariante debe cumplir una lista con contador?** La cantidad coincide
   con los nodos alcanzables desde el primero.
3. **¿Por qué se guarda el siguiente antes de borrar un nodo?** Porque después
   de `delete` no se puede leer el nodo destruido.
4. **¿Qué casos borde se revisan al borrar?** Vacía, primer nodo, último,
   único nodo y valor ausente.
5. **¿Qué agrega un iterador?** Permite recorrer elementos por una interfaz de
   avance/consulta.
6. **¿En qué orden se libera un árbol?** Primero hijos/subárboles y finalmente
   la raíz, para no perder sus direcciones.
7. **¿Qué estructura auxiliar usa DFS iterativo?** Una pila.
8. **¿Qué estructura auxiliar usa BFS?** Una cola.
9. **¿Cómo se guardan los nodos de un heap binario en array?** Por niveles,
   conservando que el árbol sea completo.
10. **Con índices desde 1, dónde están los hijos de `i`?** En `2i` y `2i+1`.

## Repaso transversal: conceptos que suelen confundirse

- **TAD vs. estructura de datos:** el TAD especifica comportamiento; una
  estructura concreta implementa ese comportamiento.
- **BST vs. Heap:** BST ordena claves globalmente por ramas; Heap solo impone
  el orden entre padre e hijos y además completitud.
- **BST vs. AVL:** todo AVL es BST, pero un BST no necesariamente está
  balanceado.
- **Set vs. Multiset:** Set no repite; Multiset conserva multiplicidades.
- **Queue vs. Priority Queue:** Queue atiende por orden de llegada; Priority
  Queue por prioridad.
- **Cantidad vs. capacidad:** cantidad cuenta elementos válidos; capacidad
  cuenta espacios reservados.
- **Memoria estática vs. dinámica:** variables/parámetros locales frente a
  objetos reservados durante la ejecución.
- **Costo peor caso vs. amortizado:** peor caso mira una operación individual;
  amortizado reparte el costo de una secuencia de operaciones.
- **Recursión vs. complejidad:** la profundidad recursiva afecta memoria
  auxiliar, además del tiempo.
- **Interfaz vs. implementación:** la interfaz dice qué se puede hacer; la
  implementación explica cómo y con qué costo.
/*
MODELO DE PARCIAL INTEGRADOR: REFUGIO VETERINARIO

Este ejercicio parte del TAD de dominio del ejercicio 7 del modelo en Haskell.
La resolucion esta en un solo archivo para poder leerla y probarla. En una
entrega separada, la interfaz publica iria en Refugio.h y la implementacion
en Refugio.cpp; el main seria el programa cliente.

ENUNCIADO

Un refugio registra animales identificados por un codigo, un nombre y una
especie. Solo admite especies habilitadas al crear el refugio. Cada especie
tiene su propia fila de espera. Tambien se pueden programar casos clinicos,
que se atienden por urgencia (1 es la mas urgente; ante empate, va primero el
codigo menor). El refugio lleva el stock de insumos y un historial de los
ultimos movimientos.

7.a Modo implementador:
- Definir Animal, CasoClinico, Movimiento y la representacion del Refugio.
- Usar como componentes los TADs clasicos vistos: Map, Queue, Set, MultiSet,
  Priority Queue, AVL y Stack.
- Enunciar invariantes, ownership de memoria y costos de las operaciones.
- Implementar las operaciones publicas del Refugio.

7.b Modo usuario:
- Usar crearRefugio, registrarAnimal, estaRegistrado, consultarAnimal,
  cantidadEnEspera, copiarCodigosEnEspera, siguienteEnEspera, programarCaso,
  atenderCasoMasUrgente, reponerInsumo, stockDe y ultimoMovimiento.
- No acceder a los campos internos del Refugio ni a los TADs que lo componen.
- Liberar todo lo reservado dinamicamente.

CONSIDERACIONES DE C++
- El Refugio se maneja mediante un puntero opaco. La implementacion es dueña
  de sus componentes; quien llama es dueño del Refugio y debe destruirlo una
  sola vez.
- Salvo destruirRefugio, las operaciones reciben un Refugio vivo y no nulo.
- Una operacion que devuelve bool informa si encontro/realizo la operacion.
  Los parametros de salida se escriben solo cuando devuelve true.
- Las Queue y Stack tienen nodos propios. El Map de filas es dueño de cada
  Queue almacenada. Los nodos del AVL, Map y Priority Queue tampoco se
  comparten.
- Se usan new/delete y new[]/delete[] de manera correspondiente. No se usan
  contenedores de la biblioteca estandar.
- string administra su propia memoria; no se libera manualmente.
- Como en los ejercicios de la cursada, se asume que las reservas con new
  tienen exito.
*/

#include <iostream>
using namespace std;

struct Animal
{
    int codigo;
    string nombre;
    string especie;
};

struct CasoClinico
{
    int urgencia;
    int codigoAnimal;
};

enum TipoMovimiento
{
    AltaAnimal,
    CasoProgramado,
    CasoAtendido,
    InsumoRepuesto
};

struct Movimiento
{
    TipoMovimiento tipo;
    int codigo;
    string insumo;
};

enum ErrorRefugio
{
    SinError,
    CodigoDuplicado,
    EspecieNoHabilitada,
    UrgenciaInvalida,
    AnimalNoRegistrado
};

// Interfaces publicas del TAD de dominio.
struct RefugioSt;
typedef RefugioSt* Refugio;

struct InsumoInicial
{
    string nombre;
    int cantidad;
};

Refugio crearRefugio(
    const string* especies,
    int cantidadEspecies,
    const InsumoInicial* insumos,
    int cantidadInsumos);
void destruirRefugio(Refugio refugio);
ErrorRefugio registrarAnimal(Refugio refugio, const Animal& animal, int urgencia);
bool estaRegistrado(Refugio refugio, int codigo);
bool consultarAnimal(Refugio refugio, int codigo, Animal* resultado);
int cantidadEnEspera(Refugio refugio, const string& especie);
int copiarCodigosEnEspera(
    Refugio refugio,
    const string& especie,
    int* destino,
    int capacidad);
bool siguienteEnEspera(Refugio refugio, const string& especie, int* codigo);
ErrorRefugio programarCaso(Refugio refugio, CasoClinico caso);
bool atenderCasoMasUrgente(Refugio refugio, CasoClinico* resultado);
void reponerInsumo(Refugio refugio, const string& insumo);
int stockDe(Refugio refugio, const string& insumo);
bool ultimoMovimiento(Refugio refugio, Movimiento* resultado);

// ============================ TAD QUEUE ============================

struct NodoCodigo
{
    int codigo;
    NodoCodigo* sig;
};

struct QueueSt
{
    int cantidad;
    NodoCodigo* primero;
    NodoCodigo* ultimo;
};
typedef QueueSt* Queue;

static Queue emptyQ()
{
    return new QueueSt{0, nullptr, nullptr};
}
/* Tiempo O(1), stack O(1), heap O(1): reserva el encabezado. */

static bool isEmptyQ(Queue q)
{
    return q->cantidad == 0;
}
/* Tiempo O(1), stack O(1), heap O(1). */

static int sizeQ(Queue q)
{
    return q->cantidad;
}
/* Tiempo O(1), stack O(1), heap O(1). */

static void enqueue(int codigo, Queue q)
{
    NodoCodigo* nuevo = new NodoCodigo{codigo, nullptr};
    if (q->ultimo == nullptr)
    {
        q->primero = nuevo;
    }
    else
    {
        q->ultimo->sig = nuevo;
    }
    q->ultimo = nuevo;
    q->cantidad++;
}
/* Tiempo O(1), stack O(1), heap O(1): reserva un nodo. */

static bool firstQ(Queue q, int* resultado)
{
    if (isEmptyQ(q) || resultado == nullptr)
    {
        cerr << "firstQ: Queue vacia o resultado nulo.\n";
        return false;
    }
    *resultado = q->primero->codigo;
    return true;
}
/* Tiempo O(1), stack O(1), heap O(1). */

static bool dequeue(Queue q)
{
    if (isEmptyQ(q))
    {
        cerr << "dequeue: Queue vacia.\n";
        return false;
    }
    NodoCodigo* eliminado = q->primero;
    q->primero = eliminado->sig;
    if (q->primero == nullptr)
    {
        q->ultimo = nullptr;
    }
    delete eliminado;
    q->cantidad--;
    return true;
}
/* Tiempo O(1), stack O(1), heap O(1): libera un nodo. */

static void copyQ(Queue q, int* destino)
{
    NodoCodigo* actual = q->primero;
    int i = 0;
    while (actual != nullptr)
    {
        destino[i] = actual->codigo;
        i++;
        actual = actual->sig;
    }
}
/* Si hay Q elementos, tiempo O(Q), stack O(1), heap O(1). */

static void destroyQ(Queue q)
{
    while (!isEmptyQ(q))
    {
        dequeue(q);
    }
    delete q;
}
/* Si hay Q elementos, tiempo O(Q), stack O(1), libera Q nodos y el encabezado. */

/*
INV.REP Queue:
- cantidad >= 0 y coincide con los nodos alcanzables desde primero.
- primero == nullptr sii ultimo == nullptr sii cantidad == 0.
- Si no esta vacia, ultimo es alcanzable desde primero y ultimo->sig == nullptr.
*/

// ============================ TAD MAP =============================
// Map especializado para guardar Animal por codigo.

struct NodoAsocAnimal
{
    int clave;
    Animal valor;
    NodoAsocAnimal* sig;
};

struct MapAnimalesSt
{
    int cantidad;
    NodoAsocAnimal* primero;
};
typedef MapAnimalesSt* MapAnimales;

static MapAnimales emptyMapAnimales()
{
    return new MapAnimalesSt{0, nullptr};
}
/* Tiempo O(1), stack O(1), heap O(1): reserva el encabezado. */

static bool lookupM(MapAnimales mapa, int clave, Animal* resultado)
{
    NodoAsocAnimal* actual = mapa->primero;
    while (actual != nullptr && actual->clave != clave)
    {
        actual = actual->sig;
    }
    if (actual == nullptr)
    {
        return false;
    }
    *resultado = actual->valor;
    return true;
}
/* Tiempo O(A) en el peor caso, stack O(1), heap O(1). */

static void assocM(MapAnimales mapa, int clave, const Animal& animal)
{
    NodoAsocAnimal* actual = mapa->primero;
    while (actual != nullptr && actual->clave != clave)
    {
        actual = actual->sig;
    }
    if (actual != nullptr)
    {
        actual->valor = animal;
    }
    else
    {
        mapa->primero = new NodoAsocAnimal{clave, animal, mapa->primero};
        mapa->cantidad++;
    }
}
/* Tiempo O(A), stack O(1), heap O(1): agrega un nodo solo si falta la clave. */

static void destroyMapAnimales(MapAnimales mapa)
{
    NodoAsocAnimal* actual = mapa->primero;
    while (actual != nullptr)
    {
        NodoAsocAnimal* siguiente = actual->sig;
        delete actual;
        actual = siguiente;
    }
    delete mapa;
}
/* Tiempo O(A), stack O(1), libera A asociaciones y el encabezado. */

/*
INV.REP MapAnimales:
- cantidad coincide con las asociaciones alcanzables desde primero.
- No hay dos asociaciones con la misma clave ni ciclos en la lista.
*/

// Map especializado para asociar cada especie con su Queue de codigos.

struct NodoAsocFila
{
    string especie;
    Queue fila;
    NodoAsocFila* sig;
};

struct MapFilasSt
{
    int cantidad;
    NodoAsocFila* primero;
};
typedef MapFilasSt* MapFilas;

static MapFilas emptyMapFilas()
{
    return new MapFilasSt{0, nullptr};
}
/* Tiempo O(1), stack O(1), heap O(1): reserva el encabezado. */

static Queue lookupFila(MapFilas mapa, const string& especie)
{
    NodoAsocFila* actual = mapa->primero;
    while (actual != nullptr && actual->especie != especie)
    {
        actual = actual->sig;
    }
    return actual == nullptr ? nullptr : actual->fila;
}
/* Tiempo O(F), stack O(1), heap O(1). Devuelve un puntero prestado. */

static void assocFila(MapFilas mapa, const string& especie, Queue fila)
{
    NodoAsocFila* actual = mapa->primero;
    while (actual != nullptr && actual->especie != especie)
    {
        actual = actual->sig;
    }
    if (actual != nullptr)
    {
        if (actual->fila != fila)
        {
            destroyQ(actual->fila);
            actual->fila = fila;
        }
    }
    else
    {
        mapa->primero = new NodoAsocFila{especie, fila, mapa->primero};
        mapa->cantidad++;
    }
}
/*
Si F filas y Q codigos en la fila anterior:
- Tiempo O(F) al agregar una especie; O(F + Q) al reemplazar una Queue.
- Stack O(1); agrega un nodo al Map si la especie no estaba.
- El Map toma ownership de la Queue nueva.
*/

static void destroyMapFilas(MapFilas mapa)
{
    NodoAsocFila* actual = mapa->primero;
    while (actual != nullptr)
    {
        NodoAsocFila* siguiente = actual->sig;
        destroyQ(actual->fila);
        delete actual;
        actual = siguiente;
    }
    delete mapa;
}
/* Tiempo O(F + Qtotal), stack O(1), libera nodos y todas sus Queue. */

/*
INV.REP MapFilas:
- Una sola Queue por especie; el Map es dueño de cada Queue almacenada.
- Cada Queue conserva el orden FIFO de los animales de esa especie.
*/

// ============================= TAD SET =============================

struct NodoEspecie
{
    string especie;
    NodoEspecie* sig;
};

struct SetEspeciesSt
{
    int cantidad;
    NodoEspecie* primero;
};
typedef SetEspeciesSt* SetEspecies;

static SetEspecies emptySet()
{
    return new SetEspeciesSt{0, nullptr};
}
/* Tiempo O(1), stack O(1), heap O(1): reserva el encabezado. */

static bool belongsS(SetEspecies set, const string& especie)
{
    NodoEspecie* actual = set->primero;
    while (actual != nullptr && actual->especie != especie)
    {
        actual = actual->sig;
    }
    return actual != nullptr;
}
/* Tiempo O(E), stack O(1), heap O(1). */

static void addS(SetEspecies set, const string& especie)
{
    if (!belongsS(set, especie))
    {
        set->primero = new NodoEspecie{especie, set->primero};
        set->cantidad++;
    }
}
/* Tiempo O(E), stack O(1), heap O(1): reserva un nodo si no pertenecia. */

static void destroySet(SetEspecies set)
{
    NodoEspecie* actual = set->primero;
    while (actual != nullptr)
    {
        NodoEspecie* siguiente = actual->sig;
        delete actual;
        actual = siguiente;
    }
    delete set;
}
/* Tiempo O(E), stack O(1), libera E nodos y el encabezado. */

/*
INV.REP SetEspecies: no hay especies repetidas y cantidad cuenta sus nodos.
*/

// =========================== TAD MULTISET ==========================

struct NodoInsumo
{
    string nombre;
    int cantidad;
    NodoInsumo* sig;
};

struct MultiSetSt
{
    int distintos;
    NodoInsumo* primero;
};
typedef MultiSetSt* MultiSet;

static MultiSet emptyMS()
{
    return new MultiSetSt{0, nullptr};
}
/* Tiempo O(1), stack O(1), heap O(1): reserva el encabezado. */

static int occurrencesMS(MultiSet ms, const string& nombre)
{
    NodoInsumo* actual = ms->primero;
    while (actual != nullptr && actual->nombre != nombre)
    {
        actual = actual->sig;
    }
    return actual == nullptr ? 0 : actual->cantidad;
}
/* Tiempo O(S), stack O(1), heap O(1). */

static void addMS(MultiSet ms, const string& nombre)
{
    NodoInsumo* actual = ms->primero;
    while (actual != nullptr && actual->nombre != nombre)
    {
        actual = actual->sig;
    }
    if (actual != nullptr)
    {
        actual->cantidad++;
    }
    else
    {
        ms->primero = new NodoInsumo{nombre, 1, ms->primero};
        ms->distintos++;
    }
}
/* Tiempo O(S), stack O(1), heap O(1): reserva un nodo si es insumo nuevo. */

static void destroyMS(MultiSet ms)
{
    NodoInsumo* actual = ms->primero;
    while (actual != nullptr)
    {
        NodoInsumo* siguiente = actual->sig;
        delete actual;
        actual = siguiente;
    }
    delete ms;
}
/* Tiempo O(S), stack O(1), libera S nodos y el encabezado. */

/*
INV.REP MultiSet:
- Cada insumo distinto aparece una sola vez.
- Las cantidades almacenadas son siempre positivas.
*/

// ======================= TAD PRIORITY QUEUE ========================
// Min-heap en arreglo dinamico. Urgencia menor tiene mayor prioridad.

struct PriorityQueueSt
{
    int cantidad;
    int capacidad;
    CasoClinico* elementos;
};
typedef PriorityQueueSt* PriorityQueue;

static bool antes(CasoClinico a, CasoClinico b)
{
    return a.urgencia < b.urgencia
        || (a.urgencia == b.urgencia && a.codigoAnimal < b.codigoAnimal);
}
/* Tiempo O(1), stack O(1), heap O(1). */

static PriorityQueue emptyPQ()
{
    PriorityQueue pq = new PriorityQueueSt{0, 4, nullptr};
    pq->elementos = new CasoClinico[pq->capacidad];
    return pq;
}
/* Tiempo O(1), stack O(1), heap O(1): reserva encabezado y 4 casos. */

static bool isEmptyPQ(PriorityQueue pq)
{
    return pq->cantidad == 0;
}
/* Tiempo O(1), stack O(1), heap O(1). */

static void resizePQ(PriorityQueue pq)
{
    int nuevaCapacidad = pq->capacidad * 2;
    CasoClinico* nuevos = new CasoClinico[nuevaCapacidad];
    for (int i = 0; i < pq->cantidad; i++)
    {
        nuevos[i] = pq->elementos[i];
    }
    delete[] pq->elementos;
    pq->elementos = nuevos;
    pq->capacidad = nuevaCapacidad;
}
/* Si hay C casos, tiempo y espacio temporal O(C), stack O(1).
Reserva arreglo doble y libera el arreglo anterior. */

static void insertPQ(PriorityQueue pq, CasoClinico caso)
{
    if (pq->cantidad == pq->capacidad)
    {
        resizePQ(pq);
    }
    int actual = pq->cantidad;
    pq->cantidad++;
    while (actual > 0)
    {
        int padre = (actual - 1) / 2;
        if (!antes(caso, pq->elementos[padre]))
        {
            break;
        }
        pq->elementos[actual] = pq->elementos[padre];
        actual = padre;
    }
    pq->elementos[actual] = caso;
}
/* Sin redimensionar, tiempo O(log C); si duplica capacidad, O(C).
Stack O(1); puede reservar un arreglo doble. Amortizado O(log C). */

static bool findMinPQ(PriorityQueue pq, CasoClinico* resultado)
{
    if (isEmptyPQ(pq) || resultado == nullptr)
    {
        cerr << "findMinPQ: Priority Queue vacia o resultado nulo.\n";
        return false;
    }
    *resultado = pq->elementos[0];
    return true;
}
/* Tiempo O(1), stack O(1), heap O(1). */

static bool deleteMinPQ(PriorityQueue pq)
{
    if (isEmptyPQ(pq))
    {
        cerr << "deleteMinPQ: Priority Queue vacia.\n";
        return false;
    }
    pq->cantidad--;
    if (pq->cantidad == 0)
    {
        return true;
    }

    CasoClinico ultimo = pq->elementos[pq->cantidad];
    int actual = 0;
    int hijo = 1;
    while (hijo < pq->cantidad)
    {
        int menor = hijo;
        int derecho = hijo + 1;
        if (derecho < pq->cantidad
            && antes(pq->elementos[derecho], pq->elementos[hijo]))
        {
            menor = derecho;
        }
        if (!antes(pq->elementos[menor], ultimo))
        {
            break;
        }
        pq->elementos[actual] = pq->elementos[menor];
        actual = menor;
        hijo = 2 * actual + 1;
    }
    pq->elementos[actual] = ultimo;
    return true;
}
/* Tiempo O(log C), stack O(1), heap O(1). */

static void destroyPQ(PriorityQueue pq)
{
    delete[] pq->elementos;
    delete pq;
}
/* Tiempo O(capacidad), stack O(1), libera arreglo y encabezado. */

/*
INV.REP Priority Queue:
- El arreglo tiene cantidad elementos ocupados y capacidad posiciones.
- Para cada hijo, el padre no tiene menor prioridad que el hijo.
*/

// ============================= TAD AVL =============================

struct NodoAVL
{
    int codigo;
    int altura;
    NodoAVL* izq;
    NodoAVL* der;
};
typedef NodoAVL* AVL;

static int alturaAVL(AVL a)
{
    return a == nullptr ? 0 : a->altura;
}
/* Tiempo O(1), stack O(1), heap O(1). */

static void actualizarAltura(AVL a)
{
    int izquierda = alturaAVL(a->izq);
    int derecha = alturaAVL(a->der);
    a->altura = 1 + (izquierda > derecha ? izquierda : derecha);
}
/* Tiempo O(1), stack O(1), heap O(1). */

static int factorBalance(AVL a)
{
    return a == nullptr ? 0 : alturaAVL(a->izq) - alturaAVL(a->der);
}
/* Tiempo O(1), stack O(1), heap O(1). */

static AVL rotarDerecha(AVL raiz)
{
    AVL nuevaRaiz = raiz->izq;
    raiz->izq = nuevaRaiz->der;
    nuevaRaiz->der = raiz;
    actualizarAltura(raiz);
    actualizarAltura(nuevaRaiz);
    return nuevaRaiz;
}
/* Tiempo O(1), stack O(1), heap O(1); solo reencadena punteros. */

static AVL rotarIzquierda(AVL raiz)
{
    AVL nuevaRaiz = raiz->der;
    raiz->der = nuevaRaiz->izq;
    nuevaRaiz->izq = raiz;
    actualizarAltura(raiz);
    actualizarAltura(nuevaRaiz);
    return nuevaRaiz;
}
/* Tiempo O(1), stack O(1), heap O(1); solo reencadena punteros. */

static AVL insertarAVL(AVL a, int codigo)
{
    if (a == nullptr)
    {
        return new NodoAVL{codigo, 1, nullptr, nullptr};
    }
    if (codigo < a->codigo)
    {
        a->izq = insertarAVL(a->izq, codigo);
    }
    else if (codigo > a->codigo)
    {
        a->der = insertarAVL(a->der, codigo);
    }
    else
    {
        return a;
    }

    actualizarAltura(a);
    int balance = factorBalance(a);
    if (balance > 1)
    {
        if (codigo > a->izq->codigo)
        {
            a->izq = rotarIzquierda(a->izq);
        }
        return rotarDerecha(a);
    }
    if (balance < -1)
    {
        if (codigo < a->der->codigo)
        {
            a->der = rotarDerecha(a->der);
        }
        return rotarIzquierda(a);
    }
    return a;
}
/* Con A nodos, tiempo O(log A) y stack O(log A); reserva un nodo O(1)
si el codigo no estaba. Rebalancear cuesta O(1) en cada nivel. */

static bool belongsAVL(AVL a, int codigo)
{
    while (a != nullptr)
    {
        if (codigo == a->codigo)
        {
            return true;
        }
        a = codigo < a->codigo ? a->izq : a->der;
    }
    return false;
}
/* Tiempo O(log A), stack O(1), heap O(1). */

static void destroyAVL(AVL a)
{
    if (a != nullptr)
    {
        destroyAVL(a->izq);
        destroyAVL(a->der);
        delete a;
    }
}
/* Tiempo O(A), stack O(log A) por la altura AVL; libera A nodos. */

/*
INV.REP AVL:
- Respeta el orden BST, no almacena codigos repetidos.
- La diferencia de alturas de los hijos de cada nodo es como maximo uno.
- altura guarda la altura correcta; altura(nullptr) = 0.
*/

// ============================= TAD STACK ===========================

struct NodoMovimiento
{
    Movimiento movimiento;
    NodoMovimiento* sig;
};

struct StackSt
{
    int cantidad;
    NodoMovimiento* tope;
};
typedef StackSt* Stack;

static Stack emptyStack()
{
    return new StackSt{0, nullptr};
}
/* Tiempo O(1), stack O(1), heap O(1): reserva el encabezado. */

static bool isEmptyStack(Stack stack)
{
    return stack->cantidad == 0;
}
/* Tiempo O(1), stack O(1), heap O(1). */

static void pushS(Stack stack, const Movimiento& movimiento)
{
    stack->tope = new NodoMovimiento{movimiento, stack->tope};
    stack->cantidad++;
}
/* Tiempo O(1), stack O(1), heap O(1): reserva un nodo. */

static bool topS(Stack stack, Movimiento* resultado)
{
    if (isEmptyStack(stack))
    {
        return false;
    }
    *resultado = stack->tope->movimiento;
    return true;
}
/* Tiempo O(1), stack O(1), heap O(1). */

static void destroyStack(Stack stack)
{
    while (!isEmptyStack(stack))
    {
        NodoMovimiento* eliminado = stack->tope;
        stack->tope = eliminado->sig;
        delete eliminado;
        stack->cantidad--;
    }
    delete stack;
}
/* Tiempo O(H), stack O(1), libera H nodos y el encabezado. */

/*
INV.REP Stack: cantidad cuenta los nodos alcanzables desde tope; el primer
nodo es el mas reciente.
*/

// =========================== TAD REFUGIO ===========================

struct RefugioSt
{
    MapAnimales animales;
    MapFilas filas;
    SetEspecies especies;
    MultiSet insumos;
    PriorityQueue casos;
    AVL codigos;
    Stack historial;
};

/*
INV.REP Refugio:
- animales tiene una sola entrada por codigo y codigos es un AVL con
  exactamente esos mismos codigos.
- Cada animal aparece una sola vez en la Queue de su especie.
- Las especies de filas pertenecen al Set de especies habilitadas.
- Cada caso de la Priority Queue refiere a un codigo de animal registrado.
- El MultiSet contiene cantidades positivas; Stack guarda los movimientos.

El Refugio es dueño de todos sus componentes. MapFilas es dueño de sus Queue.
*/

Refugio crearRefugio(
    const string* especies,
    int cantidadEspecies,
    const InsumoInicial* insumos,
    int cantidadInsumos)
{
    if (cantidadEspecies < 0 || cantidadInsumos < 0
        || (cantidadEspecies > 0 && especies == nullptr)
        || (cantidadInsumos > 0 && insumos == nullptr))
    {
        cerr << "crearRefugio: argumentos invalidos.\n";
        return nullptr;
    }
    for (int i = 0; i < cantidadInsumos; i++)
    {
        if (insumos[i].cantidad < 0)
        {
            cerr << "crearRefugio: stock negativo.\n";
            return nullptr;
        }
    }

    Refugio refugio =
        new RefugioSt{nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr};
    refugio->animales = emptyMapAnimales();
    refugio->filas = emptyMapFilas();
    refugio->especies = emptySet();
    refugio->insumos = emptyMS();
    refugio->casos = emptyPQ();
    refugio->historial = emptyStack();

    for (int i = 0; i < cantidadEspecies; i++)
    {
        addS(refugio->especies, especies[i]);
    }
    for (int i = 0; i < cantidadInsumos; i++)
    {
        for (int j = 0; j < insumos[i].cantidad; j++)
        {
            addMS(refugio->insumos, insumos[i].nombre);
        }
    }
    return refugio;
}
/*
Si E especies habilitadas y N unidades de insumo:
- Tiempo: O(E^2 + N*S), porque Set y MultiSet estan implementados con listas.
- Stack: O(1).
- Heap: O(1) encabezados, mas los nodos de especies e insumos O(E + S).
*/

void destruirRefugio(Refugio refugio)
{
    if (refugio == nullptr)
    {
        return;
    }
    if (refugio->animales != nullptr)
    {
        destroyMapAnimales(refugio->animales);
    }
    if (refugio->filas != nullptr)
    {
        destroyMapFilas(refugio->filas);
    }
    if (refugio->especies != nullptr)
    {
        destroySet(refugio->especies);
    }
    if (refugio->insumos != nullptr)
    {
        destroyMS(refugio->insumos);
    }
    if (refugio->casos != nullptr)
    {
        destroyPQ(refugio->casos);
    }
    destroyAVL(refugio->codigos);
    if (refugio->historial != nullptr)
    {
        destroyStack(refugio->historial);
    }
    delete refugio;
}
/*
Si A animales, F filas, Qtotal codigos en fila, E especies, S insumos,
C casos y H movimientos:
- Tiempo: O(A + F + Qtotal + E + S + C + A + H).
- Stack: O(log A) por la liberacion recursiva del AVL.
- Heap: libera todos los nodos, arreglos y encabezados del Refugio.
*/

ErrorRefugio registrarAnimal(Refugio refugio, const Animal& animal, int urgencia)
{
    if (belongsAVL(refugio->codigos, animal.codigo))
    {
        return CodigoDuplicado;
    }
    if (!belongsS(refugio->especies, animal.especie))
    {
        return EspecieNoHabilitada;
    }
    if (urgencia < 1 || urgencia > 5)
    {
        return UrgenciaInvalida;
    }

    Queue fila = lookupFila(refugio->filas, animal.especie);
    if (fila == nullptr)
    {
        fila = emptyQ();
        assocFila(refugio->filas, animal.especie, fila);
    }

    assocM(refugio->animales, animal.codigo, animal);
    refugio->codigos = insertarAVL(refugio->codigos, animal.codigo);
    enqueue(animal.codigo, fila);
    insertPQ(refugio->casos, CasoClinico{urgencia, animal.codigo});
    pushS(refugio->historial, Movimiento{AltaAnimal, animal.codigo, ""});
    return SinError;
}
/*
Si A animales, E especies habilitadas, F filas y C casos:
- Tiempo: O(A + E + F + log A + log C) amortizado.
- Stack: O(log A), por insertarAVL.
- Heap: reserva asociaciones/nodos para el animal, su fila, el AVL y el Stack.
  insertPQ puede redimensionar su arreglo y costar O(C) en el peor caso.
*/

bool estaRegistrado(Refugio refugio, int codigo)
{
    return belongsAVL(refugio->codigos, codigo);
}
/* Tiempo O(log A), stack O(1), heap O(1). */

bool consultarAnimal(Refugio refugio, int codigo, Animal* resultado)
{
    if (resultado == nullptr)
    {
        cerr << "consultarAnimal: resultado nulo.\n";
        return false;
    }
    return lookupM(refugio->animales, codigo, resultado);
}
/* Tiempo O(A), stack O(1), heap O(1). */

int cantidadEnEspera(Refugio refugio, const string& especie)
{
    Queue fila = lookupFila(refugio->filas, especie);
    return fila == nullptr ? 0 : sizeQ(fila);
}
/* Tiempo O(F), stack O(1), heap O(1). */

int copiarCodigosEnEspera(
    Refugio refugio,
    const string& especie,
    int* destino,
    int capacidad)
{
    int cantidad = cantidadEnEspera(refugio, especie);
    if (capacidad < cantidad || (cantidad > 0 && destino == nullptr))
    {
        cerr << "copiarCodigosEnEspera: destino insuficiente.\n";
        return -1;
    }
    if (cantidad > 0)
    {
        copyQ(lookupFila(refugio->filas, especie), destino);
    }
    return cantidad;
}
/*
Con F filas y Q codigos en esa Queue:
- Tiempo O(F + Q), stack O(1), heap O(1).
- Escribe en el arreglo del cliente; no reserva memoria.
- Devuelve -1 si la capacidad no alcanza o el destino es nulo cuando hace falta.
*/

bool siguienteEnEspera(Refugio refugio, const string& especie, int* codigo)
{
    if (codigo == nullptr)
    {
        cerr << "siguienteEnEspera: codigo nulo.\n";
        return false;
    }
    Queue fila = lookupFila(refugio->filas, especie);
    if (fila == nullptr || isEmptyQ(fila))
    {
        return false;
    }
    if (!firstQ(fila, codigo))
    {
        return false;
    }
    dequeue(fila);
    return true;
}
/* Tiempo O(F), stack O(1), heap O(1); dequeue libera un nodo de la Queue. */

ErrorRefugio programarCaso(Refugio refugio, CasoClinico caso)
{
    if (caso.urgencia < 1 || caso.urgencia > 5)
    {
        return UrgenciaInvalida;
    }
    if (!estaRegistrado(refugio, caso.codigoAnimal))
    {
        return AnimalNoRegistrado;
    }
    insertPQ(refugio->casos, caso);
    pushS(refugio->historial,
          Movimiento{CasoProgramado, caso.codigoAnimal, ""});
    return SinError;
}
/*
Tiempo O(log A + log C) amortizado; stack O(1).
Heap: agrega un elemento a la Priority Queue y un nodo al Stack.
*/

bool atenderCasoMasUrgente(Refugio refugio, CasoClinico* resultado)
{
    if (resultado == nullptr)
    {
        cerr << "atenderCasoMasUrgente: resultado nulo.\n";
        return false;
    }
    if (isEmptyPQ(refugio->casos))
    {
        return false;
    }
    if (!findMinPQ(refugio->casos, resultado))
    {
        return false;
    }
    deleteMinPQ(refugio->casos);
    pushS(refugio->historial,
          Movimiento{CasoAtendido, resultado->codigoAnimal, ""});
    return true;
}
/*
Tiempo O(log C), stack O(1), heap O(1): no reserva memoria para la Queue y
pushS reserva un nodo de historial.
*/

void reponerInsumo(Refugio refugio, const string& insumo)
{
    addMS(refugio->insumos, insumo);
    pushS(refugio->historial, Movimiento{InsumoRepuesto, 0, insumo});
}
/* Tiempo O(S), stack O(1), heap O(1): puede reservar un nodo en cada TAD. */

int stockDe(Refugio refugio, const string& insumo)
{
    return occurrencesMS(refugio->insumos, insumo);
}
/* Tiempo O(S), stack O(1), heap O(1). */

bool ultimoMovimiento(Refugio refugio, Movimiento* resultado)
{
    if (resultado == nullptr)
    {
        cerr << "ultimoMovimiento: resultado nulo.\n";
        return false;
    }
    return topS(refugio->historial, resultado);
}
/* Tiempo O(1), stack O(1), heap O(1). */

/*
COSTOS DEL TAD REFUGIO
Sean A animales, F especies con Queue, E especies habilitadas, S insumos
distintos, C casos y H movimientos:
- crearRefugio: O(E^2 + N*S), siendo N la cantidad total de unidades iniciales.
- registrarAnimal: O(A + F + E + log A + log C) amortizado.
- estaRegistrado: O(log A); consultarAnimal: O(A).
- cantidadEnEspera: O(F); copiarCodigosEnEspera: O(F + Q), con Q en espera.
- siguienteEnEspera: O(F), mas dequeue O(1).
- programarCaso: O(log A + log C) amortizado.
- atenderCasoMasUrgente: O(log C).
- reponerInsumo y stockDe: O(S).
- ultimoMovimiento: O(1).
- destruirRefugio: O(A + F + Qtotal + E + S + C + A + H).

Memoria dinamica: el Refugio y sus TADs viven en el heap. Las funciones
operacionales usan O(1) memoria auxiliar, salvo las rotaciones/recursion del
AVL: O(log A) de stack. El heap de prioridades puede duplicar su arreglo.
*/

// ============================== USUARIO ============================
// El cliente usa exclusivamente las operaciones publicas del Refugio.

static bool verificar(bool condicion, const string& descripcion)
{
    if (!condicion)
    {
        cerr << "Fallo: " << descripcion << ".\n";
    }
    return condicion;
}
/* Tiempo O(1) mas el costo de imprimir el mensaje si falla; stack O(1), heap O(1). */

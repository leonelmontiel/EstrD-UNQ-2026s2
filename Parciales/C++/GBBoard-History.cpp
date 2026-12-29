#include <cstdlib>
#include <iostream>

using namespace std;

struct Coord
{
    int columna;
    int fila;
};

struct Cell
{
    int negro;
    int azul;
    int verde;
    int rojo;
};

enum Color
{
    AZUL,
    NEGRO,
    ROJO,
    VERDE
};

enum Dir
{
    NORTE,
    ESTE,
    SUR,
    OESTE
};

enum TipoCambio
{
    NO_CHANGE,
    CHANGE_CELL,
    HEAD_CHANGE
};

struct ChangeType
{
    TipoCambio tipo;
    Coord coordenada;
};

// ---------------- IMPLEMENTADOR DEL TAD GBBoard ----------------

bool mismaCoord(Coord a, Coord b)
{
    return a.columna == b.columna && a.fila == b.fila;
}
/* COSTOS:
   - Costo operacional: compara dos pares de enteros. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

bool menorCoord(Coord a, Coord b)
{
    return a.columna < b.columna ||
           (a.columna == b.columna && a.fila < b.fila);
}
/* COSTOS:
   - Costo operacional: compara dos pares de enteros. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

Cell emptyCell()
{
    return Cell{0, 0, 0, 0};
}
/* COSTOS:
   - Costo operacional: crea una celda con sus cuatro cantidades en cero. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

Cell ponerEn(Color color, Cell celda)
{
    switch (color)
    {
    case AZUL:
        celda.azul++;
        break;
    case NEGRO:
        celda.negro++;
        break;
    case ROJO:
        celda.rojo++;
        break;
    case VERDE:
        celda.verde++;
        break;
    }
    return celda;
}
/* COSTOS:
   - Costo operacional: actualiza una de las cuatro cantidades. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

int nroBolitasEn(Color color, Cell celda)
{
    switch (color)
    {
    case AZUL:
        return celda.azul;
    case NEGRO:
        return celda.negro;
    case ROJO:
        return celda.rojo;
    case VERDE:
        return celda.verde;
    }
    cerr << "nroBolitasEn: Color invalido" << endl;
    exit(EXIT_FAILURE);
}
/* COSTOS:
   - Costo operacional: consulta una de las cuatro cantidades. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

// History se implementa con representaciones concretas para los tres tipos
// usados por GBBoard: Coord, Cell y ChangeType.
struct NodoHistCoord
{
    Coord valor;
    NodoHistCoord* sig;
};

struct PilaHistCoord
{
    NodoHistCoord* tope;
    NodoHistCoord* ultimo;
};

struct HistoryCoord
{
    Coord actual;
    PilaHistCoord anteriores;
    PilaHistCoord futuros;
    PilaHistCoord descartados;
};

struct NodoHistCell
{
    Cell valor;
    NodoHistCell* sig;
};

struct PilaHistCell
{
    NodoHistCell* tope;
    NodoHistCell* ultimo;
};

struct HistoryCell
{
    Cell actual;
    PilaHistCell anteriores;
    PilaHistCell futuros;
    PilaHistCell descartados;
};

struct NodoHistCambio
{
    ChangeType valor;
    NodoHistCambio* sig;
};

struct PilaHistCambio
{
    NodoHistCambio* tope;
    NodoHistCambio* ultimo;
};

struct HistoryChange
{
    ChangeType actual;
    PilaHistCambio anteriores;
    PilaHistCambio futuros;
    PilaHistCambio descartados;
};

/*
INV.REP. de cada History:
- El encabezado existe y actual es el valor vigente.
- Cada pila tiene tope == nullptr sii ultimo == nullptr.
- Si no está vacía, ultimo es alcanzable desde tope y ultimo->sig == nullptr.
- anteriores guarda los valores que se obtienen deshaciendo cambios.
- futuros guarda los valores que se obtienen rehaciendo cambios.
- descartados conserva futuros invalidados; nunca participa de undo/redo.
- Las tres pilas son disjuntas y cada History es dueña de sus nodos.
*/

static PilaHistCoord pilaCoordVacia()
{
    return PilaHistCoord{nullptr, nullptr};
}
/* COSTOS:
   - Costo operacional: crea una pila vacía. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva memoria. O(1). */

static bool pilaCoordVacia(PilaHistCoord pila)
{
    return pila.tope == nullptr;
}
/* COSTOS:
   - Costo operacional: consulta el tope de la pila. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void pushHist(Coord valor, PilaHistCoord* pila)
{
    NodoHistCoord* nuevo = new NodoHistCoord{valor, pila->tope};
    pila->tope = nuevo;
    if (pila->ultimo == nullptr)
    {
        pila->ultimo = nuevo;
    }
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: agrega un nodo al tope. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo. O(1). */

static Coord popHist(PilaHistCoord* pila)
{
    if (pilaCoordVacia(*pila))
    {
        cerr << "popHist: pila de coordenadas vacia" << endl;
        exit(EXIT_FAILURE);
    }
    NodoHistCoord* eliminado = pila->tope;
    Coord resultado = eliminado->valor;
    pila->tope = eliminado->sig;
    if (pila->tope == nullptr)
    {
        pila->ultimo = nullptr;
    }
    delete eliminado;
    return resultado;
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: elimina el nodo del tope. O(1).
   - Costo stack: O(1).
   - Costo heap: libera un nodo. O(1). */

static void anexarPila(PilaHistCoord* destino, PilaHistCoord* origen)
{
    if (origen->tope != nullptr)
    {
        origen->ultimo->sig = destino->tope;
        if (destino->tope == nullptr)
        {
            destino->ultimo = origen->ultimo;
        }
        destino->tope = origen->tope;
        *origen = pilaCoordVacia();
    }
}
/* Si n es la cantidad de elementos de origen:
   - Costo operacional: enlaza las pilas usando tope y ultimo. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void destruirPila(PilaHistCoord* pila)
{
    while (pila->tope != nullptr)
    {
        NodoHistCoord* eliminado = pila->tope;
        pila->tope = eliminado->sig;
        delete eliminado;
    }
    pila->ultimo = nullptr;
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: recorre y libera todos sus nodos. O(n).
   - Costo stack: O(1).
   - Costo heap: libera n nodos. O(n). */

HistoryCoord* newH(Coord valor)
{
    return new HistoryCoord{
        valor, pilaCoordVacia(), pilaCoordVacia(), pilaCoordVacia()};
}
/* COSTOS:
   - Costo operacional: crea el registro sin recorrer las pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva el encabezado. O(1). */

Coord currentH(HistoryCoord* historia)
{
    return historia->actual;
}
/* COSTOS:
   - Costo operacional: consulta el valor actual. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

void registerH(Coord valor, HistoryCoord* historia)
{
    pushHist(historia->actual, &historia->anteriores);
    historia->actual = valor;
    anexarPila(&historia->descartados, &historia->futuros);
}
/* COSTOS:
   - Costo operacional: apila el valor actual e invalida futuros enlazando pilas.
     O(1), aun cuando haya muchos futuros.
   - Costo stack: O(1).
   - Costo heap: reserva un nodo. O(1). */

bool hasUndo(HistoryCoord* historia)
{
    return !pilaCoordVacia(historia->anteriores);
}
/* COSTOS:
   - Costo operacional: consulta si hay elementos en anteriores. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

bool hasRedo(HistoryCoord* historia)
{
    return !pilaCoordVacia(historia->futuros);
}
/* COSTOS:
   - Costo operacional: consulta si hay elementos en futuros. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

void undoH(HistoryCoord* historia)
{
    if (hasUndo(historia))
    {
        pushHist(historia->actual, &historia->futuros);
        historia->actual = popHist(&historia->anteriores);
    }
}
/* COSTOS:
   - Costo operacional: mueve un estado entre pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo y libera otro; si no hay undo, no cambia. O(1). */

void redoH(HistoryCoord* historia)
{
    if (hasRedo(historia))
    {
        pushHist(historia->actual, &historia->anteriores);
        historia->actual = popHist(&historia->futuros);
    }
}
/* COSTOS:
   - Costo operacional: mueve un estado entre pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo y libera otro; si no hay redo, no cambia. O(1). */

void destroyH(HistoryCoord* historia)
{
    destruirPila(&historia->anteriores);
    destruirPila(&historia->futuros);
    destruirPila(&historia->descartados);
    delete historia;
}
/* Si h es la cantidad total de nodos en las tres pilas:
   - Costo operacional: recorre y libera todas las pilas. O(h).
   - Costo stack: O(1).
   - Costo heap: libera h nodos y el encabezado. O(h). */

static PilaHistCell pilaCellVacia()
{
    return PilaHistCell{nullptr, nullptr};
}
/* COSTOS:
   - Costo operacional: crea una pila vacía. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva memoria. O(1). */

static bool pilaCellVacia(PilaHistCell pila)
{
    return pila.tope == nullptr;
}
/* COSTOS:
   - Costo operacional: consulta el tope de la pila. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void pushHist(Cell valor, PilaHistCell* pila)
{
    NodoHistCell* nuevo = new NodoHistCell{valor, pila->tope};
    pila->tope = nuevo;
    if (pila->ultimo == nullptr)
    {
        pila->ultimo = nuevo;
    }
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: agrega un nodo al tope. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo. O(1). */

static Cell popHist(PilaHistCell* pila)
{
    if (pilaCellVacia(*pila))
    {
        cerr << "popHist: pila de celdas vacia" << endl;
        exit(EXIT_FAILURE);
    }
    NodoHistCell* eliminado = pila->tope;
    Cell resultado = eliminado->valor;
    pila->tope = eliminado->sig;
    if (pila->tope == nullptr)
    {
        pila->ultimo = nullptr;
    }
    delete eliminado;
    return resultado;
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: elimina el nodo del tope. O(1).
   - Costo stack: O(1).
   - Costo heap: libera un nodo. O(1). */

static void anexarPila(PilaHistCell* destino, PilaHistCell* origen)
{
    if (origen->tope != nullptr)
    {
        origen->ultimo->sig = destino->tope;
        if (destino->tope == nullptr)
        {
            destino->ultimo = origen->ultimo;
        }
        destino->tope = origen->tope;
        *origen = pilaCellVacia();
    }
}
/* Si n es la cantidad de elementos de origen:
   - Costo operacional: enlaza las pilas usando tope y ultimo. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void destruirPila(PilaHistCell* pila)
{
    while (pila->tope != nullptr)
    {
        NodoHistCell* eliminado = pila->tope;
        pila->tope = eliminado->sig;
        delete eliminado;
    }
    pila->ultimo = nullptr;
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: recorre y libera todos sus nodos. O(n).
   - Costo stack: O(1).
   - Costo heap: libera n nodos. O(n). */

HistoryCell* newH(Cell valor)
{
    return new HistoryCell{
        valor, pilaCellVacia(), pilaCellVacia(), pilaCellVacia()};
}
/* COSTOS:
   - Costo operacional: crea el registro sin recorrer las pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva el encabezado. O(1). */

Cell currentH(HistoryCell* historia)
{
    return historia->actual;
}
/* COSTOS:
   - Costo operacional: consulta el valor actual. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

void registerH(Cell valor, HistoryCell* historia)
{
    pushHist(historia->actual, &historia->anteriores);
    historia->actual = valor;
    anexarPila(&historia->descartados, &historia->futuros);
}
/* COSTOS:
   - Costo operacional: apila el valor actual e invalida futuros enlazando pilas.
     O(1), aun cuando haya muchos futuros.
   - Costo stack: O(1).
   - Costo heap: reserva un nodo. O(1). */

bool hasUndo(HistoryCell* historia)
{
    return !pilaCellVacia(historia->anteriores);
}
/* COSTOS:
   - Costo operacional: consulta si hay elementos en anteriores. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

bool hasRedo(HistoryCell* historia)
{
    return !pilaCellVacia(historia->futuros);
}
/* COSTOS:
   - Costo operacional: consulta si hay elementos en futuros. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

void undoH(HistoryCell* historia)
{
    if (hasUndo(historia))
    {
        pushHist(historia->actual, &historia->futuros);
        historia->actual = popHist(&historia->anteriores);
    }
}
/* COSTOS:
   - Costo operacional: mueve un estado entre pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo y libera otro; si no hay undo, no cambia. O(1). */

void redoH(HistoryCell* historia)
{
    if (hasRedo(historia))
    {
        pushHist(historia->actual, &historia->anteriores);
        historia->actual = popHist(&historia->futuros);
    }
}
/* COSTOS:
   - Costo operacional: mueve un estado entre pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo y libera otro; si no hay redo, no cambia. O(1). */

void destroyH(HistoryCell* historia)
{
    destruirPila(&historia->anteriores);
    destruirPila(&historia->futuros);
    destruirPila(&historia->descartados);
    delete historia;
}
/* Si h es la cantidad total de nodos en las tres pilas:
   - Costo operacional: recorre y libera todas las pilas. O(h).
   - Costo stack: O(1).
   - Costo heap: libera h nodos y el encabezado. O(h). */

static PilaHistCambio pilaCambioVacia()
{
    return PilaHistCambio{nullptr, nullptr};
}
/* COSTOS:
   - Costo operacional: crea una pila vacía. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva memoria. O(1). */

static bool pilaCambioVacia(PilaHistCambio pila)
{
    return pila.tope == nullptr;
}
/* COSTOS:
   - Costo operacional: consulta el tope de la pila. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void pushHist(ChangeType valor, PilaHistCambio* pila)
{
    NodoHistCambio* nuevo = new NodoHistCambio{valor, pila->tope};
    pila->tope = nuevo;
    if (pila->ultimo == nullptr)
    {
        pila->ultimo = nuevo;
    }
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: agrega un nodo al tope. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo. O(1). */

static ChangeType popHist(PilaHistCambio* pila)
{
    if (pilaCambioVacia(*pila))
    {
        cerr << "popHist: pila de cambios vacia" << endl;
        exit(EXIT_FAILURE);
    }
    NodoHistCambio* eliminado = pila->tope;
    ChangeType resultado = eliminado->valor;
    pila->tope = eliminado->sig;
    if (pila->tope == nullptr)
    {
        pila->ultimo = nullptr;
    }
    delete eliminado;
    return resultado;
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: elimina el nodo del tope. O(1).
   - Costo stack: O(1).
   - Costo heap: libera un nodo. O(1). */

static ChangeType topHist(PilaHistCambio pila)
{
    if (pilaCambioVacia(pila))
    {
        cerr << "topHist: pila de cambios vacia" << endl;
        exit(EXIT_FAILURE);
    }
    return pila.tope->valor;
}
/* COSTOS:
   - Costo operacional: consulta el valor del tope. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void anexarPila(PilaHistCambio* destino, PilaHistCambio* origen)
{
    if (origen->tope != nullptr)
    {
        origen->ultimo->sig = destino->tope;
        if (destino->tope == nullptr)
        {
            destino->ultimo = origen->ultimo;
        }
        destino->tope = origen->tope;
        *origen = pilaCambioVacia();
    }
}
/* Si n es la cantidad de elementos de origen:
   - Costo operacional: enlaza las pilas usando tope y ultimo. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void destruirPila(PilaHistCambio* pila)
{
    while (pila->tope != nullptr)
    {
        NodoHistCambio* eliminado = pila->tope;
        pila->tope = eliminado->sig;
        delete eliminado;
    }
    pila->ultimo = nullptr;
}
/* Si n es la cantidad de elementos de la pila:
   - Costo operacional: recorre y libera todos sus nodos. O(n).
   - Costo stack: O(1).
   - Costo heap: libera n nodos. O(n). */

HistoryChange* newH(ChangeType valor)
{
    return new HistoryChange{
        valor, pilaCambioVacia(), pilaCambioVacia(), pilaCambioVacia()};
}
/* COSTOS:
   - Costo operacional: crea el registro sin recorrer las pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva el encabezado. O(1). */

ChangeType currentH(HistoryChange* historia)
{
    return historia->actual;
}
/* COSTOS:
   - Costo operacional: consulta el valor actual. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

void registerH(ChangeType valor, HistoryChange* historia)
{
    pushHist(historia->actual, &historia->anteriores);
    historia->actual = valor;
    anexarPila(&historia->descartados, &historia->futuros);
}
/* COSTOS:
   - Costo operacional: apila el valor actual e invalida futuros enlazando pilas.
     O(1), aun cuando haya muchos futuros.
   - Costo stack: O(1).
   - Costo heap: reserva un nodo. O(1). */

bool hasUndo(HistoryChange* historia)
{
    return !pilaCambioVacia(historia->anteriores);
}
/* COSTOS:
   - Costo operacional: consulta si hay elementos en anteriores. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

bool hasRedo(HistoryChange* historia)
{
    return !pilaCambioVacia(historia->futuros);
}
/* COSTOS:
   - Costo operacional: consulta si hay elementos en futuros. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

void undoH(HistoryChange* historia)
{
    if (hasUndo(historia))
    {
        pushHist(historia->actual, &historia->futuros);
        historia->actual = popHist(&historia->anteriores);
    }
}
/* COSTOS:
   - Costo operacional: mueve un estado entre pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo y libera otro; si no hay undo, no cambia. O(1). */

void redoH(HistoryChange* historia)
{
    if (hasRedo(historia))
    {
        pushHist(historia->actual, &historia->anteriores);
        historia->actual = popHist(&historia->futuros);
    }
}
/* COSTOS:
   - Costo operacional: mueve un estado entre pilas. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva un nodo y libera otro; si no hay redo, no cambia. O(1). */

void destroyH(HistoryChange* historia)
{
    destruirPila(&historia->anteriores);
    destruirPila(&historia->futuros);
    destruirPila(&historia->descartados);
    delete historia;
}
/* Si h es la cantidad total de nodos en las tres pilas:
   - Costo operacional: recorre y libera todas las pilas. O(h).
   - Costo stack: O(1).
   - Costo heap: libera h nodos y el encabezado. O(h). */

/*
En las tres representaciones:
- newH/currentH/registerH/undoH/redoH cuestan O(1).
- destroyH cuesta O(h), con h igual al total de nodos de sus tres pilas.
- registerH invalida futuros enlazando la pila a descartados en O(1), y
  destroyH libera esos nodos al destruir toda la historia.
*/

bool puedeMoverA(Coord tamano, Dir direccion, Coord actual)
{
    switch (direccion)
    {
    case NORTE:
        return actual.fila + 1 < tamano.fila;
    case ESTE:
        return actual.columna + 1 < tamano.columna;
    case SUR:
        return actual.fila > 0;
    case OESTE:
        return actual.columna > 0;
    }
    return false;
}
/* COSTOS:
   - Costo operacional: consulta una coordenada y compara límites. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

Coord moverA(Coord actual, Dir direccion)
{
    switch (direccion)
    {
    case NORTE:
        actual.fila++;
        break;
    case ESTE:
        actual.columna++;
        break;
    case SUR:
        actual.fila--;
        break;
    case OESTE:
        actual.columna--;
        break;
    }
    return actual;
}
/* COSTOS:
   - Costo operacional: actualiza una coordenada según la dirección. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

struct NodoMap
{
    Coord clave;
    HistoryCell* valor;
    int altura;
    NodoMap* izq;
    NodoMap* der;
};

/*
INV.REP. del Map de celdas:
- La raíz representa un AVL de claves Coord ordenadas lexicográficamente.
- Cada clave aparece una sola vez y cada valor apunta a una HistoryCell válida.
- La diferencia entre las alturas de los hijos de cada nodo es como máximo uno.
- Cada nodo del AVL es dueño de la HistoryCell asociada.
*/

static int altura(NodoMap* arbol)
{
    return arbol == nullptr ? 0 : arbol->altura;
}
/* COSTOS:
   - Costo operacional: consulta la altura almacenada en la raíz. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void actualizarAltura(NodoMap* arbol)
{
    int alturaIzquierda = altura(arbol->izq);
    int alturaDerecha = altura(arbol->der);
    arbol->altura = 1 + (alturaIzquierda > alturaDerecha
                             ? alturaIzquierda
                             : alturaDerecha);
}
/* COSTOS:
   - Costo operacional: consulta las alturas de los dos hijos y actualiza la
     altura del nodo. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static int balance(NodoMap* arbol)
{
    return altura(arbol->izq) - altura(arbol->der);
}
/* COSTOS:
   - Costo operacional: resta las alturas de los hijos. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static NodoMap* rotarDerecha(NodoMap* raiz)
{
    NodoMap* nuevaRaiz = raiz->izq;
    raiz->izq = nuevaRaiz->der;
    nuevaRaiz->der = raiz;
    actualizarAltura(raiz);
    actualizarAltura(nuevaRaiz);
    return nuevaRaiz;
}
/* COSTOS:
   - Costo operacional: modifica una cantidad constante de enlaces y alturas.
     O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static NodoMap* rotarIzquierda(NodoMap* raiz)
{
    NodoMap* nuevaRaiz = raiz->der;
    raiz->der = nuevaRaiz->izq;
    nuevaRaiz->izq = raiz;
    actualizarAltura(raiz);
    actualizarAltura(nuevaRaiz);
    return nuevaRaiz;
}
/* COSTOS:
   - Costo operacional: modifica una cantidad constante de enlaces y alturas.
     O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static NodoMap* rebalancear(NodoMap* raiz)
{
    actualizarAltura(raiz);
    int diferencia = balance(raiz);

    if (diferencia > 1)
    {
        if (balance(raiz->izq) < 0)
        {
            raiz->izq = rotarIzquierda(raiz->izq);
        }
        return rotarDerecha(raiz);
    }
    if (diferencia < -1)
    {
        if (balance(raiz->der) > 0)
        {
            raiz->der = rotarDerecha(raiz->der);
        }
        return rotarIzquierda(raiz);
    }
    return raiz;
}
/* COSTOS:
   - Costo operacional: actualiza una altura y realiza como máximo dos
     rotaciones. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static NodoMap* buscar(NodoMap* raiz, Coord clave)
{
    NodoMap* actual = raiz;
    while (actual != nullptr && !mismaCoord(actual->clave, clave))
    {
        actual = menorCoord(clave, actual->clave) ? actual->izq : actual->der;
    }
    return actual;
}
/* Si C es la cantidad de coordenadas almacenadas:
   - Costo operacional: recorre una rama del AVL. O(log C) peor caso.
   - Costo stack: O(1), el recorrido es iterativo.
   - Costo heap: no reserva ni libera memoria. O(1). */

static NodoMap* insertar(NodoMap* raiz, Coord clave, HistoryCell* valor)
{
    if (raiz == nullptr)
    {
        return new NodoMap{clave, valor, 1, nullptr, nullptr};
    }
    if (mismaCoord(raiz->clave, clave))
    {
        cerr << "insertar: clave duplicada" << endl;
        exit(EXIT_FAILURE);
    }

    if (menorCoord(clave, raiz->clave))
    {
        raiz->izq = insertar(raiz->izq, clave, valor);
    }
    else
    {
        raiz->der = insertar(raiz->der, clave, valor);
    }
    return rebalancear(raiz);
}
/* Si C es la cantidad de coordenadas almacenadas:
   - Costo operacional: busca la posición e inserta/rebalancea en un AVL. O(log C)
     peor caso.
   - Costo stack: O(log C), por la recursión sobre la altura del AVL.
   - Costo heap: reserva un nodo nuevo. O(1). */

static void destruirMap(NodoMap* raiz)
{
    if (raiz != nullptr)
    {
        destruirMap(raiz->izq);
        destruirMap(raiz->der);
        destroyH(raiz->valor);
        delete raiz;
    }
}
/* Si C es la cantidad de claves y H el total de nodos de historia:
   - Costo operacional: destruye el AVL y todas las historias asociadas.
     O(C + H).
   - Costo stack: O(log C), porque el árbol está balanceado.
   - Costo heap: libera los nodos AVL y sus historias. O(C + H). */

struct GBBoard
{
    Coord tamano;
    HistoryCoord* cabeza;
    NodoMap* celdas;
    HistoryChange* cambios;
};

// En esta version C++ las operaciones reciben GBBoard* y lo modifican in-place.
// Asi se conserva el comportamiento del TAD sin copiar todas las historias.
/*
INV.REP. de GBBoard:
- GBBoard no es nullptr; tamano.columna > 0 y tamano.fila > 0.
- cabeza y cambios apuntan a historias válidas; celdas es un AVL válido.
- currentH(cabeza) es una coordenada dentro de [0, columnas) x [0, filas).
- Cada clave del AVL es una coordenada dentro del tablero.
- Por cada HEAD_CHANGE en la historia vigente de cambios hay un cambio
  correspondiente en cabeza.
- Por cada CHANGE_CELL c en la historia vigente de cambios hay un cambio
  correspondiente en la historia asociada a c en celdas.
- La historia cambios comienza en NO_CHANGE. Las historias particulares y la
  historia global se mantienen sincronizadas para poder deshacer/rehacer.
- Las celdas que nunca fueron modificadas no aparecen en celdas.
- GBBoard es dueño de cabeza, celdas, cambios y de sus estructuras internas.
*/

GBBoard* emptyGBB(int columnas, int filas)
{
    if (columnas <= 0 || filas <= 0)
    {
        cerr << "emptyGBB: dimensiones deben ser positivas" << endl;
        exit(EXIT_FAILURE);
    }

    Coord tamano{columnas, filas};
    Coord inicio{0, 0};
    ChangeType inicial{NO_CHANGE, Coord{0, 0}};
    return new GBBoard{tamano, newH(inicio), nullptr, newH(inicial)};
}
/* Costo operacional: crea el tablero y sus dos historias iniciales. O(1).
   - Costo stack: O(1).
   - Costo heap: reserva el tablero y dos encabezados. O(1). */

bool puedeMover(Dir direccion, GBBoard* tablero)
{
    return puedeMoverA(tablero->tamano, direccion, currentH(tablero->cabeza));
}
/* Costo operacional: consulta la posición y compara sus coordenadas. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

void mover(Dir direccion, GBBoard* tablero)
{
    if (!puedeMover(direccion, tablero))
    {
        cerr << "mover: no se puede mover en esa direccion" << endl;
        exit(EXIT_FAILURE);
    }

    Coord nuevaPosicion = moverA(currentH(tablero->cabeza), direccion);
    ChangeType cambio{HEAD_CHANGE, Coord{0, 0}};
    registerH(nuevaPosicion, tablero->cabeza);
    registerH(cambio, tablero->cambios);
}
/* COSTOS:
   - Costo operacional: actualiza dos historias con operaciones O(1). O(1).
   - Costo stack: O(1).
   - Costo heap: reserva dos nodos de historia. O(1). */

void poner(Color color, GBBoard* tablero)
{
    Coord posicion = currentH(tablero->cabeza);
    NodoMap* nodo = buscar(tablero->celdas, posicion);
    Cell nuevaCelda;

    if (nodo == nullptr)
    {
        nuevaCelda = ponerEn(color, emptyCell());
        HistoryCell* historiaCelda = newH(emptyCell());
        registerH(nuevaCelda, historiaCelda);
        tablero->celdas = insertar(tablero->celdas, posicion, historiaCelda);
    }
    else
    {
        nuevaCelda = ponerEn(color, currentH(nodo->valor));
        registerH(nuevaCelda, nodo->valor);
    }

    ChangeType cambio{CHANGE_CELL, posicion};
    registerH(cambio, tablero->cambios);
}
/* Si C es la cantidad de coordenadas modificadas:
   - Costo operacional: búsqueda y posible inserción en el AVL, más registerH.
     O(log C) peor caso.
   - Costo stack: O(log C) al insertar; O(1) si la celda ya existe.
   - Costo heap: si es nueva, reserva un nodo AVL, un encabezado de HistoryCell
     y dos nodos de historia; si ya existía, reserva dos nodos de historia. */

int nroBolitas(Color color, GBBoard* tablero)
{
    Coord posicion = currentH(tablero->cabeza);
    NodoMap* nodo = buscar(tablero->celdas, posicion);
    if (nodo == nullptr)
    {
        return 0;
    }
    return nroBolitasEn(color, currentH(nodo->valor));
}
/* Si C es la cantidad de coordenadas modificadas:
   - Costo operacional: busca la posición en el AVL. O(log C) peor caso.
   - Costo stack: O(1), la búsqueda es iterativa.
   - Costo heap: no reserva ni libera memoria. O(1). */

void undoGBB(GBBoard* tablero)
{
    if (!hasUndo(tablero->cambios))
    {
        return;
    }

    ChangeType cambio = currentH(tablero->cambios);
    if (cambio.tipo == HEAD_CHANGE)
    {
        if (!hasUndo(tablero->cabeza))
        {
            cerr << "undoGBB: historias desincronizadas" << endl;
            exit(EXIT_FAILURE);
        }
        undoH(tablero->cabeza);
    }
    else if (cambio.tipo == CHANGE_CELL)
    {
        NodoMap* nodo = buscar(tablero->celdas, cambio.coordenada);
        if (nodo == nullptr || !hasUndo(nodo->valor))
        {
            cerr << "undoGBB: historia de celda inexistente" << endl;
            exit(EXIT_FAILURE);
        }
        undoH(nodo->valor);
    }
    else
    {
        cerr << "undoGBB: cambio global invalido" << endl;
        exit(EXIT_FAILURE);
    }
    undoH(tablero->cambios);
}
/* Si C es la cantidad de celdas modificadas:
   - Costo operacional: consulta/mueve historias en O(1); para CHANGE_CELL busca
     en el AVL. O(log C) peor caso.
   - Costo stack: O(1), la búsqueda es iterativa.
   - Costo heap: reserva y libera un nodo de historia. O(1). */

void redoGBB(GBBoard* tablero)
{
    if (!hasRedo(tablero->cambios))
    {
        return;
    }

    ChangeType cambio = topHist(tablero->cambios->futuros);
    if (cambio.tipo == HEAD_CHANGE)
    {
        if (!hasRedo(tablero->cabeza))
        {
            cerr << "redoGBB: historias desincronizadas" << endl;
            exit(EXIT_FAILURE);
        }
        redoH(tablero->cabeza);
    }
    else if (cambio.tipo == CHANGE_CELL)
    {
        NodoMap* nodo = buscar(tablero->celdas, cambio.coordenada);
        if (nodo == nullptr || !hasRedo(nodo->valor))
        {
            cerr << "redoGBB: historia de celda inexistente" << endl;
            exit(EXIT_FAILURE);
        }
        redoH(nodo->valor);
    }
    else
    {
        cerr << "redoGBB: cambio global invalido" << endl;
        exit(EXIT_FAILURE);
    }
    redoH(tablero->cambios);
}
/* Si C es la cantidad de celdas modificadas:
   - Costo operacional: consulta/mueve historias en O(1); para CHANGE_CELL busca
     en el AVL. O(log C) peor caso.
   - Costo stack: O(1), la búsqueda es iterativa.
   - Costo heap: reserva y libera un nodo de historia. O(1). */

void destroyGBB(GBBoard* tablero)
{
    destroyH(tablero->cabeza);
    destruirMap(tablero->celdas);
    destroyH(tablero->cambios);
    delete tablero;
}
/* Si C es la cantidad de claves y H la cantidad total de nodos de todas las
   historias, se liberan C nodos AVL, H nodos de historia y sus encabezados.
   - Costo operacional: O(C + H).
   - Costo stack: O(log C) por el AVL balanceado.
   - Costo heap: libera los nodos AVL, las historias y sus encabezados. O(C + H). */

// -------------------- USUARIO DEL TAD GBBoard --------------------
// Ejercicio 1: llenar el tablero usando solo la interfaz del TAD.

void irAlBorde(Dir direccion, GBBoard* tablero)
{
    if (puedeMover(direccion, tablero))
    {
        mover(direccion, tablero);
        irAlBorde(direccion, tablero);
    }
}
/* Si d es la distancia al borde en esa dirección:
   - Costo operacional: realiza d movimientos O(1). O(d).
   - Costo stack: O(d), por la recursión.
   - Costo heap: cada movimiento reserva dos nodos de historia. O(d). */

void llenarFila(GBBoard* tablero)
{
    poner(ROJO, tablero);
    if (puedeMover(ESTE, tablero))
    {
        mover(ESTE, tablero);
        llenarFila(tablero);
    }
}
/* Si W es la cantidad de columnas y C la cantidad de celdas modificadas:
   - Costo operacional: W operaciones poner O(log C) y W-1 movimientos O(1).
     O(W log C) peor caso.
   - Costo stack: O(W), por la recursión.
   - Costo heap: agrega O(W) nodos de historia y, si son celdas nuevas, O(W)
     nodos AVL y encabezados de historia. */

void llenarFilas(GBBoard* tablero)
{
    llenarFila(tablero);
    if (puedeMover(NORTE, tablero))
    {
        irAlBorde(OESTE, tablero);
        mover(NORTE, tablero);
        llenarFilas(tablero);
    }
}
/* Si H es la cantidad de filas, W la de columnas y C la cantidad de celdas
   modificadas:
   - Costo operacional: O(H * W log C), incluyendo los movimientos.
   - Costo stack: O(H + W) por las recursiones de filas y columnas.
   - Costo heap: O(H * W) nodos de historia y, si son celdas nuevas,
     O(H * W) nodos AVL y encabezados de historia. */

void ponerRojoEnTodas(GBBoard* tablero)
{
    irAlBorde(OESTE, tablero);
    irAlBorde(SUR, tablero);
    llenarFilas(tablero);
}
/* Costo operacional: O(H * W log C), siendo H filas, W columnas y C las celdas
   modificadas. La inicialización añade O(H + W), que queda dominado.
   - Costo stack: O(H + W).
   - Costo heap: O(H * W) nodos de historia y, para las celdas nuevas,
     O(H * W) nodos AVL y encabezados de historia. */

// ------------------------------ Ejercicio 3 ------------------------------
/*
Representación propuesta:
Cada uno de HistoryCoord, HistoryCell y HistoryChange guarda su valor actual
y tres pilas enlazadas del mismo tipo: anteriores, futuros y descartados.

INV.REP.:
- actual es el valor vigente.
- El tope de anteriores es el valor al que se llega con el próximo undo.
- El tope de futuros es el valor al que se llega con el próximo redo.
- Las pilas son disjuntas, no tienen ciclos y conservan tope y último consistentes.

newH y currentH consultan/crean el valor actual en O(1).
registerH apila actual en anteriores, reemplaza actual e invalida futuros en O(1).
undoH apila actual en futuros y desapila anteriores en O(1).
redoH apila actual en anteriores y desapila futuros en O(1).

En una implementación con memoria manual, descartar todos los nodos de futuros
en registerH costaría O(k), donde k es la cantidad de futuros. Para conservar
O(1), se enlazan esos nodos a descartados en O(1) y se liberan junto con las
otras pilas en destroyH.
*/

#include <cassert>
#include <iostream>
#include <sstream>
#include <stdexcept>

using namespace std;

struct NodoInt
{
    int elem;
    NodoInt* sig;
};
/*
INV.REP. de los nodos compartidos por Set, Stack y Queue:
- Cada nodo almacena un elemento y un puntero al siguiente.
- El último nodo de cada lista tiene sig == nullptr.
- Las estructuras no comparten sus nodos: cada una es dueña de su propia lista.
*/

struct SetSt
{
    int cantidad;
    NodoInt* primero;
};
/*
INV.REP. del Set:
- cantidad >= 0 y coincide con la cantidad de nodos alcanzables desde primero.
- primero == nullptr sii cantidad == 0.
- No hay dos nodos con el mismo elemento y la lista no tiene ciclos.
*/
typedef SetSt* Set;

Set emptyS()
{
    return new SetSt{0, nullptr};
}
/* Siendo n la cantidad de elementos:
- Costo operacional: se crea el encabezado sin recorrer elementos. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reserva un encabezado. O(1).
*/

bool belongsS(int x, Set s)
{
    NodoInt* actual = s->primero;
    while (actual != nullptr && actual->elem != x)
    {
        actual = actual->sig;
    }
    return actual != nullptr;
}
/* Siendo n la cantidad de elementos del Set:
- Costo operacional: se recorre la lista hasta encontrar x o llegar al final. O(n).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

void AddS(int x, Set s)
{
    if (!belongsS(x, s))
    {
        s->primero = new NodoInt{x, s->primero};
        s->cantidad++;
    }
}
/* Siendo n la cantidad de elementos del Set:
- Costo operacional: se busca x con belongsS y, si no está, se agrega al principio. O(n).
- Costo stack: la búsqueda y la inserción son iterativas. O(1).
- Costo heap: si x no estaba, se reserva un nodo; en otro caso no se reserva. O(1).
*/

void RemoveS(int x, Set s)
{
    NodoInt* anterior = nullptr;
    NodoInt* actual = s->primero;
    while (actual != nullptr && actual->elem != x)
    {
        anterior = actual;
        actual = actual->sig;
    }

    if (actual != nullptr)
    {
        if (anterior == nullptr)
        {
            s->primero = actual->sig;
        }
        else
        {
            anterior->sig = actual->sig;
        }
        delete actual;
        s->cantidad--;
    }
}
/* Siendo n la cantidad de elementos del Set:
- Costo operacional: se busca x recorriendo como máximo toda la lista. O(n).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: si x está, se libera un nodo; no se reserva memoria. O(1).
*/

Set unionS(Set s1, Set s2)
{
    Set resultado = emptyS();
    NodoInt* actual = s1->primero;
    while (actual != nullptr)
    {
        AddS(actual->elem, resultado);
        actual = actual->sig;
    }

    actual = s2->primero;
    while (actual != nullptr)
    {
        AddS(actual->elem, resultado);
        actual = actual->sig;
    }
    return resultado;
}
/* Siendo n1 y n2 las cantidades de elementos de los Sets:
- Costo operacional: se recorren ambas listas y cada AddS busca si el elemento ya está en el resultado. En el peor caso, O((n1+n2)^2).
- Costo stack: se usan variables locales y los recorridos son iterativos. O(1).
- Costo heap: se reserva un Set nuevo con hasta n1+n2 nodos. O(n1+n2).
*/

void destroyS(Set s)
{
    NodoInt* actual = s->primero;
    while (actual != nullptr)
    {
        NodoInt* siguiente = actual->sig;
        delete actual;
        actual = siguiente;
    }
    delete s;
}
/* Siendo n la cantidad de elementos del Set:
- Costo operacional: se recorren y liberan todos los nodos. O(n).
- Costo stack: el recorrido es iterativo. O(1).
- Costo heap: se liberan los n nodos y el encabezado; no se reserva memoria. O(n) liberaciones.
*/

struct StackSt
{
    int cantidad;
    NodoInt* tope;
};
/*
INV.REP. del Stack:
- cantidad >= 0 y coincide con la cantidad de nodos alcanzables desde tope.
- tope == nullptr sii cantidad == 0.
- El primer nodo es el tope y la lista no tiene ciclos.
*/
typedef StackSt* Stack;

Stack emptyStack()
{
    return new StackSt{0, nullptr};
}
/* Siendo n la cantidad de elementos:
- Costo operacional: se crea un encabezado vacío. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reserva un encabezado. O(1).
*/

void pushS(int x, Stack s)
{
    s->tope = new NodoInt{x, s->tope};
    s->cantidad++;
}
/* Siendo n la cantidad de elementos del Stack:
- Costo operacional: el nodo nuevo se agrega directamente en el tope. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reserva un nodo. O(1).
*/

int topS(Stack s)
{
    if (s->tope == nullptr)
    {
        throw runtime_error("topS: Stack vacio");
    }
    return s->tope->elem;
}
/* Siendo n la cantidad de elementos del Stack:
- Costo operacional: se consulta el primer nodo sin recorrer la lista. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

int popS(Stack s)
{
    if (s->tope == nullptr)
    {
        throw runtime_error("popS: Stack vacio");
    }

    NodoInt* eliminado = s->tope;
    int resultado = eliminado->elem;
    s->tope = eliminado->sig;
    delete eliminado;
    s->cantidad--;
    return resultado;
}
/* Siendo n la cantidad de elementos del Stack:
- Costo operacional: se desconecta y elimina el primer nodo. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se libera un nodo y no se reserva memoria. O(1).
*/

void destroyStack(Stack s)
{
    while (s->tope != nullptr)
    {
        NodoInt* eliminado = s->tope;
        s->tope = eliminado->sig;
        delete eliminado;
    }
    delete s;
}
/* Siendo n la cantidad de elementos del Stack:
- Costo operacional: se recorren y liberan todos los nodos. O(n).
- Costo stack: el recorrido es iterativo. O(1).
- Costo heap: se liberan los n nodos y el encabezado; no se reserva memoria. O(n) liberaciones.
*/

struct QueueSt
{
    int cantidad;
    NodoInt* primero;
    NodoInt* ultimo;
};
/*
INV.REP. de la Queue:
- cantidad >= 0 y coincide con la cantidad de nodos desde primero hasta ultimo.
- primero == nullptr sii ultimo == nullptr sii cantidad == 0.
- Si no está vacía, ultimo es alcanzable desde primero y ultimo->sig == nullptr.
- La lista no tiene ciclos y conserva el orden FIFO.
*/
typedef QueueSt* Queue;

Queue emptyQ()
{
    return new QueueSt{0, nullptr, nullptr};
}
/* Siendo n la cantidad de elementos:
- Costo operacional: se crea el encabezado vacío sin recorrer elementos. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reserva un encabezado. O(1).
*/

int firstQ(Queue q)
{
    if (q->primero == nullptr)
    {
        throw runtime_error("firstQ: Queue vacia");
    }
    return q->primero->elem;
}
/* Siendo n la cantidad de elementos de la Queue:
- Costo operacional: se consulta primero sin recorrer la lista. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

void Enqueue(int x, Queue q)
{
    NodoInt* nuevo = new NodoInt{x, nullptr};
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
/* Siendo n la cantidad de elementos de la Queue:
- Costo operacional: se enlaza el nuevo nodo usando ultimo. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reserva un nodo. O(1).
*/

void Dequeue(Queue q)
{
    if (q->primero == nullptr)
    {
        throw runtime_error("Dequeue: Queue vacia");
    }

    NodoInt* eliminado = q->primero;
    q->primero = eliminado->sig;
    if (q->primero == nullptr)
    {
        q->ultimo = nullptr;
    }
    delete eliminado;
    q->cantidad--;
}
/* Siendo n la cantidad de elementos de la Queue:
- Costo operacional: se elimina el primer nodo y se actualizan los punteros. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se libera un nodo y no se reserva memoria. O(1).
*/

void destroyQ(Queue q)
{
    while (q->primero != nullptr)
    {
        NodoInt* eliminado = q->primero;
        q->primero = eliminado->sig;
        delete eliminado;
    }
    delete q;
}
/* Siendo n la cantidad de elementos de la Queue:
- Costo operacional: se recorren y liberan todos los nodos. O(n).
- Costo stack: el recorrido es iterativo. O(1).
- Costo heap: se liberan los n nodos y el encabezado; no se reserva memoria. O(n) liberaciones.
*/

struct NodoAsoc
{
    int clave;
    int valor;
    NodoAsoc* sig;
};
/*
INV.REP. de las asociaciones:
- Cada nodo almacena una clave y su valor.
- El último nodo tiene sig == nullptr.
*/

struct MapSt
{
    int cantidad;
    NodoAsoc* primero;
};
/*
INV.REP. del Map:
- cantidad >= 0 y coincide con la cantidad de asociaciones alcanzables desde primero.
- primero == nullptr sii cantidad == 0.
- No hay dos asociaciones con la misma clave y la lista no tiene ciclos.
*/
typedef MapSt* Map;

Map emptyM()
{
    return new MapSt{0, nullptr};
}
/* Siendo k la cantidad de asociaciones:
- Costo operacional: se crea el encabezado sin recorrer asociaciones. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reserva un encabezado. O(1).
*/

void assocM(int clave, int valor, Map m)
{
    NodoAsoc* actual = m->primero;
    while (actual != nullptr && actual->clave != clave)
    {
        actual = actual->sig;
    }

    if (actual != nullptr)
    {
        actual->valor = valor;
    }
    else
    {
        m->primero = new NodoAsoc{clave, valor, m->primero};
        m->cantidad++;
    }
}
/* Siendo k la cantidad de asociaciones del Map:
- Costo operacional: se busca la clave; si existe se actualiza y, si no, se agrega al principio. O(k).
- Costo stack: el recorrido es iterativo y usa variables locales constantes. O(1).
- Costo heap: si la clave no estaba, se reserva un nodo; si estaba, no se reserva. O(1).
*/

bool lookupM(int clave, Map m, int* resultado)
{
    NodoAsoc* actual = m->primero;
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
/* Siendo k la cantidad de asociaciones del Map:
- Costo operacional: se recorren asociaciones hasta encontrar la clave o llegar al final. O(k).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

void deleteM(int clave, Map m)
{
    NodoAsoc* anterior = nullptr;
    NodoAsoc* actual = m->primero;
    while (actual != nullptr && actual->clave != clave)
    {
        anterior = actual;
        actual = actual->sig;
    }

    if (actual != nullptr)
    {
        if (anterior == nullptr)
        {
            m->primero = actual->sig;
        }
        else
        {
            anterior->sig = actual->sig;
        }
        delete actual;
        m->cantidad--;
    }
}
/* Siendo k la cantidad de asociaciones del Map:
- Costo operacional: se busca la clave recorriendo como máximo toda la lista. O(k).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: si se encuentra la clave, se libera su nodo; no se reserva memoria. O(1).
*/

void destroyM(Map m)
{
    NodoAsoc* actual = m->primero;
    while (actual != nullptr)
    {
        NodoAsoc* siguiente = actual->sig;
        delete actual;
        actual = siguiente;
    }
    delete m;
}
/* Siendo k la cantidad de asociaciones del Map:
- Costo operacional: se recorren y liberan todas las asociaciones. O(k).
- Costo stack: el recorrido es iterativo. O(1).
- Costo heap: se liberan los k nodos y el encabezado; no se reserva memoria. O(k) liberaciones.
*/

struct MultiSetSt
{
    Map cantidades;
};
/*
INV.REP. del MultiSet:
- cantidades apunta a un Map válido, del cual el MultiSet es dueño.
- Cada clave representa un elemento y cada valor es una cantidad estrictamente positiva.
- El Map interno conserva sus propios invariantes y no contiene claves repetidas.
*/
typedef MultiSetSt* MultiSet;

MultiSet emptyMS()
{
    return new MultiSetSt{emptyM()};
}
/* Siendo m la cantidad de elementos distintos:
- Costo operacional: se crea el MultiSet y su Map vacío. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reservan los encabezados del MultiSet y del Map. O(1).
*/

void addMS(int x, MultiSet ms)
{
    int cantidad;
    if (lookupM(x, ms->cantidades, &cantidad))
    {
        assocM(x, cantidad + 1, ms->cantidades);
    }
    else
    {
        assocM(x, 1, ms->cantidades);
    }
}
/* Siendo m la cantidad de elementos distintos:
- Costo operacional: se consulta la cantidad y se actualiza o agrega la asociación en el Map. O(m).
- Costo stack: las operaciones son iterativas y usan variables locales constantes. O(1).
- Costo heap: solo se reserva un nodo si x todavía no estaba. O(1).
*/

int occurrencesMS(int x, MultiSet ms)
{
    int cantidad;
    if (lookupM(x, ms->cantidades, &cantidad))
    {
        return cantidad;
    }
    return 0;
}
/* Siendo m la cantidad de elementos distintos:
- Costo operacional: se busca x en el Map interno. O(m).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

MultiSet unionMS(MultiSet a, MultiSet b)
{
    MultiSet resultado = emptyMS();
    NodoAsoc* actual = a->cantidades->primero;
    while (actual != nullptr)
    {
        assocM(actual->clave, actual->valor, resultado->cantidades);
        actual = actual->sig;
    }

    actual = b->cantidades->primero;
    while (actual != nullptr)
    {
        int cantidad;
        if (lookupM(actual->clave, resultado->cantidades, &cantidad))
        {
            assocM(actual->clave, cantidad + actual->valor, resultado->cantidades);
        }
        else
        {
            assocM(actual->clave, actual->valor, resultado->cantidades);
        }
        actual = actual->sig;
    }
    return resultado;
}
/* Siendo m1 y m2 las cantidades de elementos distintos:
- Costo operacional: se copian las asociaciones de a y luego se hacen búsquedas y actualizaciones por cada asociación de b. En el peor caso, O((m1+m2)^2).
- Costo stack: los recorridos son iterativos. O(1).
- Costo heap: se reserva un MultiSet nuevo con hasta m1+m2 asociaciones. O(m1+m2).
*/

MultiSet intersectionMS(MultiSet a, MultiSet b)
{
    MultiSet resultado = emptyMS();
    NodoAsoc* actual = a->cantidades->primero;
    while (actual != nullptr)
    {
        int cantidadB;
        if (lookupM(actual->clave, b->cantidades, &cantidadB))
        {
            int menor = actual->valor < cantidadB ? actual->valor : cantidadB;
            assocM(actual->clave, menor, resultado->cantidades);
        }
        actual = actual->sig;
    }
    return resultado;
}
/* Siendo m1 y m2 las cantidades de elementos distintos:
- Costo operacional: por cada asociación de a se busca su clave en b y se agrega al resultado si existe. O(m1*(m1+m2)) en el peor caso.
- Costo stack: los recorridos son iterativos. O(1).
- Costo heap: el resultado puede almacenar como máximo min(m1,m2) asociaciones. O(min(m1,m2)).
*/

void destroyMS(MultiSet ms)
{
    destroyM(ms->cantidades);
    delete ms;
}
/* Siendo m la cantidad de elementos distintos:
- Costo operacional: se destruye el Map interno y luego el encabezado del MultiSet. O(m).
- Costo stack: la liberación del Map es iterativa. O(1).
- Costo heap: se liberan las asociaciones y ambos encabezados; no se reserva memoria. O(m) liberaciones.
*/

struct HeapSt
{
    int cantidad;
    int capacidad;
    int* elementos;
};
/*
INV.REP. del Heap:
- elementos apunta a un arreglo reservado con capacidad posiciones.
- capacidad > 0 y 0 <= cantidad <= capacidad.
- Los elementos ocupan las posiciones desde 0 hasta cantidad-1, sin huecos.
- Para todo hijo i > 0, elementos[(i-1)/2] <= elementos[i].
*/
typedef HeapSt* BinHeap;

BinHeap emptyHeap()
{
    HeapSt* h = new HeapSt;
    h->cantidad = 0;
    h->capacidad = 4;
    h->elementos = new int[h->capacidad];
    return h;
}
/* Siendo n la cantidad de elementos:
- Costo operacional: se crea el encabezado y un arreglo de capacidad inicial fija. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reservan el encabezado y cuatro posiciones para el arreglo. O(1).
*/

bool isEmptyHeap(BinHeap h)
{
    return h->cantidad == 0;
}
/* Siendo n la cantidad de elementos:
- Costo operacional: se consulta cantidad sin recorrer el arreglo. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

int findMin(BinHeap h)
{
    if (isEmptyHeap(h))
    {
        throw runtime_error("findMin: Heap vacio");
    }
    return h->elementos[0];
}
/* Siendo n la cantidad de elementos:
- Costo operacional: el mínimo está en la raíz, en la posición 0. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

static void redimensionar(BinHeap h)
{
    int nuevaCapacidad = h->capacidad * 2;
    int* nuevos = new int[nuevaCapacidad];
    for (int i = 0; i < h->cantidad; i++)
    {
        nuevos[i] = h->elementos[i];
    }
    delete[] h->elementos;
    h->elementos = nuevos;
    h->capacidad = nuevaCapacidad;
}
/* Siendo n la cantidad de elementos actuales:
- Costo operacional: se copian los n elementos al arreglo nuevo. O(n).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reserva un arreglo del doble de capacidad y se libera el anterior. O(capacidad) de espacio temporal.
*/

void InsertH(int x, BinHeap h)
{
    if (h->cantidad == h->capacidad)
    {
        redimensionar(h);
    }

    int actual = h->cantidad;
    h->cantidad++;
    while (actual > 0)
    {
        int padre = (actual - 1) / 2;
        if (h->elementos[padre] <= x)
        {
            break;
        }
        h->elementos[actual] = h->elementos[padre];
        actual = padre;
    }
    h->elementos[actual] = x;
}
/* Siendo n la cantidad de elementos:
- Costo operacional: se flota x por un camino del Heap, de altura logarítmica. Sin redimensionar, O(log n); si se duplica el arreglo, O(n) en el peor caso. Amortizado, O(log n).
- Costo stack: el flotado es iterativo y usa variables locales constantes. O(1).
- Costo heap: se reserva un arreglo nuevo solo si se llena la capacidad; en ese caso se copian los elementos. O(n) temporal al redimensionar.
*/

static void hundir(int pos, BinHeap h)
{
    int valor = h->elementos[pos];
    int hijo = 2 * pos + 1;
    while (hijo < h->cantidad)
    {
        int hijoMenor = hijo;
        int hijoDerecho = hijo + 1;
        if (hijoDerecho < h->cantidad &&
            h->elementos[hijoDerecho] < h->elementos[hijo])
        {
            hijoMenor = hijoDerecho;
        }
        if (h->elementos[hijoMenor] >= valor)
        {
            break;
        }
        h->elementos[pos] = h->elementos[hijoMenor];
        pos = hijoMenor;
        hijo = 2 * pos + 1;
    }
    h->elementos[pos] = valor;
}
/* Siendo n la cantidad de elementos del Heap:
- Costo operacional: se baja por los niveles eligiendo el hijo menor. O(log n).
- Costo stack: se usan variables locales constantes y no hay recursión. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

BinHeap crearHeap(const int* elementos, int cantidad)
{
    if (cantidad < 0)
    {
        throw runtime_error("crearHeap: cantidad negativa");
    }

    BinHeap h = emptyHeap();
    if (cantidad > h->capacidad)
    {
        delete[] h->elementos;
        h->capacidad = cantidad;
        h->elementos = new int[h->capacidad];
    }

    h->cantidad = cantidad;
    for (int i = 0; i < cantidad; i++)
    {
        h->elementos[i] = elementos[i];
    }
    for (int i = h->cantidad / 2 - 1; i >= 0; i--)
    {
        hundir(i, h);
    }
    return h;
}
/* Siendo n la cantidad de elementos del arreglo recibido:
- Costo operacional: se copian los n elementos y luego se hunden los nodos internos desde abajo hacia arriba. La construcción completa cuesta O(n).
- Costo stack: la copia y el heapify son iterativos. O(1).
- Costo heap: se reserva un encabezado y un arreglo para max(4,n) elementos. O(n).
*/

void DeleteMin(BinHeap h)
{
    if (isEmptyHeap(h))
    {
        throw runtime_error("DeleteMin: Heap vacio");
    }

    h->cantidad--;
    if (h->cantidad > 0)
    {
        h->elementos[0] = h->elementos[h->cantidad];
        hundir(0, h);
    }
}
/* Siendo n la cantidad de elementos:
- Costo operacional: se reemplaza la raíz por el último elemento y se lo hunde. O(log n).
- Costo stack: se usan variables locales constantes y el hundido es iterativo. O(1).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

void destroyHeap(BinHeap h)
{
    delete[] h->elementos;
    delete h;
}
/* Siendo c la capacidad del arreglo:
- Costo operacional: se libera el arreglo y luego el encabezado. O(c) por el arreglo.
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se libera el arreglo dinámico y el encabezado; no se reserva memoria. O(c) liberaciones.
*/

struct NodoT
{
    int elem;
    NodoT* izq;
    NodoT* der;
};
/*
INV.REP. del BST:
- Un árbol vacío se representa con nullptr.
- En cada nodo, todos los elementos del subárbol izquierdo son menores que elem.
- Todos los elementos del subárbol derecho son mayores que elem.
- Ambos subárboles cumplen recursivamente el invariante y no se almacenan duplicados.
- Los nodos son propiedad del árbol y no se comparten entre subárboles.
*/
typedef NodoT* Tree;

Tree insertT(Tree t, int x)
{
    if (t == nullptr)
    {
        return new NodoT{x, nullptr, nullptr};
    }
    if (x < t->elem)
    {
        t->izq = insertT(t->izq, x);
    }
    else if (x > t->elem)
    {
        t->der = insertT(t->der, x);
    }
    return t;
}
/* Siendo h la altura del BST:
- Costo operacional: se sigue una rama hasta encontrar la posición de x. O(h).
- Costo stack: se usa un frame por cada nivel recorrido. O(h).
- Costo heap: se reserva un nodo si x no estaba; si ya estaba, no se reserva memoria. O(1).
*/

bool belongsT(Tree t, int x)
{
    if (t == nullptr)
    {
        return false;
    }
    if (x == t->elem)
    {
        return true;
    }
    if (x < t->elem)
    {
        return belongsT(t->izq, x);
    }
    return belongsT(t->der, x);
}
/* Siendo h la altura del BST:
- Costo operacional: se compara x con los nodos de una sola rama. O(h).
- Costo stack: la búsqueda es recursiva y usa un frame por nivel. O(h).
- Costo heap: no se reserva ni se libera memoria. O(1).
*/

void inOrder(Tree t, ostream& out)
{
    if (t != nullptr)
    {
        inOrder(t->izq, out);
        out << t->elem << ' ';
        inOrder(t->der, out);
    }
}
/* Siendo n la cantidad de nodos y h la altura:
- Costo operacional: se visita cada nodo una vez para imprimirlo. O(n).
- Costo stack: hay como máximo un frame por nivel de recursión. O(h).
- Costo heap: no se reserva memoria dinámica. O(1).
*/

struct NodoColaArbol
{
    Tree elem;
    NodoColaArbol* sig;
};
/*
INV.REP. de la Queue auxiliar del recorrido por niveles:
- Cada nodo guarda un puntero prestado a un nodo del árbol y el siguiente de la Queue.
- primero == nullptr sii ultimo == nullptr; si no está vacía, ultimo es alcanzable desde primero y ultimo->sig == nullptr.
- La Queue no es dueña de los nodos Tree; solo libera sus propios NodoColaArbol.
*/

static void encolarArbol(Tree t, NodoColaArbol*& primero, NodoColaArbol*& ultimo)
{
    NodoColaArbol* nuevo = new NodoColaArbol{t, nullptr};
    if (ultimo == nullptr)
    {
        primero = nuevo;
    }
    else
    {
        ultimo->sig = nuevo;
    }
    ultimo = nuevo;
}
/* Siendo q la cantidad de nodos en la Queue auxiliar:
- Costo operacional: agrega el nodo al final usando el puntero ultimo. O(1).
- Costo stack: se usan variables locales constantes. O(1).
- Costo heap: se reserva un nodo auxiliar para la Queue. O(1).
*/

void breadthFirst(Tree t, ostream& out)
{
    if (t == nullptr)
    {
        return;
    }

    NodoColaArbol* primero = nullptr;
    NodoColaArbol* ultimo = nullptr;
    encolarArbol(t, primero, ultimo);

    while (primero != nullptr)
    {
        NodoColaArbol* actual = primero;
        Tree nodo = actual->elem;
        primero = primero->sig;
        if (primero == nullptr)
        {
            ultimo = nullptr;
        }
        delete actual;

        out << nodo->elem << ' ';
        if (nodo->izq != nullptr)
        {
            encolarArbol(nodo->izq, primero, ultimo);
        }
        if (nodo->der != nullptr)
        {
            encolarArbol(nodo->der, primero, ultimo);
        }
    }
}
/* Siendo n la cantidad de nodos y w el ancho máximo del árbol:
- Costo operacional: cada nodo se encola, desencola e imprime una vez. O(n).
- Costo stack: el recorrido es iterativo y usa variables locales constantes. O(1).
- Costo heap: la Queue auxiliar tiene hasta w nodos a la vez; en total se crean y liberan n nodos auxiliares. O(w) espacio simultáneo.
*/

static int alturaSiAVL(Tree t)
{
    if (t == nullptr)
    {
        return 0;
    }

    int alturaIzq = alturaSiAVL(t->izq);
    if (alturaIzq == -1)
    {
        return -1;
    }
    int alturaDer = alturaSiAVL(t->der);
    if (alturaDer == -1)
    {
        return -1;
    }

    int diferencia = alturaIzq - alturaDer;
    if (diferencia < -1 || diferencia > 1)
    {
        return -1;
    }
    return 1 + (alturaIzq > alturaDer ? alturaIzq : alturaDer);
}
/* Siendo n la cantidad de nodos y h la altura:
- Costo operacional: calcula las alturas al volver de la recursión y visita cada nodo como máximo una vez. O(n).
- Costo stack: se usa un frame por nivel del árbol. O(h).
- Costo heap: no se reserva memoria dinámica. O(1).
*/

bool esAVL(Tree t)
{
    return alturaSiAVL(t) != -1;
}
/* Siendo n la cantidad de nodos y h la altura:
- Costo operacional: delega en alturaSiAVL, que revisa el balance y calcula la altura en una recorrida. O(n).
- Costo stack: depende de la recursión de alturaSiAVL. O(h).
- Costo heap: no se reserva memoria dinámica. O(1).
*/

void destroyT(Tree t)
{
    if (t != nullptr)
    {
        destroyT(t->izq);
        destroyT(t->der);
        delete t;
    }
}
/* Siendo n la cantidad de nodos y h la altura:
- Costo operacional: se visitan y liberan todos los nodos del árbol. O(n).
- Costo stack: la liberación es recursiva, con un frame por nivel. O(h).
- Costo heap: se liberan los n nodos; no se reserva memoria. O(n) liberaciones.
*/

static void probarStackYQueue()
{
    Stack s = emptyStack();
    pushS(3, s);
    pushS(7, s);
    assert(topS(s) == 7);
    assert(popS(s) == 7);
    assert(topS(s) == 3);
    assert(popS(s) == 3);
    destroyStack(s);

    Queue q = emptyQ();
    Enqueue(4, q);
    Enqueue(9, q);
    assert(firstQ(q) == 4);
    Dequeue(q);
    assert(firstQ(q) == 9);
    Dequeue(q);
    destroyQ(q);
}

static void probarSetMapYMultiSet()
{
    Set a = emptyS();
    Set b = emptyS();
    AddS(1, a);
    AddS(2, a);
    AddS(2, a);
    AddS(2, b);
    AddS(3, b);
    assert(belongsS(1, a));
    assert(!belongsS(3, a));

    Set unido = unionS(a, b);
    assert(unido->cantidad == 3);
    RemoveS(1, unido);
    assert(!belongsS(1, unido));
    destroyS(a);
    destroyS(b);
    destroyS(unido);

    Map m = emptyM();
    assocM(10, 100, m);
    assocM(10, 150, m);
    int valor = 0;
    assert(lookupM(10, m, &valor) && valor == 150);
    assert(!lookupM(12, m, &valor));
    deleteM(10, m);
    assert(!lookupM(10, m, &valor));
    destroyM(m);

    MultiSet ms1 = emptyMS();
    MultiSet ms2 = emptyMS();
    addMS(5, ms1);
    addMS(5, ms1);
    addMS(8, ms1);
    addMS(5, ms2);
    addMS(9, ms2);
    addMS(9, ms2);

    MultiSet unionMSResult = unionMS(ms1, ms2);
    assert(occurrencesMS(5, unionMSResult) == 3);
    assert(occurrencesMS(8, unionMSResult) == 1);
    assert(occurrencesMS(9, unionMSResult) == 2);

    MultiSet intersectionMSResult = intersectionMS(ms1, ms2);
    assert(occurrencesMS(5, intersectionMSResult) == 1);
    assert(occurrencesMS(8, intersectionMSResult) == 0);
    assert(occurrencesMS(9, intersectionMSResult) == 0);
    destroyMS(ms1);
    destroyMS(ms2);
    destroyMS(unionMSResult);
    destroyMS(intersectionMSResult);
}

static void probarHeap()
{
    const int iniciales[] = {8, 3, 7, 1, 6, 2};
    BinHeap h = crearHeap(iniciales, 6);
    InsertH(-1, h);

    const int ordenados[] = {-1, 1, 2, 3, 6, 7, 8};
    for (int i = 0; i < 7; i++)
    {
        assert(findMin(h) == ordenados[i]);
        DeleteMin(h);
    }
    assert(isEmptyHeap(h));
    destroyHeap(h);
}

static void probarArbol()
{
    Tree t = nullptr;
    const int valores[] = {8, 4, 12, 2, 6, 10, 14, 1};
    for (int i = 0; i < 8; i++)
    {
        t = insertT(t, valores[i]);
    }
    t = insertT(t, 6);

    assert(belongsT(t, 10));
    assert(!belongsT(t, 11));
    assert(esAVL(t));

    ostringstream orden;
    inOrder(t, orden);
    assert(orden.str() == "1 2 4 6 8 10 12 14 ");

    ostringstream niveles;
    breadthFirst(t, niveles);
    assert(niveles.str() == "8 4 12 2 6 10 14 1 ");

    t = insertT(t, 0);
    assert(!esAVL(t));
    destroyT(t);
}

int main()
{
    probarStackYQueue();
    probarSetMapYMultiSet();
    probarHeap();
    probarArbol();
    cout << "Todas las pruebas pasaron." << endl;
    return 0;
}

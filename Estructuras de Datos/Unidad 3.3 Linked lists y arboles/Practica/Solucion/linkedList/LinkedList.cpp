#include "LinkedList.h"
#include <stdexcept>

using namespace std;

struct NodoL {
    int elem;
    NodoL *siguiente;
};

struct LinkedListSt {
    // INV.REP.: cantidad >= 0 y es la cantidad de nodos alcanzables desde primero.
    // Si cantidad == 0, primero y ultimo son nullptr.
    // Si cantidad > 0, primero y ultimo no son nullptr, ultimo es alcanzable
    // desde primero, ultimo->siguiente == nullptr y hay exactamente cantidad nodos.
    // Heap de la lista: O(cantidad), por sus nodos; la estructura ocupa O(1).
    int cantidad;
    NodoL *primero;
    NodoL *ultimo;
};

struct IteratorSt {
    // INV.REP.: current es nullptr o apunta a un nodo válido.
    NodoL *current;
};

// Operacional O(1), stack O(1), heap O(1): reserva un LinkedListSt.
LinkedList nil() {
    LinkedListSt *l = new LinkedListSt;
    l->cantidad = 0;
    l->primero = nullptr;
    l->ultimo = nullptr;
    return l;
}

// Operacional O(1), stack O(1), heap O(1) auxiliar: no reserva ni libera.
bool isEmpty(LinkedList xs) {
    return xs->cantidad == 0;
}

// Operacional O(1), stack O(1), heap O(1) auxiliar: no reserva ni libera.
int head(LinkedList xs) {
    if (xs->cantidad == 0)
        throw runtime_error("La lista esta vacia");
    return xs->primero->elem;
}

// Operacional O(1), stack O(1), heap O(1): reserva un NodoL.
NodoL *createNode(int elem) {
    NodoL *node = new NodoL;
    node->elem = elem;
    node->siguiente = nullptr;
    return node;
}

// Operacional O(1), stack O(1), heap O(1): reserva un NodoL.
void Cons(int x, LinkedList xs) {
    NodoL *node = createNode(x);
    node->siguiente = xs->primero;
    if (xs->ultimo == nullptr)
        xs->ultimo = node;
    xs->primero = node;
    xs->cantidad++;
}

// Operacional O(1), stack O(1), heap O(1): libera un NodoL.
void Tail(LinkedList xs) {
    if (xs->cantidad == 0)
        throw runtime_error("La lista esta vacia");

    NodoL *tmp = xs->primero;
    xs->primero = xs->primero->siguiente;
    xs->cantidad--;
    delete tmp;
    if (xs->primero == nullptr)
        xs->ultimo = nullptr;
}

// Operacional O(1), stack O(1), heap O(1) auxiliar: no reserva ni libera.
int length(LinkedList xs) {
    return xs->cantidad;
}

// Operacional O(1), stack O(1), heap O(1): reserva un NodoL.
void Snoc(int x, LinkedList xs) {
    NodoL *node = createNode(x);
    if (xs->primero == nullptr) {
        xs->primero = node;
        xs->ultimo = node;
    } else {
        xs->ultimo->siguiente = node;
        xs->ultimo = node;
    }
    xs->cantidad++;
}

// Operacional O(n), stack O(1), heap O(1) auxiliar: libera n nodos y la lista.
void DestroyL(LinkedList xs) {
    NodoL *actual = xs->primero;
    while (actual != nullptr) {
        NodoL *tmp = actual;
        actual = actual->siguiente;
        delete tmp;
    }
    delete xs;
}

// Operacional O(1), stack O(1), heap O(1): reserva un IteratorSt.
ListIterator getIterator(LinkedList xs) {
    IteratorSt *i = new IteratorSt;
    i->current = xs->primero;
    return i;
}

// Operacional O(1), stack O(1), heap O(1) auxiliar: no reserva ni libera.
int current(ListIterator ixs) {
    return ixs->current->elem;
}

// Operacional O(1), stack O(1), heap O(1) auxiliar: no reserva ni libera.
void SetCurrent(int x, ListIterator ixs) {
    ixs->current->elem = x;
}

// Operacional O(1), stack O(1), heap O(1) auxiliar; requiere current != nullptr.
void Next(ListIterator ixs) {
    ixs->current = ixs->current->siguiente;
}

// Operacional O(1), stack O(1), heap O(1) auxiliar: no reserva ni libera.
bool atEnd(ListIterator ixs) {
    return ixs->current == nullptr;
}

// Operacional O(1), stack O(1), heap O(1): libera el IteratorSt.
void DisposeIterator(ListIterator ixs) {
    delete ixs;
}

// Operacional O(1), stack O(1), heap O(1) auxiliar: transfiere nodos y libera ys.
void Append(LinkedList xs, LinkedList ys) {
    if (ys->primero == nullptr) {
        delete ys;
        return;
    }

    if (xs->primero == nullptr) {
        xs->primero = ys->primero;
        xs->ultimo = ys->ultimo;
        xs->cantidad = ys->cantidad;
    } else {
        xs->ultimo->siguiente = ys->primero;
        xs->ultimo = ys->ultimo;
        xs->cantidad += ys->cantidad;
    }
    delete ys;
}

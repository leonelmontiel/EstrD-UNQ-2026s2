#include "Set.h"

struct NodoS
{
    int elem;         // valor del nodo
    NodoS *siguiente; // puntero al siguiente nodo
};

/*  INV.REP:
     * cantidad >= 0
     * cantidad coincide con el numero de nodos a recorrer desde
       primero hasta el final por siguiente.
     * No hay dos nodos con el mismo elemento.
*/

struct SetSt
{
    int cantidad;   // cantidad de elementos diferentes
    NodoS *primero; // puntero al primer nodo
};

Set emptyS()
{
    SetSt *set = new SetSt;
    set->cantidad = 0;
    set->primero = nullptr;

    return set;
}

bool isEmptyS(Set s)
{
    return s->primero == nullptr;
}

bool belongsS(int x, Set s)
{
    NodoS *current = s->primero;
    bool flag = false;

    while (current != nullptr && !flag)
    {
        flag = x == current->elem;
        current = current->siguiente;
    }

    return flag;
}

void AddS(int x, Set s)
{
    NodoS *current = s->primero;
    bool found = false;

    while (current != nullptr && !found)
    {
        found = x == current->elem;
        current = current->siguiente;
    }

    if (!found) // no lo encontre
    {
        NodoS *node = new NodoS;
        node->elem = x;
        node->siguiente = s->primero;
        s->primero = node;
        s->cantidad++;
    }
}

void RemoveS(int x, Set s)
{
    NodoS *prev = nullptr;
    NodoS *current = s->primero;

    while (current != nullptr && current->elem != x)
    {
        prev = current;
        current = current->siguiente;
    }

    if (current != nullptr)
    {
        if (prev != nullptr)
            prev->siguiente = current->siguiente;
        else
            s->primero = current->siguiente;

        delete current;
        s->cantidad--;
    }
}

int sizeS(Set s)
{
    return s->cantidad;
}

LinkedList setToList(Set s)
{
    LinkedList list = nil();
    NodoS *current = s->primero;

    while (current != nullptr)
    {
        int elem = current->elem;
        Snoc(elem, list);
        current = current->siguiente;
    }

    return list;
}

void DestroyS(Set s)
{
    NodoS *current = s->primero;

    while (current != nullptr)
    {
        NodoS *next = current->siguiente;
        delete current;
        current = next;
    }

    delete s;
}
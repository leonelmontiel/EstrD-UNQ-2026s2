#include "Queue.h"

struct NodoQ
{
    int elem;         // valor del nodo
    NodoQ *siguiente; // puntero al siguiente nodo
};

/*  INV.REP:
     * cantidad >= 0
     * si primero == NULL -> ultimo == NULL y cantidad == 0
     * si ultimo == NULL -> primero == NULL y cantidad == 0
     * se debe poder recorrer la cantidad de nodos desde primero,
       a traves de primero->siguiente hasta llegar a ultimo
     * el primero que entra es el primero en salir FIFO
 */
struct QueueSt
{
    int cantidad;   // cantidad de elementos
    NodoQ *primero; // puntero al primer nodo
    NodoQ *ultimo;  // puntero al ultimo nodo
};

Queue emptyQ()
{
    QueueSt *q = new QueueSt;
    q->cantidad = 0;
    q->primero = nullptr;
    q->ultimo = nullptr;

    return q;
}

bool isEmptyQ(Queue q)
{
    return q->cantidad == 0;
}

int firstQ(Queue q) // PARCIAL
{
    return q->primero->elem;
}

void Enqueue(int x, Queue q)
{
    NodoQ *node = new NodoQ;
    node->elem = x;
    node->siguiente = nullptr;

    if (q->ultimo != nullptr)
        q->ultimo->siguiente = node;
    else
        q->primero = node;

    q->ultimo = node;
    q->cantidad++;
}

void Dequeue(Queue q)
{
    if (q->primero != nullptr) // hay elementos
    {
        NodoQ *tmp = q->primero;

        q->primero = q->primero->siguiente;
        if (q->primero == nullptr) // habia un solo elemento
            q->ultimo = nullptr;

        delete tmp;
        q->cantidad--;
    }
}

int lengthQ(Queue q)
{
    return q->cantidad;
}

void MergeQ(Queue q1, Queue q2)
{
    if (q1->cantidad == 0) // q1 es vacio
    {
        q1->cantidad = q2->cantidad;
        q1->primero = q2->primero;
        q1->ultimo = q2->ultimo;
    }
    else // q1 no es vacio
    {
        q1->ultimo->siguiente = q2->primero;
        q1->cantidad += q2->cantidad;

        if (q2->ultimo != nullptr) // tiene elementos
            q1->ultimo = q2->ultimo;
    }

    delete q2;
}

void DestroyQ(Queue q)
{
    if (q->cantidad > 0)
    {
        NodoQ *current = q->primero;

        while (current != nullptr)
        {
            NodoQ *next = current->siguiente;
            delete current;
            current = next;
        }
    }

    delete q;
}
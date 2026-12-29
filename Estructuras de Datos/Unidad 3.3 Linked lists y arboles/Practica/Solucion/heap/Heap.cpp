#include "Heap.h"
#include <limits.h>

struct BinHeapHeaderSt
{
    int maxSize; // INV.REP.: curSize < maxSize
    int curSize;
    int *elems;
};

BinHeap emptyHeap()
{
    BinHeapHeaderSt *h = new BinHeapHeaderSt;
    h->maxSize = 16;
    h->curSize = 0;
    h->elems = new int[h->maxSize];
    h->elems[0] = INT_MIN; // Macro definida en limits.h
    return h;
}

bool isEmptyHeap(BinHeap h)
{
    return h->curSize == 0;
}

int findMin(BinHeap h)
{
    return h->elems[1];
}

// Auxiliar para ampliar el espacio de elementos de la heap
void AumentarEspacio(BinHeap h)
{
    int *newElements = new int[h->maxSize * 2];
    for (int i = 0; i <= h->curSize; i++)
    {
        newElements[i] = h->elems[i];
    }
    delete h->elems;
    h->maxSize *= 2;
    h->elems = newElements;
}

void InsertH(int x, BinHeap h)
{
    if (h->curSize == h->maxSize - 1)
    {
        AumentarEspacio(h);
    }
    // Flotar el nuevo elemento (haciendo lugar para él)
    int curNode = ++h->curSize;
    while (x < h->elems[curNode / 2])
    {
        h->elems[curNode] = h->elems[curNode / 2];
        curNode /= 2;
    }
    h->elems[curNode] = x;
}

void DeleteMin(BinHeap h)
{ // PRECOND: h->curSize > 0
    int child;
    int curNode;
    int last = h->elems[h->curSize--];
    for (curNode = 1; curNode * 2 <= h->curSize; curNode = child)
    {
        child = curNode * 2;
        if ((child != h->curSize) // Elige el hijo más chico
            && (h->elems[child + 1] < h->elems[child]))
        {
            child++;
        }
        // Baja un nivel, si el hijo más chico es más chico que last
        if (last > h->elems[child])
        {
            h->elems[curNode] = h->elems[child];
        }
        else
        {
            break;
        } // O termina (evitando comparar dos veces lo mismo)
    }
    h->elems[curNode] = last;
}

// Auxiliar para hundir un nodo
void hundir(int pos, BinHeap h)
{
    int child;
    int last = h->elems[pos];
    for (; pos * 2 <= h->curSize; pos = child)
    {
        child = pos * 2;
        if ((child != h->curSize) && (h->elems[child + 1] < h->elems[child]))
        {
            child++;
        }
        if (h->elems[child] < last)
        {
            h->elems[pos] = h->elems[child];
        }
        else
        {
            break;
        }
    }
    h->elems[pos] = last;
}

BinHeap crearHeap(int *elements, int cant)
{
    BinHeapHeaderSt *h = new BinHeapHeaderSt;
    h->maxSize = cant * 2;
    h->curSize = cant;
    h->elems = new int[h->maxSize];
    h->elems[0] = INT_MIN;

    for (size_t i = 1; i <= cant; i++)
    {
        h->elems[i] = elements[i - 1];
    }

    for (int i = h->curSize / 2; i > 0; i--)
    {
        hundir(i, h);
    }
    return h;
}
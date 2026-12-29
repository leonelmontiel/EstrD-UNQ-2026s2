#include <iostream>
#include "QueueT.h"
#include "../../../../../Unidad 3.2 Punteros y Arrays/Practica/Solucion/arraylist/ArrayList.h"

using namespace std;

// Dado un árbol binario de enteros devuelve la suma entre sus elementos.
int sumarT(Tree t)
{
    if (isEmptyT(t))
    {
        return 0;
    }

    int sum = 0;
    QueueT q = emptyQ();
    Enqueue(t, q);

    while (!isEmptyQ(q))
    {
        Tree node = firstQ(q);
        Dequeue(q);
        sum += rootT(node);

        if (!isEmptyT(left(node)))
        {
            Enqueue(left(node), q);
        }

        if (!isEmptyT(right(node)))
        {
            Enqueue(right(node), q);
        }
    }

    DestroyQ(q);
    return sum;
}

// Dado un árbol binario devuelve su cantidad de elementos, es decir, el tamaño del árbol (size en inglés).
int sizeT(Tree t)
{
    if (isEmptyT(t))
    {
        return 0;
    }

    int count = 0;
    QueueT q = emptyQ();
    Enqueue(t, q);

    while (!isEmptyQ(q))
    {
        Tree node = firstQ(q);
        Dequeue(q);
        count++;

        if (!isEmptyT(left(node)))
        {
            Enqueue(left(node), q);
        }
        if (!isEmptyT(right(node)))
        {
            Enqueue(right(node), q);
        }
    }

    DestroyQ(q);
    return count;
}

// Dados un elemento y un árbol binario devuelve True si existe un elemento igual a ese en el árbol.
bool perteneceT(int e, Tree t)
{
    if (isEmptyT(t))
    {
        return false;
    }

    bool found = false;
    QueueT q = emptyQ();
    Enqueue(t, q);

    while (!isEmptyQ(q) && !found)
    {
        Tree node = firstQ(q);
        Dequeue(q);
        found = rootT(node) == e;

        if (!isEmptyT(left(node)))
        {
            Enqueue(left(node), q);
        }
        if (!isEmptyT(right(node)))
        {
            Enqueue(right(node), q);
        }
    }

    DestroyQ(q);
    return found;
}

// Dados un elemento e y un árbol binario devuelve la cantidad de elementos del árbol que son
// iguales a e.
int aparicionesT(int e, Tree t)
{
    if (isEmptyT(t))
    {
        return 0;
    }

    int count = 0;
    QueueT q = emptyQ();
    Enqueue(t, q);

    while (!isEmptyQ(q))
    {
        Tree node = firstQ(q);
        Dequeue(q);
        count += rootT(node) == e ? 1 : 0;

        if (!isEmptyT(left(node)))
        {
            Enqueue(left(node), q);
        }
        if (!isEmptyT(right(node)))
        {
            Enqueue(right(node), q);
        }
    }

    DestroyQ(q);
    return count;
}

// Dado un árbol devuelve una lista con todos sus elementos.
ArrayList toList(Tree t)
{
    QueueT q = emptyQ();
    ArrayList list = newArrayList();

    if (!isEmptyT(t))
    {
        Enqueue(t, q);
    }

    while (!isEmptyQ(q))
    {
        Tree current = firstQ(q);
        Dequeue(q);
        add(rootT(current), list);

        if (!isEmptyT(left(current)))
        {
            Enqueue(left(current), q);
        }
        if (!isEmptyT(right(current)))
        {
            Enqueue(right(current), q);
        }
    }
    DestroyQ(q);

    return list;
}

// visualizar ArrayList
void printLengthAL(ArrayList xs)
{
    cout << "La cantidad de elementos del Arreglo es: "
         << lentghAL(xs) << endl;
}

void printElementAL(int x, ArrayList xs)
{
    cout << get(x, xs) << endl;
}

void showArrayList(ArrayList xs)
{
    int cantidad = lentghAL(xs);

    printLengthAL(xs);
    for (int i = 0; i < cantidad; i++)
    {
        cout << "pos[" << i << "] ";
        printElementAL(i, xs);
    }
}

int main()
{
    // Crear un árbol de ejemplo
    Tree t = nodeT(1, nodeT(2, emptyT(), emptyT()), nodeT(3, emptyT(), emptyT()));

    // Probar sumarT
    cout << "Suma de los elementos del arbol: " << sumarT(t) << endl; // Espera: 6

    // Probar sizeT
    cout << "Tamanho del arbol: " << sizeT(t) << endl; // Espera: 3

    // Probar perteneceT
    cout << "El elemento 2 pertenece al arbol: " << (perteneceT(2, t) ? "true" : "false") << endl; // Espera: true
    cout << "El elemento 4 pertenece al arbol: " << (perteneceT(4, t) ? "true" : "false") << endl; // Espera: false

    // Probar aparicionesT
    cout << "Cantidad de apariciones del elemento 2 en el arbol: " << aparicionesT(2, t) << endl; // Espera: 1
    cout << "Cantidad de apariciones del elemento 4 en el arbol: " << aparicionesT(4, t) << endl; // Espera: 0

    // Probar toList y mostrar ArrayList
    ArrayList list = toList(t);
    showArrayList(list); // Espera: 1, 2, 3

    remove(list);
    return 0;
}

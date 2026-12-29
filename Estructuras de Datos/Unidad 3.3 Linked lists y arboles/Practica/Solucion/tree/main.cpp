#include <iostream>
#include "Tree.h"
#include "../../../../Unidad 3.2 Punteros y Arrays/Practica/Solucion/arraylist/ArrayList.h"

using namespace std;

int sumarT(Tree t)
{
    if (isEmptyT(t))
        return 0;

    return rootT(t) + sumarT(left(t)) + sumarT(right(t));
}

int sizeT(Tree t)
{
    if (isEmptyT(t))
        return 0;

    return 1 + sizeT(left(t)) + sizeT(right(t));
}

bool perteneceT(int e, Tree t)
{
    if (isEmptyT(t))
        return false;

    return e == rootT(t) || perteneceT(e, left(t)) || perteneceT(e, right(t));
}

int aparicionesT(int e, Tree t)
{
    if (isEmptyT(t))
        return 0;

    return ((e == rootT(t)) ? 1 : 0 + aparicionesT(e, left(t)) + aparicionesT(e, right(t)));
}

int heightT(Tree t)
{
    if (isEmptyT(t))
        return 0;

    return 1 + max(heightT(left(t)), heightT(right(t)));
}

void toListHelper(Tree t, ArrayList list)
{
    if (isEmptyT(t))
    {
        return;
    }

    add(rootT(t), list);
    toListHelper(left(t), list);
    toListHelper(right(t), list);
}

// Dado un árbol devuelve una lista con todos sus elementos.
ArrayList toList(Tree t)
{
    ArrayList list = newArrayList();
    toListHelper(t, list);
    return list;
}

void leavesHelper(Tree t, ArrayList list)
{
    if (isEmptyT(t))
    {
        return;
    }
    if (isEmptyT(left(t)) && isEmptyT(right(t)))
    {
        add(rootT(t), list);
    }
    leavesHelper(left(t), list);
    leavesHelper(right(t), list);
}

// Dado un árbol devuelve los elementos que se encuentran en sus hojas.
ArrayList leaves(Tree t)
{
    ArrayList list = newArrayList();
    leavesHelper(t, list);
    return list;
}

void levelNHelper(int n, Tree t, ArrayList list)
{
    if (n <= 0 || isEmptyT(t))
    {
        return;
    }

    if (n == 1)
    {
        add(rootT(t), list);
    }
    else
    {
        levelNHelper(n - 1, left(t), list);
        levelNHelper(n - 1, right(t), list);
    }
}

// Dados un número n y un árbol devuelve una lista con los nodos de nivel n.
ArrayList levelN(int n, Tree t)
{
    ArrayList list = newArrayList();
    levelNHelper(n, t, list);
    return list;
}

// Visualizar ArrayList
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
    // Crear un árbol para probar
    Tree t1 = nodeT(1, emptyT(), emptyT());
    Tree t2 = nodeT(2, emptyT(), emptyT());
    Tree t3 = nodeT(3, t1, t2);
    Tree t4 = nodeT(4, t3, emptyT());

    // Probar las funciones implementadas
    cout << "Suma de los elementos del arbol: " << sumarT(t4) << endl; // Esperado: 10
    cout << "Cantidad de elementos del arbol: " << sizeT(t4) << endl;  // Esperado: 4
    cout << "Altura del arbol: " << heightT(t4) << endl;               // Esperado: 3

    ArrayList list = toList(t4);
    cout << "Elementos del arbol en lista:" << endl;
    showArrayList(list);

    ArrayList hojas = leaves(t4);
    cout << "Hojas del arbol:" << endl;
    showArrayList(hojas);

    ArrayList nivel2 = levelN(2, t4);
    cout << "Elementos del nivel 2 del arbol:" << endl;
    showArrayList(nivel2);

    // Probar perteneceT
    cout << "El elemento 2 pertenece al arbol: " << (perteneceT(2, t4) ? "Si" : "No") << endl; // Esperado: Sí
    cout << "El elemento 5 pertenece al arbol: " << (perteneceT(5, t4) ? "Si" : "No") << endl; // Esperado: No

    // Probar aparicionesT
    cout << "Cantidad de apariciones del elemento 2: " << aparicionesT(2, t4) << endl; // Esperado: 1
    cout << "Cantidad de apariciones del elemento 3: " << aparicionesT(3, t4) << endl; // Esperado: 1

    return 0;
}

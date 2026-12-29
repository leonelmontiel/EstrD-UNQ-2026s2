#include <iostream>
#include "LinkedList.h"

using namespace std;

int sumatoria(LinkedList xs)
{
    ListIterator i = getIterator(xs);
    int sum = 0;

    while (!atEnd(i))
    {
        sum += current(i);
        Next(i);
    }
    DisposeIterator(i);

    return sum;
}

void Sucesores(LinkedList xs)
{
    ListIterator i = getIterator(xs);

    while (!atEnd(i))
    {
        int elem = current(i) + 1;
        SetCurrent(elem, i);
        Next(i);
    }

    DisposeIterator(i);
}

bool pertenece(int x, LinkedList xs)
{
    ListIterator i = getIterator(xs);
    bool found = false;

    while (!found && !atEnd(i))
    {
        found |= x == current(i);
        Next(i);
    }
    DisposeIterator(i);

    return found;
}

int apariciones(int x, LinkedList xs)
{
    ListIterator i = getIterator(xs);
    int count = 0;

    while (!atEnd(i))
    {
        count += x == current(i) ? 1 : 0;
        Next(i);
    }
    DisposeIterator(i);

    return count;
}

int minimo(LinkedList xs) // xs no es vacio
{
    ListIterator i = getIterator(xs);
    int min = current(i);
    Next(i);

    while (!atEnd(i))
    {
        int elem = current(i);
        min = min > elem ? elem : min;
        Next(i);
    }
    DisposeIterator(i);

    return min;
}

LinkedList copy(LinkedList xs)
{
    ListIterator i = getIterator(xs);
    LinkedList list = nil();

    while (!atEnd(i))
    {
        int elem = current(i);
        Snoc(elem, list);
        Next(i);
    }
    DisposeIterator(i);

    return list;
}

// void Append(LinkedList xs, LinkedList ys)
// {
//     ListIterator i = getIterator(ys);

//     while (!atEnd(i))
//     {
//         Snoc(current(i), xs);
//         Next(i);
//     }
//     DisposeIterator(i);
//     DestroyL(ys);
// }

// void Append(LinkedList xs, LinkedList ys)
// {
//     while (!isEmpty(ys))
//     {
//         int elem = head(ys);
//         Snoc(elem, xs);
//         Tail(ys);
//     }

//     DestroyL(ys);
// }

int main()
{
    LinkedList list = nil();
    Cons(3, list);
    Cons(2, list);
    Cons(1, list);
    Snoc(4, list);

    cout << "La sumatoria es: " << sumatoria(list) << endl; // Debería imprimir 10

    Sucesores(list);
    cout << "Despues de Sucesores, la sumatoria es: " << sumatoria(list) << endl; // Debería imprimir 14

    cout << "El elemento 6 " << (pertenece(6, list) ? "pertenece" : "no pertenece") << " a la lista." << endl; // No debería pertenecer
    cout << "El elemento 3 " << (pertenece(3, list) ? "pertenece" : "no pertenece") << " a la lista." << endl; // Debería pertenecer

    cout << "El numero 1 aparece " << apariciones(1, list) << " veces en la lista." << endl; // Debería imprimir 0
    cout << "El numero 3 aparece " << apariciones(3, list) << " veces en la lista." << endl; // Debería imprimir 1

    cout << "El elemento minimo de la lista es: " << minimo(list) << endl; // Debería imprimir 2

    LinkedList copiedList = copy(list);
    cout << "La sumatoria de la lista copiada es: " << sumatoria(copiedList) << endl; // Debería imprimir 14

    LinkedList anotherList = nil();
    Cons(5, anotherList);
    Cons(6, anotherList);

    Append(list, anotherList);
    cout << "La sumatoria de la lista despues de Append es: " << sumatoria(list) << endl; // Debería imprimir 25

    DestroyL(list);
    DestroyL(copiedList);

    return 0;
}
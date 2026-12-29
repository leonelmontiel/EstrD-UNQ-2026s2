#include "ArrayList.h"
#include <iostream>

using namespace std;

int sumatoria(ArrayList xs)
{
    int count = 0;

    for (int i = 0; i < lentghAL(xs); i++)
        count += get(i, xs);

    return count;
}

void sucesores(ArrayList xs)
{
    for (int i = 0; i < lentghAL(xs); i++)
    {
        int tmp = get(i, xs) + 1;
        set(i, tmp, xs);
    }
}

bool pertenece(int x, ArrayList xs)
{
    bool found = false;
    int i = 0;
    while (!found && i < lentghAL(xs))
    {
        found = x == get(i, xs);
        i++;
    }

    return found;
}

int apariciones(int x, ArrayList xs)
{
    int count = 0;

    for (int i = 0; i < lentghAL(xs); i++)
    {
        if (x == get(i, xs))
            count++;
    }

    return count;
}

ArrayList append(ArrayList xs, ArrayList ys)
{
    int lenXS = lentghAL(xs);
    int lenYS = lentghAL(ys);
    ArrayList arr = newArrayListWith(lenXS + lenYS);

    for (int i = 0; i < lenXS; i++)
    {
        int x = get(i, xs);
        add(x, arr);
    }

    for (int i = 0; i < lenYS; i++)
    {
        int y = get(i, ys);
        add(y, arr);
    }

    return arr;
}

int minimo(ArrayList xs)
{
    int min = get(0, xs);

    for (int i = 1; i < lentghAL(xs); i++)
    {
        int x = get(i, xs);
        if (min > x)
            min = x;
    }

    return min;
}

void printAL(ArrayList xs)
{
    cout << "[";
    for (int i = 0; i < lentghAL(xs); i++)
    {
        cout << get(i, xs);
        if (i + 1 < lentghAL(xs))
            cout << ", ";
    }
    cout << "]\n";
}

int main()
{
    // Crear una lista y cargar elementos
    ArrayList arr = newArrayList();
    add(2, arr);
    add(5, arr);
    add(3, arr);

    cout << "Lista arr: ";
    printAL(arr);

    // sumatoria
    cout << "sumatoria(arr) = " << sumatoria(arr) << " (esperado: 10)" << endl;

    // sucesores
    sucesores(arr);
    cout << "Tras sucesores(arr): ";
    printAL(arr); // deberia ser [3, 6, 4]
    cout << "sumatoria(arr) = " << sumatoria(arr) << " (esperado: 13)" << endl;

    // pertenece
    cout << "pertenece(6, arr)? " << (pertenece(6, arr) ? "true" : "false") << " (esperado: true)" << endl;
    cout << "pertenece(10, arr)? " << (pertenece(10, arr) ? "true" : "false") << " (esperado: false)" << endl;

    // apariciones
    add(6, arr); // ahora arr = [3,6,4,6]
    cout << "Tras agregar otro 6, arr: ";
    printAL(arr);
    cout << "apariciones(6, arr) = " << apariciones(6, arr) << " (esperado: 2)" << endl;

    // minimo
    cout << "minimo(arr) = " << minimo(arr) << " (esperado: 3)" << endl;

    // Probar append
    ArrayList otro = newArrayList();
    add(100, otro);
    add(200, otro);

    cout << "Lista otro: ";
    printAL(otro);

    ArrayList combinado = append(arr, otro);
    cout << "append(arr, otro) = ";
    printAL(combinado);
    // esperado: [3, 6, 4, 6, 100, 200]

    cout << "sumatoria(combinado) = " << sumatoria(combinado) << endl;

    return 0;
}
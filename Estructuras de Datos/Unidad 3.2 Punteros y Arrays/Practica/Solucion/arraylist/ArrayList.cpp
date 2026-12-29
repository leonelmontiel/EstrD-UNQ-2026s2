#include "ArrayList.h"
#include <stdexcept>

using namespace std;

struct ArrayListSt
{
    int capacidad;  // tamano del array
    int *elementos; // array de elementos
    int cantidad;   // cant elementos
};

ArrayList newArrayList()
{
    ArrayListSt *al = new ArrayListSt;
    al->capacidad = 16;
    al->elementos = new int[al->capacidad];
    al->cantidad = 0;

    return al;
}

ArrayList newArrayListWith(int capacidad)
{
    ArrayListSt *al = new ArrayListSt;
    al->capacidad = capacidad;
    al->elementos = new int[capacidad];
    al->cantidad = 0;

    return al;
}

int lentghAL(ArrayList xs)
{
    return xs->cantidad;
}

int get(int i, ArrayList xs)
{
    if (i < 0 || i >= xs->cantidad) // [1,2,3]
        throw runtime_error("Posicion invalida");

    return xs->elementos[i];
}

void set(int i, int x, ArrayList xs)
{
    if (i < 0 || i >= xs->cantidad)
        throw runtime_error("Posicion invalida");

    xs->elementos[i] = x;
}

void resize(int capacidad, ArrayList xs)
{
    if (capacidad == xs->capacidad)
        return; // no hace nada

    int *tmp = new int[capacidad];

    // elementos a copiar = min(cantidad actual, nueva capacidad)
    int count = (capacidad > xs->capacidad) ? xs->cantidad : capacidad;

    for (int i = 0; i < count; i++)
        tmp[i] = xs->elementos[i];

    delete[] xs->elementos;
    xs->elementos = tmp;
    xs->capacidad = capacidad;
    xs->cantidad = count;
}

void add(int x, ArrayList xs)
{
    if (xs->cantidad == xs->capacidad)
    {
        int *tmp = new int[xs->capacidad * 2];

        for (int i = 0; i < xs->cantidad; i++)
            tmp[i] = xs->elementos[i];

        delete[] xs->elementos;
        xs->elementos = tmp;
        xs->capacidad *= 2;
    }

    xs->elementos[xs->cantidad] = x;
    xs->cantidad++;
}

void remove(ArrayList xs)
{
    if (xs->cantidad > 0)
        xs->cantidad--;
}
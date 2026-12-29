#include <iostream>

using namespace std;

// Proposito: Imprime la representacion numerica del consecuente del
//            primer caracter, hasta la posicion del segundo caracter
// Precondición: c1 < c2
void printFromTo(char c1, char c2)
{
    for (int i = 0; c1 + i <= c2; i++)
    {
        cout << c1 + i << ", ";
    }

    cout << endl;
}

// Proposito: Retorna el factorial de un numero
// Precondición: n >= 0
int fc(int n)
{
    int x = 1;
    while (n > 0)
    {
        x = x * n;
        n--;
    }
    return x;
}

// Proposito: Retorna la suma de n y su consecuentes
//            hasta que n sea igual a m
// Precondición: n <= m
int ft(int n, int m)
{
    if (n == m)
    {
        return n;
    }
    return n + ft(n + 1, m);
}

// seria ideal que la funcion cuente con un caso base
// si no siempre va a terminar en false y no retorna nada
// puede mejorarse haciendolo con una iteracion en vez de
// una recursion, para que la funcion ocupe menos memoria estatica
// y tenga un unico stack frame en el stack

int ft2(int n, int m)
{
    int value;

    if (n == m)
    {
        return n;
    }

    for (; n < m; n++)
    {
        value += n;
    }

    return value;
}

// ------------------------------------------

int main()
{
    printFromTo('b', 'd');
    cout << fc(4) << endl;
    // cout << ft(2, 4) << endl;
    cout << ft(2, 2) << endl;
    return 0;
}

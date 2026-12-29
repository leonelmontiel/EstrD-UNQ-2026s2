#include <iostream>
#include <stdexcept>
#include <cstdlib>

using namespace std;

void title(string s)
{
    cout << endl
         << s << endl;
}

// Propósito: imprime n veces un string s.
void printN(int n, string s)
{
    if (n < 0)
    {
        throw invalid_argument("El numero no puede ser negativo");
    }

    for (int i = 0; i < n; i++)
    {
        cout << "Iteracion " << i << ": " << s << endl;
    }
}

// Propósito: imprime los números desde n hasta 0, separados por saltos de línea.
void cuentaRegresiva(int n)
{
    if (n > 0)
    {
        while (n > 0)
        {
            cout << n << endl;
            n--;
        }
    }
    else
    {
        while (n < 0)
        {
            cout << n << endl;
            n++;
        }
    }
    cout << n << endl;
}

void cuentaRegresivaFor(int n)
{
    if (n > 0)
    {
        for (int i = n; i > 0; i--)
        {
            cout << i << endl;
        }
    }
    else
    {
        for (int i = n; i < 0; i++)
        {
            cout << i << endl;
        }
    }
    cout << 0 << endl;
}

// Propósito: imprime los números de 0 hasta n, separados por saltos de línea.
void desdeCeroHastaN(int n)
{
    if (n > 0)
    {
        for (int i = 0; i <= n; i++)
        {
            cout << i << endl;
        }
    }
    else
    {
        for (int i = 0; i >= n; i--)
        {
            cout << i << endl;
        }
    }
}
// Propósito: realiza la multiplicación entre dos números (sin utilizar la operación * de C++).
int mult(int n, int m)
{
    int sum = 0;

    for (int i = 0; i < abs(m); i++)
    {
        sum += n;
    }

    if (m < 0)
        sum = -sum;

    return sum;
}

// Propósito: imprime los primeros n char del string s, separados por un salto de línea.
// Precondición : el string tiene al menos n char.
void primerosN(int n, string s)
{
    for (int i = 0; i < n; i++)
    {
        cout << s[i] << endl;
    }
}

// Propósito: indica si un char c aparece en el string s.
bool pertenece(char c, string s)
{
    for (int i = 0; i < s.size(); i++)
    {
        if (s[i] == c)
            return true;
    }

    return false;
}

// Propósito: devuelve la cantidad de apariciones de un char c en el string s.
int apariciones(char c, string s)
{
    int count = 0;

    for (int i = 0; i < s.size(); i++)
    {
        if (s[i] == c)
            count++;
    }

    return count;
}

int main()
{
    cout << "Hello world!" << endl;

    title("printN iterativo");

    title("Falla si n es menor a cero:");
    try
    {
        printN(-1, "print");
    }
    catch (const invalid_argument &e)
    {
        cout << "Error: " << e.what() << endl;
    }
    title("Imprimir cero veces no hace nada:");
    printN(0, "print");
    title("Imprime n veces s:");
    printN(3, "print");

    title("Cuenta regresiva de 5:");
    cuentaRegresiva(5);
    title("Cuenta regresiva de 0:");
    cuentaRegresiva(0);
    title("Cuenta regresiva de -5:");
    cuentaRegresiva(-5);

    title("FOR Cuenta regresiva de 5:");
    cuentaRegresivaFor(5);
    title("FOR Cuenta regresiva de 0:");
    cuentaRegresivaFor(0);
    title("FOR Cuenta regresiva de -5:");
    cuentaRegresivaFor(-5);

    title("Imprime desde 0 hasta 3:");
    desdeCeroHastaN(3);
    title("Imprime desde 0 hasta -3:");
    desdeCeroHastaN(-3);
    title("Imprime desde 0 hasta 0:");
    desdeCeroHastaN(0);

    title("multiplicar 2 . 3:");
    cout << mult(2, 3) << endl;
    title("multiplicar 2 . -3:");
    cout << mult(2, -3) << endl;
    title("multiplicar 2 . 0:");
    cout << mult(2, 0) << endl;
    title("multiplicar 0 . 2:");
    cout << mult(0, 2) << endl;
    title("multiplicar -2 . 2:");
    cout << mult(-2, 2) << endl;
    title("multiplicar -2 . -2:");
    cout << mult(-2, -2) << endl;

    title("Imprimir los primeros 5 char de Hello world!");
    primerosN(5, "Hello world!");
    title("Imprimir los primeros 0 char de Hello world!");
    primerosN(0, "Hello world!");
    title("Imprimir los primeros -1 char de Hello world!");
    primerosN(-1, "Hello world!");
    title("Imprimir los primeros 12 char de Hello world!");
    primerosN(12, "Hello world!");
    title("Imprimir los primeros 16 char de Hello world!"); // hace cosas raras
    primerosN(16, "Hello world!");

    title("Pertecene c a 'hola'");
    cout << boolalpha << pertenece('c', "hola") << endl;
    title("Pertecene o a 'hola'");
    cout << boolalpha << pertenece('o', "hola") << endl;

    title("l aparece 2 veces en 'hello'");
    cout << apariciones('l', "Hello") << endl;
    title("z aparece 0 veces en 'hello'");
    cout << apariciones('z', "Hello") << endl;
}
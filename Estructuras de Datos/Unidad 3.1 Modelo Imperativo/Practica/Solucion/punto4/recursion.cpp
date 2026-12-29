#include <iostream>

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
        cout << flush;
        throw invalid_argument("El numero no puede ser negativo");
    }

    if (n != 0)
    {
        printN(n - 1, s);
        cout << "Iteracion " << n - 1 << ": " << s << endl;
    }
}

// Propósito: imprime los números desde n hasta 0, separados por saltos de línea.
void cuentaRegresiva(int n)
{
    if (n == 0)
    {
        cout << n << endl;
        return;
    }

    cout << n << endl;

    if (n > 0)
        cuentaRegresiva(n - 1);
    else
        cuentaRegresiva(n + 1);
}

// Propósito: imprime los números de 0 hasta n, separados por saltos de línea.
void desdeCeroHastaN(int n)
{
    if (n == 0)
    {
        cout << n << endl;
        return;
    }

    if (n > 0)
        desdeCeroHastaN(n - 1);
    else
        desdeCeroHastaN(n + 1);

    cout << n << endl;
}

// Propósito: realiza la multiplicación entre dos números (sin utilizar la operación * de C++).
int mult(int n, int m)
{
    if (n == 0)
        return 0;

    if (n > 0)
        return m + mult(n - 1, m);
    else
        return -mult(-n, m);
}

// Propósito: imprime los primeros n char del string s, separados por un salto de línea.
// Precondición: el string tiene al menos n char.
void primerosN(int n, string s)
{
    if (n <= 0)
        return;

    if (n > s.size()) // si se pasa del tamaño, limitarlo
        n = s.size();

    primerosN(n - 1, s);
    cout << s[n - 1] << endl;
}

// Precodición: El string no es NULL
string tail(string s)
{
    return s.substr(1);
}

// Propósito: indica si un char c aparece en el string s.
bool pertenece(char c, string s)
{
    if (s.empty())
        return false;

    return c == s[0] || pertenece(c, tail(s));
}

// Propósito: devuelve la cantidad de apariciones de un char c en el string s.
int apariciones(char c, string s)
{
    if (s.empty())
        return 0;

    return ((c == s[0]) ? 1 : 0) + apariciones(c, tail(s));
}

int main()
{
    title("print recursivo");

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

    title("Cuenta regresiva de 5");
    cuentaRegresiva(5);
    title("Cuenta regresiva de -5");
    cuentaRegresiva(-5);

    title("desde 0 hasta 5");
    desdeCeroHastaN(5);
    title("desde 0 hasta -5");
    desdeCeroHastaN(-5);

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

    return 0;
}
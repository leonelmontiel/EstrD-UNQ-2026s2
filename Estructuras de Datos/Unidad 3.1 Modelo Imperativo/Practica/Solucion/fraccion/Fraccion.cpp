#include "Fraccion.h"
#include <stdexcept>

using namespace std;

Fraccion consFraccion(int numerador, int denominador)
{
    if (denominador == 0)
    {
        throw invalid_argument("El denominador no puede ser cero");
    }

    Fraccion f;
    f.numerador = numerador;
    f.denominador = denominador;

    return f;
}

int numerador(Fraccion f)
{
    return f.numerador;
}

int denominador(Fraccion f)
{
    return f.denominador;
}

float division(Fraccion f)
{
    return (float)f.numerador / f.denominador;
}

Fraccion multF(Fraccion f1, Fraccion f2)
{
    Fraccion f;
    f.numerador = f1.numerador * f2.numerador;
    f.denominador = f1.denominador * f2.denominador;
    return f;
}

// Calcula el maximo comun divisor
int mcd(int a, int b)
{
    while (b != 0)
    {
        int temp = b;
        b = a % b;
        a = temp;
    }
    return a;
}

// Devuelve una fraccion que resulta de simplificar la dada por parametro
Fraccion simplificada(Fraccion f)
{
    int divisor = mcd(abs(f.numerador), abs(f.denominador)); // abs por si son negativos
    Fraccion resultado;
    resultado.numerador = f.numerador / divisor;
    resultado.denominador = f.denominador / divisor;

    if (resultado.denominador < 0)
    {
        resultado.numerador *= -1;
        resultado.denominador *= -1;
    }

    return resultado;
}

// Devuelve la fraccion resultante de sumar las fracciones
Fraccion sumF(Fraccion f1, Fraccion f2)
{
    Fraccion f;
    f.numerador = f1.numerador * f2.denominador + f2.numerador * f1.denominador;
    f.denominador = f1.denominador * f2.denominador;
    return f;
}
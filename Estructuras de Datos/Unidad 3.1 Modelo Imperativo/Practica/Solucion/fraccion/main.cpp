#include <iostream>
#include "Fraccion.h"

using namespace std;

void showFraccion(Fraccion f)
{
    cout << f.numerador << "/" << f.denominador << endl;
}

int main()
{
    Fraccion f1 = consFraccion(2, 4);
    Fraccion f2 = consFraccion(3, 6);

    cout << "Fraccion 1: ";
    showFraccion(f1);

    cout << "Fraccion 2: ";
    showFraccion(f2);

    // División
    cout << "Division de f1: " << division(f1) << endl;

    // Multiplicación
    Fraccion producto = multF(f1, f2);
    cout << "Multiplicacion: ";
    showFraccion(producto);

    // Suma
    Fraccion suma = sumF(f1, f2);
    cout << "Suma: ";
    showFraccion(suma);

    // Simplificación de la suma
    Fraccion simplificadaSuma = simplificada(suma);
    cout << "Suma simplificada: ";
    showFraccion(simplificadaSuma);

    return 0;
}
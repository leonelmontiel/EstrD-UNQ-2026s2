#include <iostream>
using namespace std;
#include "Fraccion.h"

// Propósito: construye una fraccion
// Precondición: el denominador no es cero
Fraccion consFraccion(int numerador, int denominador) {
    if (denominador == 0) {
        cerr << "El denominador no debe ser 0.";
        exit(1);
    }

    Fraccion f;
    f.numerador = numerador;
    f.denominador = denominador;

    return f;
};

// Propósito: devuelve el numerador
int numerador(Fraccion f) {
    return f.numerador;
};

// Propósito: devuelve el denominador
int denominador(Fraccion f) {
    return f.denominador;
};

// Propósito: devuelve el resultado de hacer la división
float division(Fraccion f) {
    return f.numerador / f.denominador;
};

// Propósito: devuelve una fracción que resulta de multiplicar las fracciones
// (sin simplificar)
Fraccion multF(Fraccion f1, Fraccion f2) {
    Fraccion nuevaFraccion;
    nuevaFraccion.numerador = f1.numerador * f2.numerador;
    nuevaFraccion.denominador = f1.denominador * f2.denominador;

    return nuevaFraccion;
};

// Propósito: devuelve una fracción que resulta
// de simplificar la dada por parámetro
Fraccion simplificada(Fraccion p) {
    int num = p.numerador;
    int den = p.denominador;

    if (num < 0) num = -num;
    if (den < 0) den = -den;
    
    while (den != 0) {
      int resto = num % den;
      num = den;
      den = resto;  
    }

    p.numerador /= num;
    p.denominador /= num;
    return p;
};

// Propósito: devuelve la fracción resultante de sumar las fracciones
Fraccion sumF(Fraccion f1, Fraccion f2) {
    Fraccion nueva;
    if (f1.denominador == f2.denominador) {
        nueva.numerador = f1.numerador + f2.numerador;
        nueva.denominador = f1.denominador;
    } else {
        nueva.denominador = f1.denominador * f2.denominador;
        nueva.numerador = (f1.numerador * f2.denominador) + (f1.denominador * f2.numerador); 
    }
    return nueva;
};
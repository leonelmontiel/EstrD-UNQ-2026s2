#include <iostream>
using namespace std;
#include "ej4Rec.h"

/* Dar dos implementaciones para las siguientes funciones, una iterativa y otra recursiva, y utilizando
la menor cantidad posible de variables. Recordar definir subtareas en caso de que sea estrictamente
necesario. */

/* Propósito: imprime n veces un string s */
void printN(int n, string s) {
    if (n > 0) {
        cout << s << endl;
        printN(n-1, s);
    }
};

//Propósito: imprime los números desde n hasta 0, separados por saltos de línea.
void cuentaRegresiva(int n) {
    if (n >= 0) {
        cout << n << endl;
        cuentaRegresiva(n-1);
    }
};

//Propósito: imprime los números de 0 hasta n, separados por saltos de línea.
void desdeCeroHastaN(int n) {
    if (n >= 0) {
        desdeCeroHastaN(n-1);
        cout << n << endl;
    }
};

//Propósito: realiza la multiplicación entre dos números (sin utilizar la operación * de C++).
int mult(int n, int m) {
    if (n > 1) {
        return m + mult(n-1, m);
    }
};

//Propósito: imprime los primeros n char del string s, separados por un salto de línea.
//Precondición: el string tiene al menos n char.
void primerosNDesde(string s, int n, int i) {
    if (i < n) {
        cout << s[i] << '\n';
        primerosNDesde(s, n, i + 1);
    }
};

void primerosN(int n, string s) {
    if (n > 0) {
        if (s.length() < n) {
            cerr << "La cantidad de caracteres que se quiere imprimir es mayor a los del string dado.";
            exit(1);
        };
        primerosNDesde(s, n, 0);
    };
};

//Propósito: indica si un char c aparece en el string s.
bool perteneceAux(char c, string s, int i) {
    return i < s.length() && (s[i] == c || perteneceAux(c, s, i+1));
};

bool pertenece(char c, string s) {
    return perteneceAux(c, s, 0);
};

//Propósito: devuelve la cantidad de apariciones de un char c en el string s. 
int unoSi(bool condicion) {
   return condicion ? 1 : 0; 
}

int aparicionesAux(char c, string s, int i) {
    if (i < s.length()) {
        return unoSi(s[i] == c) + aparicionesAux(c, s, i+1);
    };
};

int apariciones(char c, string s) {
    return aparicionesAux(c, s, 0);
};
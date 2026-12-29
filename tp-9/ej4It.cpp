#include <iostream>
using namespace std;
#include "ej4It.h"

/* Dar dos implementaciones para las siguientes funciones, una iterativa y otra recursiva, y utilizando
la menor cantidad posible de variables. Recordar definir subtareas en caso de que sea estrictamente
necesario. */

/* Propósito: imprime n veces un string s */
void printN(int n, string s) {
    while (n > 0) {
        cout << s << endl;
        n--;
    }
};

//Propósito: imprime los números desde n hasta 0, separados por saltos de línea.
void cuentaRegresiva(int n) {
    while(n >= 0) {
        cout << n << endl;
        n--;
    }
};

//Propósito: imprime los números de 0 hasta n, separados por saltos de línea.
void desdeCeroHastaN(int n) {
    int i = 0;
    while (i <= n) {
        cout << i << endl;
        i++;
    }
};

//Propósito: realiza la multiplicación entre dos números (sin utilizar la operación * de C++).
int mult(int n, int m) {
    int res = 0;
    while (n > 0) {
        res += m;
        n--;
    }
    return res;
};

//Propósito: imprime los primeros n char del string s, separados por un salto de línea.
//Precondición: el string tiene al menos n char.
void primerosN(int n, string s) {
    if (s.length() < n) {
        cerr << "La cantidad de caracteres que se quiere imprimir es mayor a los del string dado.";
        exit(1);
    };

    for (int i = 0; i < n; i++) {
        cout << s[i] << '\n';
    };
};

//Propósito: indica si un char c aparece en el string s.
bool pertenece(char c, string s) {
    int i = 0;
    while (i < s.length() && s[i] != c) {
        i++;
    }
    return i < s.length();
};

//Propósito: devuelve la cantidad de apariciones de un char c en el string s. 
int apariciones(char c, string s) {
    int cont = 0;
    for(int i = 0; i < s.length(); i++) {
        if (s[i] == c) {
            cont++;
        };
    };
    return cont;
};
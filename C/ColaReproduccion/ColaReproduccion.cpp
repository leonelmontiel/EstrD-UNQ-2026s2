#include <iostream>
using namespace std;
#include "ColaReproduccion.h"

ColaReproduccion nuevaCola() {
    ColaReproduccion q = new ColaStr;
    q->primero = NULL;
    q->actual = NULL;
    q->ultimo = NULL;

    for(int i = 0; i < MAXMARCAS; i++) {
        q->marcas[i] = NULL;
    }

    return q;
};

bool esColaVacia(ColaReproduccion q) {
    return q->primero == NULL;
};

void encolar(ColaReproduccion q, string c) {
    //PREC: c no está en la cola.
    if(q->primero == NULL) {
        Nodo nuevo = new NodoStr;
        nuevo->c = c;
        nuevo->next = NULL;
        nuevo->prev = NULL;
        q->primero = nuevo;
        q->actual = nuevo;
        q->ultimo = nuevo;
    } else {
        Nodo current = q->primero;
        while(current != NULL) {
            if(current->c == c) {
                cerr << "La canción '" << c << "' ya existe en la cola.";
                exit(1);
            }
            current = current->next;
        }
        NodoStr* nuevo = new NodoStr;
        nuevo->c = c;
        nuevo->next = NULL;
        nuevo->prev = q->ultimo;
        q->ultimo->next = nuevo;
        q->ultimo = nuevo;
    }
};

void avanzar(ColaReproduccion q) {
    if (q->actual != q->ultimo) {
        q->actual = q->actual->next;
    } 
};

void retroceder(ColaReproduccion q) {
    if (q->actual != q->primero) {
        q->actual = q->actual->prev;
    }
};

string actual(ColaReproduccion q) {
//PREC: la cola ni actual deben ser NULL.
    if (q == NULL || q->actual == NULL) {
        cerr << "La cola está vacía";
        exit(1);
    }

    return q->actual->c;
};

int restantes(ColaReproduccion q) {
    Nodo current = q->actual->next;
    int res = 0;
    while (current != NULL) {
        res++;
        current = current->next;
    }
    return res;
};

void marcar(int k, ColaReproduccion q) {
// PREC: La posición de la marca debe estar dentro del rango.
    if (k < 0 || k > MAXMARCAS) {
        cerr << "La posición de la marca está fuera del rango.";
        exit(1);
    }

    q->marcas[k] = q->actual;
};

void irAMarca(int k, ColaReproduccion q) {
// PREC: La posición de la marca debe estar dentro del rango.
    if (k < 0 || k > MAXMARCAS) {
        cerr << "La posición de la marca está fuera del rango.";
        exit(1);
    }

    Nodo m = q->marcas[k];
    if (m == NULL) {
        cerr << "La posición de la marca deseada es NULL";
        exit(1);
    } else {
        q->actual = m;
    }
};
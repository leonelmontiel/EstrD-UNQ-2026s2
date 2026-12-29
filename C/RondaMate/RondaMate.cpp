#include <iostream>
#include "RondaMate.h"
using namespace std;

NodoTomador* nuevoIntegrante(int id, NodoTomador* siguiente) {
    NodoTomador* nuevo = new NodoTomador;
    nuevo->id = id;
    nuevo->sig = siguiente;
    nuevo->tieneElMate = false;
    return nuevo;
}

RondaMate crearRonda(int cebadorId) {
    NodoTomador* cebador = nuevoIntegrante(cebadorId, nullptr);
    cebador->tieneElMate = true;
    cebador->sig = cebador;

    RondaMate ronda = new RondaMateSt;
    ronda->cantIntegrantes = 1;
    ronda->cebador = cebador;
    ronda->ultimoQueTomo = cebador;
    return ronda;
}

void agregarTomador(int nuevoId, RondaMate ronda) {
    NodoTomador* actual = ronda->cebador;
    NodoTomador* ultimo = nullptr;
    for (int i = 0; i < ronda->cantIntegrantes; i++) {
        if (actual->id == nuevoId) {
            cerr << "El id del nuevo integrante ya existe en la ronda.\n";
            exit(1);
        }
        ultimo = actual;
        actual = actual->sig;
    }

    NodoTomador* nuevo = nuevoIntegrante(nuevoId, actual);
    ultimo->sig = nuevo;
    ronda->cantIntegrantes++;
}

int cebarYPasarMate(RondaMate ronda) {
    NodoTomador* cebador = ronda->cebador;
    NodoTomador* ultimo = ronda->ultimoQueTomo;

    if (!cebador->tieneElMate) {
        cerr << "El cebador debe tener el mate para cebar.\n";
        exit(1);
    }
    if (ultimo != cebador && ultimo->tieneElMate) {
        cerr << "El último que tomó todavía tiene el mate.\n";
        exit(1);
    }

    NodoTomador* siguiente = ultimo->sig;
    cebador->tieneElMate = false;
    siguiente->tieneElMate = true;
    ronda->ultimoQueTomo = siguiente;
    return siguiente->id;
}

void devolverMateAlCebador(int tomadorId, RondaMate ronda) {
    NodoTomador* ultimo = ronda->ultimoQueTomo;
    if (ultimo->id != tomadorId) {
        cerr << "El tomador indicado no es el último que tomó.\n";
        exit(1);
    }
    if (!ultimo->tieneElMate) {
        cerr << "El último que tomó no tiene el mate.\n";
        exit(1);
    }

    ultimo->tieneElMate = false;
    ronda->cebador->tieneElMate = true;
}

void decirGracias(int tomadorId, RondaMate ronda) {
    // Empezar por el sucesor permite que anterior sea el último si sale el cebador.
    NodoTomador* anterior = ronda->cebador;
    NodoTomador* actual = anterior->sig;
    int recorridos = 1;

    while (recorridos < ronda->cantIntegrantes && actual->id != tomadorId) {
        anterior = actual;
        actual = actual->sig;
        recorridos++;
    }

    if (actual->id != tomadorId) {
        cerr << "El tomador no pertenece a la ronda.\n";
        exit(1);
    }
    if (ronda->cantIntegrantes == 1) {
        cerr << "No se puede eliminar al único integrante de la ronda.\n";
        exit(1);
    }
    if (actual->tieneElMate) {
        cerr << "El tomador no puede salir de la ronda mientras tiene el mate.\n";
        exit(1);
    }

    if (actual == ronda->cebador) {
        ronda->cebador = actual->sig;
    }
    if (actual == ronda->ultimoQueTomo) {
        ronda->ultimoQueTomo = anterior;
    }

    anterior->sig = actual->sig;
    ronda->cantIntegrantes--;
    delete actual;
}

void eliminarRonda(RondaMate ronda) {
    NodoTomador* actual = ronda->cebador;
    for (int i = 1; i < ronda->cantIntegrantes; i++) {
        // Se borra el sucesor para mantener actual válido hasta el final.
        NodoTomador* siguiente = actual->sig;
        actual->sig = siguiente->sig;
        delete siguiente;
    }
    delete actual;
    delete ronda;
}

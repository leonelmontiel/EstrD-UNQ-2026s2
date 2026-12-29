#include <iostream>
#include "ListaFiguritas.h"
using namespace std;

LF crearLista() {
    LF lf = new ListaFiguritasStr;
    lf->cant = 0;
    lf->actual = NULL;
    lf->primero = NULL;

    return lf; 
};

bool esVacia(LF lf) {
    return (lf->cant == 0);
};

int primera(LF lf) {
    return lf->primero->idFig;
}

void agregarInicio(int id, LF lf) {
// PREC: la figurita con el id dado no debe existir en la lista.
    LFNStr* prim = lf->primero;
    if (prim == NULL) {
        prim = new LFNStr;
        prim->idFig = id;
        prim->sig = NULL;

        lf->primero = prim;
        lf->actual = prim;
    } else {
        LFNStr* current = prim;
        while(current != NULL) {
            if (current->idFig == id) {
                cerr << "La figurita con el id " << id << " ya se encuentra en la lista.";
                exit(1);
            }
            current = current->sig;
        }

        LFNStr* nPrim = new LFNStr;
        nPrim->idFig = id;
        nPrim->sig = prim;
        lf->primero = nPrim;
    }
    lf->cant++;
};

void agregarFinal(int id, LF lf) {
// PREC: la figurita con el id dado no debe existir en la lista.
    LFNStr* current = lf->primero;
    LFNStr* last = NULL;

    while (current != NULL) {
        if (current->idFig == id) {
            cerr << "La figurita con el id " << id << " ya se encuentra en la lista.";
            exit(1);
        }
        last = current;
        current = current->sig;
    }

    LFNStr* fig = new LFNStr;
    fig->idFig = id;
    fig->sig = NULL;

    if (last == NULL) {
        lf->primero = fig;
        lf->actual = fig;
    } else {
        last->sig = fig;
    }
    
    lf->cant++;
};

void quitarPrimera(LF lf) {
// PREC: la lista de figuritas no debe ser vacía.
    LFNStr* prim = lf->primero;
    if (prim == NULL) {
        cerr << "Debe existir al menos una figurita en la lista para poder quitar la primera.";
        exit(1);
    }

    lf->primero = prim->sig;
    if (lf->actual == prim) {
        lf->actual = lf->primero;
    }
    lf->cant--;
    delete prim;
};

int longitud(LF lf) {
    return lf->cant;
};

bool pertenece(int id, LF lf) {
    LFNStr* prim = lf->primero;

    while (prim != NULL && prim->idFig != id) {
        prim = prim->sig;
    }

    return prim != NULL;
};

void iniciarRecorrido(LF lf) {
    lf->actual = lf->primero;
};

int actual(LF lf) {
    return lf->actual->idFig;
};

void avanzar(LF lf) {
    if (lf->actual != NULL) {
        lf->actual = lf->actual->sig;
    }
};

bool terminoRecorrido(LF lf) {
    return lf->actual == NULL;
};
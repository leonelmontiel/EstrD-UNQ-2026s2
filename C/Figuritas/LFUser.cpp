#include <iostream>
#include "LFUser.h"

static void agregarUnicos(LF origen, LF destino) {
    bool cursorAlFinal = terminoRecorrido(origen);
    int idCursor = 0;
    if (!cursorAlFinal) {
        idCursor = actual(origen);
    }

    iniciarRecorrido(origen);
    while (!terminoRecorrido(origen)) {
        int id = actual(origen);
        if (!pertenece(id, destino)) {
            agregarInicio(id, destino);
        }
        avanzar(origen);
    }

    iniciarRecorrido(origen);
    if (cursorAlFinal) {
        while (!terminoRecorrido(origen)) {
            avanzar(origen);
        }
    } else {
        while (!terminoRecorrido(origen) && actual(origen) != idCursor) {
            avanzar(origen);
        }
    }

    iniciarRecorrido(destino);
}

LF combinar(LF lf1, LF lf2) {
    LF combinada = crearLista();
    agregarUnicos(lf1, combinada);
    agregarUnicos(lf2, combinada);
    return combinada;
};

int figuritasEnComun(LF lf1, LF lf2) {
    // si alguna de las lista es vacia, se retorna 0
    if (esVacia(lf1) || esVacia(lf2)) {
        return 0;
    }
    // sino, se obtiene el actual de lf1 para no perderlo
    int originalCurrent = actual(lf1);
    // se inicializa un contador
    int cant = 0;
    // se inicia el recorrido de lf1
    iniciarRecorrido(lf1);
    // mientras no terminó el recorrido de lf1 o contador < longitud de lf2 (para no seguir recorriendo cuando lf2 es igual que las coincidencias, ya que en cada lista no existen figuritas repetidas), entonces:
    while (!terminoRecorrido(lf1) && cant < longitud(lf2)) {
        // si el current iterado pertenece a lf2, se suma 1 al contador
        if (pertenece(actual(lf1), lf2)) {
            cant++;
        }
        // se avanza al siguiente nodo de current
        avanzar(lf1);
    }
    // se inicia nuevamente el recorrido de lf1
    iniciarRecorrido(lf1);
    // mientras no termino recorrido de lf1 y current != actual
    while (!terminoRecorrido(lf1) && originalCurrent != actual(lf1)) {
        // se avanza al siguiente nodo de current
        avanzar(lf1);
    }
    // se retorna el contador
    return cant;
};

bool estaIncluido(LF lf1, LF lf2) {
    // inicializar en verdadero variable include
    bool include = true;
    // si la longitud de lf1 es 0 entonces está incluída en lf2
    if (longitud(lf1) == 0) {
        return include;
    }
    // sino, guardar actual original de lf1
    int originalCurrent = actual(lf1);
    // iniciar recorrido de lf1
    iniciarRecorrido(lf1);
    // mientras no termino recorrido && incluido sea verdadero:
    while (!terminoRecorrido(lf1) && include) {
        // si actual no pertenece a lf2:
        if (!pertenece(actual(lf1), lf2)) {
            // actualizar a forma negativa el valor de include
            include = !include;
        }
        // avanzar a siguiente nodo actual
        avanzar(lf1);
    }
    // iniciar recorrido lf1
    iniciarRecorrido(lf1);
    // mientras no termino recorrido de lf1 y actual iterable != actual original
    while (!terminoRecorrido(lf1) && actual(lf1) != originalCurrent) {
        // avanzar al siguiente nodo actual
        avanzar(lf1);
    }
    // se retorna incluido
    return include;
};

// VERSIÓN EN DONDE NO IMPORTA QUE SE MODIFIQUE EL ACTUAL DE LA LISTA
/* bool estaIncluido(LF lf1, LF lf2) {
    bool termino = terminoRecorrido(lf1);
    if (longitud(lf1) == 0) {
        return termino;
    }
    iniciarRecorrido(lf1);
    while (!termino && pertenece(actual(lf1), lf2)) {
        avanzar(lf1);
        termino = terminoRecorrido(lf1);
    }
    iniciarRecorrido(lf1);
    return termino;
} */
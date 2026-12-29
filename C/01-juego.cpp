#include <iostream>
#include "01-juego.h"

struct Juego {
    std::string titulo;
    float precio;
    int cantidad;
};

Juego* crearJuego(std::string titulo, float precio, int cantidad) {
    Juego* j = new Juego;
    j->titulo = titulo;
    j->precio = precio;
    j->cantidad = cantidad;
    
    return j;
}

void actualizarJuego(Juego* j, float precio, int cantidad) {
    j->precio = precio;
    j->cantidad = cantidad;
}

bool mismoTitulo(Juego* j, std::string titulo) {
    return j->titulo == titulo;
}

void destruirJuego(Juego* j) {
    delete j;
}

#include "02-catalogo-estructura.h"
#include "01-juego.h"

typedef struct NodoJuego {
    Juego* juego;
} NodoJuego;

struct CatalogoSt {
    NodoJuego* nodos;   // arreglo dinámico de nodos
    int cantidad;       // juegos distintos registrados
    int capacidad;      // posiciones disponibles en el arreglo
};

static Juego* buscarJuego(Catalogo c, std::string titulo);
static void redimensionar(Catalogo c);

Catalogo crearCatalogo() {
    Catalogo c = new CatalogoSt;
    // El arreglo empieza con lugar para dos juegos.
    c->capacidad = 2;
    c->nodos = new NodoJuego[c->capacidad];
    c->cantidad = 0;
    return c;
}

void registrarJuego(Catalogo c,
                    std::string titulo,
                    float precio,
                    int cantidad) {
    if (buscarJuego(c, titulo) != nullptr) {
        return;
    }

    if (c->cantidad == c->capacidad) {
        redimensionar(c);
    }

    c->nodos[c->cantidad].juego = crearJuego(titulo, precio, cantidad);
    c->cantidad++;
}

bool existeJuego(Catalogo c, std::string titulo) {
    return buscarJuego(c, titulo) != nullptr;
}

void destruirCatalogo(Catalogo c) {
    // El catálogo creó estos juegos, así que también es responsable de destruirlos.
    for (int i = 0; i < c->cantidad; i++) {
        destruirJuego(c->nodos[i].juego);
    }

    delete[] c->nodos;
    delete c;
}

static Juego* buscarJuego(Catalogo c, std::string titulo) {
    int i = 0;
    while (i < c->cantidad
           && !mismoTitulo(c->nodos[i].juego, titulo)) {
        i++;
    }

    if (i < c->cantidad) {
        return c->nodos[i].juego;
    } else {
        return nullptr;
    }
}

static void redimensionar(Catalogo c) {
    int nuevaCapacidad = c->capacidad * 2;
    NodoJuego* nuevosNodos = new NodoJuego[nuevaCapacidad];

    for (int i = 0; i < c->cantidad; i++) {
        // Se copia el puntero: el Juego sigue siendo el mismo objeto en memoria.
        nuevosNodos[i] = c->nodos[i];
    }

    delete[] c->nodos;
    c->nodos = nuevosNodos;
    c->capacidad = nuevaCapacidad;
}
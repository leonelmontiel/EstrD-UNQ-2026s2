#ifndef CATALOGO_ESTRUCTURA_H
#define CATALOGO_ESTRUCTURA_H

#include <string>

struct CatalogoSt;
typedef struct CatalogoSt* Catalogo;

Catalogo crearCatalogo();

void registrarJuego(Catalogo c,
                    std::string titulo,
                    float precio,
                    int cantidad);

bool existeJuego(Catalogo c, std::string titulo);

void destruirCatalogo(Catalogo c);

#endif
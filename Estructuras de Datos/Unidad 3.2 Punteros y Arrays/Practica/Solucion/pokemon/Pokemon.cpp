#include "Pokemon.h"
#include <stdexcept>

struct PokeSt
{
    TipoDePokemon tipo;
    int vida;
};

Pokemon consPokemon(TipoDePokemon tipo)
{
    PokeSt *p = new PokeSt;
    p->tipo = tipo;
    p->vida = 100;

    return p;
}

TipoDePokemon tipoDePokemon(Pokemon p)
{
    return p->tipo;
}

int energia(Pokemon p)
{
    return p->vida;
}

// precond: energia es un numero positivo
void perderEnergia(int energia, Pokemon p)
{
    if (energia <= 0)
        throw runtime_error("La energia debe ser positiva");

    p->vida -= energia;
    if (p->vida < 0)
        p->vida = 0;
}

bool tipoSuperaA(TipoDePokemon t1, TipoDePokemon t2)
{
    return (t1 == "Agua" && t2 == "Fuego") ||
           (t1 == "Fuego" && t2 == "Planta") ||
           (t1 == "Planta" && t2 == "Agua");
}

bool superaA(Pokemon p1, Pokemon p2)
{
    return tipoSuperaA(p1->tipo, p2->tipo);
}
#include "Entrenador.h"

struct EntrenadorSt
{
    string nombre;
    Pokemon *pokemon;
    int cantPokemon;
};

Entrenador consEntrenador(string nombre, int cantidad, Pokemon *pokemon)
{
    EntrenadorSt *e = new EntrenadorSt;
    e->nombre = nombre;
    e->pokemon = pokemon;
    e->cantPokemon = cantidad;

    return e;
}

string nombreDeEntrenador(Entrenador e)
{
    return e->nombre;
}

int cantidadDePokemon(Entrenador e)
{
    return e->cantPokemon;
}

int cantidadDePokemonDe(TipoDePokemon tipo, Entrenador e)
{
    int count = 0;
    for (int i = 0; i < e->cantPokemon; i++)
    {
        if (tipoDePokemon(e->pokemon[i]) == tipo)
            count++;
    }

    return count;
}

// PRECOND: existen al menos i − 1 pokemon
Pokemon pokemonNro(int i, Entrenador e)
{
    return e->pokemon[i - 1];
}

bool leGanaATodos(Entrenador e1, Entrenador e2)
{

    for (int i = 0; i < e2->cantPokemon; i++)
    {
        bool algunoLeGana = false;
        for (int j = 0; j < e1->cantPokemon; j++)
        {
            if (superaA(e1->pokemon[j], e2->pokemon[i]))
            {
                algunoLeGana = true;
                break;
            }
        }

        if (!algunoLeGana)
            return false;
    }

    return true;
}
#include <iostream>
#include "Pokemon.h"
#include "Entrenador.h"

using namespace std;

void printPokemon(Pokemon p)
{
    cout << "[ Pokemon ] Tipo: " << tipoDePokemon(p)
         << " | Energia: " << energia(p) << "%" << endl;
}

void printEntrenador(Entrenador e)
{
    cout << "Entrenador: " << nombreDeEntrenador(e) << endl;
    cout << "Cantidad de Pokemon: " << cantidadDePokemon(e) << endl;

    for (int i = 1; i <= cantidadDePokemon(e); i++)
    {
        cout << "  #" << i << " -> ";
        printPokemon(pokemonNro(i, e));
    }
    cout << endl;
}

int main()
{
    cout << "=== PRUEBA DE SUPERA A ===" << endl
         << endl;

    // Crear algunos Pokémon
    Pokemon agua = consPokemon("Agua");
    Pokemon fuego = consPokemon("Fuego");
    Pokemon planta = consPokemon("Planta");

    // Mostrar sus datos
    printPokemon(agua);
    printPokemon(fuego);
    printPokemon(planta);
    cout << endl;

    // Probar superaA (comparaciones)
    cout << "Agua supera a Fuego?   " << (superaA(agua, fuego) ? "Si" : "No") << endl;
    cout << "Fuego supera a Planta? " << (superaA(fuego, planta) ? "Si" : "No") << endl;
    cout << "Planta supera a Agua?  " << (superaA(planta, agua) ? "Si" : "No") << endl;
    cout << "Fuego supera a Agua?   " << (superaA(fuego, agua) ? "Si" : "No") << endl;

    cout << endl
         << "=== PRUEBAS DE ENTRENADOR ===" << endl
         << endl;

    // Armar equipos para dos entrenadores
    Pokemon equipoAsh[3] = {agua, fuego, planta};
    Pokemon equipoBrock[2] = {fuego, planta};

    Entrenador ash = consEntrenador("Ash", 3, equipoAsh);
    Entrenador brock = consEntrenador("Brock", 2, equipoBrock);

    // Mostrar info de entrenadores
    printEntrenador(ash);
    printEntrenador(brock);

    // Probar cantidadDePokemonDe
    cout << "Ash tiene " << cantidadDePokemonDe("Agua", ash)
         << " pokemon de tipo Agua" << endl;
    cout << "Brock tiene " << cantidadDePokemonDe("Planta", brock)
         << " pokemon de tipo Planta" << endl;

    // Probar leGanaATodos
    cout << "Ash le gana a todos los de Brock? "
         << (leGanaATodos(ash, brock) ? "Si" : "No") << endl;

    cout << "Brock le gana a todos los de Ash? "
         << (leGanaATodos(brock, ash) ? "Si" : "No") << endl;

    cout << endl
         << "=== FIN DE PRUEBAS ===" << endl;

    return 0;
}
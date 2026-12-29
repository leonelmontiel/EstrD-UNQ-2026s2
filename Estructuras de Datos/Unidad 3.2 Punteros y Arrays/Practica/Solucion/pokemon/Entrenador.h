#include "Pokemon.h"

struct EntrenadorSt;

typedef EntrenadorSt *Entrenador;

Entrenador consEntrenador(string nombre, int cantidad, Pokemon *pokemon); // O(1)
string nombreDeEntrenador(Entrenador e);                                  // O(1)
int cantidadDePokemon(Entrenador e);                                      // O(1)
int cantidadDePokemonDe(TipoDePokemon tipo, Entrenador e);                // O(P) siendo P la cantidad de Pokemones del Entrenador
Pokemon pokemonNro(int i, Entrenador e);                                  // O(1)
bool leGanaATodos(Entrenador e1, Entrenador e2);                          // O(n * m) siendo n los Pokemones de e1 y m los Pokemones de e2
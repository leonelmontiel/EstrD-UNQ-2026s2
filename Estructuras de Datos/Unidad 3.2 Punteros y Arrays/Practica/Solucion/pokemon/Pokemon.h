#include <string>

using namespace std;

typedef string TipoDePokemon;

struct PokeSt;

typedef PokeSt *Pokemon;

Pokemon consPokemon(TipoDePokemon tipo);    // O(1)
TipoDePokemon tipoDePokemon(Pokemon p);     // O(1)
int energia(Pokemon p);                     // O(1)
void perderEnergia(int energia, Pokemon p); // O(1)
bool superaA(Pokemon p1, Pokemon p2);       // O(1)
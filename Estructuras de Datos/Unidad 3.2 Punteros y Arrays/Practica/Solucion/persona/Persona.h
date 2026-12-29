#include <string>

using namespace std;

struct PersonaSt;

typedef PersonaSt *Persona;

Persona consPersona(string nombre, int edad);  // O(1)
string nombre(Persona p);                      // O(1)
int edad(Persona p);                           // O(1)
void crecer(Persona p);                        // O(1)
void cambioDeNombre(string nombre, Persona p); // O(1)
bool esMayorQueLaOtra(Persona p1, Persona p2); // O(1)
Persona laQueEsMayor(Persona p1, Persona p2);  // O(1)
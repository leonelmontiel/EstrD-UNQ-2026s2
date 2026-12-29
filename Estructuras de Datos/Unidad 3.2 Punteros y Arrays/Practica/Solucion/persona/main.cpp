#include <iostream>
#include "Persona.h"

void showPersona(Persona p)
{
    cout << "Nombre: " << nombre(p) << endl;
    cout << "Edad: " << edad(p) << endl;
}

int main()
{
    Persona juan = consPersona("Juan", 22);
    Persona laura = consPersona("Laura", 25);
    showPersona(juan);
    cout << endl;
    showPersona(laura);
    crecer(juan);
    cout << endl;
    showPersona(juan);
    cout << endl
         << "Laura es mayor que Juan? ";
    cout << boolalpha << esMayorQueLaOtra(laura, juan);
    cout << endl
         << endl;
    cout << "La que es mayor: " << endl;
    showPersona(laQueEsMayor(laura, juan));

    return 0;
}
#include <iostream>
#include "Set.h"
#include "../linkedList/LinkedList.h"

using namespace std;

int main()
{
    // Creamos un conjunto vacío
    Set set = emptyS();

    // Agregamos algunos elementos al conjunto
    AddS(1, set); // va a quedar primero
    AddS(2, set);
    AddS(3, set);

    // Verificamos si el conjunto está vacío
    cout << "El conjunto esta vacio? " << (isEmptyS(set) ? "Si" : "No") << endl;

    // Agregamos un elemento repetido
    AddS(2, set); // no deberia cambiar nada

    // Verificamos la pertenencia de algunos elementos
    cout << "El conjunto contiene el elemento 2? " << (belongsS(2, set) ? "Si" : "No") << endl;
    cout << "El conjunto contiene el elemento 4? " << (belongsS(4, set) ? "Si" : "No") << endl;

    // Mostramos la cantidad de elementos en el conjunto
    cout << "Cantidad de elementos en el conjunto (deberia ser 3): " << sizeS(set) << endl;

    // --- Probamos RemoveS ---

    cout << "\nProbando RemoveS...\n";

    // 1) Eliminar un elemento del medio (por ejemplo 2)
    RemoveS(2, set);
    cout << "Luego de RemoveS(2), contiene 2? " << (belongsS(2, set) ? "Si" : "No") << endl;
    cout << "Cantidad (deberia ser 2): " << sizeS(set) << endl;

    // 2) Eliminar el primero (depende cómo quedaron, pero seguro 1 o 3 está primero)
    // Para estar seguros, eliminamos 1 y vemos qué pasa
    RemoveS(1, set);
    cout << "Luego de RemoveS(1), contiene 1? " << (belongsS(1, set) ? "Si" : "No") << endl;
    cout << "Cantidad (deberia ser 1): " << sizeS(set) << endl;

    // 3) Eliminar el último que queda
    RemoveS(3, set);
    cout << "Luego de RemoveS(3), conjunto vacio? " << (isEmptyS(set) ? "Si" : "No") << endl;
    cout << "Cantidad (deberia ser 0): " << sizeS(set) << endl;

    // 4) Probar borrar algo que no está (no deberia romper ni cambiar nada)
    RemoveS(99, set);
    cout << "Luego de RemoveS(99) en conjunto vacio, sigue vacio? " << (isEmptyS(set) ? "Si" : "No") << endl;
    cout << "Cantidad (deberia seguir siendo 0): " << sizeS(set) << endl;

    // Volvemos a agregar algunos elementos para probar setToList
    AddS(10, set);
    AddS(20, set);
    AddS(30, set);

    // Creamos una lista con los elementos del conjunto
    LinkedList list = setToList(set);

    // Mostramos los elementos de la lista
    ListIterator iter = getIterator(list);
    cout << "\nElementos del conjunto (via lista): ";
    while (!atEnd(iter))
    {
        cout << current(iter) << " ";
        Next(iter);
    }
    cout << endl;

    // Liberamos la memoria ocupada por el conjunto y la lista
    DestroyS(set);
    DestroyL(list);

    // Extra: probar RemoveS sobre un conjunto ya destruido NO se debe hacer.
    // Si queres probar RemoveS sobre conjunto vacio:
    /*
    Set s2 = emptyS();
    RemoveS(1, s2);
    DestroyS(s2);
    */

    return 0;
}
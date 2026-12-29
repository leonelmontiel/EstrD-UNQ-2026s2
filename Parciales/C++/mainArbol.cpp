#include <iostream>
#include "Arbol.h"
using namespace std;

int main () {
    Arbol a = new NodoArbol{{0, 4}, nullptr, nullptr};
    Arbol a1 = new NodoArbol{{2, 1}, a, nullptr};
    Arbol a2 = new NodoArbol{{4, 8}, a1, a};
    Celda* c = &a2->celda;
    Camino cm = new NodoDir{DER, nullptr};
    cout << "Existe camino?: " << existeCamino(cm, a2) << endl;
    cout << "Cantidad Rojas celda actual: " << cantRojas(a2->celda) << endl;
    cout << "Cantidad Rojas en camino: " << rojasEnCamino(cm, a2) << endl;
    cout << "Celda con más rojas: " << celdaConMasRojas(a2)->rojas << endl;
};
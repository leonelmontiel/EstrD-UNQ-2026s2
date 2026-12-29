#include <iostream>
using namespace std;
#include "ColaReproduccion.h"

int main() {
    ColaReproduccion q = nuevaCola();
    //cout << esColaVacia(q) << endl;
    //cout << actual(q) << endl;
    encolar(q, "Scar Tissue - Red Hot Chili Peppers");
/*     cout << "Primero: " << q->primero->c << endl;
    cout << "Actual: " << actual(q) << endl;
    cout << "Ultimo: " << q->ultimo->c << endl; */
    encolar(q, "La Pollera Colorada - Los Charros");
    //cout << esColaVacia(q) << endl;
/*     cout << "Primero: " << q->primero->c << endl;
    cout << "Segundo: " << q->primero->next->c << endl;
    cout << "Ultimo: " << q->ultimo->c << endl;
    cout << "Anteultimo: " << q->ultimo->prev->c << endl; */
    encolar(q, "Nuvole Bianche - Ludovico Einaudi");
    /* cout << "Primero: " << q->primero->c << endl;
    cout << "Segundo: " << q->primero->next->c << endl;
    cout << "Tercero: " << q->primero->next->next->c << endl;
    cout << "Ultimo: " << q->ultimo->c << endl;
    cout << "Anteultimo: " << q->ultimo->prev->c << endl;
    cout << "Actual: " << actual(q) << endl;
    avanzar(q);
    cout << "Actual luego de avanzar: " << actual(q) << endl;
    retroceder(q);
    cout << "Actual luego de retroceder: " << actual(q) << endl;
    retroceder(q);
    cout << "Actual luego de retroceder: " << actual(q) << endl;
    encolar(q, "La Pollera Colorada - Los Charros"); */
    cout << "Desde " << actual(q) << ". Quedan por reproducir: " << restantes(q) << endl;
    marcar(0, q);
    cout << "Marca 0: " << q->marcas[0]->c << endl;
    avanzar(q);
    marcar(4, q);
    cout << "Marca 4: " << q->marcas[4]->c << endl;
    avanzar(q);
    marcar(0, q);
    cout << "Marca 0: " << q->marcas[0]->c << endl;
    irAMarca(4, q);
    cout << "Actual luego de ir a la marca 4: " << actual(q) << endl;
    irAMarca(7, q);
};
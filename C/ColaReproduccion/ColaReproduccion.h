#include <iostream>
using namespace std;
#define MAXMARCAS 8

/* INVARIANTES DE REPRESENTACIÓN:
siendo q una ColaReproduccion:
    - q no es NULL
    - q->primero == NULL <=> q->ultimo == NULL
    - q->primero == NULL <=> q->actual == NULL
siendo n un nodo:
    - n->next->prev == n (si n->next != NULL)
si hay elementos, y siendo c el nombre de una canción:
    - q->ultimo->next == NULL
    - q->primero->prev == NULL
    - si se parte de q->primero y se aplica next, eventualmente se llega a NULL.
    - si se parte de q->primero y se aplica next hasta que se llega a un nodo cuyo siguiente es NULL, entonces ese es el último. Y además, se pasó por todos los nodos de q.
    - todas las marcas también son accesibles desde q->primero aplicando next.
    - todas las marcas que no son NULL están en la cola.
    - q->actual también.
    - no hay dos nodos con la misma c.
 */

struct NodoStr {
    string c;
    NodoStr* prev;
    NodoStr* next;
};
typedef NodoStr* Nodo;

struct ColaStr {
    Nodo primero;
    Nodo actual;
    Nodo ultimo;
    Nodo marcas[MAXMARCAS]; //cada lugar guarda un Nodo (si está vacío es NULL);
};
typedef ColaStr* ColaReproduccion;

ColaReproduccion nuevaCola(); //O(1)
bool esColaVacia(ColaReproduccion q); //O(1)
void encolar(ColaReproduccion q, string c); //O(N)
void avanzar(ColaReproduccion q); //O(1)
void retroceder(ColaReproduccion q); //O(1)
string actual(ColaReproduccion q); //O(1)
int restantes(ColaReproduccion q); //O(R)
void marcar(int k, ColaReproduccion q); //O(1)
void irAMarca(int k, ColaReproduccion q); //O(1)
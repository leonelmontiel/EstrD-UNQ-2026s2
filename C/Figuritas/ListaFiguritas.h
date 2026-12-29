#include <iostream>

/* INVARIANTES DE REPRESENTACIÓN:
siendo lf una ListaFiguritasStr:
- lf->cant >= 0
    - si lf->cant == 0, entonces actual y primero son NULL.
    - si lf-cant >= 1, entonces actual y primero no son NULL.
- lf->cant coincide con la cantidad total de fig que existen en la lista.
- lf->actual puede ser NULL cuando el recorrido terminó.
siendo fig un LFNStr:
- fig->idFig es único, irrepetible.
- salvo el último, todo fig tiene otro fig como siguente.
- solo un fig->sig es NULL, no existe más de un fig con ese valor.
- la fig que tiene NULL en fig->sig es la última de la lista.
 */

struct LFNStr {
    //NODO
    int idFig;
    LFNStr* sig;
};

// LinkedList
struct ListaFiguritasStr {
    int cant;
    LFNStr* actual;
    LFNStr* primero;
};
typedef ListaFiguritasStr* LF;

LF crearLista();
bool esVacia(LF lf);
int primera(LF lf);
void agregarInicio(int id, LF lf);// *
void agregarFinal(int id, LF lf);// * 
void quitarPrimera(LF lf);// *
int longitud(LF lf);
bool pertenece(int id, LF lf);
void iniciarRecorrido(LF lf);
int actual(LF lf);
void avanzar(LF lf);
bool terminoRecorrido(LF lf);
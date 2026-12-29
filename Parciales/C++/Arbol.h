#include <iostream>

struct Celda {
    int verdes;
    int rojas;
};

struct NodoArbol {
    Celda celda;
    NodoArbol* izq;
    NodoArbol* der;
};
typedef NodoArbol* Arbol;

enum Direccion { IZQ, DER };

struct NodoDir {
    Direccion dir;
    NodoDir* sig;
};
typedef NodoDir* Camino;

// Un arbol representa celdas de un tablero de Gobstones. Cada celda almacena la cantidad de bolitas verdes y rojas. Desde la raiz se puede llegar a otras celdas siguiendo direcciones izquierda o derecha.

int cantRojas(Celda c); // devuelve la cantidad de bolitas rojas.
void vaciar(Celda* c); // deja la celda sin bolitas de ninguno de los dos colores. Se garantiza que c no es nullptr.
bool existeCamino(Camino camino, Arbol a); // devuelve true si el camino termina en un nodo existente. El camino vacio existe si y solo si el arbol no esta vacio. Debe funcionar tambien con caminos invalidos.
int rojasEnCamino(Camino camino, Arbol a); // devuelve la cantidad de bolitas rojas de la celda al final del camino. Recibe caminos validos.
void vaciarCeldaEn(Camino camino, Arbol a); // vacia la celda al final del camino, sin modificar la estructura del arbol. Recibe caminos validos.
Celda* celdaConMasRojas(Arbol a); // Debe devolver un puntero a la celda del arbol con mayor cantidad de bolitas rojas. No debe crear una copia de la celda ni modificar el arbol. Se garantiza que a no es vacio. En caso de empate, respetar el orden raiz-izquierda-derecha indicado arriba.

struct ResultadoCamino {
    int longitud;
    Camino camino;
};

Camino caminoMasLargo(Arbol a); // devuelve una lista nueva con las direcciones desde la raiz hasta una hoja mas lejana. Para un arbol vacio o un arbol cuya raiz es una hoja, devuelve un camino vacio.
ResultadoCamino caminoMasLargoAux(Arbol a); // calcula en una sola recorrida la longitud del camino y el camino mismo. La longitud se mide en cantidad de direcciones: una hoja tiene longitud 0; para un subarbol vacio se puede usar longitud -1.

/* La lista devuelta por caminoMasLargo es propiedad de quien llama a la funcion. Indicar como se libera correctamente. La implementacion debe evitar dejar listas auxiliares sin liberar al descartar el camino mas corto. */
void vaciarCeldas(Camino caminos[], int cantidad, Arbol a); // vacia la celda al final de cada camino del arreglo. Se garantiza que todos los caminos son validos. No modifica ni libera las listas de caminos.
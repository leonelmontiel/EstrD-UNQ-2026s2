#include <iostream>
#include "Arbol.h"
using namespace std;

/* El primer nodo de un Camino indica la primera direccion a seguir desde la raiz.

Salvo que se indique lo contrario, los caminos recibidos por las funciones existen en el arbol.
No se permite usar contenedores de la biblioteca estandar (vector, list, etc.). Se deben usar las estructuras dadas, punteros y memoria dinamica.
En las funciones que eligen entre celdas con la misma cantidad de rojas, se debe elegir la primera encontrada en recorrido raiz-izquierda-derecha. Para el camino mas largo, en caso de empate entre subarboles, se debe elegir el izquierdo.

INVARIANTES DE REPRESENTACIÓN:
Siendo c una Celda, a un Arbol y cm un Camino:
- Las cantidades de bolitas de c son mayores o iguales a cero. - Un a vacio y un cm vacio se representan con nullptr
- el último nodo del cm tiene cm->sig == nullptr
*/

int cantRojas(Celda c) {
// devuelve la cantidad de bolitas rojas.
    return c.rojas;
};

void vaciar(Celda* c) {
// deja la celda sin bolitas de ninguno de los dos colores. Se garantiza que c no es nullptr.
    c->verdes = 0;
    c->rojas = 0;
};

bool existeCamino(Camino camino, Arbol a) {
// devuelve true si el camino termina en un nodo existente. El camino vacio existe si y solo si el arbol no esta vacio. Debe funcionar tambien con caminos invalidos.
    // si a es vacío arrojar error
    if (a == nullptr) {
        return false;
    }
    // obtener pos de a como punto de partida
    Arbol pos = a;
    // obtener dir inicial del camino
    Camino dir = camino;
    // mientras camino no sea null
    while (dir != nullptr) {
        // si dir es Izq
        if (dir->dir == IZQ) {
            // pos = pos->izq
            pos = pos->izq;
        } else {
            // pos = pos->der
            pos = pos->der;
        }
        // si la posición del árbol es null retorna false
        if (pos == nullptr) {
            return false; 
        }
        // dir ahora es el siguiente de dir
        dir = dir->sig;
    }
    // retorna la pregunta de si dir es null para saber que llegó hasta el final en un a válido
    return true;
};
/* Siendo n la cantidad de direcciones del camino:
- Costo operacional: se reccorre como máximo las n direcciones del camino. Por eso su costo es O(n).
- Costo stack: se usa una cantidad fija de variables y se itera sobre esas variables en el mismo frame. Su costo es O(1).
- Costo heap: No se reserva espacio de memoria. Su costo es O(1). */

int rojasEnCamino(Camino camino, Arbol a) {
// devuelve la cantidad de bolitas rojas de la celda al final del camino. Recibe caminos validos.
    // si es un a vacío retorna error
    if (a == nullptr) {
        cerr << "El árbol no puede estar vacío";
        exit(1);
    }
    // se copia el camino y la posición actual de a para iterar
    Camino cam = camino;
    Arbol arb = a;
    // mientras el camino no sea vacío
    while (cam != nullptr) {
        // si dir es izq
        if (cam->dir == IZQ) {
            //chequear que la subrama izquierda de a no sea vacía
            if (arb->izq == nullptr) {
                cerr << "La subrama izquierda está vacía";
                exit(1);
            }
            // avanzar por la subrama izquierda
            arb = arb->izq;
        } else {
            // chequear que la subrama derecha de a no sea vacía
            if (arb->der == nullptr) {
                cerr << "La subrama derecha está vacía";
                exit(1);
            }
            // avanzar por la subrama derecha  
            arb = arb->der;     
        }
        // avanzar en el camino
        cam = cam->sig;
    }
    // en este punto el camino está vacío, entonces retorna las bolitas rojas de la celda actual de a
    return arb->celda.rojas;
};
/* Siendo n la cantidad de direcciones del camino:"
- Costo operacional: se itera por las n direcciones del camino y avanzando por la altura del árbol, cuando se llegue al final del camino se retorna la cantidad de bolitas rojas, sino error. Esto demanda un costo O(n) al recorrer todo el camino.
- Costo stack: hay una cantidad fijas de variables locales y se itera en el mismo frame. Su costo es O(1).
- Costo heap: no se reserva nuevo espacio de memoria. Su costo es O(1). */

void vaciarCeldaEn(Camino camino, Arbol a) {
// vacia la celda al final del camino, sin modificar la estructura del arbol. Recibe caminos validos.
    // retornar error si es un árbol vacío
    if (a == nullptr) {
        cerr << "El árbol está vacío.";
        exit(1);
    }
    // obtener una copia del camino y una del árbol
    Camino cam = camino;
    Arbol arb = a;
    // mientras el camino no sea vacío
    while (cam != nullptr) {
        // si la dir actual es izquierda
        if (cam->dir == IZQ) {
            // si la subrama izquierda es vacía, lanza error
            if (arb->izq == nullptr) {
                cerr << "La subrama izquierda está vacía.";
                exit(1);
            }
            // avanzar hacia la rama izquierda
            arb = arb->izq;
        } else { // sino
            // si la subrama derecha es vacía, lanza error
            if (arb->der == nullptr) {
                cerr << "La subrama derecha está vacía";
                exit(1);
            }
            // avanzar hacia la rama derecha
            arb = arb->der;
        }
        // la dirección actual ahora es la siguiente
        cam = cam->sig;
    }
    // la celda actual del árbol se vacía
    vaciar(&arb->celda);
};
/* Siendo n la cantidad de direcciones del camino:
- Costo operacional: se recorren la n direcciones del camino hasta llegar al final y así poder vaciar esa celda. Como se itera por cada una de la direcciones, su costo es O(n).
- Costo stack: se usa una cantidad de variables fijas y se itera en el mismo frame. Se llama a la función auxiliar vaciar, que agrega un frame de tamaño constante. Su costo es O(1).
- Costo heap: no se reserva nuevo espacio de memoria, su costo es O(1). */

Celda* celdaConMasRojas(Arbol a) {
// Debe devolver un puntero a la celda del arbol con mayor cantidad de bolitas rojas. No debe crear una copia de la celda ni modificar el arbol. Se garantiza que a no es vacio. En caso de empate, respetar el orden raiz-izquierda-derecha indicado arriba.
    // retornar null si el árbol está vacío
    if (a == nullptr) {
        return nullptr;
    }
    // guardar el puntero de la celda actual
    Celda* c = &a->celda;
    // retornar el puntero de la celda que tenga más rojas entre la actual, la subrama izquierda y la subrama derecha
    Celda* cIzq = celdaConMasRojas(a->izq);
    Celda* cDer = celdaConMasRojas(a->der);
    if (cIzq != nullptr && cantRojas(*cIzq) > cantRojas(*c)) {
        c = cIzq;
    } 
    if (cDer != nullptr && cantRojas(*cDer) > cantRojas(*c)) {
        c = cDer; 
    }
    return c;
};
/* Siendo n el tamaño del árbol y h la altura:
- Costo operacional: se recorre recursivamente todo el árbol para obtener el puntero a la celda con más bolitas rojas. Esto tiene un costo (n).
- Costo stack: debido a la recursión, se genera un frame por cada nivel del árbol, por eso su costo es O(h).
- Costo heap: no se reserva nuevo espacio de memoria. */

static void liberarCamino(Camino camino) {
    while (camino != nullptr) {
        Camino siguiente = camino->sig;
        delete camino;
        camino = siguiente;
    }
}
/* Siendo n la cantidad de direcciones del camino:
- Costo operacional: se recorren las n direcciones para dejar el camino vacío. Esto tiene un costo O(n).
- Costo stack: se usan una cantidad fija de variables en la iteración. Su costo es O(1).
- Costo heap: no se reserva nuevo espacio de memoria, sino más bien se libera. Esto cuesta O(1). */

ResultadoCamino caminoMasLargoAux(Arbol a) {
// calcula en una sola recorrida la longitud del camino y el camino mismo. La longitud se mide en cantidad de direcciones: una hoja tiene longitud 0; para un subarbol vacio se puede usar longitud -1.
    // retornar resultado de camino con longitud -1 y sin camino, si a es null
    if (a == nullptr) {
        return {-1, nullptr};
    }
    // si el tamaño del camino izquierdo es mayor que el del camino derecho
    ResultadoCamino camI = caminoMasLargoAux(a->izq);
    ResultadoCamino camD = caminoMasLargoAux(a->der);
    // si las longitudes de cada rama es -1, entonces retornar un resultado de camino vacío
    if (camI.longitud == -1 && camD.longitud == -1) {
        return {0, nullptr};
    }
    // si la longitud del camino más largo es el izquierdo
    if (camI.longitud >= camD.longitud) {
        // liberar el camino derecho
        liberarCamino(camD.camino);
        // retornar el resultado de camino izquierdo + direccion izquierda como actual y longitud + 1 
        return {camI.longitud + 1, new NodoDir{IZQ, camI.camino}};
    } else {
        // sino, liberar el camino izquierdo
        liberarCamino(camI.camino);
        // retornar el resultado de camino izquierdo + direccion izquierda como actual y longitud + 1 
        return {camD.longitud + 1, new NodoDir{DER, camD.camino}};
    }
};
/* Siendo n la cantidad de nodos del árbol:
- Costo operacional: Se realiza recursión sobre las subramas visitando lo n nodos, liberando el camino corto en cada paso y retornando la más larga entre ellas además de su longitud. Entonces el costo es O(n) + O(n) => O(n).
- Costo stack: como se realiza recursión, se generan dos frames fijos constantes en cada nivel del árbol. Entonces esto cuesta (h).
- Costo heap: se reservan n nodos de dirección en cada paso. Entonces su costo es O(n). */

Camino caminoMasLargo(Arbol a) {
// devuelve una lista nueva con las direcciones desde la raiz hasta una hoja mas lejana. Para un arbol vacio o un arbol cuya raiz es una hoja, devuelve un camino vacio.
    // retornar el camino del resultado de camino más largo
    return caminoMasLargoAux(a).camino;
};
/* Siendo n la cantidad de nodos del árbol:
- Costo operacional: se delega la operación a la subtarea, accediendo al camino para retornarlo. Esto cuesta O(n).
- Costo stack: se delega a la operación auxiliar que cuesta O(h).
- Costo heap: se delega el costo de la operación auxiliar. Cuesta O(n). */

void vaciarCeldas(Camino caminos[], int cantidad, Arbol a) {
// vacia la celda al final de cada camino del arreglo. Se garantiza que todos los caminos son validos. No modifica ni libera las listas de caminos.
     // iterar por cada camino del array
     for (int i = 0; i < cantidad; i++) {
         // obtener el camino del array según el índice
        Camino camino = caminos[i];
        // llamar a la función vaciarCeldaEn pasándole el camino y el árbol
        vaciarCeldaEn(camino, a);
     }
};
/* Siendo N la cantidad de caminos del array y n la cantidad de direcciones de cada camino:
- vaciarCeldaEn -> O(n)/O(1)/O(1)
- Costo operacional: se recorre cada camino del array para ir vaciando la celda al final de cada uno en el árbol. Su costo es O(n) * N => O(n*N).
- Costo stack: por cada iteración se llama a la función que vacía la celda, la cual termina antes de procesar el siguiente camino, por eso su costo es O(1).
- Costo heap: no se reserva nuevo espacio de memoria. Su costo es O(1). */
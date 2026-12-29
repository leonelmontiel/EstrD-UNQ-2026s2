#include <iostream>
#include "Ronda.h"

struct RondaNode {
    int value;
    RondaNode * next;
    RondaNode * prev;
};

struct RondaStr {
    RondaNode * current;
};

/* La representación es similar a las listas encadenadas pero con doble encadenamiento.
Cada nodo conoce a su anterior y a su siguiente.

Se proveen implementadas algunas funciones para comprender la representación: */

Ronda mkRonda(){
    RondaStr* ronda = new RondaStr;
    ronda -> current = NULL;
    return ronda;
};
/* Siendo r una ronda:
- costo operacional: solo se instancia y retorna una ronda con current en NULL. Esto cuesta O(1).
- costo stack: se usan una cantidad fija de variables locales y parámetros, por eso cuesta O(1).
- costo heap: reserva memoria para una sola estructura RondaStr en la heap, cuesta O(1). */

int current(Ronda ronda){
    return ronda -> current -> value;
};
/* Siendo r una ronda:
- costo operacional: solo retorna un campo de un nodo apuntado, su costo es O(1).
- costo stack: no se usan variables locales, solo recibe un parámetro y se obtiene un valor de la estructura, cuesta O(1).
- costo heap: no se reserva memoria dinámica, cuesta O(1). */

void move(int pos, Ronda ronda){
    if(ronda -> current == NULL) { return; }
    if(pos > 0) {
        for(int i=0; i<pos; i++){
            ronda -> current = ronda -> current -> next;
        }
    } else {
        for(int i=0; i>pos; i--){
            ronda -> current = ronda -> current -> prev;
        }
    }
};
/* Siendo r una ronda y n cantidad de posiciones:
- costo operacional: se reasigna un campo de r n veces. Esto cuesta O(n).
- costo stack: se utilizan parámetros y solo se modifica un espacio fijo de la estructura, no se crean nuevas variables locales. Su costo es O(1).
- costo heap: no se reserva memoria dinámica, cuesta O(1).  */

/* EJERCICIOS:
Importante: En todos los ejercicios se evalúa el uso eficiente de recursos así como el
análisis y justificación de costos.
1 - Escribir las invariantes de representación para poder mantener la coherencia del TAD en
la representación

Siendo r una Ronda y n un RondaNode:
- para todo n, tanto n->prev como n->next, no puede ser NULL.
- para todo n, n->prev y n->next tienen a un RondaNode asociado.
- si n->next == un RondaNode m, n->prev no puede ser n.
- si n->prev == un RondaNode m, n->next no puede ser n.
- para una r nueva, current es NULL.
- A partir de cualquier nodo se puede llegar al mismo nodo recorriendo sucesivos next o sucesivos prev.
*/

// 2 - Implementar las operaciones insert, remove y length del TAD ronda
void insert(int value, Ronda ronda) {
// que inserta un elemento como el nuevo elemento actual de la ronda dada. Si la ronda ya tiene elementos, el anterior valor actual se mueve a la posición previa.
    RondaNode* elem = new RondaNode;
    elem->value = value;
    if (ronda->current == NULL) {
        elem->prev = elem;
        elem->next = elem;
    } else {
        // obtener el current y su next
        RondaNode* current = ronda->current;
        RondaNode* next = current->next;
        // el prev del nuevo elem ahora es el viejo current
        elem->prev = current;
        // el next del nuevo elem ahora es el next del viejo current
        elem->next = next;
        // vincular el next de current al nuevo elem
        current->next = elem;
        // vincular el prev del siguiente del nuevo elem a elem
        next->prev = elem;
    }
    // current ahora es elem
    ronda->current = elem;
};
/* Siendo r una ronda:
- costo operacional: se agrega un nodo a la ronda actualizando el current y los enlaces vinculados a él. Esto cuesta O(1).
- costo stack: se utilizan los parámetros dados y se hace uso de variables locales, pero solo se modifican espacios fijos de la estructura. Esto cuesta O(1).
- costo heap: se agrega un espacio en la heap para crear un nuevo nodo, así que esto cuesta O(1).
 */

void remove(Ronda ronda) {
// que, suponiendo de que la lista no está vacía, remueve el elemento actual, moviendo el valor anterior a la posición actual. Si la lista está vacía, no hace nada.
    RondaNode* current = ronda->current;
    if (current != NULL) {
        RondaNode* prev = current->prev;
        RondaNode* next = current->next;
        if (prev == current && next == current) {
            ronda->current = NULL;
        } else {
            next->prev = prev;
            ronda->current = prev;
            ronda->current->next = next;
        }
        delete current; 
    }
};
/* Siendo r una ronda:
- costo operacional: se borra el elemento current de r y de la memoria, se reasigna el previo como nuevo current. Su costo es O(1).
- costo stack: se usa un parámetro y una cantidad fija de variables locales, no se llaman a nuevas funciones, su costo es O(1).
- costo heap: libera un nodo y no reserva memoria nueva. Esto es O(1).
 */

int length(Ronda ronda) {
// que indica la cantidad de elementos en la ronda.
// AYUDA: utilizar el elemento actual para detectar cuándo terminar.
    RondaNode* current = ronda->current;
    if (current == NULL) {
        return 0;
    } else {
        RondaNode* i = current->next;
        int size = 1;
        while (i != current) {
            i = i->next;
            size++;
        }
        return size;
    }
};
/* Siendo r una ronda:
- costo operacional: itera los nodos enlazados desde current hasta llegar nuevamente a current, retorna la cantidad obtenida de pasos. Su costo es O(n) siendo n esa cantidad de nodos enlazados.
- costo stack: no se llaman a funciones, pero sí se itera sobre una cantidad fija de variables locales. Todo ocurre en el mismo frame. Su costo es O(1). 
- costo heap: No se reserva nuevo espacio de memoria, su costo es O(1). */
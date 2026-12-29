#include <iostream>
using namespace std;

struct NodoL
{
    int elem;
    NodoL* siguiente;
};

struct LinkedListSt
{
    int cantidad;
    NodoL* primero;
    NodoL* ultimo;
};
typedef LinkedListSt* LinkedList;

/* INVARIANTES DE REPRESENTACIÓN:
Siendo n un NodoL* y l una LinkedListSt*:
- si l está vacía:
    - l->cantidad == 0,
    - l->primero == NULL y
    - l->ultimo == NULL.
- si l no está vacía:
    - l->cantidad > 0,
    - l->primero != NULL,
    - l->ultimo != NULL,
    - l->ultimo->siguiente == NULL,
    - partiendo de l->primero, si se aplica n->siguiente (l->cantidad - 1) de veces se llega a l->ultimo y
    - partiendo de l->primero, si se aplica n->siguiente l->cantidad de veces se llega a NULL.
    - si l->cantidad == 1:
        - n->siguiente == NULL y
        - l->primero y l->ultimo son el mismo n.
    - si l->cantidad > 1:
        - l->primero->siguiente == otro nodo m.
 */

int* ascendente(int* a, int i) {
/* Dada una lista de números y su tamaño, devuelve un array
con los elementos que sean mayores a todos los anteriores del tamaño exacto al
esperado. */
    if (i == 0) {
        return new int[0];
    }

    int cantidad = 1;
    int maximo = a[0];

    for (int j = 1; j < i; j++) {
        if (a[j] > maximo) {
            cantidad++;
            maximo = a[j];
        }
    }

    int* arr = new int[cantidad];
    arr[0] = a[0];

    maximo = a[0];
    int posicion = 1;

    for (int j = 1; j < i; j++) {
        if (a[j] > maximo) {
            arr[posicion] = a[j];
            posicion++;
            maximo = a[j];
        }
    }

    return arr;
};

// Como implementador del tad LinkedList implementar la función
// 1- ESCRIBIR LOS INVARIANTES ANTES DE RESOLVER LAS FUNCIONES *
// 2- REPRESENTAR GRAFICAMENTE COMO FUNCIONA LA FUNCIÓN
// 3- ESCRIBIR LOS PASOS DE LA IMPLEMENTACIÓN EN LA FUNCIÓN
// 4- ESCRIBIR EL CÓDIGO DE CADA PASO

/* 
    --elem --siguiente
NodoL* n = {1, m}, m = {2, p} p = {3, NULL}
    --cantidad --primero --ultimo 
LinkedList l = {3, n, p} [n->m->p->NULL]
*/
int* toArray(LinkedList l) {
    // crea un array con los elementos de la linkedList
    // obtener cantidad de l
    int size = l->cantidad;
    // si l está vacía, retorna un array vacío
    if (size == 0) {
        return new int[0];
    }
    // instanciar contador en 0
    int i = 0;
    // obtener el primer nodo de l como current
    NodoL* current = l->primero;
    // crear array con tamaño de l'
    int* arr = new int[size];
    // mientras contador es menor que cantidad de l
    while (i < size) {
        // agregar elem de current al array
        arr[i] = current->elem;
        // current pasa a ser su siguiente
        current = current->siguiente;
        // se incrementa en 1 el contador
        i++;
    }
    // se retorna el array
    return arr;
};

/* 
    --elem --siguiente
NodoL* n = {1, m}, m = {2, o}, o = {3, p} p = {4, NULL}
    --cantidad --primero --ultimo 
LinkedList l = {4, n, p} [n->m->o->p->NULL]
reverse(l) => {4, p, n} [NULL<-n<-m<-o<-p]

prev=N
curr=n
1* next=m / curr->sig=N / prev=n->N / curr=m
2* next=o / curr->sig=n->N / prev=m->n->N / curr=o
3* next=p / curr->sig=m->n->N / prev=o->m->n->N / curr=p
4* next=N / curr->sig=o->m->n->N / prev=p->o->m->n->N / curr=N
*/
void reverse(LinkedList l) {
    // Modifica la linkedlist original, no crea un nuevo espacio en la heap
    // obtener cantidad de l
    int size = l->cantidad;
    // si cantidad > 1 entonces
    if (size > 1) {
        // instanciar el previo en NULL
        NodoL* prev = NULL;
        // instanciar el current como el primero
        NodoL* current = l->primero;
        int i = 0;
        // por cada nodo
        while(i < size && current != NULL) {
            // next de current
            NodoL* next = current->siguiente;
            // current->sig = prev
            current->siguiente = prev;
            // prev = current
            prev = current;
            // current = next
            current = next;
            i++;
        }
        l->ultimo = l->primero;
        l->primero = prev;
    }
};

/* 
int arr[3] = [0, 1, 2]
NodoL* a={0, b} / b={1, c} / c={2, N}
from(arr, 3) = {3, a, c}

l->c=0 / l->p=N / l->u=N
elem=0
prev=N
curr={0, N}
l->p={0, N} / l->u={0, N} / l->c=1
i=1
1* prev={0, N} / elem=1 / next={1, N} / prev->sig={1, N} / curr={1, N} / l->u={1, N} / l->c=2 / i=2
2* prev={1, N} / elem=2 / next={2, N} / prev->sig={2, N} / curr={2, N} / l->u={2, N} / l->c=3 / i=3
*/
LinkedList from(int arr[], int size) {
// convierte los elementos del array en una linkedlist
    // instanciar un nodo current con elem y su siguiente en null
    NodoL* current = new NodoL;
    current->elem = arr[0];
    // instanciar una linkedlist con el tamaño dado por parámetro
    LinkedList l = new LinkedListSt;
    l->cantidad = size;
    // el primer nodo de la linkedlist es current
    l->primero = current;
    // inicializar un contador en 1
    int i = 1;
    // mientras i sea más chico que el size
    while (i < size) {
        // instanciar un nodo next con nuevo elem
        NodoL* next = new NodoL;
        next->elem = arr[i];
        // el siguiente de current es next
        current->siguiente = next;
        // se actualiza current con el siguiente valor
        current = next;
        // incrementar contador
        i++;
    }
    // el siguiente de current (que es el último) es NULL
    current->siguiente = NULL;
    // el ultimo es current;
    l->ultimo = current;
    // retornar linkedlist
    return l;
}; 

int main() {
/*     NodoL* n3 = new NodoL{-6, NULL};
    NodoL* n2 = new NodoL{0, n3};
    NodoL* n1 = new NodoL{6, n2};
    NodoL* n0 = new NodoL{2, n1};

    LinkedList l = new LinkedListSt;
    l->cantidad = 4;
    l->primero = n0;
    l->ultimo = n3; */

    int arr[3];
    arr[0] = 0; arr[1] = 1; arr[2] = 2;

    LinkedList l = from(arr, 3);
    NodoL* current = l->primero;
    cout << l->cantidad << endl;
    cout << l->primero->elem << endl;
    cout << l->ultimo->elem << endl;
    while (current != NULL) {
        cout << current->elem << endl;
        current = current->siguiente;
    }

    //int* arr = toArray(l);
/*     reverse(l);
    NodoL* current = l->primero;
    while (current != NULL) {
        cout << current->elem << endl;
        current = current->siguiente;
    } */
    /* cout << l->cantidad << endl;
    cout << l->primero << endl;
    cout << l->ultimo << endl;
    cout << arr[1] << endl;
    cout << arr[2] << endl;
    cout << arr[3] << endl; 
    delete n0; delete n1; delete n2; delete n3;
    delete[] arr;*/
}
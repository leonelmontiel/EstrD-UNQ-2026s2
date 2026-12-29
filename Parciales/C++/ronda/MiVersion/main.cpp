#include <iostream>
#include "Ronda.h"
using namespace std;

/* 3 - Implementar las siguientes funciones como usuario del TAD ronda: */
int * toArray(Ronda ronda) {
// construye un array con todos los valores de la ronda dada
    int size = length(ronda);
    if (size == 0) {
        return new int[0];
    } else {
        int* arr = new int[size];
        for (int i = 0; i < size; i++) {
            arr[i] = current(ronda);
            move(1, ronda);
        }
        return arr;
    }
};
/* Siendo r una ronda y n la cantidad de elementos de r:
- costo operacional:
    - length -> O(n)
    - current y move -> O(1)
se recorren n veces los elementos de r para ir construyendo el array con ese mismo tamaño. Como hace operaciones constantes n veces. El costo de esta función es: O(n) + ((O(1) + O(1)) * n) => O(n) + O(n) => O(n).
- costo stack: se usa una cantidad fija de variables locales. Se llaman a funciones externas y se consumen de forma constante, no hay recursión, se itera en el mismo frame. Las llamadas a length, current y move no agregan espacio proporcional a n. Entonces el costo total es O(1).
- costo heap: se reserva un arreglo de n enteros. El costo total es O(n). */

Ronda fromArray(int len, int * arra) {
/* que construye una ronda con todos los valores del
array dado. El elemento actual del resultado debe ser el primer elemento del array dado */
    // se instancia una ronda vacía
    Ronda r = mkRonda();
    // si len es 0, se retorna la ronda vacía
    if (len == 0) {
        return r;
    }
    // sino se inicializa un iterador 0
    // se incrementa el índice hasta llegar a len
    for (int i = 0; i < len; i++) {
        // se inserta el elemento actual en la ronda
        insert(arra[i], r);
    }
    move(1, r);
    // se retorna la ronda
    return r; 
};
/* Siendo n la cantidad de elementos del array:
- costo operacional: en el peor caso, se iteran n veces los elementos del array para ir construyendo la ronda con esos mismos elementos.
    - mkRonda, insert -> O(1)
    - move -> O(n)
Si bien move es lineal, cuando se llama a esa función, se hace m veces el corrimiento de posición. Entonces el costo total es: O(1) + (n * O(1)) + O(m) => O(n) + O(m) => como m=1 => O(n) + O(1) => O(n)
- costo stack: se usa una cantidad fija de variables locales, se llaman a funciones externas pero se consumen de forma fija. No se hace recursión, se itera en el mismo frame. Las llamadas a mkRonda, insert y move no agregan espacio proporcional a n. Entonces el costo total es O(1).
- costo heap: se reserva un espacio de memoria para la crear la ronda y un nodo por cada n elemento del array. Entonces esto cuesta O(n). */

int main() {
    int size = 5;
    int* arr = new int[size];
    for (int i = 0; i < size; i++) {
        arr[i] = i;
    }
    Ronda r = fromArray(size, arr);
    cout << "Cantidad nodos en ronda: " << length(r) << endl;
    cout << "Current: " << current(r) << endl;
    move(1, r);
    cout << "Current: " << current(r) << endl;
    delete[] arr;
};
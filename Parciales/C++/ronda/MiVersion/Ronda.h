#include <iostream>

struct RondaStr;
typedef RondaStr* Ronda;

Ronda mkRonda(); // que crea una ronda sin elementos
int current(Ronda ronda); // que retorna el elemento actual de la ronda, suponiendo que la ronda no está vacía. Falla si está vacía.
void move(int pos, Ronda ronda); // que mueve el elemento actual la cantidad indicada de posiciones hacia adelante o hacia atrás.
void insert(int value, Ronda ronda); // que inserta un elemento como el nuevo elemento actual de la ronda dada. Si la ronda ya tiene elementos, el anterior valor actual se mueve a la posición previa.
void remove(Ronda ronda); // que, suponiendo de que la lista no está vacía, remueve el elemento actual, moviendo el valor anterior a la posición actual. Si la lista está vacía, no hace nada
int length(Ronda ronda); // que indica la cantidad de elementos en la ronda AYUDA: utilizar el elemento actual para detectar cuándo terminar.
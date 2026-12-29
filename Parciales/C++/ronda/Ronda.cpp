#include <cstddef>

struct Node
{
    int value;
    Node *prev; // El puntero prev no es NULL
    Node *next; // El puntero next no es NULL
};

struct RondaSt
{
    Node *current;
};

typedef RondaSt *Ronda; // El puntero Ronda no es NULL

/* INV.REP: Dado un nodo A y B
    * Si el nodo A tiene asociado en next a B -> B tiene asociado a A en prev
    * Si el nodo A tiene asociado en prev a B -> B tiene asociado a A en next
    * A partir de cualquier nodo se puede llegar al mismo nodo recorriendo
      sucesivos next o sucesivos prev.
   OBS:
    * Si hay un único nodo n, se cumple que: n->next == n y n->prev == n
    * Una Ronda vacía se representa con current == NULL
*/

// interfaz
Ronda mkRonda();                     // Construye una Ronda vacía
int current(Ronda ronda);            // PRECOND: Hay al menos un elemento en la ronda
void insert(int value, Ronda ronda); // Inserta un elemento a la Ronda(queda posicionado como actual)
void move(int n, Ronda ronda);       // Mueve el current para atrás y adelante(si n es 0 se mantiene en el elemento actual)
void remove(Ronda ronda);            // Elimina el elemento actual, queda posicionado en el previo.(Si la Ronda está vacía no hace nada)
int length(Ronda ronda);             // Cuenta la cantidad de elementos en la Ronda

// Usuario
Ronda fromArray(int len, int *arr); // El current debe quedar en el primer elemento insertado
int *toArray(Ronda ronda);

// -------------------------------------------------------------------------------------------------

Ronda mkRonda()
{
    RondaSt *r = new RondaSt;
    r->current = NULL;

    return r;
}
/*
Costo operacional (en peor caso): O(1)
- La operación new y asignación son O(1).
Costo en memoria:
* Estática: O(1)
    - No hay recursión ni llamados a funciones lineales.
* Dinámica: O(1)
    - Se reserva memoria dinámica para la estructura RondaSt(r) O(1).
*/

int current(Ronda ronda)
{
    return ronda->current->value;
}
/*
Costo operacional (en peor caso): O(1)
- La operacion de acceso es O(1).
Costo en memoria:
* Estática: O(1)
    - No hay recursión ni llamados a funciones lineales.
* Dinámica: O(1)
    - No se reserva espacio en memoria dinámica.
*/

void insert(int value, Ronda ronda)
{
    Node *node = new Node;
    node->value = value;

    if (ronda->current == NULL)
    {
        node->prev = node;
        node->next = node;
    }
    else
    {
        Node *actual = ronda->current;
        Node *siguiente = actual->next;
        node->prev = actual;
        node->next = siguiente;
        actual->next = node;
        siguiente->prev = node;
    }

    ronda->current = node;
}
/*
Costo operacional (en peor caso): O(1)
- La operación new es O(1).
- Todas las asignaciones, accesos y comparaciones son O(1).
Costo en memoria:
* Estática: O(1)
    - No hay recursión ni llamados a funciones lineales.
* Dinámica: O(1)
    - Se reserva espacio para un Node(node) en la heap.
*/

void move(int n, Ronda ronda)
{
    if (ronda->current == NULL)
        return;

    if (n > 0)
    {
        for (int i = 0; i < n; i++)
        {
            ronda->current = ronda->current->next;
        }
    }

    if (n < 0)
        for (int i = 0; i > n; i--)
        {
            ronda->current = ronda->current->prev;
        }
}
/*
Costo operacional (en peor caso): O(n), siendo n la cantidad de posiciones que se mueve el current
- Se realiza un acceso y asignación a memoria por cada iteración O(n).
Costo en memoria:
* Estática: O(1)
    - No hay recursión ni llamados a funciones lineales.
* Dinámica: O(1)
    - No se reserva espacio en memoria dinámica.
*/

void remove(Ronda ronda)
{
    Node *current = ronda->current;

    if (current == NULL)
        return;

    if (current == current->next) // hay un solo nodo
    {
        ronda->current = NULL;
    }
    else
    {
        Node *next = current->next;
        Node *prev = current->prev;

        next->prev = current->prev;
        prev->next = current->next;

        ronda->current = prev;
    }

    delete current;
}
/*
Costo operacional (en peor caso): O(1)
- Todas las operaciones son constantes.
Costo en memoria:
* Estática: O(1)
    - No hay recursión ni llamados a funciones lineales.
* Dinámica: O(1)
    - Se libera memoria dinámica de un Nodo(current) O(1).
*/

int length(Ronda ronda)
{
    Node *current = ronda->current;
    if (current == NULL)
        return 0;

    int count = 1;
    Node *i = current->next;
    while (i != current)
    {
        count++;
        i = i->next;
    }

    return count;
}
/*
Costo operacional (en peor caso): O(n), siendo n la cantidad total de Nodos en la Ronda(ronda)
- Se realizan operaciones constantes por cada iteración O(n).
Costo en memoria:
* Estática: O(1)
    - No hay recursión ni llamados a funciones lineales.
* Dinámica: O(1)
    - No se reserva espacio en memoria dinámica.
*/

// -------------------------------------------------------------------------------------------------

Ronda fromArray(int len, int *arr)
{
    Ronda ronda = mkRonda();

    for (int i = 0; i < len; i++)
    {
        insert(arr[i], ronda);
    }
    move(1, ronda);

    return ronda;
}
/*
Costo operacional (en peor caso): O(n), siendo n = len
- mkRonda es O(1).
- Por cada elemento del array se usa: insert, de costo O(1).
- move es O(1) en este caso, ya que se mueve una sola vez.

Costo en memoria:
* Estática: O(1)
    - mkRonda, insert  y move son O(1) en memoria estática.
* Dinámica: O(n), siendo n = len
    - Se reserva espacio para n elementos pertenecientes a la Ronda(ronda) en la memoria heap.
*/

int *toArray(Ronda ronda)
{
    int len = length(ronda);
    int *arr = new int[len];

    for (int i = 0; i < len; i++)
    {
        arr[i] = current(ronda);
        move(1, ronda);
    }

    return arr;
}
/*
Costo operacional (en peor caso): O(n + n) = O(n), siendo n la cantidad de elementos en la Ronda(ronda)
- El costo de length es O(n).
- El bucle hace n veces : current O(1) y move O(1) -> O(n).
- move es O(1) en este caso, ya que se mueve una sola vez.
Costo en memoria:
* Estática: O(1)
    - length, current y move son O(1) en memoria estática.
* Dinámica: O(n), siendo n la cantidad de elementos de la Ronda(ronda)
    - Se reserva un array dinámico de tamaño n (arr).
*/
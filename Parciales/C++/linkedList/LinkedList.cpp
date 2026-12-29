#include <cstddef>

struct NodoL
{
    int elem;
    NodoL *siguiente;
};

struct LinkedListSt
{
    int cantidad;
    NodoL *primero;
    NodoL *ultimo;
};

typedef LinkedListSt *LinkedList;

/*
INV.REP:
    - El puntero LinkedList no es NULL
    - La cantidad es igual al número de nodos que se pueden recorrer,
      desde el 'primero' mediante primero->siguiente hasta llegar a NULL.
    - Si primero == NULL -> ultimo == NULL
    - Si ultimo == NULL -> primero == NULL
OBS:
    - Si ultimo != NULL -> ultimo->siguiente == NULL
*/

int *toArray(LinkedList l)
{
    int len = l->cantidad;
    int *arr = new int[len];
    NodoL *current = l->primero;

    for (int i = 0; i < len; i++)
    {
        arr[i] = current->elem;
        current = current->siguiente;
    }

    return arr;
}

void Reverse(LinkedList l)
{
    if (l->cantidad <= 1)
        return;

    NodoL *prev = NULL;
    NodoL *current = l->primero;
    NodoL *next = NULL;

    l->ultimo = current;

    while (current != NULL)
    {
        next = current->siguiente;
        current->siguiente = prev;
        prev = current;
        current = next;
    }

    l->primero = prev;
}

// len > 0
LinkedList fromArray(int len, int *arr)
{
    NodoL *current = new NodoL;
    current->elem = arr[0];

    LinkedListSt *l = new LinkedListSt;
    l->cantidad = len;
    l->primero = current;

    for (int i = 1; i < len; i++)
    {
        NodoL *next = new NodoL;
        next->elem = arr[i];
        current->siguiente = next;
        current = next;
    }

    current->siguiente = NULL;
    l->ultimo = current;

    return l;
}

int *ascendente(int *a, int size)
{
    if (size == 0)
        return new int[0];

    int count = 1;
    int maxActual = a[0];

    for (int i = 1; i < size; i++)
    {
        if (a[i] > maxActual)
        {
            count++;
            maxActual = a[i];
        }
    }

    int *res = new int[count];
    res[0] = a[0];

    int j = 1;
    maxActual = a[0];

    for (int i = 1; i < size; i++)
    {
        if (a[i] > maxActual)
        {
            res[j++] = a[i];
            maxActual = a[i];
        }
    }

    return res;
}

// ------------------------------------------------------------



// interfaz
LinkedList emptyLL();                 // O(1)
void snoc(LinkedList xs, int value);  // O(1)
void destroy(LinkedList xs);          // O(N)

int* ascendente(int values[], int n)
{
    LinkedList list = emptyLL();

    if (n == 0)
    {
        return new int[0];
    }

    int max = values[0];
    snoc(list, values[0]);

    for (int i = 1; i < n; i++)
    {
        if (values[i] > max)
        {
            snoc(list, values[i]);
            max = values[i];
        }
    }

    int* array = toArray(list);
    destroy(list);

    return array;
}
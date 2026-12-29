#include <iostream>
#include "Heap.h"

using namespace std;

int main()
{
    // Crear un heap vacío
    BinHeap h = emptyHeap();
    cout << "Heap vacio creado.\n";

    // Verificar si el heap está vacío
    if (isEmptyHeap(h))
    {
        cout << "El heap esta vacio.\n";
    }
    else
    {
        cout << "El heap no esta vacio.\n";
    }

    // Insertar elementos en el heap
    InsertH(5, h);
    InsertH(2, h);
    InsertH(9, h);
    InsertH(1, h);
    InsertH(7, h);

    //     1
    //    / \
    //   2   9
    //  / \
    // 5   7

    // Verificar si el heap está vacío después de insertar elementos
    if (isEmptyHeap(h))
    {
        cout << "El heap esta vacio.\n";
    }
    else
    {
        cout << "El heap no esta vacio.\n";
    }

    // Encontrar el elemento mínimo
    cout << "El elemento minimo del heap es: " << findMin(h) << "\n";

    // Eliminar el elemento mínimo
    DeleteMin(h);
    cout << "El elemento minimo fue eliminado.\n";
    cout << "El nuevo elemento minimo del heap es: " << findMin(h) << "\n";

    // Crear un heap a partir de un array
    int elements[] = {10, 3, 6, 8, 4};
    int cant = sizeof(elements) / sizeof(elements[0]);
    BinHeap h2 = crearHeap(elements, cant);
    cout << "Heap creado a partir de un array.\n";
    cout << "El elemento minimo del nuevo heap es: " << findMin(h2) << "\n";

    // Insertar un elemento en el nuevo heap
    InsertH(2, h2);
    cout << "Se inserto el elemento 2 en el nuevo heap.\n";
    cout << "El nuevo elemento minimo del heap es: " << findMin(h2) << "\n";

    // Eliminar el elemento mínimo del nuevo heap
    DeleteMin(h2);
    cout << "El elemento minimo fue eliminado del nuevo heap.\n";
    cout << "El nuevo elemento minimo del heap es: " << findMin(h2) << "\n";

    return 0;
}

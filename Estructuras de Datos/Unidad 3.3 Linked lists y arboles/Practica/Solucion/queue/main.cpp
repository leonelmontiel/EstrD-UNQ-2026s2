#include <iostream>
#include "Queue.h"

using namespace std;

void imprimirCola(Queue q)
{
    // hacemos una copia superficial para no destruir la original
    Queue aux = emptyQ();

    cout << "[ ";
    while (!isEmptyQ(q))
    {
        int x = firstQ(q);
        cout << x << " ";
        Enqueue(x, aux);
        Dequeue(q);
    }
    cout << "]";

    // restauramos q desde aux
    while (!isEmptyQ(aux))
    {
        Enqueue(firstQ(aux), q);
        Dequeue(aux);
    }

    DestroyQ(aux);
}

int main()
{
    cout << "=== PRUEBA DE QUEUE ===\n\n";

    // Crear cola vacía
    Queue q = emptyQ();
    cout << "Cola creada. Esta vacia? " << (isEmptyQ(q) ? "SI" : "NO") << "\n";

    // Encolar elementos
    cout << "\nEncolando 10, 20, 30...\n";
    Enqueue(10, q);
    Enqueue(20, q);
    Enqueue(30, q);

    cout << "Cola actual: ";
    imprimirCola(q);
    cout << "\n";

    // Ver el primero
    cout << "firstQ: " << firstQ(q) << "\n";

    // Desencolar uno
    cout << "\nDesencolando...\n";
    Dequeue(q);

    cout << "Cola actual: ";
    imprimirCola(q);
    cout << "\n";
    cout << "firstQ: " << firstQ(q) << "\n";

    // lengthQ
    cout << "\nCantidad de elementos: " << lengthQ(q) << "\n";

    // Crear segunda cola para MergeQ
    cout << "\n=== Probando MergeQ ===\n";
    Queue q2 = emptyQ();
    Enqueue(100, q2);
    Enqueue(200, q2);

    cout << "q2 antes de merge: ";
    imprimirCola(q2);
    cout << "\n";

    cout << "q mergeada con q2...\n";
    MergeQ(q, q2);

    cout << "q final: ";
    imprimirCola(q);
    cout << "\n";

    // Destruir ambas
    DestroyQ(q);

    cout << "\nCola destruida. FIN.\n";

    return 0;
}
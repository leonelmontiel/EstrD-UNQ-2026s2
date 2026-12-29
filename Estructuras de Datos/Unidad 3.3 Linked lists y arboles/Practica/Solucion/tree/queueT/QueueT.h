#include "../Tree.h"
// g++ main.cpp QueueT.cpp "../Tree.cpp" "../../../../../Unidad 3.2 Punteros y Arrays/Practica/Solucion/arraylist/ArrayList.cpp" -o queueT

struct QueueTSt;
typedef QueueTSt *QueueT;

QueueT emptyQ();
bool isEmptyQ(QueueT q);
void Enqueue(Tree t, QueueT q);
Tree firstQ(QueueT q);
void Dequeue(QueueT q);
void DestroyQ(QueueT q);

struct QueueSt;
typedef QueueSt *Queue; // El puntero no es NULL

// Q representa la cantidad de elementos de la Queue
Queue emptyQ();                  // O(1)
bool isEmptyQ(Queue q);          // O(1)
int firstQ(Queue q);             // O(1) // PARCIAL
void Enqueue(int x, Queue q);    // O(1)
void Dequeue(Queue q);           // O(1)
int lengthQ(Queue q);            // O(1)
void MergeQ(Queue q1, Queue q2); // O(1)
void DestroyQ(Queue q);          // O(Q)
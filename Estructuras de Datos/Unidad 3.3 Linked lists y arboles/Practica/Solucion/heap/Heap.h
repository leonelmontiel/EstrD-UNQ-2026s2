struct BinHeapHeaderSt;

typedef BinHeapHeaderSt *BinHeap; // INV.REP.: el puntero NO es NULL

// INTERFAZ
BinHeap emptyHeap();
bool isEmptyHeap(BinHeap h);
int findMin(BinHeap h);
void InsertH(int x, BinHeap h);
void DeleteMin(BinHeap h);
BinHeap crearHeap(int *elements, int cant);
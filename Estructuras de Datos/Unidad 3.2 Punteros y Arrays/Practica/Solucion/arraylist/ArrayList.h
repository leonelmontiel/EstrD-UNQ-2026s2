struct ArrayListSt;

typedef ArrayListSt *ArrayList;

ArrayList newArrayList();                  // O(1)
ArrayList newArrayListWith(int capacidad); // O(1)
int lentghAL(ArrayList xs);                // O(1)
int get(int i, ArrayList xs);              // O(1)
void set(int i, int x, ArrayList xs);      // O(1)
void resize(int capacidad, ArrayList xs);  // O(min(cantidad de elementos en xs, capacidad))
void add(int x, ArrayList xs);             // O(n) amortizado
void remove(ArrayList xs);                 // O(1)
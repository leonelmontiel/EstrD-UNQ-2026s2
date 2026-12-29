#include "../linkedList/LinkedList.h"
// g++ main.cpp Set.cpp ../linkedList/LinkedList.cpp -o set para crear ejecutable

struct SetSt;
typedef SetSt *Set;          // No es NULL
                             // S representa la cantidad de elementos del Set
Set emptyS();                // O(1)
bool isEmptyS(Set s);        // O(1)
bool belongsS(int x, Set s); // O(S)
void AddS(int x, Set s);     // O(S)
void RemoveS(int x, Set s);  // O(S)
int sizeS(Set s);            // O(1)
LinkedList setToList(Set s); // O(S)
void DestroyS(Set s);        // O(S)
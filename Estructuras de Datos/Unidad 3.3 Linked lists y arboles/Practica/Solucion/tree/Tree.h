struct NodeT;
typedef NodeT *Tree;

Tree emptyT();                               // O(1)
Tree nodeT(int elem, Tree left, Tree right); // O(1)
bool isEmptyT(Tree t);                       // O(1)
int rootT(Tree t);                           // O(1)
Tree left(Tree t);                           // O(1)
Tree right(Tree t);                          // O(1)
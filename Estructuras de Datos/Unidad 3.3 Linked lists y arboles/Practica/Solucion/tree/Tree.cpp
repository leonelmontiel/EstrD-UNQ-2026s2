#include "Tree.h"

/*  INV.REP:
 * Todos los nodos del Sub arbol izquierdo son mas chicos que el de la raiz
 * Todos los nodos del sub arbol derecho son mas grande que el de la raiz
 * Todos los sub arboles cumplen ser BST
 */
struct NodeT
{
    int elem;
    NodeT *left;
    NodeT *right;
};

Tree emptyT()
{
    return nullptr;
}

// PRECOND: left y right son BST
Tree nodeT(int elem, Tree left, Tree right)
{
    NodeT *t = new NodeT;
    t->elem = elem;
    t->left = left;
    t->right = right;

    return t;
}

bool isEmptyT(Tree t)
{
    return t == nullptr;
}

// PRECOND: t no es vacio
int rootT(Tree t) // PARCIAL
{
    return t->elem;
}

// PRECOND: t no es vacio
Tree left(Tree t) // PARCIAL
{
    return t->left;
}

// PRECOND: t no es vacio
Tree right(Tree t) // PARCIAL
{
    return t->right;
}
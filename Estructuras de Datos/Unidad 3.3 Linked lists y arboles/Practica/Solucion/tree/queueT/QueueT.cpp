#include "QueueT.h"
#include <iostream>

struct NodeQ
{
    Tree treeNode;
    NodeQ *next;
};

struct QueueTSt
{
    NodeQ *front;
    NodeQ *rear;
};

QueueT emptyQ()
{
    QueueT q = new QueueTSt;
    q->front = nullptr;
    q->rear = nullptr;
    return q;
}

bool isEmptyQ(QueueT q)
{
    return q->front == nullptr;
}

void Enqueue(Tree t, QueueT q)
{
    NodeQ *newNode = new NodeQ;
    newNode->treeNode = t;
    newNode->next = nullptr;
    if (q->rear != nullptr)
    {
        q->rear->next = newNode;
    }
    else
    {
        q->front = newNode;
    }
    q->rear = newNode;
}

Tree firstQ(QueueT q)
{
    if (isEmptyQ(q))
    {
        std::cerr << "Queue is empty" << std::endl;
        exit(1);
    }
    return q->front->treeNode;
}

void Dequeue(QueueT q)
{
    if (isEmptyQ(q))
    {
        std::cerr << "Queue is empty" << std::endl;
        exit(1);
    }
    NodeQ *temp = q->front;
    q->front = q->front->next;
    if (q->front == nullptr)
    {
        q->rear = nullptr;
    }
    delete temp;
}

void DestroyQ(QueueT q)
{
    while (!isEmptyQ(q))
    {
        Dequeue(q);
    }
    delete q;
}

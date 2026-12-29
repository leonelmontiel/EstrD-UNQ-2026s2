#include "Par.h"

Par consPar(int x, int y) {
    Par p;
    p.x = x;
    p.y = y;

    return p;
}

int fst(Par p) {
    return p.x;
}

int snd(Par p) {
    return p.y;
}

int maxDelPar(Par p) {
    return (p.x > p.y) ? p.x : p.y;
} 

Par swap(Par p) {
    int tmp = p.x;
    p.x = p.y;
    p.y = tmp;
    
    return p;
}

Par divisionYResto(int n, int m) {
    Par p;
    p.x = n / m;
    p.y = n % m;

    return p;
}
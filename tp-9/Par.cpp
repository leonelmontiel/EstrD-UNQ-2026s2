#include "Par.h"

Par consPar(int x, int y) {
    Par p;
    p.x = x;
    p.y = y;
    return p;
};

int fst(Par p) {
    return p.x;
};

int snd(Par p) {
    return p.y;
};

int maxDelPar(Par p) {
    if (p.x > p.y) {
        return p.x;
    } else {
        return p.y;
    }
};

Par swap(Par p)  {
    Par swapped;
    swapped.x = p.y;
    swapped.y = p.x;
    return swapped;
};

Par divisionYResto(int n, int m) {
    Par p;
    p.x = n / m;
    p.y = n % m;
    return p;
};
#include <iostream>
#include "Par.h"

using namespace std;

void showPar(Par p) {
    cout << "(" << fst(p) << ", " << snd(p) << ")" << endl;
}

int main() {
    Par p = consPar(5, 10);

    cout << "Par p: ";
    showPar(p);
    cout << "maxDelPar: " << maxDelPar(p) << endl;
    cout << endl;
    
    Par swapPar = swap(p);
    cout << "Par p swap: ";
    showPar(swapPar); 
    cout << endl;

    Par divYMod = divisionYResto(9, 3);
    cout << "Par divYMod: ";
    showPar(divYMod); 
    cout << "maxDelPar : " << maxDelPar(divYMod) << endl;

    return 0;
}
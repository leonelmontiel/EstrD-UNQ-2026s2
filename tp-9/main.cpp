#include <iostream>
using namespace std;
//#include "Par.h"
//#include "ej4It.h"
//#include "ej4Rec.h"
#include "Fraccion.h"

/* void runEjercicio3() {
    Par p = consPar(5, 7);
    cout << fst(p) << endl;
    cout << snd(p) << endl;
    cout << maxDelPar(p) << endl;
    cout << "---------" << endl;

    p = swap(p);
    cout << fst(p) << endl;
    cout << snd(p) << endl;
    cout << maxDelPar(p) << endl;
    cout << "---------" << endl;

    p = divisionYResto(40, 10);
    cout << fst(p) << endl;
    cout << snd(p) << endl;
    cout << maxDelPar(p) << endl;
    cout << "---------" << endl;
    
    p = divisionYResto(40, 15);
    cout << fst(p) << endl;
    cout << snd(p) << endl;
    cout << maxDelPar(p) << endl;
    cout << "---------" << endl;
};

void runEjercicio4() {
    //printN(3, "Prueba");
    //cuentaRegresiva(3);
    //desdeCeroHastaN(5);
    //cout << mult(3, 5) << endl;
    //primerosN(7, "Leonel");
    //cout << pertenece('l', "Leo");
    cout << apariciones('x', "Leonel");
}; */

void runEjercicio5() {
    Fraccion f = consFraccion(0,5);
    cout << f.numerador << "/" << f.denominador << endl;
    cout << division(f) << endl;
    Fraccion f2 = consFraccion(34,5);
    cout << f2.numerador << "/" << f2.denominador << endl;
    Fraccion f3 = multF(f, f2);
    cout << numerador(f3) << "/" << denominador(f3) << endl;
    Fraccion simpl = simplificada(f);
    cout << numerador(simpl) << "/" << denominador(simpl) << endl;
    Fraccion sum = sumF(f, f2);
    cout << numerador(sum) << "/" << denominador(sum) << endl;
};

int main() {
    //runEjercicio3();
    //runEjercicio4();
    runEjercicio5();
};
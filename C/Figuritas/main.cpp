#include <iostream>
#include "LFUser.h"
using namespace std;

int main() {
    Usuario usuario;
    LF lf1 = crearLista();
    LF lf2 = crearLista();

    agregarInicio(0, lf1);
    agregarInicio(3, lf1);
    agregarInicio(2, lf2);
    agregarInicio(1, lf2);
    agregarInicio(0, lf2); 
    agregarInicio(3, lf2);

    //LF lfCom = combinar(lf1, lf2);

    cout << "Cantidad: " << longitud(lf1) << endl;
    cout << "Primera: " << primera(lf1) << endl;
    cout << "Actual: " << actual(lf1) << endl;
    cout << "Cantidad lf1: " << longitud(lf1) << endl;
    cout << "Cantidad lf2: " << longitud(lf2) << endl;
    cout << "Está la primera lista incluida en la segunda lista? 1=SI, 0=NO : " << estaIncluido(lf1, lf2) << endl;
    cout << "Primera: " << primera(lf1) << endl;
    cout << "Actual: " << actual(lf1) << endl;
}
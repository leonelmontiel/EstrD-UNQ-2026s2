#include <iostream>
#include "RondaMate.h"

int main() {
    RondaMate ronda = crearRonda(1);
    agregarTomador(2, ronda);
    agregarTomador(3, ronda);

    std::cout << "Integrantes: " << ronda->cantIntegrantes << '\n';
    std::cout << "Cebador: " << ronda->cebador->id << '\n';
    std::cout << "Toma el mate: " << cebarYPasarMate(ronda) << '\n';
    devolverMateAlCebador(2, ronda);
    std::cout << "Toma el mate: " << cebarYPasarMate(ronda) << '\n';
    devolverMateAlCebador(3, ronda);

    decirGracias(2, ronda);
    std::cout << "Integrantes luego de la salida: "
              << ronda->cantIntegrantes << '\n';

    eliminarRonda(ronda);
}

#include <cassert>
#include <iostream>
#include <new>
#include <stdexcept>

enum class Jugador
{
    Rojo,
    Amarillo
};

enum class Estado
{
    EnCurso,
    GanoRojo,
    GanoAmarillo,
    Empate
};

struct PartidaSt
{
    int filas;
    int columnas;
    int cantidadJugadas;
    Jugador turno;
    Estado estado;
    int* celdas;
};

typedef PartidaSt* Partida;

int indice(Partida partida, int fila, int columna)
{
    return fila * partida->columnas + columna;
}

int codigo(Jugador jugador)
{
    return jugador == Jugador::Rojo ? 1 : 2;
}

Jugador jugadorDeCodigo(int ficha)
{
    return ficha == 1 ? Jugador::Rojo : Jugador::Amarillo;
}

Jugador siguiente(Jugador jugador)
{
    return jugador == Jugador::Rojo ? Jugador::Amarillo : Jugador::Rojo;
}

Partida crearPartida(int filas, int columnas)
{
    if (filas < 4 || columnas < 4)
    {
        throw std::invalid_argument("El tablero debe tener al menos 4x4");
    }

    Partida partida = new PartidaSt{
        filas, columnas, 0, Jugador::Rojo, Estado::EnCurso, nullptr};
    try
    {
        partida->celdas = new int[filas * columnas]();
    }
    catch (const std::bad_alloc&)
    {
        delete partida;
        throw;
    }
    return partida;
}

void destruirPartida(Partida partida)
{
    if (partida != nullptr)
    {
        delete[] partida->celdas;
        delete partida;
    }
}

int filas(Partida partida)
{
    return partida->filas;
}

int columnas(Partida partida)
{
    return partida->columnas;
}

Jugador jugadorActual(Partida partida)
{
    return partida->turno;
}

Estado estadoPartida(Partida partida)
{
    return partida->estado;
}

int cantidadJugadas(Partida partida)
{
    return partida->cantidadJugadas;
}

bool fichaEn(Partida partida, int fila, int columna, Jugador& ficha)
{
    if (fila < 0 || fila >= partida->filas
        || columna < 0 || columna >= partida->columnas)
    {
        throw std::out_of_range("Coordenada fuera del tablero");
    }

    int valor = partida->celdas[indice(partida, fila, columna)];
    if (valor == 0)
    {
        return false;
    }

    ficha = jugadorDeCodigo(valor);
    return true;
}

int columnasConTopeDe(Partida partida, Jugador jugador, int* destino)
{
    if (destino == nullptr)
    {
        throw std::invalid_argument("El arreglo destino no puede ser nulo");
    }

    int cantidad = 0;
    for (int columna = 0; columna < partida->columnas; columna++)
    {
        int fila = partida->filas - 1;
        while (fila >= 0
            && partida->celdas[indice(partida, fila, columna)] == 0)
        {
            fila--;
        }

        if (fila >= 0
            && partida->celdas[indice(partida, fila, columna)] == codigo(jugador))
        {
            destino[cantidad] = columna;
            cantidad++;
        }
    }
    return cantidad;
}

int contarDireccion(
    Partida partida,
    int fila,
    int columna,
    int deltaFila,
    int deltaColumna,
    Jugador jugador)
{
    int cantidad = 0;
    int codigoJugador = codigo(jugador);
    fila += deltaFila;
    columna += deltaColumna;

    while (fila >= 0 && fila < partida->filas
        && columna >= 0 && columna < partida->columnas
        && partida->celdas[indice(partida, fila, columna)] == codigoJugador)
    {
        cantidad++;
        fila += deltaFila;
        columna += deltaColumna;
    }
    return cantidad;
}

bool hayCuatro(Partida partida, int fila, int columna, Jugador jugador)
{
    const int direcciones[4][2] = {
        {1, 0}, {0, 1}, {1, 1}, {1, -1}};

    for (int i = 0; i < 4; i++)
    {
        int deltaFila = direcciones[i][0];
        int deltaColumna = direcciones[i][1];
        int cantidad = 1
            + contarDireccion(
                partida, fila, columna, deltaFila, deltaColumna, jugador)
            + contarDireccion(
                partida, fila, columna, -deltaFila, -deltaColumna, jugador);
        if (cantidad >= 4)
        {
            return true;
        }
    }
    return false;
}

void jugar(Partida partida, int columna)
{
    if (partida->estado != Estado::EnCurso)
    {
        throw std::logic_error("La partida ya termino");
    }
    if (columna < 0 || columna >= partida->columnas)
    {
        throw std::out_of_range("Columna fuera del tablero");
    }

    int fila = 0;
    while (fila < partida->filas
        && partida->celdas[indice(partida, fila, columna)] != 0)
    {
        fila++;
    }
    if (fila == partida->filas)
    {
        throw std::overflow_error("La columna esta llena");
    }

    Jugador jugador = partida->turno;
    partida->celdas[indice(partida, fila, columna)] = codigo(jugador);
    partida->cantidadJugadas++;

    if (hayCuatro(partida, fila, columna, jugador))
    {
        partida->estado = jugador == Jugador::Rojo
            ? Estado::GanoRojo : Estado::GanoAmarillo;
    }
    else if (partida->cantidadJugadas == partida->filas * partida->columnas)
    {
        partida->estado = Estado::Empate;
    }

    partida->turno = siguiente(jugador);
}

void jugarSecuencia(Partida partida, const int* jugadas, int cantidad)
{
    for (int i = 0; i < cantidad; i++)
    {
        jugar(partida, jugadas[i]);
    }
}

void probarErrorColumnaLlena()
{
    Partida partida = crearPartida(5, 4);
    const int jugadas[] = {0, 2, 1, 3, 0, 2, 0, 0, 0};
    jugarSecuencia(partida, jugadas, 9);
    bool detectado = false;
    try
    {
        jugar(partida, 0);
    }
    catch (const std::overflow_error&)
    {
        detectado = true;
    }
    assert(detectado);
    destruirPartida(partida);
}

void pruebas()
{
    bool dimensionesInvalidas = false;
    try
    {
        crearPartida(3, 4);
    }
    catch (const std::invalid_argument&)
    {
        dimensionesInvalidas = true;
    }
    assert(dimensionesInvalidas);

    Partida horizontal = crearPartida(4, 4);
    const int jugadasHorizontales[] = {0, 0, 1, 1, 2, 2, 3};
    jugarSecuencia(horizontal, jugadasHorizontales, 7);
    assert(estadoPartida(horizontal) == Estado::GanoRojo);
    assert(cantidadJugadas(horizontal) == 7);
    Jugador ficha = Jugador::Amarillo;
    assert(fichaEn(horizontal, 0, 0, ficha) && ficha == Jugador::Rojo);
    bool coordenadaInvalida = false;
    try
    {
        fichaEn(horizontal, 4, 0, ficha);
    }
    catch (const std::out_of_range&)
    {
        coordenadaInvalida = true;
    }
    assert(coordenadaInvalida);
    bool jugadaTrasFin = false;
    try
    {
        jugar(horizontal, 0);
    }
    catch (const std::logic_error&)
    {
        jugadaTrasFin = true;
    }
    assert(jugadaTrasFin);
    destruirPartida(horizontal);

    Partida vertical = crearPartida(4, 4);
    const int jugadasVerticales[] = {0, 1, 0, 1, 0, 1, 0};
    jugarSecuencia(vertical, jugadasVerticales, 7);
    assert(estadoPartida(vertical) == Estado::GanoRojo);
    destruirPartida(vertical);

    Partida diagonal = crearPartida(4, 4);
    const int jugadasDiagonales[] = {0, 1, 1, 2, 2, 3, 2, 3, 3, 0, 3};
    jugarSecuencia(diagonal, jugadasDiagonales, 11);
    assert(estadoPartida(diagonal) == Estado::GanoRojo);
    destruirPartida(diagonal);

    Partida empate = crearPartida(4, 4);
    const int jugadasEmpate[] = {1, 3, 0, 0, 2, 2, 0, 2,
        0, 2, 3, 3, 3, 1, 1, 1};
    jugarSecuencia(empate, jugadasEmpate, 16);
    assert(estadoPartida(empate) == Estado::Empate);
    destruirPartida(empate);

    Partida consulta = crearPartida(4, 5);
    const int jugadasConsulta[] = {0, 1, 2};
    jugarSecuencia(consulta, jugadasConsulta, 3);
    int columnasRojas[5];
    int cantidadRojas =
        columnasConTopeDe(consulta, Jugador::Rojo, columnasRojas);
    assert(cantidadRojas == 2);
    assert(columnasRojas[0] == 0 && columnasRojas[1] == 2);
    destruirPartida(consulta);

    Partida columnaLlena = crearPartida(5, 4);
    const int jugadasColumnaLlena[] = {0, 2, 1, 3, 0, 2, 0, 0, 0};
    jugarSecuencia(columnaLlena, jugadasColumnaLlena, 9);
    assert(estadoPartida(columnaLlena) == Estado::EnCurso);
    destruirPartida(columnaLlena);
    probarErrorColumnaLlena();
}

int main()
{
    pruebas();
    std::cout << "Todas las pruebas de C++ pasaron.\n";
    return 0;
}

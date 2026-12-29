#include <cstdlib>
#include <iostream>
#include <string>

using namespace std;

struct Pelicula
{
    int id;
    string titulo;
};

struct NodoPrestamo
{
    int idPelicula;
    int idSocio;
    NodoPrestamo* sig;
};

struct NodoDevolucion
{
    int idPelicula;
    NodoDevolucion* ant;
    NodoDevolucion* sig;
};

struct VideoclubSt
{
    int cantidadPeliculas;
    int capacidadPeliculas;
    Pelicula* peliculas;
    int cantidadPrestamos;
    NodoPrestamo* prestamos;
    int cantidadDevoluciones;
    NodoDevolucion* primeraDevolucion;
    NodoDevolucion* ultimaDevolucion;
};

typedef VideoclubSt* Videoclub;

/*
INV.REP. de Videoclub:
- Videoclub es un puntero no nulo a un encabezado vivo.
- 0 <= cantidadPeliculas <= capacidadPeliculas y peliculas tiene capacidad
  posiciones reservadas.
- Los primeros cantidadPeliculas lugares del array están ocupados; no hay
  identificadores repetidos y los identificadores y títulos son válidos.
- cantidadPrestamos coincide con los nodos alcanzables desde prestamos.
  La lista no tiene ciclos, no hay películas repetidas y cada película
  prestada está en el catálogo.
- cantidadDevoluciones coincide con los nodos alcanzables desde
  primeraDevolucion. primeraDevolucion == nullptr sii ultimaDevolucion ==
  nullptr sii cantidadDevoluciones == 0.
- Si la lista doble no está vacía, primeraDevolucion->ant == nullptr y
  ultimaDevolucion->sig == nullptr. Los enlaces ant y sig son consistentes.
- Videoclub es dueño del array y de todos los nodos de ambas listas.
*/

// ---------------- INTERFAZ PUBLICA DEL TAD VIDEOCLUB ----------------

Videoclub crearVideoclub(int capacidadInicial);
void destruirVideoclub(Videoclub v);
int cantidadPeliculas(Videoclub v);
bool agregarPelicula(Videoclub v, int id, const string& titulo);
bool consultarPelicula(Videoclub v, int id, Pelicula* resultado);
bool eliminarPelicula(Videoclub v, int id);
bool prestarPelicula(Videoclub v, int id, int idSocio);
bool devolverPelicula(Videoclub v, int id);
int cantidadPrestamos(Videoclub v);
int cantidadDevoluciones(Videoclub v);
int copiarHistorialDevoluciones(Videoclub v, int* destino, int capacidad);
int copiarHistorialDevolucionesInverso(
    Videoclub v, int* destino, int capacidad);

// ---------------- IMPLEMENTADOR DEL TAD VIDEOCLUB ----------------

static void validarVideoclub(Videoclub v, const char* operacion)
{
    if (v == nullptr)
    {
        cerr << operacion << ": Videoclub nulo" << endl;
        exit(EXIT_FAILURE);
    }
}
/* COSTOS:
   - Costo operacional: valida un puntero. O(1).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static int indicePelicula(Videoclub v, int id)
{
    int i = 0;
    while (i < v->cantidadPeliculas && v->peliculas[i].id != id)
    {
        i++;
    }
    return i;
}
/* Siendo m la cantidad de películas:
   - Costo operacional: recorre el catálogo hasta encontrar el id o terminar.
     O(m).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static bool estaPrestada(Videoclub v, int id)
{
    NodoPrestamo* actual = v->prestamos;
    while (actual != nullptr && actual->idPelicula != id)
    {
        actual = actual->sig;
    }
    return actual != nullptr;
}
/* Siendo p la cantidad de préstamos activos:
   - Costo operacional: recorre la lista hasta encontrar el id o terminar.
     O(p).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

static void asegurarCapacidad(Videoclub v)
{
    if (v->cantidadPeliculas == v->capacidadPeliculas)
    {
        int nuevaCapacidad = v->capacidadPeliculas * 2;
        Pelicula* nuevasPeliculas = new Pelicula[nuevaCapacidad];
        for (int i = 0; i < v->cantidadPeliculas; i++)
        {
            nuevasPeliculas[i] = v->peliculas[i];
        }
        delete[] v->peliculas;
        v->peliculas = nuevasPeliculas;
        v->capacidadPeliculas = nuevaCapacidad;
    }
}
/* Siendo m la cantidad de películas y c la capacidad actual:
   - Costo operacional: solo al llenarse el array se copian sus m elementos.
     O(m) en ese caso; O(1) si hay lugar.
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: al crecer, reserva un array de capacidad 2*c y libera el
     anterior. O(c) posiciones reservadas y O(c) liberadas. */

Videoclub crearVideoclub(int capacidadInicial)
{
    if (capacidadInicial < 1)
    {
        cerr << "crearVideoclub: la capacidad inicial debe ser positiva"
             << endl;
        exit(EXIT_FAILURE);
    }

    return new VideoclubSt{
        0,
        capacidadInicial,
        new Pelicula[capacidadInicial],
        0,
        nullptr,
        0,
        nullptr,
        nullptr};
}
/* Siendo c la capacidad inicial:
   - Costo operacional: inicializa el encabezado y reserva el array. O(c).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: reserva un encabezado y un array de c películas. O(c). */

void destruirVideoclub(Videoclub v)
{
    if (v != nullptr)
    {
        NodoPrestamo* prestamo = v->prestamos;
        while (prestamo != nullptr)
        {
            NodoPrestamo* siguiente = prestamo->sig;
            delete prestamo;
            prestamo = siguiente;
        }

        NodoDevolucion* devolucion = v->primeraDevolucion;
        while (devolucion != nullptr)
        {
            NodoDevolucion* siguiente = devolucion->sig;
            delete devolucion;
            devolucion = siguiente;
        }

        delete[] v->peliculas;
        delete v;
    }
}
/* Siendo p la cantidad de préstamos, h la cantidad de devoluciones y c la
   capacidad del array:
   - Costo operacional: libera los nodos y el array completo. O(p+h+c).
   - Costo stack: el recorrido es iterativo. O(1).
   - Costo heap: libera p+h nodos, el array y el encabezado. O(p+h+c)
     liberaciones. */

int cantidadPeliculas(Videoclub v)
{
    validarVideoclub(v, "cantidadPeliculas");
    return v->cantidadPeliculas;
}
/* Siendo m la cantidad de películas:
   - Costo operacional: consulta el campo cantidadPeliculas. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

bool agregarPelicula(Videoclub v, int id, const string& titulo)
{
    validarVideoclub(v, "agregarPelicula");
    if (id <= 0 || titulo.empty())
    {
        cerr << "agregarPelicula: id y titulo deben ser validos" << endl;
        exit(EXIT_FAILURE);
    }

    if (indicePelicula(v, id) < v->cantidadPeliculas)
    {
        return false;
    }

    asegurarCapacidad(v);
    v->peliculas[v->cantidadPeliculas] = Pelicula{id, titulo};
    v->cantidadPeliculas++;
    return true;
}
/* Siendo m la cantidad de películas y c su capacidad actual:
   - Costo operacional: busca el id en O(m); si el array está lleno, además
     copia m películas. O(m).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: normalmente no reserva memoria; cuando crece el array,
     reserva 2*c posiciones y libera el array anterior. O(c). */

bool consultarPelicula(Videoclub v, int id, Pelicula* resultado)
{
    validarVideoclub(v, "consultarPelicula");
    if (resultado == nullptr)
    {
        cerr << "consultarPelicula: resultado nulo" << endl;
        exit(EXIT_FAILURE);
    }

    int indice = indicePelicula(v, id);
    if (indice == v->cantidadPeliculas)
    {
        return false;
    }
    *resultado = v->peliculas[indice];
    return true;
}
/* Siendo m la cantidad de películas:
   - Costo operacional: busca el id recorriendo el array. O(m).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: no reserva ni libera memoria; copia el valor al resultado.
     O(1). */

bool eliminarPelicula(Videoclub v, int id)
{
    validarVideoclub(v, "eliminarPelicula");
    int indice = indicePelicula(v, id);
    if (indice == v->cantidadPeliculas || estaPrestada(v, id))
    {
        return false;
    }

    for (int i = indice; i < v->cantidadPeliculas - 1; i++)
    {
        v->peliculas[i] = v->peliculas[i + 1];
    }
    v->cantidadPeliculas--;
    return true;
}
/* Siendo m la cantidad de películas y p la cantidad de préstamos:
   - Costo operacional: busca en el catálogo y en los préstamos; si elimina,
     puede desplazar hasta m películas. O(m+p).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

bool prestarPelicula(Videoclub v, int id, int idSocio)
{
    validarVideoclub(v, "prestarPelicula");
    if (idSocio <= 0)
    {
        cerr << "prestarPelicula: id de socio invalido" << endl;
        exit(EXIT_FAILURE);
    }
    if (indicePelicula(v, id) == v->cantidadPeliculas || estaPrestada(v, id))
    {
        return false;
    }

    v->prestamos = new NodoPrestamo{id, idSocio, v->prestamos};
    v->cantidadPrestamos++;
    return true;
}
/* Siendo m la cantidad de películas y p la cantidad de préstamos:
   - Costo operacional: busca en el catálogo y en la lista de préstamos.
     O(m+p).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: reserva un nodo de préstamo. O(1). */

bool devolverPelicula(Videoclub v, int id)
{
    validarVideoclub(v, "devolverPelicula");
    NodoPrestamo* anterior = nullptr;
    NodoPrestamo* actual = v->prestamos;
    while (actual != nullptr && actual->idPelicula != id)
    {
        anterior = actual;
        actual = actual->sig;
    }
    if (actual == nullptr)
    {
        return false;
    }

    if (anterior == nullptr)
    {
        v->prestamos = actual->sig;
    }
    else
    {
        anterior->sig = actual->sig;
    }
    delete actual;
    v->cantidadPrestamos--;

    NodoDevolucion* nueva = new NodoDevolucion{
        id, v->ultimaDevolucion, nullptr};
    if (v->ultimaDevolucion == nullptr)
    {
        v->primeraDevolucion = nueva;
    }
    else
    {
        v->ultimaDevolucion->sig = nueva;
    }
    v->ultimaDevolucion = nueva;
    v->cantidadDevoluciones++;
    return true;
}
/* Siendo p la cantidad de préstamos y h la cantidad de devoluciones:
   - Costo operacional: recorre la lista simple para encontrar el préstamo;
     agrega al final de la doble en tiempo constante. O(p).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: libera un nodo de préstamo y reserva un nodo de devolución.
     O(1). */

int cantidadPrestamos(Videoclub v)
{
    validarVideoclub(v, "cantidadPrestamos");
    return v->cantidadPrestamos;
}
/* Siendo p la cantidad de préstamos:
   - Costo operacional: consulta el campo cantidadPrestamos. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

int cantidadDevoluciones(Videoclub v)
{
    validarVideoclub(v, "cantidadDevoluciones");
    return v->cantidadDevoluciones;
}
/* Siendo h la cantidad de devoluciones:
   - Costo operacional: consulta el campo cantidadDevoluciones. O(1).
   - Costo stack: O(1).
   - Costo heap: no reserva ni libera memoria. O(1). */

int copiarHistorialDevoluciones(
    Videoclub v, int* destino, int capacidad)
{
    validarVideoclub(v, "copiarHistorialDevoluciones");
    if (destino == nullptr || capacidad < v->cantidadDevoluciones)
    {
        cerr << "copiarHistorialDevoluciones: destino nulo o capacidad "
                "insuficiente"
             << endl;
        exit(EXIT_FAILURE);
    }

    int i = 0;
    NodoDevolucion* actual = v->primeraDevolucion;
    while (actual != nullptr)
    {
        destino[i] = actual->idPelicula;
        i++;
        actual = actual->sig;
    }
    return i;
}
/* Siendo h la cantidad de devoluciones:
   - Costo operacional: recorre y copia todos los nodos. O(h).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: no reserva memoria; escribe en el array propiedad del
     usuario. O(1). */

int copiarHistorialDevolucionesInverso(
    Videoclub v, int* destino, int capacidad)
{
    validarVideoclub(v, "copiarHistorialDevolucionesInverso");
    if (destino == nullptr || capacidad < v->cantidadDevoluciones)
    {
        cerr << "copiarHistorialDevolucionesInverso: destino nulo o capacidad "
                "insuficiente"
             << endl;
        exit(EXIT_FAILURE);
    }

    int i = 0;
    NodoDevolucion* actual = v->ultimaDevolucion;
    while (actual != nullptr)
    {
        destino[i] = actual->idPelicula;
        i++;
        actual = actual->ant;
    }
    return i;
}
/* Siendo h la cantidad de devoluciones:
   - Costo operacional: recorre la lista doble desde el final y copia todos
     los nodos. O(h).
   - Costo stack: usa una cantidad constante de variables. O(1).
   - Costo heap: no reserva memoria; escribe en el array propiedad del
     usuario. O(1). */

// ---------------- USUARIO DEL TAD VIDEOCLUB ----------------
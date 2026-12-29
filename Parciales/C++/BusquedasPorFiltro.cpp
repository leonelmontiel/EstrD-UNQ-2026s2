#include <iostream>
#include <cstdlib>

using namespace std;

const int MAX_CLAVE = 64;

/*
INV.REP. general de las claves String:
- Una clave es un arreglo de MAX_CLAVE chars terminado con '\0'.
- Las claves no contienen '\0' antes del final reservado.
- Las claves no tienen una longitud mayor que MAX_CLAVE - 1.
*/

static void copiarClave(char destino[MAX_CLAVE], const char* origen)
{
    int i = 0;
    while (origen[i] != '\0' && i < MAX_CLAVE - 1)
    {
        destino[i] = origen[i];
        i++;
    }
    destino[i] = '\0';
}
/* Costo O(L), siendo L la cantidad de chars copiados. */

static int compararClave(const char* clave1, const char* clave2)
{
    int i = 0;
    while (clave1[i] != '\0' && clave2[i] != '\0')
    {
        if (clave1[i] < clave2[i])
        {
            return -1;
        }
        if (clave1[i] > clave2[i])
        {
            return 1;
        }
        i++;
    }

    if (clave1[i] == '\0' && clave2[i] == '\0')
    {
        return 0;
    }
    if (clave1[i] == '\0')
    {
        return -1;
    }
    return 1;
}
/* Costo O(L), siendo L la cantidad de chars comparados. */

// ---------------- MAP STRING -> INT ----------------

struct NodoMapaInt
{
    char clave[MAX_CLAVE];
    int valor;
    int altura;
    NodoMapaInt* izquierdo;
    NodoMapaInt* derecho;
};

typedef NodoMapaInt* MapInt;

/*
INV.REP. de MapInt:
- Es un AVL vacio o un arbol donde todas las claves del subarbol izquierdo
  son menores y todas las del subarbol derecho son mayores.
- Una clave aparece una sola vez.
- altura == 1 + el maximo de las alturas de los hijos.
- La diferencia de alturas entre los hijos de cada nodo es como mucho uno.
- Las hojas tienen altura 1 y el arbol vacio tiene altura 0.
- El arbol no tiene ciclos.
*/

static int alturaMapInt(MapInt mapa)
{
    if (mapa == nullptr)
    {
        return 0;
    }
    return mapa->altura;
}
/* Costo O(1). */

static NodoMapaInt* crearNodoMapInt(
    const char* clave,
    int valor,
    NodoMapaInt* izquierdo,
    NodoMapaInt* derecho)
{
    NodoMapaInt* nuevo = new NodoMapaInt;
    copiarClave(nuevo->clave, clave);
    nuevo->valor = valor;
    nuevo->izquierdo = izquierdo;
    nuevo->derecho = derecho;
    nuevo->altura =
        1 + ((alturaMapInt(izquierdo) > alturaMapInt(derecho))
                ? alturaMapInt(izquierdo)
                : alturaMapInt(derecho));
    return nuevo;
}
/* Costo O(L), siendo L el largo de la clave. */

static int factorMapInt(MapInt mapa)
{
    if (mapa == nullptr)
    {
        return 0;
    }
    return alturaMapInt(mapa->izquierdo) - alturaMapInt(mapa->derecho);
}
/* Costo O(1). */

static MapInt rotarDerechaMapInt(MapInt mapa)
{
    NodoMapaInt* nuevaRaiz = mapa->izquierdo;
    NodoMapaInt* subArbolMedio = nuevaRaiz->derecho;

    nuevaRaiz->derecho =
        crearNodoMapInt(
            mapa->clave,
            mapa->valor,
            subArbolMedio,
            mapa->derecho);
    delete mapa;

    nuevaRaiz->izquierdo =
        nuevaRaiz->izquierdo;
    nuevaRaiz->altura =
        1 + ((alturaMapInt(nuevaRaiz->izquierdo) >
              alturaMapInt(nuevaRaiz->derecho))
                ? alturaMapInt(nuevaRaiz->izquierdo)
                : alturaMapInt(nuevaRaiz->derecho));
    return nuevaRaiz;
}
/* Reconstruye el nivel rotado. Costo O(L), siendo L el largo de las claves
   recorridas al crear los dos nuevos nodos. */

static MapInt rotarIzquierdaMapInt(MapInt mapa)
{
    NodoMapaInt* nuevaRaiz = mapa->derecho;
    NodoMapaInt* subArbolMedio = nuevaRaiz->izquierdo;

    nuevaRaiz->izquierdo =
        crearNodoMapInt(
            mapa->clave,
            mapa->valor,
            mapa->izquierdo,
            subArbolMedio);
    delete mapa;

    nuevaRaiz->derecho = nuevaRaiz->derecho;
    nuevaRaiz->altura =
        1 + ((alturaMapInt(nuevaRaiz->izquierdo) >
              alturaMapInt(nuevaRaiz->derecho))
                ? alturaMapInt(nuevaRaiz->izquierdo)
                : alturaMapInt(nuevaRaiz->derecho));
    return nuevaRaiz;
}
/* Reconstruye el nivel rotado. Costo O(L). */

static MapInt rebalancearMapInt(MapInt mapa)
{
    if (mapa == nullptr)
    {
        return nullptr;
    }

    mapa->altura =
        1 + ((alturaMapInt(mapa->izquierdo) >
              alturaMapInt(mapa->derecho))
                ? alturaMapInt(mapa->izquierdo)
                : alturaMapInt(mapa->derecho));

    int factor = factorMapInt(mapa);
    if (factor > 1)
    {
        if (factorMapInt(mapa->izquierdo) >= 0)
        {
            return rotarDerechaMapInt(mapa);
        }

        mapa->izquierdo = rotarIzquierdaMapInt(mapa->izquierdo);
        return rotarDerechaMapInt(mapa);
    }

    if (factor < -1)
    {
        if (factorMapInt(mapa->derecho) <= 0)
        {
            return rotarIzquierdaMapInt(mapa);
        }

        mapa->derecho = rotarDerechaMapInt(mapa->derecho);
        return rotarIzquierdaMapInt(mapa);
    }

    return mapa;
}
/* Puede hacer una o dos rotaciones. Costo O(L). */

MapInt emptyMapInt()
{
    return nullptr;
}
/* Costo O(1). */

bool lookupMapInt(MapInt mapa, const char* clave, int* resultado)
{
    while (mapa != nullptr)
    {
        int comparacion = compararClave(clave, mapa->clave);
        if (comparacion == 0)
        {
            if (resultado != nullptr)
            {
                *resultado = mapa->valor;
            }
            return true;
        }
        if (comparacion < 0)
        {
            mapa = mapa->izquierdo;
        }
        else
        {
            mapa = mapa->derecho;
        }
    }
    return false;
}
/* Siendo K la cantidad de claves:
   sigue una sola rama. Costo O(L*log K), siendo L el largo de la clave. */

static MapInt actualizarMapInt(MapInt mapa, const char* clave, int valor)
{
    if (mapa == nullptr)
    {
        return crearNodoMapInt(clave, valor, nullptr, nullptr);
    }

    int comparacion = compararClave(clave, mapa->clave);
    if (comparacion == 0)
    {
        mapa->valor = valor;
        return mapa;
    }
    if (comparacion < 0)
    {
        mapa->izquierdo = actualizarMapInt(mapa->izquierdo, clave, valor);
    }
    else
    {
        mapa->derecho = actualizarMapInt(mapa->derecho, clave, valor);
    }
    return rebalancearMapInt(mapa);
}

void assocMapInt(MapInt* mapa, const char* clave, int valor)
{
    if (mapa == nullptr)
    {
        cerr << "assocMapInt: puntero nulo" << endl;
        exit(EXIT_FAILURE);
    }
    *mapa = actualizarMapInt(*mapa, clave, valor);
}
/* Siendo K la cantidad de claves:
   busca una rama y rebalancea hacia arriba. Costo O(L*log K), con L el
   largo de las claves comparadas. */

static NodoMapaInt* minimoMapInt(MapInt mapa)
{
    while (mapa != nullptr && mapa->izquierdo != nullptr)
    {
        mapa = mapa->izquierdo;
    }
    return mapa;
}
/* Costo O(L*log K) para comparar claves como mucho una vez por nivel. */

static MapInt eliminarMapIntNodo(MapInt mapa, const char* clave)
{
    if (mapa == nullptr)
    {
        return nullptr;
    }

    int comparacion = compararClave(clave, mapa->clave);
    if (comparacion < 0)
    {
        mapa->izquierdo = eliminarMapIntNodo(mapa->izquierdo, clave);
        return rebalancearMapInt(mapa);
    }
    if (comparacion > 0)
    {
        mapa->derecho = eliminarMapIntNodo(mapa->derecho, clave);
        return rebalancearMapInt(mapa);
    }

    if (mapa->izquierdo == nullptr)
    {
        MapInt derecho = mapa->derecho;
        delete mapa;
        return derecho;
    }
    if (mapa->derecho == nullptr)
    {
        MapInt izquierdo = mapa->izquierdo;
        delete mapa;
        return izquierdo;
    }

    NodoMapaInt* sucesor = minimoMapInt(mapa->derecho);
    copiarClave(mapa->clave, sucesor->clave);
    mapa->valor = sucesor->valor;
    char claveSucesor[MAX_CLAVE];
    copiarClave(claveSucesor, sucesor->clave);
    mapa->derecho =
        eliminarMapIntNodo(mapa->derecho, claveSucesor);
    return rebalancearMapInt(mapa);
}

void deleteMapInt(MapInt* mapa, const char* clave)
{
    if (mapa == nullptr)
    {
        cerr << "deleteMapInt: puntero nulo" << endl;
        exit(EXIT_FAILURE);
    }
    *mapa = eliminarMapIntNodo(*mapa, clave);
}
/* Siendo K la cantidad de claves:
   busca, reemplaza si hace falta y rebalancea. Costo O(L*log K). */

static MapInt copiarMapInt(MapInt mapa)
{
    if (mapa == nullptr)
    {
        return nullptr;
    }
    return crearNodoMapInt(
        mapa->clave,
        mapa->valor,
        copiarMapInt(mapa->izquierdo),
        copiarMapInt(mapa->derecho));
}
/* Siendo K la cantidad de claves: recorre y copia todos los nodos.
   Costo O(K*L), con L el largo de las claves. */

void destruirMapInt(MapInt mapa)
{
    if (mapa != nullptr)
    {
        destruirMapInt(mapa->izquierdo);
        destruirMapInt(mapa->derecho);
        delete mapa;
    }
}
/* Siendo K la cantidad de claves: libera todos los nodos. Costo O(K). */

// ---------------- FILTROS ----------------

enum TipoFiltro
{
    MENOR_A,
    MAYOR_A,
    IGUAL_A,
    DISTINTO_A
};

struct NodoFiltro
{
    TipoFiltro tipo;
    char atributo[MAX_CLAVE];
    int numero;
    NodoFiltro* siguiente;
};

typedef NodoFiltro* Filtro;

Filtro menorA(const char* atributo, int numero)
{
    Filtro filtro = new NodoFiltro;
    filtro->tipo = MENOR_A;
    copiarClave(filtro->atributo, atributo);
    filtro->numero = numero;
    filtro->siguiente = nullptr;
    return filtro;
}
/* Costo O(L). */

Filtro mayorA(const char* atributo, int numero)
{
    Filtro filtro = new NodoFiltro;
    filtro->tipo = MAYOR_A;
    copiarClave(filtro->atributo, atributo);
    filtro->numero = numero;
    filtro->siguiente = nullptr;
    return filtro;
}
/* Costo O(L). */

Filtro igualA(const char* atributo, int numero)
{
    Filtro filtro = new NodoFiltro;
    filtro->tipo = IGUAL_A;
    copiarClave(filtro->atributo, atributo);
    filtro->numero = numero;
    filtro->siguiente = nullptr;
    return filtro;
}
/* Costo O(L). */

Filtro distintoA(const char* atributo, int numero)
{
    Filtro filtro = new NodoFiltro;
    filtro->tipo = DISTINTO_A;
    copiarClave(filtro->atributo, atributo);
    filtro->numero = numero;
    filtro->siguiente = nullptr;
    return filtro;
}
/* Costo O(L). */

bool aplica(Filtro filtro, MapInt atributos)
{
    int valor;
    if (!lookupMapInt(atributos, filtro->atributo, &valor))
    {
        return false;
    }

    if (filtro->tipo == MENOR_A)
    {
        return valor < filtro->numero;
    }
    if (filtro->tipo == MAYOR_A)
    {
        return valor > filtro->numero;
    }
    if (filtro->tipo == IGUAL_A)
    {
        return valor == filtro->numero;
    }
    return valor != filtro->numero;
}
/* Siendo A la cantidad de atributos:
   hace un lookup en el AVL. Costo O(L*log A). */

bool aplicanTodos(Filtro filtros, MapInt atributos)
{
    while (filtros != nullptr)
    {
        if (!aplica(filtros, atributos))
        {
            return false;
        }
        filtros = filtros->siguiente;
    }
    return true;
}
/* Siendo F la cantidad de filtros y A la cantidad de atributos:
   recorre los filtros y hace un lookup por cada uno.
   Costo O(F*L*log A). */

Filtro copiarFiltros(Filtro filtros)
{
    if (filtros == nullptr)
    {
        return nullptr;
    }

    Filtro nuevo = new NodoFiltro;
    nuevo->tipo = filtros->tipo;
    copiarClave(nuevo->atributo, filtros->atributo);
    nuevo->numero = filtros->numero;
    nuevo->siguiente = copiarFiltros(filtros->siguiente);
    return nuevo;
}
/* Siendo F la cantidad de filtros: copia todos los nodos.
   Costo O(F*L). */

void destruirFiltros(Filtro filtros)
{
    while (filtros != nullptr)
    {
        Filtro siguiente = filtros->siguiente;
        delete filtros;
        filtros = siguiente;
    }
}
/* Siendo F la cantidad de filtros: libera todos los nodos. Costo O(F). */

// ---------------- MAP STRING -> ATRIBUTOS ----------------

struct NodoProducto
{
    char nombre[MAX_CLAVE];
    MapInt atributos;
    int altura;
    NodoProducto* izquierdo;
    NodoProducto* derecho;
};

typedef NodoProducto* MapProductos;

/*
INV.REP. de MapProductos:
- Es un AVL de nombres de productos.
- Cada nombre aparece una sola vez.
- Los nombres menores estan a la izquierda y los mayores a la derecha.
- Cada producto tiene su propio MapInt de atributos.
- El atributo "precio" existe en cada MapInt.
- Las alturas guardadas son correctas y el factor de balance esta entre -1 y 1.
- Los nodos no tienen ciclos.
*/

static int alturaProductos(MapProductos mapa)
{
    if (mapa == nullptr)
    {
        return 0;
    }
    return mapa->altura;
}
/* Costo O(1). */

static NodoProducto* crearNodoProducto(
    const char* nombre,
    MapInt atributos,
    NodoProducto* izquierdo,
    NodoProducto* derecho)
{
    NodoProducto* nuevo = new NodoProducto;
    copiarClave(nuevo->nombre, nombre);
    nuevo->atributos = atributos;
    nuevo->izquierdo = izquierdo;
    nuevo->derecho = derecho;
    nuevo->altura =
        1 + ((alturaProductos(izquierdo) > alturaProductos(derecho))
                ? alturaProductos(izquierdo)
                : alturaProductos(derecho));
    return nuevo;
}
/* Costo O(L), con L el largo del nombre. */

static int factorProductos(MapProductos mapa)
{
    if (mapa == nullptr)
    {
        return 0;
    }
    return alturaProductos(mapa->izquierdo) -
           alturaProductos(mapa->derecho);
}
/* Costo O(1). */

static MapProductos rotarDerechaProductos(MapProductos mapa)
{
    NodoProducto* nuevaRaiz = mapa->izquierdo;
    NodoProducto* medio = nuevaRaiz->derecho;

    nuevaRaiz->derecho =
        crearNodoProducto(
            mapa->nombre,
            mapa->atributos,
            medio,
            mapa->derecho);

    nuevaRaiz->derecho->altura =
        1 + ((alturaProductos(nuevaRaiz->derecho->izquierdo) >
              alturaProductos(nuevaRaiz->derecho->derecho))
                ? alturaProductos(nuevaRaiz->derecho->izquierdo)
                : alturaProductos(nuevaRaiz->derecho->derecho));

    delete mapa;
    nuevaRaiz->altura =
        1 + ((alturaProductos(nuevaRaiz->izquierdo) >
              alturaProductos(nuevaRaiz->derecho))
                ? alturaProductos(nuevaRaiz->izquierdo)
                : alturaProductos(nuevaRaiz->derecho));
    return nuevaRaiz;
}
/* Costo O(L), con L el largo de las claves. */

static MapProductos rotarIzquierdaProductos(MapProductos mapa)
{
    NodoProducto* nuevaRaiz = mapa->derecho;
    NodoProducto* medio = nuevaRaiz->izquierdo;

    nuevaRaiz->izquierdo =
        crearNodoProducto(
            mapa->nombre,
            mapa->atributos,
            mapa->izquierdo,
            medio);

    nuevaRaiz->izquierdo->altura =
        1 + ((alturaProductos(nuevaRaiz->izquierdo->izquierdo) >
              alturaProductos(nuevaRaiz->izquierdo->derecho))
                ? alturaProductos(nuevaRaiz->izquierdo->izquierdo)
                : alturaProductos(nuevaRaiz->izquierdo->derecho));

    delete mapa;
    nuevaRaiz->altura =
        1 + ((alturaProductos(nuevaRaiz->izquierdo) >
              alturaProductos(nuevaRaiz->derecho))
                ? alturaProductos(nuevaRaiz->izquierdo)
                : alturaProductos(nuevaRaiz->derecho));
    return nuevaRaiz;
}
/* Costo O(L). */

static MapProductos rebalancearProductos(MapProductos mapa)
{
    if (mapa == nullptr)
    {
        return nullptr;
    }

    mapa->altura =
        1 + ((alturaProductos(mapa->izquierdo) >
              alturaProductos(mapa->derecho))
                ? alturaProductos(mapa->izquierdo)
                : alturaProductos(mapa->derecho));

    int factor = factorProductos(mapa);
    if (factor > 1)
    {
        if (factorProductos(mapa->izquierdo) >= 0)
        {
            return rotarDerechaProductos(mapa);
        }

        mapa->izquierdo =
            rotarIzquierdaProductos(mapa->izquierdo);
        return rotarDerechaProductos(mapa);
    }
    if (factor < -1)
    {
        if (factorProductos(mapa->derecho) <= 0)
        {
            return rotarIzquierdaProductos(mapa);
        }

        mapa->derecho =
            rotarDerechaProductos(mapa->derecho);
        return rotarIzquierdaProductos(mapa);
    }
    return mapa;
}
/* Puede realizar una o dos rotaciones. Costo O(L). */

static MapProductos actualizarProducto(
    MapProductos mapa,
    const char* nombre,
    MapInt atributos)
{
    if (mapa == nullptr)
    {
        return crearNodoProducto(nombre, atributos, nullptr, nullptr);
    }

    int comparacion = compararClave(nombre, mapa->nombre);
    if (comparacion == 0)
    {
        destruirMapInt(mapa->atributos);
        mapa->atributos = atributos;
        return mapa;
    }
    if (comparacion < 0)
    {
        mapa->izquierdo =
            actualizarProducto(mapa->izquierdo, nombre, atributos);
    }
    else
    {
        mapa->derecho =
            actualizarProducto(mapa->derecho, nombre, atributos);
    }
    return rebalancearProductos(mapa);
}

bool lookupProducto(
    MapProductos mapa,
    const char* nombre,
    MapInt* atributos)
{
    while (mapa != nullptr)
    {
        int comparacion = compararClave(nombre, mapa->nombre);
        if (comparacion == 0)
        {
            if (atributos != nullptr)
            {
                *atributos = mapa->atributos;
            }
            return true;
        }
        if (comparacion < 0)
        {
            mapa = mapa->izquierdo;
        }
        else
        {
            mapa = mapa->derecho;
        }
    }
    return false;
}
/* Siendo P la cantidad de productos:
   sigue una sola rama. Costo O(L*log P). */

void destruirMapProductos(MapProductos mapa)
{
    if (mapa != nullptr)
    {
        destruirMapProductos(mapa->izquierdo);
        destruirMapProductos(mapa->derecho);
        destruirMapInt(mapa->atributos);
        delete mapa;
    }
}
/* Siendo P la cantidad de productos y A la cantidad total de atributos:
   libera todos los nodos de producto y todos los atributos.
   Costo O(P+A). */

static NodoProducto* minimoProducto(MapProductos mapa)
{
    while (mapa != nullptr && mapa->izquierdo != nullptr)
    {
        mapa = mapa->izquierdo;
    }
    return mapa;
}
/* Sigue el hijo izquierdo. Costo O(L*log P). */

static MapProductos eliminarProductoNodo(
    MapProductos mapa,
    const char* nombre)
{
    if (mapa == nullptr)
    {
        return nullptr;
    }

    int comparacion = compararClave(nombre, mapa->nombre);
    if (comparacion < 0)
    {
        mapa->izquierdo =
            eliminarProductoNodo(mapa->izquierdo, nombre);
        return rebalancearProductos(mapa);
    }
    if (comparacion > 0)
    {
        mapa->derecho =
            eliminarProductoNodo(mapa->derecho, nombre);
        return rebalancearProductos(mapa);
    }

    if (mapa->izquierdo == nullptr)
    {
        MapProductos derecho = mapa->derecho;
        destruirMapInt(mapa->atributos);
        delete mapa;
        return derecho;
    }
    if (mapa->derecho == nullptr)
    {
        MapProductos izquierdo = mapa->izquierdo;
        destruirMapInt(mapa->atributos);
        delete mapa;
        return izquierdo;
    }

    NodoProducto* sucesor = minimoProducto(mapa->derecho);
    destruirMapInt(mapa->atributos);
    copiarClave(mapa->nombre, sucesor->nombre);
    mapa->atributos = copiarMapInt(sucesor->atributos);
    char nombreSucesor[MAX_CLAVE];
    copiarClave(nombreSucesor, sucesor->nombre);
    mapa->derecho =
        eliminarProductoNodo(mapa->derecho, nombreSucesor);
    return rebalancearProductos(mapa);
}

void deleteProducto(MapProductos* mapa, const char* nombre)
{
    if (mapa == nullptr)
    {
        cerr << "deleteProducto: puntero nulo" << endl;
        exit(EXIT_FAILURE);
    }
    *mapa = eliminarProductoNodo(*mapa, nombre);
}
/* Siendo P la cantidad de productos y A la cantidad maxima de atributos:
   busca una rama, elimina y rebalancea.
   Costo O(L*log P + A*L). */

static MapProductos copiarMapProductos(MapProductos mapa)
{
    if (mapa == nullptr)
    {
        return nullptr;
    }

    MapInt atributosNuevos = copiarMapInt(mapa->atributos);
    return crearNodoProducto(
        mapa->nombre,
        atributosNuevos,
        copiarMapProductos(mapa->izquierdo),
        copiarMapProductos(mapa->derecho));
}
/* Siendo P la cantidad de productos y A la cantidad total de atributos:
   copia todo el AVL y los MapInt asociados.
   Costo O(P*L + A*L). */

// ---------------- BUSQUEDA ----------------

struct BusquedaSt
{
    MapProductos productos;
    Filtro filtros;
};

typedef BusquedaSt* Busqueda;

/*
INV.REP. de Busqueda:
- productos es un AVL valido de nombres de productos.
- filtros es una lista no ciclica de filtros.
- Cada producto tiene el atributo "precio".
- Los filtros estan en el orden en que fueron agregados.
- El AVL productos contiene solamente los productos que cumplen todos los
  filtros guardados en filtros.
- Busqueda es dueña de todos los nodos de productos y filtros.
*/

Busqueda emptyB()
{
    Busqueda busqueda = new BusquedaSt;
    busqueda->productos = nullptr;
    busqueda->filtros = nullptr;
    return busqueda;
}
/* Crea una busqueda vacia. Costo O(1). */

void registrar(
    Busqueda busqueda,
    const char* nombre,
    int precio,
    MapInt atributos)
{
    if (busqueda == nullptr)
    {
        cerr << "registrar: Busqueda nula" << endl;
        exit(EXIT_FAILURE);
    }

    MapInt atributosNuevos = copiarMapInt(atributos);
    assocMapInt(&atributosNuevos, "precio", precio);
    busqueda->productos =
        actualizarProducto(
            busqueda->productos,
            nombre,
            atributosNuevos);
}
/* Siendo P la cantidad de productos y A la cantidad de atributos:
   copia A atributos, agrega precio y busca el lugar del producto.
   Costo O(A*L + L*log P). */

static void insertarProductosQueCumplen(
    MapProductos actual,
    Filtro filtros,
    MapProductos* resultado);

Busqueda filtrar(Filtro filtro, Busqueda busqueda)
{
    if (busqueda == nullptr)
    {
        cerr << "filtrar: Busqueda nula" << endl;
        exit(EXIT_FAILURE);
    }

    Busqueda nueva = emptyB();
    nueva->filtros = copiarFiltros(busqueda->filtros);
    Filtro ultimo = nullptr;
    if (nueva->filtros == nullptr)
    {
        nueva->filtros = copiarFiltros(filtro);
    }
    else
    {
        ultimo = nueva->filtros;
        while (ultimo->siguiente != nullptr)
        {
            ultimo = ultimo->siguiente;
        }
        ultimo->siguiente = copiarFiltros(filtro);
    }

    Filtro todosLosFiltros = nueva->filtros;
    insertarProductosQueCumplen(
        busqueda->productos,
        todosLosFiltros,
        &nueva->productos);
    return nueva;
}
/* Siendo P la cantidad de productos, A la cantidad maxima de atributos y
   F la cantidad de filtros:
   copia la estructura, recorre P productos y aplica F filtros.
   Costo O(P*F*L*log A). */

static void insertarProductosQueCumplen(
    MapProductos actual,
    Filtro filtros,
    MapProductos* resultado)
{
    if (actual == nullptr)
    {
        return;
    }

    insertarProductosQueCumplen(
        actual->izquierdo,
        filtros,
        resultado);

    if (aplicanTodos(filtros, actual->atributos))
    {
        MapInt atributosNuevos = copiarMapInt(actual->atributos);
        *resultado =
            actualizarProducto(
                *resultado,
                actual->nombre,
                atributosNuevos);
    }

    insertarProductosQueCumplen(
        actual->derecho,
        filtros,
        resultado);
}
/* Siendo P la cantidad de productos y A la cantidad maxima de atributos:
   visita P nodos y aplica todos los filtros.
   Costo O(P*F*L*log A). */

void destruirBusqueda(Busqueda busqueda)
{
    if (busqueda != nullptr)
    {
        destruirMapProductos(busqueda->productos);
        destruirFiltros(busqueda->filtros);
        delete busqueda;
    }
}
/* Siendo P la cantidad de productos y F la cantidad de filtros:
   libera el Map de productos y sus atributos y la lista de filtros.
   Costo O(P+A+F). */

struct ResultadoBusqueda
{
    char nombre[MAX_CLAVE];
    int precio;
};

/*
ResultadoBusqueda representa un par (nombre, precio) obtenido de la busqueda.
No usa punteros ni listas adicionales.
*/

bool siguiente(Busqueda busqueda, char* nombre, int* precio)
{
    if (busqueda == nullptr)
    {
        cerr << "siguiente: Busqueda nula" << endl;
        exit(EXIT_FAILURE);
    }
    if (busqueda->productos == nullptr)
    {
        return false;
    }

    NodoProducto* primero = minimoProducto(busqueda->productos);
    MapInt atributos = primero->atributos;
    int precioEncontrado;
    if (!lookupMapInt(atributos, "precio", &precioEncontrado))
    {
        return false;
    }

    if (nombre != nullptr)
    {
        copiarClave(nombre, primero->nombre);
    }
    if (precio != nullptr)
    {
        *precio = precioEncontrado;
    }

    deleteProducto(&busqueda->productos, primero->nombre);
    return true;
}
/* Siendo P la cantidad de productos y A la cantidad de atributos:
   busca el minimo en el AVL, consulta el precio y elimina el producto.
   Costo O(L*log P + L*log A), con L el largo de las claves.
   Al encontrar un producto lo elimina de la Busqueda. */

static void llenarResultados(
    MapProductos actual,
    ResultadoBusqueda* destino,
    int capacidad,
    int cantidadMaxima,
    int* cantidad)
{
    if (actual == nullptr || *cantidad >= cantidadMaxima)
    {
        return;
    }

    llenarResultados(
        actual->izquierdo,
        destino,
        capacidad,
        cantidadMaxima,
        cantidad);

    if (*cantidad >= cantidadMaxima)
    {
        return;
    }

    if (*cantidad < capacidad)
    {
        int precio;
        if (lookupMapInt(actual->atributos, "precio", &precio))
        {
            copiarClave(destino[*cantidad].nombre, actual->nombre);
            destino[*cantidad].precio = precio;
            (*cantidad)++;
        }
    }

    llenarResultados(
        actual->derecho,
        destino,
        capacidad,
        cantidadMaxima,
        cantidad);
}

int alguienTieneN(
    Busqueda busqueda,
    int n,
    ResultadoBusqueda* destino,
    int capacidad)
{
    if (busqueda == nullptr)
    {
        cerr << "alguienTieneN: Busqueda nula" << endl;
        exit(EXIT_FAILURE);
    }
    if (n <= 0 || destino == nullptr || capacidad <= 0)
    {
        return 0;
    }

    int cantidad = 0;
    int cantidadMaxima = n;
    if (cantidadMaxima > capacidad)
    {
        cantidadMaxima = capacidad;
    }

    llenarResultados(
        busqueda->productos,
        destino,
        capacidad,
        cantidadMaxima,
        &cantidad);
    return cantidad;
}
/* EJERCICIO 1:
   devuelve hasta n pares (nombre, precio) en el arreglo destino.
   Si hay menos productos disponibles devuelve solamente esos.

   Siendo P la cantidad de productos y A la cantidad maxima de atributos:
   recorre el AVL en orden hasta llenar n posiciones y busca el precio de
   cada uno.
   Costo O(min(n,P) * L * log A).
   El recorrido sobre el AVL puede terminar despues de visitar n productos.
   Costo stack O(log P) por el recorrido recursivo del AVL.
   Costo heap O(1), porque no reserva memoria auxiliar.
*/

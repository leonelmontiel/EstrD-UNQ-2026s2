struct NodoTomador {
    int id;
    NodoTomador* sig;
    bool tieneElMate;
};

struct RondaMateSt {
    int cantIntegrantes;
    NodoTomador* cebador;
    NodoTomador* ultimoQueTomo;
};
typedef RondaMateSt* RondaMate;

/* INVARIANTES DE REPRESENTACIÓN:
siendo r una RondaMate:
    - r->cantIntegrantes > 0 (>=1)
    - r no puede ser NULL, ni r->cebador, ni r->ultimoQueTomo
    - r->ultimoQueTomo pertenece a la ronda
    - si se empieza por r->cebador y se aplica sig r->cantIntegrantes veces, se llega a r->cebador
siendo n un NodoTomador:
    - para cada nodo n, n->sig NO es NULL
    - para cada nodo n existe un nodo m tal que m->sig == n
    - hay un único n tal que n->tieneElMate
    - no hay ids repetidos
*/

/*
n = cantIntegrantes.
Memoria estática (auxiliar): O(1) en todas las operaciones; usan una cantidad
fija de punteros y contadores locales, sin importar n.

Costos por operación:
- nuevoIntegrante: tiempo O(1); reserva un NodoTomador (O(1) dinámica).
- crearRonda: tiempo O(1); reserva la estructura y un nodo (O(1) dinámica).
- agregarTomador: tiempo O(n) por buscar un ID repetido; reserva un nodo.
- cebarYPasarMate: tiempo O(1); consulta y modifica una cantidad fija de campos,
  sin reservar ni liberar memoria dinámica.
- devolverMateAlCebador: tiempo O(1); valida y modifica una cantidad fija de
  campos, sin reservar ni liberar memoria dinámica.
- decirGracias: tiempo O(n) por buscar al integrante; libera su nodo (O(1)
  dinámica liberada), sin reservar memoria.
- eliminarRonda: tiempo O(n) porque libera los n nodos; además libera la
  estructura de la ronda. No reserva memoria dinámica.

agregarTomador requiere un ID que no exista. decirGracias requiere que el ID
exista, no tenga el mate y no sea el único integrante. eliminarRonda libera
el objeto recibido: el llamador no debe volver a usar ese puntero.

Una ronda activa ocupa O(n) de memoria dinámica: un objeto RondaMateSt y
un NodoTomador por integrante.
*/
RondaMate crearRonda(int cebadorId);
void agregarTomador(int nuevoId, RondaMate ronda);
int cebarYPasarMate(RondaMate ronda);
void devolverMateAlCebador(int tomadorId, RondaMate ronda);
void decirGracias(int tomadorId, RondaMate ronda);
void eliminarRonda(RondaMate ronda);
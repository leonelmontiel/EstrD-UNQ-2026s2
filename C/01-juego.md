# Parte 1: TAD Juego
## Representación

```cpp
struct Juego {
    std::string titulo;
    float precio;
    int cantidad;
};
```
## Operaciones

```cpp
Juego* crearJuego(std::string titulo, float precio, int cantidad);
void actualizarJuego(Juego* j, float precio, int cantidad);
bool mismoTitulo(Juego* j, std::string titulo);
void destruirJuego(Juego* j);
```

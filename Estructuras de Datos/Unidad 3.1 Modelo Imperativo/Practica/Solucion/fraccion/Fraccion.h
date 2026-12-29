struct RegistroFraccion
{
    int numerador;
    int denominador;
};

typedef struct RegistroFraccion Fraccion;

// Precondición: el denominador no es cero
Fraccion consFraccion(int numerador, int denominador); // O(1)
int numerador(Fraccion f);                             // O(1)
int numerador(Fraccion f);                             // O(1)
float division(Fraccion f);                            // O(1)
Fraccion multF(Fraccion f1, Fraccion f2);              // O(1)
Fraccion simplificada(Fraccion p);                     // O(n)
Fraccion sumF(Fraccion f1, Fraccion f2);               // O(1)
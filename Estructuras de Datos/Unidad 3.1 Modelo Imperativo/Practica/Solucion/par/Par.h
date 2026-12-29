struct RegistroPar {
    int x;
    int y;
};

typedef struct RegistroPar Par;

Par consPar(int x, int y);        // O(1)
int fst(Par p);                   // O(1)
int snd(Par p);                   // O(1)
int maxDelPar(Par p);             // O(1)
Par swap(Par p);                  // O(1)
Par divisionYResto(int n, int m); // O(1)
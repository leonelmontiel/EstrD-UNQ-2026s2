-- Vamos a recorrer arboles de celdas Gobstones usando una lista de direcciones, que marcaran un camino dentro de un arbol.
data Arbol a = Vacio | Nodo a (Arbol a) (Arbol a) deriving Show
data Dir = Izq | Der deriving Show
data Celda = ConsCelda Int Int deriving Show
-- Nota: El orden de las bolitas en el constructor ConsCelda es primero verdes y luego rojas.

c0 = ConsCelda 1 0
c1 = ConsCelda 4 6
c2 = ConsCelda 2 1
c3 = ConsCelda 0 7
a0 = Vacio
a1 = Nodo c0 Vacio Vacio
a2 = Nodo c1 a1 a0
a3 = Nodo c2 a1 a2
a4 = Nodo c3 a3 a2


{- Nota: Todas las funciones que reciben un camino por par´ametro tienen la precondici´on de que el camino existe
en el ´arbol, salvo la primera, que chequea si un camino existe o no. -}
existeCamino :: [Dir] -> Arbol Celda -> Bool
{- Dado un camino y un ´arbol, indica si ese camino existe en el ´arbol. Un camino existe si puedo completarlo sin
que se termine el ´arbol. -}
existeCamino _ Vacio = False
existeCamino [] _ = True
existeCamino (dir:dirs) (Nodo _ ai ad) = 
    if esIzq dir
        then existeCamino dirs ai
        else existeCamino dirs ad
{- Siendo n la cantidad de direcciones de la lista dada y h la altura máxima del árbol:
- esIzq -> O(1)
En el peor caso, se recorren los n elementos de la lista de direcciones, desviándose por la rama correspondiente según la dirección actual. Su costo es: O(1) * n => O(n)  -}

esIzq :: Dir -> Bool
esIzq Izq = True
esIzq _ = False
{- Solo evalua si la dirección dada es la Izq, cuesta O(1). -}

rojasDeCelda :: [Dir] -> Arbol Celda -> Int
-- Dado un camino y un arbol, retorna la cantidad de bolitas rojas que posee la celda al final del camino.
rojasDeCelda _ Vacio = error "El camino dado no existe en el árbol"
rojasDeCelda [] (Nodo c _ _) = cantRojasDe c
rojasDeCelda (dir:dirs) (Nodo _ ai ad) =
    if esIzq dir
        then rojasDeCelda dirs ai
        else rojasDeCelda dirs ad
{- Siendo n la cantidad de direcciones de la lista y h la altura máxima del árbol:
- esIzq y cantRojasDe -> O(1)
En el peor caso, se recorren los n elementos de la lista, desviándose por la rama correpondiente según la dirección actual, para retornar la cantidad de bolitas rojas de la celda posicionada. Su costo es: (O(1) * n) + O(1) => O(n). -}

cantRojasDe :: Celda -> Int
cantRojasDe (ConsCelda _ n) = n
-- Solo es una observadora de cantidad de bolitas rojas de la celda dada. Su costo es O(1).

celdaConMasRojas :: Arbol Celda -> Celda
-- Dado un ´arbol de celdas retorna la celda que tenga m´as bolitas rojas.
celdaConMasRojas arbol =
    case celdaConMasRojasMaybe arbol of
        Just c -> c
        Nothing -> error "Él árbol está vacío"

celdaConMasRojasMaybe :: Arbol Celda -> Maybe Celda
celdaConMasRojasMaybe Vacio = Nothing
celdaConMasRojasMaybe (Nodo c ai ad) =
    elegirCelda (Just c)
                        (elegirCelda (celdaConMasRojasMaybe ai) (celdaConMasRojasMaybe ad))
{- Siendo N la cantidad de celdas del árbol dado:
- ConsCelda y elegirCelda -> O(1)
Se hace recursión para recorrer todas las celdas del árbol en búsqueda de la que tenga más bolitas rojas en su haber. Su costo es: (O(1) + O(1) * n) => O(n) -}

elegirCelda :: Maybe Celda -> Maybe Celda -> Maybe Celda
elegirCelda Nothing c2 = c2
elegirCelda c1 Nothing = c1
elegirCelda (Just c1) (Just c2) = Just (laQueTieneMasRojas c1 c2)
{- Dadas dos celdas, determina cuál elegir evalúando cuál tiene más bolitas rojas.
- laQueTieneMasRojas -> O(1)
Su costo lo determina la función auxiliar => O(1) -}

laQueTieneMasRojas :: Celda -> Celda -> Celda
laQueTieneMasRojas c1 c2 =
    if cantRojasDe c1 >= cantRojasDe c2 
        then c1 
        else c2
{- Dadas dos celdas, retorna la que tenga más bolitas rojas.
- cantRojas -> O(1)
Su costo es: O(1) + O(1) => O(1) -}

vaciarCeldas :: [[Dir]] -> Arbol Celda -> Arbol Celda
-- Dada una lista de caminos vac´?a las celdas que se encuentren al final de dichos caminos.
vaciarCeldas [] arbol = arbol
vaciarCeldas (dirs:dirss) arbol = vaciarCeldas dirss (vaciarCeldaEn dirs arbol)
{- Siendo N la cantidad de listas de la lista y n la cantidad de elementos de cada lista como elemento:
- vaciarCeldaEn -> O(n)
Se recorren los N elementos de la lista para ir vaciando el árbol dado las n direcciones de cada lista. Su costo es: O(n) * N => O(n*N) -}

vaciarCeldaEn :: [Dir] -> Arbol Celda -> Arbol Celda
vaciarCeldaEn [] (Nodo c ai ad) = Nodo (ConsCelda 0 0) ai ad
vaciarCeldaEn _ Vacio = Vacio
vaciarCeldaEn (dir:dirs) (Nodo c ai ad) =
    if esIzq dir
        then Nodo c (vaciarCeldaEn dirs ai) ad
        else Nodo c ai (vaciarCeldaEn dirs ad)
{- Siendo n la cantidad de direcciones de la lista:
- esIzq, Nodo, ConsCelda -> O(1)
Se recorren los n elementos de la lista hasta llegar a la celda buscada y vaciarla. Su costo es: (O(1) * O(n)) + O(1) + O(1) => O(n) -}

caminoMasLargo :: Arbol Celda -> [Dir]
{- Dado un ´arbol retorna el camino m´as largo desde la ra´?z hasta alguna de sus hojas, o, en otras palabras,
el camino desde la raiz hasta la hoja m´as lejana. -}
caminoMasLargo arbol = snd (caminoMasLargoConLongitud arbol)
-- solo obtiene el segundo elemento de la tupla, así que el costo lo toma de caminoMasLargoConLongitud que es O(N).

caminoMasLargoConLongitud :: Arbol Celda -> (Int, [Dir])
caminoMasLargoConLongitud Vacio = (-1, []) -- (-1) representa un subárbol vacío
caminoMasLargoConLongitud (Nodo _ ai ad) =
    let (hIzq, caminoIzq) = caminoMasLargoConLongitud ai
        (hDer, caminoDer) = caminoMasLargoConLongitud ad
    in
        if hIzq == -1 && hDer == -1
            then (0, [])
            else if hIzq >= hDer
                then (hIzq + 1, Izq : caminoIzq)
                else (hDer + 1, Der : caminoDer)
{- Siendo N la cantidad de nodos del árbol:
- (:) , (+), (==) y (>=) -> O(1)
La función auxiliar se ejecuta una vez por cada nodo y por cada subárbol vacío. En cada nodo calcula el resultado de sus dos subárboles y luego compara sus alturas para elegir el camino más largo. El trabajo realizado en cada nodo es constante, por lo que su costo es:
O(N) + (ON) + O(1) => O(N). -}
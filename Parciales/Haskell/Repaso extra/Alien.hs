import Map
import PriorityQueue

data Tree a
    = NodeT a (Tree a) (Tree a)
    | EmptyT
    deriving (Eq, Show)


-- Ejercicio 1.a

conLaSumaCalculada :: Tree Int -> Tree Int
conLaSumaCalculada t =
    fst (conLaSumaCalculadaConSuma t)

-- Recursión estructural explícita: visita cada nodo una sola vez.
conLaSumaCalculadaConSuma :: Tree Int -> (Tree Int, Int)
conLaSumaCalculadaConSuma EmptyT =
    (EmptyT, 0)
conLaSumaCalculadaConSuma (NodeT x ti td) =
    let (tiCalculado, sumaIzq) = conLaSumaCalculadaConSuma ti
        (tdCalculado, sumaDer) = conLaSumaCalculadaConSuma td
    in ( NodeT (x + sumaIzq + sumaDer)
               tiCalculado
               tdCalculado
       , x + sumaIzq + sumaDer
       )

-- Costo: O(N), siendo N la cantidad de nodos del árbol.


-- Ejercicio 1.b

caminoQueSumaMas :: Tree Int -> [Int]
caminoQueSumaMas EmptyT =
    []
caminoQueSumaMas (NodeT x ti td) =
    let (caminoIzq, sumaIzq) = mejorCamino ti
        (caminoDer, sumaDer) = mejorCamino td
    in if sumaIzq >= sumaDer
         then x : caminoIzq
         else x : caminoDer

-- Devuelve el mejor camino del subárbol y su suma.
-- En caso de empate se elige el camino del subárbol izquierdo.
mejorCamino :: Tree Int -> ([Int], Int)
mejorCamino EmptyT =
    ([], 0)
mejorCamino (NodeT x ti td) =
    let (caminoIzq, sumaIzq) = mejorCamino ti
        (caminoDer, sumaDer) = mejorCamino td
    in if sumaIzq >= sumaDer
         then (x : caminoIzq, x + sumaIzq)
         else (x : caminoDer, x + sumaDer)

-- Costo: O(N), siendo N la cantidad de nodos del árbol.


-- Ejercicio 2

-- Se supone disponible el tipo:
-- data Alien = ...
-- y que Alien tiene Ord para usarlo en PriorityQueue, donde el orden
-- se basa en la cantidad de habilidades.

data Galaxia =
    ConsG (Map String (PriorityQueue Alien)) (Map String [String])


-- Ejercicio 2.a

elMasHabilidosoEntre :: [String] -> Galaxia -> [Alien]
elMasHabilidosoEntre [] (ConsG _ _) =
    []
elMasHabilidosoEntre (razaDada:razas) (ConsG aliensPorRaza habilidadesPorRaza) =
    case lookupM razaDada aliensPorRaza of
        Nothing ->
            error "La raza dada no existe"
        Just aliens ->
            maxPQ aliens : elMasHabilidosoEntre
                                razas
                                (ConsG aliensPorRaza habilidadesPorRaza)

-- En una galaxia con K razas distintas:
-- cada raza cuesta O(log K) por lookupM y luego O(1) por maxPQ.
-- Si la lista tiene R razas, el costo es O(R log K).


-- Ejercicio 2.b

ensenarARaza :: Ord Alien => String -> String -> Galaxia -> Galaxia
ensenarARaza habilidad razaDada (ConsG aliensPorRaza habilidadesPorRaza) =
    case lookupM razaDada aliensPorRaza of
        Nothing ->
            error "La raza dada no existe"
        Just aliens ->
            let aliensActualizados = ensenarATodos habilidad aliens
                aliensPorRazaActualizado =
                    assocM razaDada aliensActualizados aliensPorRaza
                habilidadesPorRazaActualizado =
                    agregarRazaAHabilidad
                        habilidad
                        razaDada
                        habilidadesPorRaza
            in ConsG aliensPorRazaActualizado habilidadesPorRazaActualizado

ensenarATodos :: Ord Alien => String -> PriorityQueue Alien -> PriorityQueue Alien
ensenarATodos habilidad aliens =
    if isEmptyPQ aliens
        then emptyPQ
        else
            let alienMasHabilidoso = maxPQ aliens
                aliensRestantes = deleteMaxPQ aliens
                alienActualizado = aprender habilidad alienMasHabilidoso
            in insertPQ alienActualizado
                       (ensenarATodos habilidad aliensRestantes)

agregarRazaAHabilidad ::
    String -> String -> Map String [String] -> Map String [String]
agregarRazaAHabilidad habilidad razaDada habilidadesPorRaza =
    case lookupM habilidad habilidadesPorRaza of
        Nothing ->
            assocM habilidad [razaDada] habilidadesPorRaza
        Just razas ->
            if elem razaDada razas
                then habilidadesPorRaza
                else assocM habilidad (razaDada:razas) habilidadesPorRaza

-- Si K1 es la cantidad de razas del primer Map y P es la cantidad de
-- aliens de la raza dada:
-- - el lookup y la actualización del primer Map cuestan O(log K1);
-- - enseñar a todos cuesta O(P log P);
-- - el lookup y la actualización del segundo Map cuestan O(log K2).
-- Por lo tanto, el costo total es O(log K1 + P log P + log K2).

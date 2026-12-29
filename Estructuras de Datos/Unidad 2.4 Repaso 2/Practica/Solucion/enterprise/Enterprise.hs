data Nave = MkN (Map Sector (Set Tripulante)) (Heap Tripulante) (Sector, Int)
{-
    INV.REP: Sea (MkN ms ht sc)
        * Un Tripulante no puede estar en dos Sectores de ms.
        * Todos los Tripulantes de ms estan en ht.
        * EL Sector de sc esta en ms.
        * El Sector de sc es el Sector con mas tripulantes de ms.
        * Todos los Tripulantes de ht estan en ms.
        * La segunda componente de sc es la cantidad de tripulantes 
          del sector guardado en la primera componente de sc.
        * Debe haber al menos algun sector en ms. 
-}

-- S la cantidad de sectores de la lista
-- T la cantidad de Tripulantes de la lista

naveVacia         :: [Sector] -> Nave                       -- O(S log S) PARCIAL
tripulantesDe     :: Sector -> Nave -> Set Tripulante       -- O(log S)
sectores          :: Nave -> [Sector]                       -- O(S)
conMayorRango     :: Nave -> Tripulante                     -- O(1) -- PARCIAL
conMasTripulantes :: Nave -> Sector                         -- O(1)
conRango          :: Rango -> Nave -> Set Tripulante        -- O(T log T)
sectorDe          :: Tripulante -> Nave -> Sector           -- O(S (log S + log T)) PARCIAL
agregarTripulante :: Tripulante -> Sector -> Nave -> Nave   -- O(log T + log S)

{-
    Definicion:
        * addSectoresVacios O(S log S)
        * emptyH O(1)
        * head O(1)
    Peor caso: O(S log S)
-}
-- Precondicion: la lista de sectores no está vacia
naveVacia ss = MkN (addSectoresVacios ss) emptyH (head ss, 0)

{-
    Definicion:
        * emptyM O(1)
        * emptyS O(1)
        * assocM O(log S)
        * recursion * S veces
    Peor caso: O(log S) * O(S) = O(S log S)
-}
addSectoresVacios :: [Sector] -> Map Sector (Set Tripulante) 
addSectoresVacios []     = emptyM
addSectoresVacios (s:ss) = assocM s emptyS (addSectoresVacios ss)

{-
    Definicion:
        * lookupM O(log S)
        * isJust O(1)
        * fromJust O(1)
        * emptyS O(1)
    Peor caso: O(log S)
-}
-- Costo: O(log S) siendo S la cantidad de sectores.
tripulantesDe s (MkN ms _ _) = let sectorBuscado = lookupM s ms
                                      in if isJust sectorBuscado
                                           then fromJust sectorBuscado
                                           else emptyS
-- ALT(mas mejor xq es mas simple)
tripulantesDe s (MkN ms _ _) = 
    case lookupM s ms of
        Nothing  -> emptyS
        Just set -> set

{-
    Definicion:
        * domM O(S)
    Justificacion:
        * Se utiliza domM en los Sectores.
    Peor caso: O(S)
-}
sectores (MkN ms _ _) = domM ms

{-
    Definicion:
        * findMin O(1)
    Justificacion:
        * Se utiliza findMin en la Heap de tripulantes.
    Peor caso: O(1)
-}
-- Precondicion: la nave no esta vacia.
-- Esta condicion es ambigua: una nave puede tener sectores pero ningun
-- tripulante, en cuyo caso findMin falla (esto se infiere por su tipo).
-- Precondicion efectiva: hay al menos un tripulante en la nave.
conMayorRango (MkN _ ht _) = findMin ht

{-
    Definicion:
        * fst O(1)
    Justificacion:
        * Se utiliza fst en la tupla sc
    Peor caso: O(1)
-}
conMasTripulantes (MkN _ _ sc) = fst sc

{-
    Definicion:
        * conRangoH O(T log T)
    Justificacion:
        * Se utiliza la funcion conrRangoH en la Heap de Tripulantes.
    Peor caso: O(T log T) 
-}
conRango r (MkN _ ht _) = conRangoH r ht

{-
    Definicion:
        * isEmptyH O(1)
        * emptyS O(1)
        * findMin O(1)
        * deleteMin O(log T)
        * agregarSiEsMismoRango O(O(log T))
        * conRangoH O(T) RECURSION
    Justificacion:
        * Se utilizan las funciones isEmptyH, emptyS, findMin, deleteMin
          y agregarSiEsMismoRango por cada tripulante de la Heap.
    Peor caso: O(log T) + O(log T) * O(T) = O(T log T)
-}
conRangoH :: Eq Rango => Rango -> Heap Tripulante -> Set Tripulante
conRangoH r ht = if isEmptyH ht
                   then emptyS
                   else agregarSiEsMismoRango r (findMin ht) (conRangoH r (deleteMin ht))

{-
    Definicion:
        * rango O(1)
        * addS O(log T)
        * st O(1)
    Justificacion:
        * Se utilizan las funciones rango y addS en Tripulantes
    Peor caso: O(log T)
-}
agregarSiEsMismoRango :: Eq Rango => Rango -> Tripulante -> Set Tripulante -> Set Tripulante
agregarSiEsMismoRango r t st = if r == rango t
                                 then addS t st
                                 else st

{-
    Definicion:
        * domM O(S)
        * buscarSectorConTripulante O(S (log S + log T))
    Justificacion:
        * Se utiliza la funcion domM, buscarSectorConTripulante 
          en los Sectores de la Nave
    Peor caso: S + S (log S log T) = O(S (log S log T))
-}
-- Precondicion: el tripulante pertenece a la nave.
sectorDe t (MkN ms _ _) = buscarSectorConTripulante (domM ms) t ms

{-
    Definicion:
        * fromJust O(1)
        * lookupM O(log S)
        * belongs O(log T)
        * recursion * S veces
    Justificacion:
        * se utilizan las funciones lookupM en los sectores, belongs en los Tripulantes
          por cada Sector de la Nave
    Peor caso: log S + log T * S = O(S (log S + log T))
-}
-- precondicion: Todos los sectores estan en el Map
buscarSectorConTripulante :: [Sector] -> Tripulante -> Map Sector (Set Tripulante) -> Sector
buscarSectorConTripulante []     _ _  = error "No hay ningun sector con el Tripulante buscado"
buscarSectorConTripulante (s:ss) t ms = 
    let set = fromJust (lookupM s ms)
     in if belongs t set then s
                         else buscarSectorConTripulante ss t ms

{-
    Definicion:
        * lookupM O(log S)
        * fromJust O(1)
        * addS O(log T)
        * sizeS O(1)
        * snd O(1)
        * assocM O(log S)
        * insertH O(log T)
    Justificacion:
        * Se utilizan las funciones lookupM, fromJust, sizeS, snd,
          assocM en Sectores y addS, insertH en el Tripulante
    Peor caso: O(log S) + O(1) + O(log T) + O(1) + O(1) + O(log S) + O(log T) = O(log T + log S)
-}
-- Precondición: El sector está en la nave y el tripulante no.
agregarTripulante t s (MkN ms ht sc) = 
    let setTripulantes = fromJust (lookupM s ms)
        nuevoSet       = addS t setTripulantes 
        nuevoSize      = sizeS nuevoSet
     in MkN (assocM s nuevoSet ms) (insertH t ht) (nuevaTupla s nuevoSize sc)
    --  in if (nuevoSize > snd sc)
    --       then MkN (assocM s nuevoSet ms) (insertH t ht) (s, nuevoSize)
    --       else MkN (assocM s nuevoSet ms) (insertH t ht) sc

nuevaTupla :: Sector -> Int -> (Sector, Int) -> (Sector, Int) -- O(1)
nuevaTupla s n (s', n') = if n > n' then (s, n) else (s', n')

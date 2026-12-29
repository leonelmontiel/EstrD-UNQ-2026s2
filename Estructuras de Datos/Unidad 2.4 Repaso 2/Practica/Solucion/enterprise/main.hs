{-
    Definicion:
        * sectores O(S)
        * tripulantesDeLosSectores O(S * (log S + T log T))
    Peor caso: O(S) + O(S * (log S + T log T)) = O(S * (log S + T log T))
-}
-- Propósito: Denota los tripulantes de la nave
tripulantes :: Nave -> Set Tripulante
tripulantes n = tripulantesDeLosSectores (sectores n) n

{-
    Definicion:
        * emptyS O(1)
        * tripulantesDe O(log S)
        * unionS O(T log T)
        * recursion S veces

    Justificacion:
        * Por cada sector se obtiene su conjunto de tripulantes y se
          lo une con el acumulado.

    Peor caso:
        O(S * (log S + T log T))
-}
tripulantesDeLosSectores :: [Sector] -> Nave -> Set Tripulante
tripulantesDeLosSectores []     _ = emptyS
tripulantesDeLosSectores (s:ss) n = unionS (tripulantesDe s n) (tripulantesDeLosSectores ss n)

{-
    Definicion:
        * sectores O(S)
        * sectorDe O(S (log S + log T))
        * listaTuplasSectorSet O(S log S)
        * tuplasSinT O(S)
        * naveVacia O(S log S)
        * reconstruirNave O(T (log S + log T))

    Justificacion:
        * Se obtiene la lista de sectores.
        * Se busca el sector del tripulante.
        * Se construye la lista de tuplas (sector, set).
        * Se recorre la lista eliminando el tripulante.
        * Se reconstruye la nave agregando todos los tripulantes.

    Peor caso:
        O(S) + O(S (log S + log T)) + O(S log S) + O(S) + O(S log S) + O(T (log S + log T))
        = O(S (log S + log T) + T (log S + log T))
-}
bajaDeTripulante :: Tripulante -> Nave -> Nave
bajaDeTripulante t n = 
    let sectoresN = sectores n
        sT        = sectorDe t n
        tuplas    = listaTuplasSectorSet sectoresN n
        nuevas    = tuplasSinT t sT tuplas
     in reconstruirNave nuevas (naveVacia sectoresN)

{-
    Definicion:
        * set2list O(T)
        * agregarTripulantes O(T (log S + log T))
        * recursion S veces

    Justificacion:
        * Por cada sector se transforma el set en lista y se agregan
          sus tripulantes a la nave.

    Peor caso:
        O(S * T (log S + log T))
-}
reconstruirNave :: [(Sector, Set Tripulante)] -> Nave -> Nave
reconstruirNave []             n = n
reconstruirNave ((s, st):ssts) n = agregarTripulantes (set2list st) s (reconstruirNave ssts n)

{-
    Definicion:
        * agregarTripulante O(log S + log T)
        * recursion T veces

    Justificacion:
        * Se agregan todos los tripulantes de la lista al sector dado.

    Peor caso:
        O(T (log S + log T))
-}
agregarTripulantes :: [Tripulante] -> Sector -> Nave -> Nave
agregarTripulantes []     _ n = n
agregarTripulantes (t:ts) s n = agregarTripulante t s (agregarTripulantes ts s n)

{-
    Definicion:
        * fst O(1)
        * sacarTripulanteEn O(log T)
        * recursion S veces

    Justificacion:
        * Se recorre la lista de sectores y se elimina el tripulante
          del sector correspondiente.

    Peor caso:
        O(S log T)
-}
tuplasSinT :: Tripulante -> Sector -> [(Sector, Set Tripulante)] -> [(Sector, Set Tripulante)]
tuplasSinT _ _  []         = []
tuplasSinT t sT (sst:ssts) =
    if sT == fst sst
       then sacarTripulanteEn t sst : tuplasSinT t sT ssts
       else sst : tuplasSinT t sT ssts

{-
    Definicion:
        * removeS O(log T)

    Justificacion:
        * Se elimina un tripulante del set del sector.

    Peor caso:
        O(log T)
-}
sacarTripulanteEn :: Tripulante -> (Sector, Set Tripulante) -> (Sector, Set Tripulante)
sacarTripulanteEn t (s, st) = (s, removeS t st)

{-
    Definicion:
        * tripulantesDe O(log S)
        * recursion S veces

    Justificacion:
        * Se construye la lista de tuplas (sector, set) recorriendo
          todos los sectores.

    Peor caso:
        O(S log S)
-}
listaTuplasSectorSet :: [Sector] -> Nave -> [(Sector, Set Tripulante)]
listaTuplasSectorSet []     _ = []
listaTuplasSectorSet (s:ss) n = tuplaSectorSet s n : listaTuplasSectorSet ss n

{-
    Definicion:
        * tripulantesDe O(log S)

    Justificacion:
        * Se obtiene el set de tripulantes de un sector.

    Peor caso:
        O(log S)
-}
tuplaSectorSet :: Sector -> Nave -> (Sector, Set Tripulante) 
tuplaSectorSet s n = (s, tripulantesDe s n)
module Organizador where

data Organizador = MkO (Map Checksum (Set Persona))
                       (Map Persona (Set Checksum))
{-
INV.REP: Sea (MkO mc mp)

    * Todo checksum en mc tiene un set no vacio de personas.
    * Toda persona en mp tiene un set no vacio de checksums.
    * Si una persona p pertenece al set asociado a c en mc,
      entonces c pertenece al set asociado a p en mp.
    * Si un checksum c pertenece al set asociado a p en mp,
      entonces p pertenece al set asociado a c en mc.
-}

nuevo :: Organizador                                                     -- O(1)
agregarPrograma :: Organizador -> Checksum -> Set Persona -> Organizador -- O(P (log P + log C))
todosLosProgramas :: Organizador -> [Checksum]                           -- O(C)
autoresDe :: Organizador -> Checksum -> Set Persona                      -- O(log C)
programasDe :: Organizador -> Persona -> Set Checksum                    -- O(log P)
programaronJuntas :: Organizador -> Persona -> Persona -> Bool           -- O(log P + C log C)
nroProgramasDePersona :: Organizador -> Persona -> Int                   -- O(log P)

{-
    Definicion:
        * emptyM O(1)
    Peor caso:
        O(1)
-}
nuevo = MkO emptyM emptyM

{-
    Definicion:
        * assocM O(log C)
        * set2list O(P)
        * agregarPersonas O(P (log P + log C))

    Justificacion:
        * Se agrega el programa al map de programas y se actualiza
          el map de personas.

    Peor caso:
        O(log C) + O(P) + O(P (log P + log C)) = O(P (log P + log C))
-}
-- precondicion: identificador del programa que se agrega no fue usado previamente en el organizador, y el Set de personas no esta vacio.
agregarPrograma (MkO mc mp) c sp =
    MkO (assocM c sp mc) (agregarPersonas c (set2list sp) mp)

{-
    Definicion:
        * lookupM O(log P)
        * emptyS O(1)
        * addS O(log C)
        * assocM O(log P)
        * recursion P veces

    Justificacion:
        * Por cada persona del set de autores se busca su conjunto de programas,
          se agrega el checksum y se reasocia en el map.

    Peor caso:
        O(P (log P + log C))
-}
agregarPersonas :: Checksum -> [Persona] -> Map Persona (Set Checksum) -> Map Persona (Set Checksum)
agregarPersonas _ []     mp = mp
agregarPersonas c (p:ps) mp =
    let setC = case lookupM mp p of
                    Nothing -> emptyS
                    Just s  -> s
        nuevoSet = addS c setC
     in assocM p nuevoSet (agregarPersonas c ps mp)

{-
    Definicion:
        * domM O(C)
    Peor caso:
        O(C)
-}
todosLosProgramas (MkO mc _) = domM mc     

{-
    Definicion:
        * lookupM O(log C)
        * fromJust O(1)

    Peor caso:
        O(log C)
-}
-- precondicion: el Checksum debe corresponder a un programa del organizador.
autoresDe (MkO mc _) c = fromJust (lookupM mc c)

{-
    Definicion:
        * lookupM O(log P)
        * fromJust O(1)

    Peor caso:
        O(log P)
-}
-- precondicion: la persona debe existir en el organizador.
programasDe (MkO _ mp) p = fromJust (lookupM mp p)

{-
    Definicion:
        * lookupM O(log P)
        * fromJust O(1)
        * intersection O(C log C)
        * isEmptyS O(1)

    Justificacion:
        * Se buscan en el Map de personas los programas de cada persona.
        * Luego se intersectan ambos sets de checksums.
        * Finalmente se verifica si la interseccion es vacia o no.

    Peor caso:
        O(log P) + O(1) + O(log P) + O(1) + O(C log C) + O(1)
        = O(log P + C log C)
-}
-- precondicion: las personas deben ser distintas.
programaronJuntas (MkO _ mp) p1 p2 =
    let cs1 = fromJust (lookupM mp p1)
        cs2 = fromJust (lookupM mp p2)
     in not (isEmptyS (intersection cs1 cs2))

{-
    Definicion:
        * lookupM O(log P)
        * fromJust O(1)
        * sizeS O(1)

    Peor caso:
        O(log P)
-}
nroProgramasDePersona (MkO _ mp) p =
    sizeS (fromJust (lookupM mp p))

-------------------------------------------------------------------------
-- PUNTO C

data Organizador = MkO (Map Checksum (Set Persona))
                       (Map Persona (Set Checksum))
                       (Maybe Checksum)

-- * maxC = Nothing si el organizador no tiene programas.
-- * Si maxC = Just c, entonces c es un programa del organizador.
-- * Si maxC = Just c, entonces no existe otro programa del organizador
--   con mas autores que c.

{-
    Definicion:
        * acceso O(1)

    Peor caso:
        O(1)
-}
elMayorPrograma :: Organizador -> Maybe Checksum
elMayorPrograma (MkO _ _ maxC) = maxC

agregarPrograma (MkO mc mp maxC) c sp =
    let nuevoMC = assocM c sp mc
        nuevoMP = agregarPersonas c (set2list sp) mp
        nuevoMax = case maxC of
                        Nothing -> Just c
                        Just c' ->
                            if sizeS sp > sizeS (fromJust (lookupM mc c'))
                               then Just c
                               else maxC
     in MkO nuevoMC nuevoMP nuevoMax
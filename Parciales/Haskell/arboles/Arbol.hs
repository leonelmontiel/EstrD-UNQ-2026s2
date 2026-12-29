data Arbol a = Vacio | Nodo a (Arbol a) (Arbol a)
    deriving Show -- solo para probar en compilador
data Dir = Izq | Der
    deriving Show
data Celda = ConsCelda Int Int -- verdes Rojas
    deriving Show 

arbol1 :: Arbol Celda
arbol1 = Nodo (ConsCelda 1 5) Vacio Vacio

arbol2 :: Arbol Celda
arbol2 =
    Nodo (ConsCelda 0 1)
        (Nodo (ConsCelda 0 3) Vacio Vacio)
        Vacio

arbol3 :: Arbol Celda
arbol3 =
    Nodo (ConsCelda 0 2)
        Vacio
        (Nodo (ConsCelda 0 7) Vacio Vacio)

arbol4 :: Arbol Celda
arbol4 =
    Nodo (ConsCelda 0 1)
        (Nodo (ConsCelda 0 4)
            (Nodo (ConsCelda 0 2) Vacio Vacio)
            (Nodo (ConsCelda 0 6) Vacio Vacio)
        )
        (Nodo (ConsCelda 0 3)
            Vacio
            (Nodo (ConsCelda 0 8) Vacio Vacio)
        )

arbol5 :: Arbol Celda
arbol5 =
    Nodo (ConsCelda 0 1)
        (Nodo (ConsCelda 0 2)
            (Nodo (ConsCelda 0 3)
                (Nodo (ConsCelda 0 10) Vacio Vacio)
                Vacio
            )
            Vacio
        )
        (Nodo (ConsCelda 0 4) Vacio Vacio)


existeCamino :: [Dir] -> Arbol Celda -> Bool
existeCamino _      Vacio          = False
existeCamino []     _              = True
existeCamino (d:ds) (Nodo _ ti td) = if esIzq d 
                                        then existeCamino ds ti
                                        else existeCamino ds td

esIzq :: Dir -> Bool
esIzq Izq = True
esIzq _   = False

rojasDeCelda :: [Dir] -> Arbol Celda -> Int
rojasDeCelda _      Vacio          = 0
rojasDeCelda []     (Nodo c _ _)   = cantRojas c
rojasDeCelda (d:ds) (Nodo _ ti td) = if esIzq d 
                                        then rojasDeCelda ds ti
                                        else rojasDeCelda ds td

cantRojas :: Celda -> Int
cantRojas (ConsCelda _ r) = r


celdaConMasRojas :: Arbol Celda -> Celda
celdaConMasRojas Vacio = error "No hay celdas"
celdaConMasRojas (Nodo c ti td)
    | isEmptyT ti && isEmptyT td = c
    | isEmptyT ti                = conMasRojas c (celdaConMasRojas td)
    | isEmptyT td                = conMasRojas c (celdaConMasRojas ti)
    | otherwise                  = conMasRojas c
                                      (conMasRojas (celdaConMasRojas ti)
                                                   (celdaConMasRojas td))

isEmptyT :: Arbol a -> Bool
isEmptyT Vacio = True
isEmptyT _     = False

-- Proposito: Retorna la celda que tiene mas bolitas rojas
conMasRojas :: Celda -> Celda -> Celda
conMasRojas c1 c2 = if cantRojas c1 > cantRojas c2 then c1 else c2


vaciarCeldas :: [[Dir]] -> Arbol Celda -> Arbol Celda 
vaciarCeldas []       t = t
vaciarCeldas (ds:dss) t = vaciarCeldas dss (vaciarCeldaEn ds t)

vaciarCeldaEn :: [Dir] -> Arbol Celda -> Arbol Celda
vaciarCeldaEn _      Vacio          = Vacio
vaciarCeldaEn []     (Nodo _ ti td) = let celdaNueva = ConsCelda 0 0
                                        in Nodo celdaNueva ti td
vaciarCeldaEn (d:ds) (Nodo c ti td) = if esIzq d 
                                        then Nodo c (vaciarCeldaEn ds ti) td
                                        else Nodo c ti (vaciarCeldaEn ds td)


caminoMasLargo :: Arbol Celda -> [Dir] 
caminoMasLargo Vacio = []
caminoMasLargo (Nodo _ ti td)
    | isEmptyT ti && isEmptyT td = []
    | isEmptyT td                = Izq : caminoMasLargo ti
    | isEmptyT ti                = Der : caminoMasLargo td
    | length (caminoMasLargo ti) > length (caminoMasLargo td)
                                 = Izq : caminoMasLargo ti
    | otherwise                  = Der : caminoMasLargo td
data Jugador = Rojo | Amarillo
    deriving (Eq, Show)

data Resultado
    = EnCurso
    | Gano Jugador
    | Empate
    deriving (Eq, Show)

data ErrorJuego
    = DimensionesInvalidas
    | ColumnaFueraDeRango
    | ColumnaLlena
    | PartidaFinalizada
    deriving (Eq, Show)

type Columna = Int

-- Cada lista interna es una columna: la cabeza es el tope de la pila.
data Partida = Partida
    { filas :: Int
    , columnas :: Int
    , tablero :: [[Jugador]]
    , jugadorActual :: Jugador
    , resultado :: Resultado
    , cantidadJugadas :: Int
    } deriving (Eq, Show)
{-
INV.REP. de Partida:
- filas >= 4 y columnas >= 4.
- tablero tiene exactamente columnas listas.
- Cada lista representa una columna: su cabeza es el tope y su longitud
  no supera filas. Sus fichas ocupan las posiciones desde la fila 0
  (inferior), sin huecos.
- cantidadJugadas es la suma de las longitudes de las columnas.
- Al comenzar, jugadorActual es Rojo; luego de cada jugada válida se alterna.
- Si resultado es EnCurso, todavía no hay ganador y queda al menos una celda.
- Si resultado es Empate, el tablero está lleno y no hay ganador.
- Si resultado es Gano j, la última jugada formó cuatro o más fichas de j.
-}

crearPartida :: Int -> Int -> Either ErrorJuego Partida
crearPartida cantidadFilas cantidadColumnas =
    if cantidadFilas < 4 || cantidadColumnas < 4
        then Left DimensionesInvalidas
        else Right (Partida cantidadFilas cantidadColumnas
            (replicate cantidadColumnas []) Rojo EnCurso 0)
{- Siendo C la cantidad de columnas:
- Costo operacional: replicate crea C columnas vacías. O(C).
- Costo memoria: se crea la lista de C columnas y la partida. O(C).
-}

atMay :: Int -> [a] -> Maybe a
atMay indice elementos =
    if indice < 0
        then Nothing
        else case (indice, elementos) of
            (0, x:_) -> Just x
            (_, []) -> Nothing
            (n, _:resto) -> atMay (n - 1) resto
{- Siendo n la cantidad de elementos recorridos:
- Costo operacional: avanza por la lista hasta el índice o el final. O(n).
- Costo memoria auxiliar: la recursión usa O(n) espacio en el peor caso.
-}

fichaEn :: Partida -> Int -> Int -> Maybe Jugador
fichaEn partida fila columna =
    if fila < 0 || fila >= filas partida
        then Nothing
        else if columna < 0 || columna >= columnas partida
            then Nothing
            else case atMay columna (tablero partida) of
                Nothing -> Nothing
                Just fichas ->
                    atMay (length fichas - 1 - fila) fichas
{- Siendo C la cantidad de columnas y F la cantidad de filas:
- Costo operacional: busca la columna y luego recorre su pila para ubicar la
  fila. O(C + F).
- Costo memoria auxiliar: los recorridos recursivos usan O(C + F) en el peor
  caso. No se crea una copia del tablero.
-}

columnasConTopeDe :: Jugador -> Partida -> [Columna]
columnasConTopeDe jugador partida =
    columnasConTopeDeDesde jugador 0 (tablero partida)
{- Siendo C la cantidad de columnas:
- Costo operacional: revisa una vez cada columna. O(C).
- Costo memoria: la lista resultado puede contener hasta C índices. O(C).
-}

columnasConTopeDeDesde :: Jugador -> Columna -> [[Jugador]] -> [Columna]
columnasConTopeDeDesde _ _ [] = []
columnasConTopeDeDesde jugador indice (columna:resto) =
    case columna of
        [] -> columnasConTopeDeDesde jugador (indice + 1) resto
        ficha:_ ->
            if ficha == jugador
                then indice : columnasConTopeDeDesde
                    jugador (indice + 1) resto
                else columnasConTopeDeDesde jugador (indice + 1) resto

reemplazarColumna :: Int -> [Jugador] -> [[Jugador]] -> [[Jugador]]
reemplazarColumna _ _ [] = []
reemplazarColumna 0 nueva (_:resto) = nueva : resto
reemplazarColumna indice nueva (columna:resto) =
    columna : reemplazarColumna (indice - 1) nueva resto
{- Siendo c el índice de la columna:
- Costo operacional: copia el prefijo hasta la columna a reemplazar. O(c).
- Costo memoria: se crea una lista nueva para ese prefijo. O(c).
-}

turnoSiguiente :: Jugador -> Jugador
turnoSiguiente Rojo = Amarillo
turnoSiguiente Amarillo = Rojo
{- Costo operacional y memoria auxiliar: O(1). -}

jugar :: Columna -> Partida -> Either ErrorJuego Partida
jugar columna partida =
    if resultado partida /= EnCurso
        then Left PartidaFinalizada
        else if columna < 0 || columna >= columnas partida
            then Left ColumnaFueraDeRango
            else case atMay columna (tablero partida) of
                Nothing -> Left ColumnaFueraDeRango
                Just fichas ->
                    if length fichas >= filas partida
                        then Left ColumnaLlena
                        else jugarEnColumna columna fichas partida
{- Siendo C la cantidad de columnas y F la cantidad de filas:
- Costo operacional: buscar y reemplazar la columna cuesta O(C), y obtener
  la altura de esa pila cuesta O(F). La detección del ganador domina y cuesta
  O((C + F)^2). Total: O((C + F)^2).
- Costo memoria: se crea una nueva lista de columnas cuyo prefijo puede medir
  C; se comparte el resto del tablero. Los recorridos para detectar ganador
  usan hasta O(C + F) espacio auxiliar.
- La partida recibida no se modifica: se devuelve una nueva partida.
-}

jugarEnColumna :: Columna -> [Jugador] -> Partida -> Either ErrorJuego Partida
jugarEnColumna columna fichas partida =
    let jugador = jugadorActual partida
        fila = length fichas
        tableroNuevo =
            reemplazarColumna columna (jugador:fichas) (tablero partida)
        jugadasNuevas = cantidadJugadas partida + 1
        resultadoNuevo =
            resultadoDeJugada
                (filas partida)
                (columnas partida)
                tableroNuevo
                fila
                columna
                jugador
                jugadasNuevas
    in Right
        (Partida
            (filas partida)
            (columnas partida)
            tableroNuevo
            (turnoSiguiente jugador)
            resultadoNuevo
            jugadasNuevas)

resultadoDeJugada
    :: Int -> Int -> [[Jugador]] -> Int -> Int -> Jugador -> Int -> Resultado
resultadoDeJugada cantidadFilas cantidadColumnas celdas fila columna jugador jugadas =
    if hayCuatro cantidadFilas cantidadColumnas celdas fila columna jugador
        then Gano jugador
        else if jugadas == cantidadFilas * cantidadColumnas
            then Empate
            else EnCurso

hayCuatro :: Int -> Int -> [[Jugador]] -> Int -> Int -> Jugador -> Bool
hayCuatro cantidadFilas cantidadColumnas celdas fila columna jugador =
    revisarDirecciones
        [(1, 0), (0, 1), (1, 1), (1, -1)]
        cantidadFilas
        cantidadColumnas
        celdas
        fila
        columna
        jugador
{- Siendo C la cantidad de columnas y F la cantidad de filas:
- Revisa cuatro direcciones. En cada una recorre a lo sumo F + C posiciones;
  cada consulta de celda cuesta O(C + F). Costo operacional:
  O((C + F)^2).
- Costo memoria auxiliar: la recursión de conteo usa O(C + F).
-}

revisarDirecciones
    :: [(Int, Int)] -> Int -> Int -> [[Jugador]] -> Int -> Int -> Jugador -> Bool
revisarDirecciones direcciones cantidadFilas cantidadColumnas celdas fila columna jugador =
    case direcciones of
        [] -> False
        (deltaFila, deltaColumna):resto ->
            if formaCuatro
                cantidadFilas
                cantidadColumnas
                celdas
                fila
                columna
                jugador
                deltaFila
                deltaColumna
                then True
                else revisarDirecciones
                    resto
                    cantidadFilas
                    cantidadColumnas
                    celdas
                    fila
                    columna
                    jugador

formaCuatro
    :: Int -> Int -> [[Jugador]] -> Int -> Int -> Jugador -> Int -> Int -> Bool
formaCuatro cantidadFilas cantidadColumnas celdas fila columna jugador deltaFila deltaColumna =
    1
        + contarDireccion
            cantidadFilas cantidadColumnas celdas fila columna jugador
            deltaFila deltaColumna
        + contarDireccion
            cantidadFilas cantidadColumnas celdas fila columna jugador
            (-deltaFila) (-deltaColumna)
        >= 4

contarDireccion
    :: Int -> Int -> [[Jugador]] -> Int -> Int -> Jugador -> Int -> Int -> Int
contarDireccion cantidadFilas cantidadColumnas celdas fila columna jugador deltaFila deltaColumna =
    contarDesde
        cantidadFilas
        cantidadColumnas
        celdas
        (fila + deltaFila)
        (columna + deltaColumna)
        jugador
        deltaFila
        deltaColumna

contarDesde
    :: Int -> Int -> [[Jugador]] -> Int -> Int -> Jugador -> Int -> Int -> Int
contarDesde cantidadFilas cantidadColumnas celdas fila columna jugador deltaFila deltaColumna =
    case fichaEnTablero cantidadFilas cantidadColumnas celdas fila columna of
        Nothing -> 0
        Just ficha ->
            if ficha == jugador
                then 1 + contarDesde
                    cantidadFilas
                    cantidadColumnas
                    celdas
                    (fila + deltaFila)
                    (columna + deltaColumna)
                    jugador
                    deltaFila
                    deltaColumna
                else 0

fichaEnTablero
    :: Int -> Int -> [[Jugador]] -> Int -> Int -> Maybe Jugador
fichaEnTablero cantidadFilas cantidadColumnas celdas fila columna =
    if fila < 0 || fila >= cantidadFilas
        then Nothing
        else if columna < 0 || columna >= cantidadColumnas
            then Nothing
            else case atMay columna celdas of
                Nothing -> Nothing
                Just fichas ->
                    atMay (length fichas - 1 - fila) fichas
{- Siendo C la cantidad de columnas y F la cantidad de filas:
- Costo operacional: accede a la columna y recorre su pila. O(C + F).
- Costo memoria auxiliar: O(C + F) por los recorridos recursivos.
-}

-- Pruebas ejecutables

exigir :: String -> Bool -> IO ()
exigir descripcion condicion =
    if condicion
        then pure ()
        else error ("Fallo: " ++ descripcion)

jugarVarias :: [Columna] -> Partida -> Partida
jugarVarias [] partida = partida
jugarVarias (columna:resto) partida =
    case jugar columna partida of
        Left err -> error ("Jugada de prueba invalida: " ++ show err)
        Right partidaNueva -> jugarVarias resto partidaNueva

partidaDesde :: Int -> Int -> [Columna] -> Partida
partidaDesde cantidadFilas cantidadColumnas jugadas =
    case crearPartida cantidadFilas cantidadColumnas of
        Left err -> error ("No se pudo crear la partida: " ++ show err)
        Right partida -> jugarVarias jugadas partida
{- Modelo de parcial resuelto: Videoclub en Haskell.

   Temas: tipos algebraicos, TADs, listas, recursión estructural y Maybe.
   No se modelan punteros ni arrays mutables: el catálogo es un TAD funcional
   representado con una lista. Los préstamos y el historial también se
   representan con listas persistentes.
-}

data Pelicula = Pelicula
    { idPelicula :: Int
    , tituloPelicula :: String
    } deriving (Eq, Show)

data Prestamo = Prestamo Int Int
    deriving (Eq, Show)

data Catalogo = Catalogo Int [Pelicula]
    deriving (Eq, Show)

data Prestamos = Prestamos Int [Prestamo]
    deriving (Eq, Show)

data Historial = Historial Int [Int]
    deriving (Eq, Show)

data Videoclub = Videoclub Catalogo Prestamos Historial
    deriving (Eq, Show)

{-
INV.REP. de Catalogo:
- La cantidad almacenada coincide con la longitud de la lista.
- Los ids son positivos, los titulos no son vacios y no hay ids repetidos.
- Las peliculas conservan el orden en que fueron agregadas.

INV.REP. de Prestamos:
- La cantidad almacenada coincide con la longitud de la lista.
- Cada id de pelicula aparece a lo sumo una vez y cada id de socio es positivo.
- Cada pelicula prestada pertenece al catalogo.

INV.REP. de Historial:
- La cantidad almacenada coincide con la longitud de la lista.
- La cabeza es la devolucion mas reciente; el final es la mas antigua.

INV.REP. de Videoclub:
- Cada componente satisface su invariante.
- Los componentes son valores inmutables. Una operacion produce un valor
  nuevo y puede compartir las partes que no cambian.
-}

-- ---------------- IMPLEMENTADOR DE LOS TADs ----------------

crearVideoclub :: Videoclub
crearVideoclub =
    Videoclub
        (Catalogo 0 [])
        (Prestamos 0 [])
        (Historial 0 [])
{- Costo operacional y memoria: crea tres encabezados vacios. O(1). -}

peliculasCatalogo :: Catalogo -> [Pelicula]
peliculasCatalogo (Catalogo _ peliculas) = peliculas

prestamosActivos :: Prestamos -> [Prestamo]
prestamosActivos (Prestamos _ prestamos) = prestamos

devolucionesRecientes :: Historial -> [Int]
devolucionesRecientes (Historial _ devoluciones) = devoluciones

catalogoDe :: Videoclub -> Catalogo
catalogoDe (Videoclub catalogo _ _) = catalogo

prestamosDe :: Videoclub -> Prestamos
prestamosDe (Videoclub _ prestamos _) = prestamos

historialDe :: Videoclub -> Historial
historialDe (Videoclub _ _ historial) = historial

buscarPelicula :: Int -> [Pelicula] -> Maybe Pelicula
buscarPelicula _ [] = Nothing
buscarPelicula idBuscado (pelicula:resto) =
    if idBuscado == idPelicula pelicula
        then Just pelicula
        else buscarPelicula idBuscado resto
{- Siendo m la cantidad de peliculas del catalogo:
- Se recorren hasta m elementos y cada comparacion cuesta O(1). O(m).
- La recursion usa O(m) espacio en el peor caso. -}

agregarAlFinal :: Pelicula -> [Pelicula] -> [Pelicula]
agregarAlFinal pelicula [] = [pelicula]
agregarAlFinal pelicula (actual:resto) =
    actual : agregarAlFinal pelicula resto
{- Siendo m la longitud de la lista:
- Se reconstruye el prefijo completo y se agrega un nodo. O(m) tiempo y
  O(m) espacio nuevo.
-}

eliminarPeliculaDeLista :: Int -> [Pelicula] -> Maybe [Pelicula]
eliminarPeliculaDeLista _ [] = Nothing
eliminarPeliculaDeLista idBuscado (pelicula:resto) =
    if idBuscado == idPelicula pelicula
        then Just resto
        else case eliminarPeliculaDeLista idBuscado resto of
            Nothing -> Nothing
            Just restoSinPelicula -> Just (pelicula:restoSinPelicula)
{- Siendo m la longitud de la lista:
- Se busca el id. Si se encuentra, se reconstruye el prefijo anterior.
  O(m) tiempo y O(m) espacio nuevo en el peor caso.
- El sufijo que no cambia se comparte con la lista original. -}

estaPrestada :: Int -> [Prestamo] -> Bool
estaPrestada _ [] = False
estaPrestada idBuscado (Prestamo idActual _:resto) =
    if idBuscado == idActual
        then True
        else estaPrestada idBuscado resto
{- Siendo p la cantidad de prestamos:
- Se recorren hasta p elementos. O(p) tiempo y O(p) espacio de recursion. -}

eliminarPrestamoDeLista :: Int -> [Prestamo] -> Maybe [Prestamo]
eliminarPrestamoDeLista _ [] = Nothing
eliminarPrestamoDeLista idBuscado (Prestamo idActual idSocio:resto) =
    if idBuscado == idActual
        then Just resto
        else case eliminarPrestamoDeLista idBuscado resto of
            Nothing -> Nothing
            Just restoSinPrestamo ->
                Just (Prestamo idActual idSocio:restoSinPrestamo)
{- Siendo p la cantidad de prestamos:
- Se busca el id y se reconstruye el prefijo anterior. O(p) tiempo y O(p)
  espacio nuevo en el peor caso.
-}

-- ---------------- OPERACIONES PUBLICAS DEL VIDECLUB ----------------

cantidadPeliculas :: Videoclub -> Int
cantidadPeliculas (Videoclub (Catalogo cantidad _) _ _) = cantidad
{- El contador se consulta directamente. Costo operacional y memoria: O(1). -}

listarPeliculas :: Videoclub -> [Pelicula]
listarPeliculas videoclub =
    peliculasCatalogo (catalogoDe videoclub)
{- Devuelve la lista inmutable del catalogo sin recorrerla ni copiarla. O(1).
   Si el usuario consume la lista completa, esa lectura cuesta O(m). -}

agregarPelicula :: Pelicula -> Videoclub -> Maybe Videoclub
agregarPelicula pelicula (Videoclub (Catalogo cantidad peliculas) prestamos historial) =
    if idPelicula pelicula <= 0 || null (tituloPelicula pelicula)
        then Nothing
        else case buscarPelicula (idPelicula pelicula) peliculas of
            Just _ -> Nothing
            Nothing ->
                Just
                    (Videoclub
                        (Catalogo
                            (cantidad + 1)
                            (agregarAlFinal pelicula peliculas))
                        prestamos
                        historial)
{- Siendo m la cantidad de peliculas:
- buscarPelicula cuesta O(m) y agregarAlFinal cuesta O(m). Total O(m).
- Se crea una lista nueva de hasta m nodos; las otras dos estructuras se
  comparten. Espacio nuevo O(m).
- Nothing indica id o titulo invalido, o id duplicado. -}

consultarPelicula :: Int -> Videoclub -> Maybe Pelicula
consultarPelicula idBuscado videoclub =
    buscarPelicula idBuscado (peliculasCatalogo (catalogoDe videoclub))
{- Siendo m la cantidad de peliculas:
- Recorre el catalogo hasta encontrar el id o llegar al final. O(m).
- Usa O(m) espacio de recursion en el peor caso.
- Nothing representa que no hay una pelicula con ese id. -}

eliminarPelicula :: Int -> Videoclub -> Maybe Videoclub
eliminarPelicula idBuscado videoclub =
    if estaPrestada idBuscado (prestamosActivos (prestamosDe videoclub))
        then Nothing
        else case eliminarPeliculaDeLista
                idBuscado (peliculasCatalogo (catalogoDe videoclub)) of
            Nothing -> Nothing
            Just peliculasNuevas ->
                case videoclub of
                    Videoclub (Catalogo cantidad _) prestamos historial ->
                        Just
                            (Videoclub
                                (Catalogo (cantidad - 1) peliculasNuevas)
                                prestamos
                                historial)
{- Siendo m la cantidad de peliculas y p la cantidad de prestamos:
- Busca en prestamos y en el catalogo; puede reconstruir el prefijo del
  catalogo. O(m+p).
- El espacio nuevo es O(m) en el peor caso.
- Nothing indica que la pelicula no existe o tiene un prestamo activo. -}

cantidadPrestamos :: Videoclub -> Int
cantidadPrestamos (Videoclub _ (Prestamos cantidad _) _) = cantidad
{- El contador se consulta directamente. Costo operacional y memoria: O(1). -}

prestarPelicula :: Int -> Int -> Videoclub -> Maybe Videoclub
prestarPelicula idPeliculaBuscada idSocio videoclub =
    if idPeliculaBuscada <= 0 || idSocio <= 0
        then Nothing
        else case consultarPelicula idPeliculaBuscada videoclub of
            Nothing -> Nothing
            Just _ ->
                if estaPrestada
                    idPeliculaBuscada
                    (prestamosActivos (prestamosDe videoclub))
                    then Nothing
                    else
                        case videoclub of
                            Videoclub catalogo (Prestamos cantidad prestamos) historial ->
                                Just
                                    (Videoclub
                                        catalogo
                                        (Prestamos
                                            (cantidad + 1)
                                            (Prestamo idPeliculaBuscada idSocio : prestamos))
                                        historial)
{- Siendo m la cantidad de peliculas y p la cantidad de prestamos:
- Consulta el catalogo y recorre los prestamos. O(m+p).
- Se agrega un nodo al frente de la lista; espacio nuevo O(1).
- Nothing indica ids invalidos, pelicula inexistente o ya prestada. -}

devolverPelicula :: Int -> Videoclub -> Maybe Videoclub
devolverPelicula idPeliculaBuscada videoclub =
    case videoclub of
        Videoclub catalogo (Prestamos cantidad prestamos) (Historial cantidadDev historial) ->
            case eliminarPrestamoDeLista idPeliculaBuscada prestamos of
                Nothing -> Nothing
                Just prestamosNuevos ->
                    Just
                        (Videoclub
                            catalogo
                            (Prestamos (cantidad - 1) prestamosNuevos)
                            (Historial
                                (cantidadDev + 1)
                                (idPeliculaBuscada : historial)))
{- Siendo p la cantidad de prestamos e h la cantidad de devoluciones:
- Busca y elimina el prestamo: O(p) tiempo y O(p) espacio nuevo en el peor
  caso. Agregar al historial mas reciente es O(1).
- Nothing indica que esa pelicula no tiene un prestamo activo. -}

cantidadDevoluciones :: Videoclub -> Int
cantidadDevoluciones (Videoclub _ _ (Historial cantidad _)) = cantidad
{- El contador se consulta directamente. Costo operacional y memoria: O(1). -}

historialAntiguoANuevo :: Videoclub -> [Int]
historialAntiguoANuevo videoclub =
    reverse
        (devolucionesRecientes (historialDe (videoclub)))
{- Siendo h la cantidad de devoluciones:
- reverse recorre la lista y construye otra lista. O(h) tiempo y O(h) espacio.
-}

historialNuevoAAntiguo :: Videoclub -> [Int]
historialNuevoAAntiguo videoclub =
    devolucionesRecientes (historialDe videoclub)
{- Devuelve la lista almacenada sin recorrerla ni copiarla. O(1).
   Consumir todos sus elementos cuesta O(h). -}

ultimaDevolucion :: Videoclub -> Maybe Int
ultimaDevolucion videoclub =
    case devolucionesRecientes (historialDe videoclub) of
        [] -> Nothing
        idDevuelto:_ -> Just idDevuelto
{- Consulta la cabeza del historial. Costo operacional y memoria: O(1).
   Nothing indica que todavia no hubo devoluciones. -}

-- ---------------- USUARIO DEL TAD VIDECLUB ----------------

esJust :: Maybe a -> Bool
esJust Nothing = False
esJust (Just _) = True
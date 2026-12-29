module BusquedasPorFiltro where

{- Parcial: Busquedas por filtro.

   Ejercicio 1: se define una funcion de usuario que entrega hasta N pares
   (nombre de producto, precio) de una busqueda.

   Ejercicio 2: se definen los invariantes de representacion de Busqueda.

   Ejercicio 3: se implementan registrar y filtrar con la representacion
   propuesta.
-}

-- ---------------- MAP ----------------

data Map k v =
    MEmpty
    | MNode k v Int (Map k v) (Map k v)
    deriving (Eq, Show)

emptyM :: Map k v
emptyM = MEmpty
{- Crea un mapa vacio. Costo O(1). -}

alturaM :: Map k v -> Int
alturaM MEmpty = 0
alturaM (MNode _ _ altura _ _) = altura
{- Consulta la altura guardada. Costo O(1). -}

crearNodoM :: k -> v -> Map k v -> Map k v -> Map k v
crearNodoM clave valor izquierdo derecho =
    MNode clave valor
        (1 + max (alturaM izquierdo) (alturaM derecho))
        izquierdo
        derecho
{- Calcula una altura a partir de las alturas de los hijos. Costo O(1). -}

factorM :: Ord k => Map k v -> Int
factorM MEmpty = 0
factorM (MNode _ _ _ izquierdo derecho) =
    alturaM izquierdo - alturaM derecho
{- Consulta dos alturas guardadas. Costo O(1). -}

rotarDerechaM :: Ord k => Map k v -> Map k v
rotarDerechaM
    (MNode clave valor _ (MNode claveIzq valorIzq _ subIzq subMedio) derecho) =
        crearNodoM claveIzq valorIzq subIzq
            (crearNodoM clave valor subMedio derecho)
rotarDerechaM mapa = mapa
{- Reconstruye como mucho dos niveles. Costo O(1). -}

rotarIzquierdaM :: Ord k => Map k v -> Map k v
rotarIzquierdaM
    (MNode clave valor _ izquierdo
        (MNode claveDer valorDer _ subMedio subDer)) =
            crearNodoM claveDer valorDer
                (crearNodoM clave valor izquierdo subMedio)
                subDer
rotarIzquierdaM mapa = mapa
{- Reconstruye como mucho dos niveles. Costo O(1). -}

rebalancearM :: Ord k => Map k v -> Map k v
rebalancearM MEmpty = MEmpty
rebalancearM (MNode clave valor _ izquierdo derecho) =
    let nodo = crearNodoM clave valor izquierdo derecho
        factor = factorM nodo
    in if factor > 1
        then if factorM izquierdo >= 0
            then rotarDerechaM nodo
            else rotarDerechaM
                (crearNodoM clave valor (rotarIzquierdaM izquierdo) derecho)
        else if factor < (-1)
            then if factorM derecho <= 0
                then rotarIzquierdaM nodo
                else rotarIzquierdaM
                    (crearNodoM clave valor izquierdo (rotarDerechaM derecho))
            else nodo
{- Todas las operaciones consultadas son constantes y puede haber una
   doble rotacion. Costo O(1). -}

lookupM :: Ord k => k -> Map k v -> Maybe v
lookupM _ MEmpty = Nothing
lookupM claveBuscada (MNode clave valor _ izquierdo derecho) =
    if claveBuscada == clave
        then Just valor
        else if claveBuscada < clave
            then lookupM claveBuscada izquierdo
            else lookupM claveBuscada derecho
{- Siendo K la cantidad de claves del Map:
   sigue una sola rama. Costo O(log K). -}

assocM :: Ord k => k -> v -> Map k v -> Map k v
assocM clave valor MEmpty =
    crearNodoM clave valor MEmpty MEmpty
assocM clave valor (MNode claveActual valorActual _ izquierdo derecho) =
    if clave == claveActual
        then crearNodoM claveActual valor izquierdo derecho
        else if clave < claveActual
            then rebalancearM
                (crearNodoM claveActual valorActual
                    (assocM clave valor izquierdo)
                    derecho)
            else rebalancearM
                (crearNodoM claveActual valorActual
                    izquierdo
                    (assocM clave valor derecho))
{- Siendo K la cantidad de claves del Map:
   recorre una rama y rebalancea los nodos reconstruidos.
   Costo O(log K). -}

deleteM :: Ord k => k -> Map k v -> Map k v
deleteM _ MEmpty = MEmpty
deleteM claveBuscada (MNode clave valor _ izquierdo derecho) =
    if claveBuscada < clave
        then rebalancearM
            (crearNodoM clave valor (deleteM claveBuscada izquierdo) derecho)
        else if claveBuscada > clave
            then rebalancearM
                (crearNodoM clave valor izquierdo
                    (deleteM claveBuscada derecho))
            else sacarNodoM izquierdo derecho
{- Siendo K la cantidad de claves del Map:
   busca y elimina en una rama y rebalancea hacia arriba.
   Costo O(log K). -}

sacarNodoM :: Ord k => Map k v -> Map k v -> Map k v
sacarNodoM MEmpty derecho = derecho
sacarNodoM izquierdo MEmpty = izquierdo
sacarNodoM izquierdo derecho =
    let minimoDerecho = minimoM derecho
        derechoSinMinimo = deleteM minimoDerecho derecho
    in case lookupM minimoDerecho derecho of
        Nothing -> izquierdo
        Just valor ->
            rebalancearM
                (crearNodoM minimoDerecho valor izquierdo derechoSinMinimo)
{- Cuando el nodo tiene dos hijos, busca el minimo y elimina una clave
   en una rama derecha. Costo O(log K). -}

minimoM :: Ord k => Map k v -> k
minimoM MEmpty = error "minimoM: el Map esta vacio"
minimoM (MNode clave _ _ MEmpty _) = clave
minimoM (MNode _ _ _ izquierdo _) = minimoM izquierdo
{- Sigue el hijo izquierdo hasta llegar al minimo.
   Siendo K la cantidad de claves, costo O(log K). -}

keysM :: Map k v -> [k]
keysM mapa = keysMCon mapa []

keysMCon :: Map k v -> [k] -> [k]
keysMCon MEmpty acumulado = acumulado
keysMCon (MNode clave _ _ izquierdo derecho) acumulado =
    keysMCon izquierdo (clave : keysMCon derecho acumulado)
{- Siendo K la cantidad de claves del Map:
   visita cada nodo una vez y agrega una clave con (:) .
   Costo O(K). -}

{-
INV.REP. del Map:
- Es un AVL: diferencia de alturas entre hijos a lo sumo uno.
- En cada nodo, todas las claves del izquierdo son menores y todas las del
  derecho son mayores.
- Cada clave aparece una sola vez y la altura guardada es correcta.

Costo de lookupM, assocM y deleteM: O(log K), siendo K la cantidad de claves.
keysM recorre todas las claves. O(K).
-}

-- ---------------- FILTROS ----------------

data Filtro =
      MenorA String Int
    | MayorA String Int
    | IgualA String Int
    | DistintoA String Int
    deriving (Eq, Show)

mkMenorA :: String -> Int -> Filtro
mkMenorA atributo numero = MenorA atributo numero
{- Construye el filtro. Costo O(1). -}

mkMayorA :: String -> Int -> Filtro
mkMayorA atributo numero = MayorA atributo numero
{- Construye el filtro. Costo O(1). -}

mkIgualA :: String -> Int -> Filtro
mkIgualA atributo numero = IgualA atributo numero
{- Construye el filtro. Costo O(1). -}

mkDistintoA :: String -> Int -> Filtro
mkDistintoA atributo numero = DistintoA atributo numero
{- Construye el filtro. Costo O(1). -}

aplica :: Filtro -> Map String Int -> Bool
aplica (MenorA atributo numero) atributos =
    case lookupM atributo atributos of
        Nothing -> False
        Just valor -> valor < numero
aplica (MayorA atributo numero) atributos =
    case lookupM atributo atributos of
        Nothing -> False
        Just valor -> valor > numero
aplica (IgualA atributo numero) atributos =
    case lookupM atributo atributos of
        Nothing -> False
        Just valor -> valor == numero
aplica (DistintoA atributo numero) atributos =
    case lookupM atributo atributos of
        Nothing -> False
        Just valor -> valor /= numero

{-
Si A es la cantidad de atributos del producto:
aplica realiza un lookup en el Map de atributos. Costo O(log A).
-}

-- ---------------- BUSQUEDA ----------------

data Busqueda =
    B (Map String (Map String Int))
      [Filtro]
    deriving (Eq, Show)

{- INV.REP. de Busqueda:
- Cada clave del primer Map es el nombre de un producto.
- Cada nombre aparece una sola vez.
- El Map asociado a un producto contiene su atributo "precio".
- El segundo componente guarda los filtros aplicados, en el orden en que
  fueron agregados.
- El primer Map contiene solamente los productos que cumplen todos los filtros
  que aparecen en el segundo componente.
-}

emptyB :: Busqueda
emptyB = B emptyM []
{- Crea una busqueda sin productos y sin filtros. Costo O(1). -}

registrar :: String -> Int -> Map String Int -> Busqueda -> Busqueda
registrar nombre precio atributos (B productos filtros) =
    let atributosConPrecio = assocM "precio" precio atributos
    in B (assocM nombre atributosConPrecio productos) filtros

{-
Siendo P la cantidad de productos de la busqueda y A la cantidad de atributos
del producto registrado:
- agregar el precio al Map de atributos cuesta O(log A);
- registrar el producto en el Map principal cuesta O(log P).
Por lo tanto registrar cuesta O(log A + log P).
-}

filtrar :: Filtro -> Busqueda -> Busqueda
filtrar filtro (B productos filtros) =
    B (filtrarProductos filtro (keysM productos) productos emptyM)
      (filtro:filtros)
{- Siendo P la cantidad de productos y A la cantidad maxima de atributos:
   obtiene las claves, recorre los productos y aplica el filtro.
   Costo O(P * (log P + log A)). -}

filtrarProductos ::
    Filtro ->
    [String] ->
    Map String (Map String Int) ->
    Map String (Map String Int) ->
    Map String (Map String Int)
filtrarProductos _ [] _ resultado = resultado
filtrarProductos filtro (nombre:nombres) productos resultado =
    case lookupM nombre productos of
        Nothing ->
            filtrarProductos filtro nombres productos resultado
        Just atributos ->
            if aplica filtro atributos
                then filtrarProductos
                    filtro
                    nombres
                    productos
                    (assocM nombre atributos resultado)
                else filtrarProductos filtro nombres productos resultado
{- Recorre a lo sumo P nombres.
   Por cada nombre hace un lookup en el Map principal, aplica el filtro
   con costo O(log A) y puede insertar el resultado con costo O(log P).
   Costo O(P * (log P + log A)). -}

siguiente :: Busqueda -> (Maybe (String, Int), Busqueda)
siguiente (B productos filtros) =
    case keysM productos of
        [] -> (Nothing, B productos filtros)
        nombre:nombres -> siguienteProducto nombre (B productos filtros)
{- Siendo P la cantidad de productos y A la cantidad de atributos:
   keysM cuesta O(P), lookupM del producto cuesta O(log P),
   lookupM del precio cuesta O(log A) y deleteM cuesta O(log P).
   Costo O(P + log P + log A), es decir O(P + log A). -}

siguienteProducto ::
    String ->
    Busqueda ->
    (Maybe (String, Int), Busqueda)
siguienteProducto nombre (B productos filtros) =
    case lookupM nombre productos of
        Nothing -> (Nothing, B productos filtros)
        Just atributos ->
            case lookupM "precio" atributos of
                Nothing -> (Nothing, B productos filtros)
                Just precio ->
                    ( Just (nombre, precio)
                    , B (deleteM nombre productos) filtros
                    )
{- Consulta el producto elegido y su atributo precio.
   Luego elimina el producto del Map.
   Costo O(log P + log A). -}

-- ---------------- EJERCICIO 1: USUARIO ----------------

alguienTieneN :: Busqueda -> Int -> [(String, Int)]
alguienTieneN busqueda numero =
    if numero <= 0
        then []
        else case siguiente busqueda of
            (Nothing, _) -> []
            (Just par, busquedaNueva) ->
                par : alguienTieneN busquedaNueva (numero - 1)

{-
Siendo P la cantidad de productos y A la cantidad maxima de atributos:
- en cada paso se usa siguiente;
- se hacen como mucho n pasos;
- si quedan menos de n productos, se corta al llegar a Nothing.
Por lo tanto, para la version pedida con n como argumento:
O(n * (P + log P + log A)).

En la imagen se espera ademas que, si hay menos de N productos, se devuelva
la cantidad disponible. Esta implementacion hace exactamente eso.
-}

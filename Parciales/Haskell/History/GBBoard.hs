type Coord = (Int, Int)            -- (Columna, Fila)
type Cell  = (Int, Int, Int, Int)  -- Negro - Azul - Verde - Rojo
data ChangeType = NoChange         -- El valor inicial de la historia de cambios
                | ChangeCell Coord -- Un cambio en la celda de la coord dada
                | HeadChange       -- Un cambio en la pos del cabezal

data Dir   = Norte | Este | Oeste | Sur
data Color = Negro | Azul | Verde | Rojo

data History a = H a [a] [a] -- current prev future (prev y future funcionan como una pila)
{-  INV.REP: Sea (H c prev future)
     - c es el valor actual.
     - prev tiene la pila de historias anteriores con el mas reciente primero
        * al agregar un elemento a c, el anterior pasa a la pila de prev
        * al hacer redo el actual pasa a la pila de prev, y el primero de future pasa a c
     - future es la pila de historias futuras, con el ultimo estado deshecho delante
        * al hacer undo, c pasa a la pila de future
-}

-- INTERFAZ History
newH     :: a -> History a              -- O(1)
register :: a -> History a -> History a -- O(1)
current  :: History a -> a              -- O(1)
undo     :: History a -> History a      -- O(1)
redo     :: History a -> History a      -- O(1)

-- Funciones disponibles                       COSTOS: Solo Dios sabe
ponerEn      :: Color -> Cell -> Cell
nroBolitasEn :: Color -> Cell -> Int
puedeMoverA  :: Coord -> Dir -> Coord -> Bool
moverA       :: Coord -> Dir -> Coord -> Coord -- PARCIAL

data GBBoard = GBB Coord                      -- Tamaño del tablero
                   (History Coord)            -- La historia del cabezal
                   (Map Coord (History Cell)) -- La historia de cada celda modificada
                   (History ChangeType)       -- La historia de todos los cambios
{-  INV.REP: 
   Sea (GBB size head cells changes), con size = (x, y):

    - x > 0 e y > 0.
    - current head es una coordenada válida dentro del tablero:
        0 <= fst (current head) < x
        0 <= snd (current head) < y
    - Toda coordenada c almacenada como clave en cells es válida dentro del tablero:
        0 <= fst c < x
        0 <= snd c < y
    - Por cada cambio HeadChange registrado en changes, existe un cambio correspondiente
        en la historia head.
    - Por cada cambio ChangeCell c registrado en changes, existe un cambio correspondiente
        en la historia asociada a c dentro de cells.
    - Si aparece ChangeCell c en changes, entonces la coordenada c debe existir como clave en cells.
    - La secuencia de cambios registrada en changes debe estar sincronizada con las historias
        particulares afectadas (head o alguna celda de cells).
    - NoChange aparece una única vez en la historia changes, como cambio inicial,
        y representa el estado en el que todavía no se realizó ningún cambio.
    - Las celdas que nunca fueron modificadas no aparecen como claves en cells.
-}

-- C representa la cantidad maxima de celdas modificadas en el tablero
emptyGBB   :: Int -> Int -> GBBoard       -- O(1)
poner      :: Color -> GBBoard -> GBBoard -- O(log C)
mover      :: Dir -> GBBoard -> GBBoard   -- O(1) -- PARCIAL
nroBolitas :: Color -> GBBoard -> Int     -- O(log C)
puedeMover :: Dir -> GBBoard -> Bool      -- O(1)
undo       :: GBBoard -> GBBoard          -- O(log C)
redo       :: GBBoard -> GBBoard          -- O(log C)

-- X representa la cantidad de coordenadas en el Map
-- C = X porque representa la cantidad de celdas modificadas, la cual se encuentran en el Map
{-  
    COSTOS:
     - Crear un par O(1)
     - newH O(1) x2
     - emptyM O(1)
    PEOR CASO: O(1)
-}
emptyGBB x y = if x > 0 && y > 0 then GBB (x, y) 
                                        (newH (0, 0))
                                        emptyM
                                        (newH NoChange)
                                 else error "Los valores deben ser mayor a Cero"

{-
    COSTOS: 
     - current O(1)
     - ponerEnM O(log X)
     - register O(1)
    PEOR CASO: O(log C)
    JUSTIFICACION: X = C (line 55)
-}
poner c (GBB size head cells changes) = 
    let pos = current head
     in GBB size 
            head 
            (ponerEnM c pos cells) 
            (register (ChangeCell pos) changes)

{-
    COSTOS:
     - lookupM O(log X)
     - assocM O(log X)
     - newH O(1)
     - register O(1)
     - ponerEn O(1)
     - emptyCell O(1)
     - current O(1)
    PEOR CASO: (log X + log X) = O(log X)
-}
ponerEnM :: Color -> Coord -> Map Coord (History Cell) -> Map Coord (History Cell)
ponerEnM c head cells = case lookupM head cells of
                            Nothing -> assocM head (newH (ponerEn c emptyCell)) cells
                            Just hc -> assocM head (register (ponerEn c (current hc)) hc) cells

ponerEn :: Color -> Cell -> Cell -- O(1)
ponerEn Negro (n, a, v, r) = (n + 1,a, v, r)
ponerEn Azul  (n, a, v, r) = (n, a + 1, v, r)
ponerEn Verde (n, a, v, r) = (n, a, v + 1, r)
ponerEn Rojo  (n, a, v, r) = (n, a, v ,r + 1)

emptyCell :: Cell -- O(1)
emptyCell = (0, 0, 0, 0)

mover d (GBB size head cells changes) = 
    let pos = current head
     in GBB size  (register (moverA size d pos) head)
            cells (register HeadChange changes)

{-
    COSTOS:
     - current O(1)
     - lookupM O(log X)
     - nroBolitasEn O(1)
    PEOR CASO: log C
    JUSTIFICACION: X = C (line 55)
-}
nroBolitas c (GBB _ head cells _) = 
    let pos = current head
     in case lookupM pos cells of
            Nothing -> 0
            Just hc -> nroBolitasEn c (current hc)

nroBolitasEn :: Color -> Cell -> Int -- O(1)
nroBolitasEn Negro (n, _, _, _) = n
nroBolitasEn Azul  (_, a, _, _) = a
nroBolitasEn Verde (_, _, v, _) = v
nroBolitasEn Rojo  (_, _, _, r) = r

{-
    COSTOS:
     - current O(1)
     - puedeMoverA O(1) deberia ser O(1) para que respete el costo de la implementacion puedeMover
    COSTO FINAL: O(1)
-}
puedeMover :: Dir -> GBBoard -> Bool 
puedeMover d (GBB size head _ _) = 
        let pos = current head
         in puedeMoverA size d pos

{-
    COSTOS:
     - current O(1)
     - undo O(1)
     - lookupM O(log X)
     - fromJust O(1)
     - assocM O(log X)
    PEOR CASO: (log X + log X) = O(log C)
    JUSTIFICACION: X = C (line 55)
-}
undo (GBB size head cells changes) = 
    case current changes of
        NoChange         -> GBB size head cells changes -- No hay cambios por realizar
        HeadChange       -> GBB size (undo head) cells (undo changes)
        ChangeCell coord -> let cell = fromJust (lookupM coord cells)
                                newCells = assocM coord (undo cell) cells
                             in GBB size head newCells (undo changes)

{-
    COSTOS:
     - redo changes O(1)
     - current O(1)
     - redo head O(1)
     - lookupM O(log X)
     - fromJust O(1)
     - redo cell O(1)
     - assocM O(log X)
    PEOR CASO: (log X + log X) = O(log X)
    JUSTIFICACION: X = C (line 55)
-}
redo :: GBBoard -> GBBoard
redo (GBB size head cells changes) =
    let newChanges = redo changes
    in case current newChanges of
        NoChange         -> GBB size head cells newChanges
        HeadChange       -> GBB size (redo head) cells newChanges
        ChangeCell coord -> let cell = fromJust (lookupM coord cells)
                                newCells = assocM coord (redo cell) cells
                             in GBB size head newCells newChanges

----------------------------------- USUARIO -----------------------------------

tablero :: GBBoard
tablero = emptyGBB 3 4 -- 3 Columnas, 4 Filas fst(0, 0) last(2, 3)

ponerRojoEnTodas = recorrerTableroYPoner Rojo tablero

-- c representa la cantidad de Celdas recorridas
-- n representa la cantidad de celdas en la Columna
-- f representa la cantidad de celdas en la Fila

{-
    COSTOS:
     - puedeMover O(1)
     - mover O(1)
     - irAlBorde * c
    PEOR CASO: O(c)
-}
irAlBorde :: Dir -> GBBoard -> GBBoard
irAlBorde d board = if puedeMover d board
                        then irAlBorde d (mover d board)
                        else board -- Ya esta en el borde
{-
    COSTOS:
     - irACeldaInicial O(n + f)
     - recorrerTableroYPoner' O(f * n log C)
    PEOR CASO: ((n + f) + (f * n log C)) = O(f * n log C)
-}
recorrerTableroYPoner :: Color -> GBBoard -> GBBoard
recorrerTableroYPoner c board = let boardPos = irACeldaInicial board
                                 in recorrerTableroYPoner' c boardPos

{-
    COSTOS:
     - estaEnLaUltimaFila O(1)
     - recorrerFilaYPoner O(n log C)
     - irSiguienteFila O(n)
     - RecorrerTableroYPoner' * f
    PEOR CASO: O((n log C) + n) * f = O(f * n log C)
-}
recorrerTableroYPoner' :: Color -> GBBoard -> GBBoard
recorrerTableroYPoner' c board = if not estaEnLaUltimaFila board
                                    then let procesarFila = recorrerFilaYPoner c board
                                          in recorrerTableroYPoner' c (irSiguienteFila procesarFila)
                                    else recorrerFilaYPoner c board -- procesar ultima Fila

estaEnLaUltimaFila :: GBBoard -> Bool -- O(1)
estaEnLaUltimaFila board = not (puedeMover Norte board)

{-
    COSTOS:
     - mover O(1)
     - irAlBorde O(f)
    PEOR CASO: O(f)
-}
-- PRECOND: Existe la siguiente fila
irSiguienteFila :: GBBoard -> GBBoard -- PARCIAL
irSiguienteFila board = mover Norte (irAlBorde Oeste board)

{-
    COSTOS:
     - irAlBorde O(n')
     - recorrerFilaYPoner' O(n log C)
    PEOR CASO: (n' + (n log C)) = O(n log C)
    JUSTIFICACION: El costo de n' es menor, en peor caso es igual a n
-}
recorrerFilaYPoner :: Color -> GBBoard -> GBBoard
recorrerFilaYPoner c board = recorrerFilaYPoner' c (irAlBorde Oeste board)

{-
    COSTOS:
     - puedeMover O(1)
     - poner O(log C)
     - irSiguienteCelda O(1)
     - recorrerFilaYPoner' * n
    PEOR CASO: (log C * n) = O(n log C)
-}
recorrerFilaYPoner' :: Color -> GBBoard -> GBBoard
recorrerFilaYPoner' c board = if puedeMover Este board
                                then recorrerFilaYPoner' c (irSiguienteCelda (poner c board))
                                else poner c board -- procesar ultima Celda

-- PRECOND: Existe una Celda lindante al Este
irSiguienteCelda :: GBBoard -> GBBoard -- O(1) PARCIAL
irSiguienteCelda board = mover Este board

{-
    COSTOS:
     - O(n)
     - O(f)
    COSTO FINAL: O(n + f)
-}
irACeldaInicial :: GBBoard -> GBBoard 
irACeldaInicial board = irAlBorde Sur (irAlBorde Oeste board)
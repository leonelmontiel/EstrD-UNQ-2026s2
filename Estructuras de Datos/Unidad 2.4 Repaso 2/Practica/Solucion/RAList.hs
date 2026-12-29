module RAList
    (RAList, emptyRAL, isEmptyRAL, lengthRAL, get, minRAL, add, elems, remove, set, addAt)
  where

{-  INV.REP: Sea (MkR n m h)
     - n es igual a la cantidad de elementos en m y h.
     - Todos los elementos como valor de m estan en h.
     - Todos los valores de h estan asociados en m.
-}
data RAList a = MkR Int (Map Int a) (Heap a)


emptyRAL :: RAList a                               -- O(1)
isEmptyRAL :: RAList a -> Bool                     -- O(1)
lengthRAL :: RAList a -> Int                       -- O(1)
get :: Int -> RAList a -> a                        -- O(log N) PARCIAL
minRAL :: Ord a => RAList a -> a                   -- O(1) PARCIAL
add :: Ord a => a -> RAList a -> RAList a          -- O(log N)
elems :: Ord a => RAList a -> [a]                  -- O(N log N)
remove :: Ord a => RAList a -> RAList a            -- O(N log N) PARCIAL
set :: Ord a => Int -> a -> RAList a -> RAList a   -- O(N log N) PARCIAL
addAt :: Ord a => Int -> a -> RAList a -> RAList a -- O(N log N) PARCIAL

-- Tienen misma cantidad de elementos entonces asumo que N = K = H


{-  COSTOS:
     - emptyM O(1)
     - emptyH O(1)
    COSTO FINAL: O(1)
-}
emptyRAL = MkR 0 emptyM emptyH

isEmptyRAL (MkR n _ _) = n == 0

lengthRAL (MkR n _ _) = n

{-  COSTOS:
     - lookupM O(log K)
    COSTO FINAL: O(log N)
    JUSTIFICACION: K = N
-}
-- PRECOND: El indice debe existir
get i (MkR _ m _) = case lookupM i m of
                      Nothing -> error "El elemento no existe"
                      Just x  -> x

{-  COSTOS: 
     - isEmptyH O(1)
     - findMin O(1)
    COSTO FINAL: O(1)
-}
-- PRECOND: La lista no es vacia
minRAL (MkR _ _ h) = if isEmptyH h
                       then error "La RAList esta vacia"
                       else findMin h

{-  COSTOS:
     - assocM O(log K)
     - insertH O(log H)
    COSTO FINAL: O(log K + log H) = O(log N)
    JUSTIFICACION: Se que K = H = N
-}
add x (MkR n m h) = MkR (n + 1) (assocM n x m) (insertH x h)

{-  COSTOS:
     - elemsDesde O(K log K)
    COSTO FINAL: O(K log K)
-}
elems (MkR n m _) = elemsDesde 0 n m

{-  COSTOS:
     - fromJust O(1)
     - lookupM O(log K)
     - recursion O(K)
    COSTO FINAL: O(K log K)
-}
elemsDesde :: Int -> Int -> Map Int a -> [a]
elemsDesde i n m =
  if i == n
     then []
     else fromJust (lookupM i m) : elemsDesde (i + 1) n m

{-  COSTOS:
     - fromJust O(1)
     - lookupM O(log K)
     - deleteM O(log K)
     - removeH O(H log H)
    COSTO FINAL: log K   + log K + H log H = 
                 2 log K + H log H         =
                 log K   + H log H         = O(N log N)
    JUSTIFICACION: Se que K = H = N
-}
remove (MkR n m h) = if n == 0
                       then error "No hay elementos a remover"
                       else let n' = n - 1
                                e  = fromJust (lookupM n' m)
                             in MkR n' (deleteM n' m) (removeH e h)

fromJust :: Maybe a -> a -- O(1)
fromJust (Just x) = x
fromJust _        = error "No existe el elemento"

{-  COSTOS:
     - findMin: O(1)
     - insertH: O(log H)
     - deleteMin: O(log H)
     - recursion: H
    PEOR CASO: (log H + log H) * H = (2log H * H) = O(H log H)
-}
removeH :: Ord a => a -> Heap a -> Heap a -- La heap no es vacia
removeH x h = let min = findMin h
               in if x == min 
                    then deleteMin h
                    else insertH min (removeH x (deleteMin h))

{-  COSTOS:
     - fromJust: O(1)
     - lookupM: O(log K)
     - insertH: O(log H)
     - removeH: O(H log H)
     - assocM: O(log K)
    PEOR CASO: log K   + log H + H log H + log K   =
               log K   + log K + log H   + H log H =
               2 log K + log H + H log H           =
               log K   + log H + H log H           = O(N log N)
    JUSTIFICACION: Se que K = H = N
-}
set i x (MkR n m h) =
  if i < 0 || i >= n
    then error "El indice no existe"
    else let viejo = fromJust (lookupM i m)
             h'    = insertH x (removeH viejo h)
             m'    = assocM i x m
          in MkR n m' h'

{-  COSTOS:
     - correrDesdeHasta: O(K log K)
     - assocM: O(log K)
     - insertH: O(log H)
    COSTO FINAL: K log K + log K + log H =
                 K log K + log H         = O(N log N)
    JUSTIFICACION: Se que K = H = N
-}
addAt i x (MkR n m h) = 
    if i < 0 || i > n
      then error "El indice no es valido"
      else MkR (n + 1) (assocM i x (correrDesdeHasta i (n - 1) m)) (insertH x h)

{-  COSTOS:
     - fromJust: O(1)
     - lookupM: O(log K)
     - assocM: O(log K)
     - recursion: K
    COSTO FINAL: O(K log K)
-}
correrDesdeHasta i j m = 
    if i > j
      then m
      else let m'      = correrDesdeHasta (i + 1) j m
               current = fromJust (lookupM i m)
            in assocM (i + 1) current m'
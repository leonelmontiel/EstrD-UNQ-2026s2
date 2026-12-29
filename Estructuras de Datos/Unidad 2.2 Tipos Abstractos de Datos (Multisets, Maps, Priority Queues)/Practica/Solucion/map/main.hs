import MapV1
--import MapV2
--import MapV3
-- (Map, emptyM, assocM, lookupM, deleteM, keys)

-- COSTOS CALCULADOS CON LA IMPLEMENTACION DE MapV1

-- K representa la cantidad de claves asociadas en el Map

{-  COSTOS:
     - keys: O(K)
     - values: O(K^2)
    PEOR CASO: O(K^2) 
-}
valuesM :: Eq k => Map k v -> [Maybe v]
valuesM m = values (keys m) m

{-  COSTOS:
     - lookupM: O(K)
     - recursion: K veces por cada clave de la lista
    PEOR CASO: O(K^2)
-}
values :: Eq k => [k] -> Map k v -> [Maybe v]
values []     _ = []
values (k:ks) m = lookupM k m : values ks m

{-  COSTOS:
     - isJust: O(1)
     - lookupM: O(K)
     - recursion: n veces, siendo n la cant de elems de la Lista
    PEOR CASO: O(K * n)
-}
todasAsociadas :: Eq k => [k] -> Map k v -> Bool
todasAsociadas []     m = True
todasAsociadas (k:ks) m = isJust (lookupM k m) && todasAsociadas ks m

isJust :: Maybe a -> Bool -- O(1)
isJust (Just _) = True
isJust Nothing  = False

{-  COSTOS:
     - emptyM: O(1)
     - assocM: O(K)
     - recursion: n veces, siendo n la longitud de la Lista
    PEOR CASO: O(K * n)
-}
listToMap :: Eq k => [(k, v)] -> Map k v
listToMap []           = emptyM
listToMap ((k, v):kvs) = assocM k v (listToMap kvs)

mapToList :: Eq k => Map k v -> [(k, v)] -- O(K^2)
mapToList m = mapToList' (keys m) m

{-  COSTOS:
     - lookupM: O(K)
     - recursion: K veces
    PEOR CASO: O(K^2)
-}
-- PRECOND: Las claves existen en el Map, La lista no tiene repetidos
mapToList' :: Eq k => [k] -> Map k v -> [(k, v)]
mapToList' []     m = []
mapToList' (k:ks) m = let v = fromJust (lookupM k m)
                       in (k, v) : mapToList' ks m

fromJust :: Maybe a -> a -- O(1)
fromJust (Just x) = x
fromJust _        = error "No tiene valor"

{-  COSTOS:
     - agregarPar: O(K)
     - recursion: n veces
    PEOR CASO: O(K * n)
-}
agruparEq :: Eq k => [(k, v)] -> Map k [v]
agruparEq []       = emptyM
agruparEq (kv:kvs) = let (k, v) = kv
                      in agregarPar kv (agruparEq kvs)

{-  COSTOS:
     - lookupM: O(K)
     - assocM: O(K)
    PEOR CASO: O(K)
-}
agregarPar :: Eq k => (k, v) -> Map k [v] -> Map k [v]
agregarPar (k, v) m = case lookupM k m of
                        Nothing -> assocM k [v] m
                        Just xs -> assocM k (v:xs) m

{-  COSTOS:
     - sumarUnoA: O(k)
     - recursion: n veces, siendo n la longitud de la Lista
    PEOR CASO: O(K * n)
-}
incrementar :: Eq k => [k] -> Map k Int -> Map k Int
incrementar []     m = m
incrementar (k:ks) m = sumarUnoA k (incrementar ks m)

{-  COSTOS:
     - lookupM: O(K)
     - assocM: O(K)
    PEOR CASO: O(K)
-}
sumarUnoA :: Eq k => k -> Map k Int -> Map k Int 
sumarUnoA k m = case lookupM k m of
                  Nothing -> m
                  Just n  -> assocM k (n + 1) m

{-  COSTOS:
     - keys: O(K)
     - agregarA: O(K^2)
    PEOR CASO: O(K^2)
-}
mergeMaps:: Eq k => Map k v -> Map k v -> Map k v
mergeMaps m1 m2 = agregarA (keys m1) m1 m2

{-  COSTOS:
     - lookupM: O(K)
     - assocM: O(K)
     - recursion: K veces
    PEOR CASO: O(K^2)
-}
-- PRECOND: Las claves de la lista existen en m1
agregarA :: Eq k => [k] -> Map k v -> Map k v -> Map k v
agregarA []     _  m2 = m2
agregarA (k:ks) m1 m2 = case lookupM k m1 of
                          Nothing -> agregarA ks m1 m2
                          Just v  -> assocM k v (agregarA ks m1 m2)

{-  COSTOS:
     - indexar': O(K^2)
    PEOR CASO: O(K^2)
-}
indexar :: [a] -> Map Int a
indexar xs = indexar' xs 0 -- ver q pasa si tiene repetidos

{-  COSTOS:
     - emptyM: O(1)
     - assocM: O(K)
     - recursion: n veces siendo n la cant de elems de la lista
    PEOR CASO: K * n = O(K^2)
    JUSTIFICACION = K == n 
-}
indexar' :: [a] -> Int -> Map Int a
indexar' []     _ = emptyM
indexar' (x:xs) n = assocM n x (indexar' xs (n + 1))

{-  COSTOS:
     - emptyM: O(1)
     - agregarOcurrencia: O(K)
     - recursion: n veces
    PEOR CASO: K * n = O(K^2)
    JUSTIFICACION: K == n
-}
ocurrencias :: String -> Map Char Int
ocurrencias []     = emptyM
ocurrencias (c:cs) = agregarOcurrencia c (ocurrencias cs)

{-  COSTOS:
     - lookupM: O(K)
     - assocM: O(K)
    PEOR CASO: (K + K) = O(K)
-}
agregarOcurrencia :: Char -> Map Char Int -> Map Char Int
agregarOcurrencia c m = case lookupM c m of 
                          Nothing -> assocM c 1 m
                          Just n  -> assocM c (n + 1) m

---------------------------------------------------------

instance (Show k, Show v, Eq k) => Show (Map k v) where
  show m = "{ " ++ showAssocs (keys m) m ++ " }"
    where showAssocs []     _ = "<emptyM>"
          showAssocs [k]    m = showAssocs' k m
          showAssocs (k:ks) m = showAssocs' k m ++ ", " ++ showAssocs ks m
          showAssocs' k m = show k ++ " -> " ++ show (fromJust (lookupM k m))

map1 = assocM 1 "Tomas"
     $ assocM 2 "Amalia"
     $ assocM 5 "Vicente"
     $ emptyM

map2 = assocM 1 "Pepe"
     $ assocM 2 "Ricky"
     $ assocM 3 "Max"
     $ assocM 3 "Maria"
     $ assocM 4 "Jorge"
     $ emptyM

map3 :: Map String Int
map3 = assocM "a" 1
     $ assocM "b" 5
     $ assocM "c" 0
     $ emptyM
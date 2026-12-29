import Map

--   2
--  / \
-- 1   4
--    /
--   3
ej1 :: Map Int String
ej1 =
  assocM 3 "c" $
  assocM 1 "a" $
  assocM 4 "d" $
  assocM 2 "b" $
  emptyM


{-  COSTOS:
     - keys O(K)
     - values O(K log K)
    COSTO FINAL: (K + K log K) = O(K log K)
-}
valuesM :: Ord k => Map k v -> [Maybe v]
valuesM m = values (keys m) m 

{-  COSTOS:
     - lookupM O(log K)
     - values * K
    COSTO FINAL: O(K log K)
-}
values :: Ord k => [k] -> Map k v -> [Maybe v]
values []     _ = []
values (k:ks) m = lookupM k m : values ks m

{-   COSTOS:
      - isJust O(1)
      - lookupM O(log K)
      - todasAsociadas * n
     COSTO FINAL: (K * n) = O(K * n)
-}
todasAsociadas :: Ord k => [k] -> Map k v -> Bool
todasAsociadas []     _ = True
todasAsociadas (k:ks) m = isJust (lookupM k m) && todasAsociadas ks m

isJust :: Maybe a -> Bool -- O(1)
isJust (Just _) = True
isJust _        = False

{-   COSTOS:
      - emptyM O(1)
      - assocM O(log K)
      - listToMap * n 
     COSTO FINAL: (log K * n) = O(n log K)
-}
listToMap :: Ord k => [(k, v)] -> Map k v
listToMap []           = emptyM
listToMap ((k, v):kvs) = assocM k v (listToMap kvs)

{-   COSTOS:
      - keys O(K)
      - pairList O(K log K)
     COSTO FINAL:  (K + K log K) = O(K log K)
-}
mapToList :: Ord k => Map k v -> [(k, v)]
mapToList m =  pairList (keys m ) m

{-   COSTOS:
      - fromJust O(1)
      - lookupM O(log K)
      pairList K
     COSTO FINAL: (log K * K) = O(K log K)
-}
-- PRECOND: Todas las claves existen en el mapa
pairList :: Ord k => [k] -> Map k v -> [(k, v)]
pairList []     _ = []
pairList (k:ks) m = (k, fromJust (lookupM k m)) : pairList ks m

fromJust :: Maybe a -> a -- O(1)
fromJust (Just x) = x
fromJust _        = error "No tiene valor"

{-   COSTOS:
      - emptyM O(1)
      - agregarPar O(log K)
      - agruparOrd * n
     COSTO FINAL: (log K * n) = O(n log K)
-}
agruparOrd :: Ord k => [(k, v)] -> Map k [v]
agruparOrd []       = emptyM
agruparOrd (kv:kvs) = agregarPar kv (agruparOrd kvs)

{-   COSTOS:
      - lookupM O(log K)
      - assocM O(log K)
     COSTO FINAL: (log K + log K) = O(log K)
-}
agregarPar :: Ord k => (k, v) -> Map k [v] -> Map k [v]
agregarPar (k, v) m = case lookupM k m of
                        Nothing -> assocM k [v] m
                        Just vs -> assocM k (v:vs) m

{-   COSTOS:
      - incrementarM O(log K)
      - incrementar n
     COSTO FINAL: (log K * n) = O(n log K)
-}
incrementar :: Ord k => [k] -> Map k Int -> Map k Int    
incrementar []     m = m
incrementar (k:ks) m = incrementar ks (incrementarM k m)

{-   COSTOS:
      - lookupM O(log K)
      - assocM O(log K)
     COSTO FINAL: (log K + log K) = O(log K)
-}
incrementarM :: Ord k => k -> Map k Int -> Map k Int
incrementarM k m = case lookupM k m of
                        Nothing  -> m
                        (Just n) -> assocM k (n + 1) m

{-   COSTOS:
      - mergeMapsK O(n log K)
      - keys O(K)
     COSTO FINAL: (n log K + K) = O(n log K)
-}   
mergeMaps:: Ord k => Map k v -> Map k v -> Map k v
mergeMaps m1 m2 = mergeMapsK (keys m1) m1 m2

{-   COSTOS:
      - fromJust O(1)
      - lookupM O(log K)
      - assocM O(log K)
      - mergeMapsK * n
     COSTO FINAL: (log K + log K * n) = O(n log K)
-}
mergeMapsK :: Ord k => [k] -> Map k v -> Map k v -> Map k v
mergeMapsK []     _  m  = m
mergeMapsK (k:ks) m1 m2 = let v = fromJust (lookupM k m1)
                           in assocM k v (mergeMapsK ks m1 m2)

{-   COSTOS:
      - assocAllByIndex O(K log K)
     COSTO FINAL: O(K log K)
-}   
indexar :: [a] -> Map Int a
indexar xs = assocAllByIndex xs 0 

{-   COSTOS:
      - emptyM O(1)
      - assocM O(log K)
      - assocAllByIndex * K
     COSTO FINAL: (log K * K) = O(K log K)
     JUSTIFICACION: porque assocM es O(log K) y K crece en cada llamado 
      desde 0 hasta n - 1
-}   
assocAllByIndex :: [a] -> Int -> Map Int a
assocAllByIndex []     _ = emptyM
assocAllByIndex (x:xs) n = assocM n x (assocAllByIndex xs (n + 1))

{-   COSTOS:
      - emptyM O(1)
      - agregarYContar O(log K)
      - ocurrencias * n
     COSTO FINAL: (log K * n) = O(n log K)
-}   
ocurrencias :: String -> Map Char Int
ocurrencias []     = emptyM
ocurrencias (c:cs) = agregarYContar c (ocurrencias cs)

{-   COSTOS:
      - lookupM O(log K)
      - assocM O(log K)
     COSTO FINAL: (log K + log K) = O(log K)
-}   
agregarYContar :: Char -> Map Char Int -> Map Char Int
agregarYContar x m = case lookupM x m of
                        Nothing  -> assocM x 1 m
                        (Just n) -> assocM x (n + 1) m
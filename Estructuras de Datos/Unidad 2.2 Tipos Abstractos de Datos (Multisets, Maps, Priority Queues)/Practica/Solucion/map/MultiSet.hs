module MultiSet
    (MultiSet, emptyMS, addMS, ocurrencesMS, unionMS, intersectionMS, multiSetToList)
  where

import MapV3
-- (Map, emptyM, assocM, lookupM, deleteM, keys)

{-  INV.REP: Sea (MS m)
     - El valor asociado a cada clave de m es > 0
-}

data MultiSet a = MS (Map a Int)
                                                                  -- M representa la cantidad de elementos del MultiSet
emptyMS :: MultiSet a                                             -- O(1)
addMS :: Ord a => a -> MultiSet a -> MultiSet a                   -- O(M)
ocurrencesMS :: Ord a => a -> MultiSet a -> Int                   -- O(M)
unionMS :: Ord a => MultiSet a -> MultiSet a -> MultiSet a        -- O(M^2)
intersectionMS :: Ord a => MultiSet a -> MultiSet a -> MultiSet a -- O(M^2)
multiSetToList :: Ord a => MultiSet a -> [(a, Int)]               -- O(M^2)

emptyMS = MS emptyM

addMS x (MS m) = MS (
  case lookupM x m of
    Nothing -> assocM x 1 m
    Just n  -> assocM x (n + 1) m
  )

ocurrencesMS x (MS m) = 
  case lookupM x m of
    Nothing -> 0
    Just n  -> n

unionMS (MS m1) (MS m2) = MS (unionM (keys m1) m1 m2) 

{-  COSTOS:
     - agregarOcurrencia: M
     - lookupM: M
     - recursion: M veces
    PEOR CASO: (M + M) * M = O(M^2)
-}
-- PROPOSITO: agrega todos los elementos del primer Map al segundo Map
unionM :: Ord a => [a] -> Map a Int -> Map a Int -> Map a Int
unionM []     _  m2 = m2
unionM (x:xs) m1 m2 = agregarOcurrencia x (lookupM x m1) (unionM xs m1 m2)

{-  COSTOS:
     - lookupM: M
     - assocM: M
    PEOR CASO: (M + M) = O(M)
-}
agregarOcurrencia :: Ord a => a -> Maybe Int -> Map a Int -> Map a Int
agregarOcurrencia _ Nothing  m = m
agregarOcurrencia x (Just n) m = case lookupM x m of
                                   Nothing -> assocM x n m
                                   Just n' -> assocM x (n + n') m

intersectionMS (MS m1) (MS m2) = MS (intersectionM (keys m1) m1 m2)

{-  COSTOS:
     - lookupM en m2: O(M)
     - lookupM en m1: O(M)
     - assocM: O(M)
     - recursion: M veces (una por cada clave en keys m1)
    PEOR CASO: M * (M + M + M) = O(M^2)
-}
-- PROPOSITO: devuelve un Map con los elemento en comun
intersectionM :: Ord a => [a] -> Map a Int -> Map a Int -> Map a Int
intersectionM []     _  _  = emptyM
intersectionM (x:xs) m1 m2 = 
  case lookupM x m2 of
    Nothing -> intersectionM xs m1 m2
    Just n  -> let n' = fromJust (lookupM x m1)
                in assocM x (min n n') (intersectionM xs m1 m2)

fromJust :: Maybe a -> a -- O(1)
fromJust (Just x) = x
fromJust _        = error "No existe el elemento"

multiSetToList (MS m) = mapToList (keys m) m

mapToList []     _ = []
mapToList (x:xs) m = let n = fromJust (lookupM x m)
                      in (x, n) : mapToList xs m
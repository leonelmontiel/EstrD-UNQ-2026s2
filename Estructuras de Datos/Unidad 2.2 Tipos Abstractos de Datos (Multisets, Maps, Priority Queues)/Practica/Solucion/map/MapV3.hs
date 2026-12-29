module MapV3
    (Map, emptyM, assocM, lookupM, deleteM, keys)
  where

{-  INV.REP: Sea (M ks vs):
     - ks tiene la misma cantidad de elementos de vs
     - vs tiene la misma cantidad de elementos de ks
     - ks no tiene elementos repetidos
    OBS:
     - Cada elemento en la posicion i de ks esta asociado al elemento i de vs
-}
data Map k v = M [k] [v]

                                               -- K representa la cant de claves de el Map
emptyM :: Map k v                              -- O(1)
assocM :: Eq k => k -> v -> Map k v -> Map k v -- O(K)
lookupM :: Eq k => k -> Map k v -> Maybe v     -- O(K)
deleteM :: Eq k => k -> Map k v -> Map k v     -- O(K)
keys :: Map k v -> [k]                         -- O(1)

emptyM = M [] []

assocM k v (M ks vs) = let (ks', vs') = assoc k v ks vs
                        in M ks' vs'

-- PRECOND: ks tiene la misma cant de elementos de vs
assoc :: Eq k => k -> v -> [k] -> [v] -> ([k], [v]) -- O(n) siendo n la cant de elementos de las listas
assoc k  v  []     _      = ([k], [v])
assoc k' v' (k:ks) (v:vs) = if k' == k
                              then (k : ks, v' : vs)
                              else let (ks', vs') = assoc k' v' ks vs
                                    in (k : ks', v : vs')

lookupM k (M ks vs) = lookup' k ks vs

-- PRECOND: ks tiene la misma cant de elementos de vs
lookup' :: Eq k => k -> [k] -> [v] -> Maybe v -- O(n)
lookup' _  []     _      = Nothing
lookup' k' (k:ks) (v:vs) = if k' == k
                            then Just v
                            else lookup' k' ks vs

deleteM k (M ks vs) = let (ks', vs') = delete k ks vs
                       in M ks' vs'

delete :: Eq k => k -> [k] -> [v] -> ([k], [v]) -- O(n)
delete _  []     _      = ([], [])
delete k' (k:ks) (v:vs) = if k' == k
                            then (ks, vs)
                            else let (ks', vs') = delete k' ks vs
                                  in (k : ks', v : vs')

keys (M ks _) = ks
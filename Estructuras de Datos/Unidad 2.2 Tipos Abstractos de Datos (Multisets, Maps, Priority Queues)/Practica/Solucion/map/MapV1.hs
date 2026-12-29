module MapV1
    (Map, emptyM, assocM, lookupM, deleteM, keys)
  where

{-  INV.REP: Sea (M kvs)
     - Para todo elemento de kvs, No se repite la primera componente
-}
data Map k v = M [(k, v)]

                                               -- K representa la cant de claves de el Map
emptyM :: Map k v                              -- O(1)
assocM :: Eq k => k -> v -> Map k v -> Map k v -- O(K) 
lookupM :: Eq k => k -> Map k v -> Maybe v     -- O(K)
deleteM :: Eq k => k -> Map k v -> Map k v     -- O(K)
keys :: Map k v -> [k]                         -- O(K)

emptyM = M []

assocM k v (M kvs) = M (assoc k v kvs)

-- PRECOND: En la lista de pares no se repite la primera componente
assoc :: Eq k => k -> v -> [(k, v)] -> [(k, v)] -- O(n) siendo n la cant de tuplas en la lista
assoc k v []       = [(k, v)]
assoc k v (kv:kvs) = if k == fst kv 
                       then let (k', v') = kv
                             in (k', v) : kvs
                       else kv : assoc k v kvs

lookupM k (M kvs) = lookup' k kvs

lookup' :: Eq k => k -> [(k, v)] -> Maybe v -- O(n)
lookup' _  []           = Nothing
lookup' k' ((k, v):kvs) = if k' == k
                           then Just v
                           else lookup' k' kvs

deleteM k (M kvs) = M (delete k kvs)

delete :: Eq k => k -> [(k, v)] -> [(k, v)] -- O(n)
delete _ []       = []
delete k (kv:kvs) = if k == fst kv
                      then kvs
                      else kv : delete k kvs

keys (M kvs) = keysL kvs

keysL :: [(k, v)] -> [k]
keysL []       = []
keysL (kv:kvs) = fst kv : keysL kvs
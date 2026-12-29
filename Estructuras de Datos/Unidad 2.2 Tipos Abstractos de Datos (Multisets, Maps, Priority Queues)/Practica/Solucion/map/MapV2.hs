module MapV2
    (Map, emptyM, assocM, lookupM, deleteM, keys)
  where

{- 
    obs: Las claves se repiten, el que vale es el ultimo en entrar
-}
data Map k v = M [(k, v)]

                                               -- K representa la cant de claves de el Map
emptyM :: Map k v                              -- O(1)
assocM :: Eq k => k -> v -> Map k v -> Map k v -- O(1) 
lookupM :: Eq k => k -> Map k v -> Maybe v     -- O(K)
deleteM :: Eq k => k -> Map k v -> Map k v     -- O(K)
keys :: Map k v -> [k]                         -- O(K^2)

emptyM = M []

assocM k v (M kvs) = M ((k, v) : kvs)

lookupM k (M kvs) = lookup' k kvs

lookup' :: Eq k => k -> [((k, v))] -> Maybe v
lookup' k []       = Nothing
lookup' k (kv:kvs) = if k == fst kv 
                      then Just (snd kv) 
                      else lookup' k kvs

deleteM :: Eq k => k (M kvs) = M (delete k kvs)  

delete :: Eq k -> k -> [(k, v)] -> [(k, v)]
delete k []       = []
delete k (kv:kvs) = if k == fst kv
                      then delete k kvs
                      else kv : delete k  kvs

keys (M kvs) = keysL kvs

keysL :: [(k, v)] -> [k] -- O(n^2)
keysL []       = []
keysL (kv:kvs) = let first = fst kv
                  in if estaEn first kvs
                       then keysL kvs 
                       else first : keysL kvs

estaEn :: Eq => k -> [(k, v)] -> Bool -- O(n) siendo n la cantidad de elems en la lista
estaEn k []       = False
estaEn k (kv:kvs) = k == fst kv || estaEn k kvs
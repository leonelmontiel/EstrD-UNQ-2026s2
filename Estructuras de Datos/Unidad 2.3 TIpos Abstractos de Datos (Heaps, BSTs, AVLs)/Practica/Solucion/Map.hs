module Map
    (Map, emptyM, assocM, lookupM, deleteM, keys)
  where

{- Inv.Rep: Sea (NodeM k v h ti td) AVL
     * Todos los pares de ti tienen clave < k
     * Todos los pares de td tienen clave > k
     * ti y td también cumplen el invariante
     * No hay claves repetidas
     * El arbol esta balanceado
     * h = 1 + max (altura ti) (altura td)
     * |altura ti - altura td| <= 1   (AVL)
-}
data Map k v
  = EmptyM
  | NodeM k v Int (Map k v) (Map k v)

                                                -- K representa la cant de claves de el Map
emptyM :: Map k v                               -- O(1)
assocM :: Ord k => k -> v -> Map k v -> Map k v -- O(log K) 
lookupM :: Ord k => k -> Map k v -> Maybe v     -- O(log K)
deleteM :: Ord k => k -> Map k v -> Map k v     -- O(log K)
keys :: Map k v -> [k]                          -- O(K)

emptyM = EmptyM

-- assocM inserta o actualiza un par (k,v) manteniendo:
--   (1) Propiedad BST (orden por clave)
--   (2) Alturas correctas (campo h)
--   (3) Balance AVL: |altura ti - altura td| <= 1
-- Costo: O(log K) asumiendo que el arbol se mantiene AVL.
assocM k v EmptyM = NodeM k v 1 EmptyM EmptyM
assocM k v (NodeM k' v' _ ti td)
  | k == k'   = mkNode k v ti td
  | k <  k'   = rebalance (mkNode k' v' (assocM k v ti) td)
  | otherwise = rebalance (mkNode k' v' ti (assocM k v td))

height :: Map k v -> Int -- O(1)
height EmptyM            = 0
height (NodeM _ _ h _ _) = h

mkNode :: k -> v -> Map k v -> Map k v -> Map k v -- O(1)
mkNode k v ti td = NodeM k v h ti td
  where
    h = 1 + max (height ti) (height td)

-- Rebalancea un nodo (ya con su altura recalculada) aplicando rotaciones AVL si hace falta.
-- LL, LR, RR, RL son los cuatro casos tipicos.
rebalance :: Map k v -> Map k v
rebalance EmptyM = EmptyM
rebalance (NodeM k v _ ti td)
  | b > 1 && bf ti >= 0  = rotateR n                            -- LL
  | b > 1                = rotateR (mkNode k v (rotateL ti) td) -- LR
  | b < -1 && bf td <= 0 = rotateL n                            -- RR
  | b < -1               = rotateL (mkNode k v ti (rotateR td)) -- RL
  | otherwise            = n
  where
    n = mkNode k v ti td
    b = bf n

-- Factor de balance: altura(ti) - altura(td)
bf :: Map k v -> Int -- O(1)
bf EmptyM               = 0
bf (NodeM _ _ _ ti td)  = height ti - height td

-- Rotacion derecha:
--      kx            ky
--     /  \          /  \
--    ky   c   =>   a   kx
--   / \              /  \
--  a   b            b    c
rotateR :: Map k v -> Map k v
rotateR m =
  case m of
    NodeM k v _ ti td ->
      case ti of
        NodeM k' v' _ a b -> mkNode k' v' a (mkNode k v b td)
        _                 -> m
    _                 -> m

-- Rotacion izquierda:
--    kx               ky
--   /  \             /  \
--  a    ky   =>     kx   c
--      / \          / \
--     b   c        a   b
rotateL :: Map k v -> Map k v
rotateL m =
  case m of
    NodeM k v _ ti td ->
      case td of
        NodeM k' v' _ b c -> mkNode k' v' (mkNode k v ti b) c
        _                 -> m
    _                 -> m

lookupM _ EmptyM = Nothing
lookupM x (NodeM k v _ ti td)
  | x == k    = Just v
  | x < k     = lookupM x ti
  | otherwise = lookupM x td

deleteM _ EmptyM = EmptyM
deleteM x (NodeM k v _ ti td)
  | x < k     = rebalance (mkNode k v (deleteM x ti) td)
  | x > k     = rebalance (mkNode k v ti (deleteM x td))
  | otherwise =
      case (ti, td) of
        (EmptyM, _) -> td
        (_, EmptyM) -> ti
        _           -> -- Dos hijos: reemplazo por el sucesor inorder (minimo del derecho)
          let (ks, vs, td') = popMin td
            in rebalance (mkNode ks vs ti td')

-- popMin devuelve (kMin, vMin, arbolSinMin)
-- Precondicion: el arbol NO es EmptyM
popMin :: Map k v -> (k, v, Map k v)
popMin (NodeM k v _ EmptyM td) = (k, v, td)
popMin (NodeM k v _ ti td)     =
  let (km, vm, ti') = popMin ti
      nuevo = mkNode k v ti' td
    in (km, vm, rebalance nuevo)
popMin EmptyM = error "popMin: árbol vacío"

keys EmptyM              = []
keys (NodeM k _ _ ti td) = keys ti ++ [k] ++ keys td
{-
  Inv.Rep: Sea (NodeT x ti td)
   * Todos los elementos de ti son menores que x
   * Todos los elementos de td son mayores que x
   * ti y td cumplen los invariantes de BST
   * No hay nodos repetidos
-}
data Tree a = EmptyT | NodeT a (Tree a) (Tree a)
  deriving Show -- Solo para poder probarlo

-- Se asume que los arboles estan balanceados, esto permite costos logaritmicos
-- N representa la cantidad de nodos del arbol

{-  COSTOS: 
     - (==, ||, <) O(1)
     - belongsBST se llama hasta la altura del arbol
    COSTO FINAL: O(log N)
    JUSTIFICACION: Solo se recorre una de las dos ramas, esto lo hace logaritmico
-}

belongsBST :: Ord a => a -> Tree a -> Bool 
belongsBST _ EmptyT          = False
belongsBST x (NodeT y ti td) = x == y || if x < y 
                                         then belongsBST x ti 
                                         else belongsBST x td

{-  COSTOS:
     - (==, <) O(1)
     - insertBST se llama hasta la altura del arbol
    COSTO FINAL: O(log N)
    JUSTIFICACION: En cada llamada recursiva solo se avanza por una rama
-}
insertBST :: Ord a => a -> Tree a -> Tree a
insertBST x EmptyT          = NodeT x EmptyT EmptyT
insertBST x (NodeT y ti td) = if x == y     then NodeT x ti td
                              else if x < y then NodeT y (insertBST x ti) td
                                            else NodeT y ti (insertBST x td) 

{-  COSTOS:
     - rearmarBST log N
     - deleteBST se llama hasta la altura del arbol
    COSTO FINAL: O(log N)
    JUSTIFICACION: En cada llamado de deleteBST se recorre una sola rama
-}
deleteBST :: Ord a => a -> Tree a -> Tree a
deleteBST x EmptyT          = EmptyT
deleteBST x (NodeT y ti td) = if x == y     then rearmarBST ti td
                              else if x < y then NodeT y (deleteBST x ti) td
                                            else NodeT y ti (deleteBST x td)


-- log N
rearmarBST :: Ord a => Tree a -> Tree a -> Tree a  -- PRECOND: ambos arboles son BSTs 
rearmarBST EmptyT td = td 
rearmarBST ti     td = NodeT (maxBST ti) (delMaxBST ti) td 

-- log N
maxBST (NodeT x _ EmptyT) = x -- PRECOND: no es vacio
maxBST (NodeT _ _ td)     = maxBST td 

-- log N
delMaxBST (NodeT _ ti EmptyT) = ti  -- PRECOND: no es vacio 
delMaxBST (NodeT x ti td)     = NodeT x ti (delMaxBST td)

{-  COSTOS:
     - splitMinBST se llama hasta la altura del arbol
    COSTO FINAL: O(log N)
    JUSTIFICACION: Se hacen operaciones constantes en cada llamado recursivo,
     solo se recorre una rama del arbol
-}
-- el arbol no es vacio
splitMinBST :: Ord a => Tree a -> (a, Tree a) -- REVISAR SI ESTA BIEN O DEBO RECORRER ti
splitMinBST EmptyT = error "El arbol vacio no tiene minimo"
splitMinBST (NodeT x EmptyT td) = (x, td)
splitMinBST (NodeT x ti td)     = let (m, ti') = splitMinBST td -- ESTA BIEN?
                                    in (m, NodeT x ti' td)

{-  COSTOS:
     - splitMaxBST se llama hasta la altura del arbol
    COSTO FINAL: O(log N)
    JUSTIFICACION: Se hacen operaciones constantes en cada llamado recursivo,
     solo se recorre una rama del arbol
-}
-- el arbol no es vacio
splitMaxBST :: Ord a => Tree a -> (a, Tree a)
splitMaxBST EmptyT = error "El arbol vacio no tiene maximo"
splitMaxBST (NodeT x ti EmptyT) = (x , ti)
splitMaxBST (NodeT x ti td)     = let (m, td') = splitMaxBST td
                                   in (m, NodeT x ti td')

{-  COSTOS:
     - allLess O(N)
     - allGreater O(N)
     - esBST se llama por cada nodo del arbol
    COSTO FINAL: O(N + N) * N = O(N^2)
-}
esBST :: Ord a => Tree a -> Bool
esBST EmptyT          = True
esBST (NodeT x ti td) = allLess x ti 
                     && allGreater x td 
                     && esBST ti 
                     && esBST td

allLess :: Ord a => a -> Tree a -> Bool -- O(N)
allLess _ EmptyT          = True
allLess x (NodeT y ti td) = x > y 
                         && allLess x ti 
                         && allLess x td

allGreater :: Ord a => a -> Tree a -> Bool -- O(N)
allGreater _ EmptyT          = True
allGreater x (NodeT y ti td) = x < y 
                            && allGreater x ti
                            && allGreater x td

{-  COSTOS:
     - elMaximoMenorA Se llama hasta la altura del arbol
    COSTO FINAL: O(log N)
    JUSTIFICACION: Se hacen operaciones constantes en cada llamado recursivo.
-}
elMaximoMenorA :: Ord a => a -> Tree a -> Maybe a
elMaximoMenorA x EmptyT          = Nothing
elMaximoMenorA x (NodeT y ti td) = if x <= y
                                    then elMaximoMenorA x ti
                                    else case elMaximoMenorA x td of
                                            Nothing -> Just y
                                            Just n  -> Just n

{-  COSTOS:
     - elMinimoMayorA Se llama hasta la altura del arbol
    COSTO FINAL: O(log N)
    JUSTIFICACION: Se hacen operaciones constantes en cada llamado recursivo.
-}
elMinimoMayorA :: Ord a => a -> Tree a -> Maybe a
elMinimoMayorA x EmptyT          = Nothing
elMinimoMayorA x (NodeT y ti td) = if x >= y
                                    then elMinimoMayorA x td
                                    else case elMinimoMayorA x ti of 
                                            Nothing -> Just y
                                            Just n  -> Just n
{-  COSTOS:
     - heighT O(N)
     - balanceado Se llama por cada nodo del arbol
    COSTO FINAL: (N) * N = O(N^2)
-}
balanceado :: Tree a -> Bool
balanceado EmptyT = True
balanceado (NodeT _ ti td) = abs (heightT ti - heightT td) <= 1
                          && balanceado ti 
                          && balanceado td

heightT :: Tree a -> Int -- O(N)
heightT EmptyT          = 0
heightT (NodeT _ ti td) = 1 + max (heightT ti) (heightT td)

-----------------

bst1 :: Tree Int
bst1 = NodeT  18   -- root                        --   BST & AVLs
         (NodeT 15 -- ti                          --       18
           (NodeT 12 EmptyT EmptyT)  -- ti        --     /    \
           (NodeT 16 EmptyT EmptyT)) -- td        --   15      22
         (NodeT 22 -- td                          --   / \     / \
           (NodeT 20 EmptyT EmptyT)  -- ti        -- 12   16 20  24
           (NodeT 24 EmptyT EmptyT)) -- td

bst2 :: Tree Int
bst2 = NodeT 40      -- root                      --         BST
         (NodeT 38  -- ti                         --         40
           (NodeT 35 EmptyT EmptyT)  -- ti        --       /    \
             (NodeT 39 EmptyT EmptyT)) -- td      --      38     45
         (NodeT 45  -- td                         --     / \    /  \
           (NodeT 43 EmptyT EmptyT)  -- ti        --    35  39  43  50
           (NodeT 50 EmptyT          -- td        --                   \
             (NodeT 60 EmptyT        -- td        --                    60
               (NodeT 70 EmptyT EmptyT)))) -- td  --                      \
                                                  --                       70 

bst3 :: Tree Int
bst3 = NodeT 40       -- root                     
         (NodeT 38    -- ti                        
           (NodeT 35                              --         BST
             (NodeT 34 EmptyT EmptyT)             --         40         NO es AVls porque:
              EmptyT) -- td                       --       /    \       si bien, si tomamos los extremos de los nodos   
             (NodeT 39 EmptyT EmptyT)) -- td      --      38     45     la diferencia es <= 1, pero si tomamos el subnodo
         (NodeT 45    -- td                       --     / \    /  \    de 45 (43,50,...) vemos que no se cumple esa condicion,
           (NodeT 43 EmptyT EmptyT)  -- ti        --    35  39  43  50  para que el arbol sea AVLs todos los subnodos deben cumplir      
           (NodeT 50 EmptyT          -- td        --   /               \
             (NodeT 60 EmptyT        -- td        -- 34                 60
               (NodeT 70 EmptyT EmptyT)))) -- td  --                      \
                                                  --                       70 

bst4 :: Tree Int
bst4 = NodeT 30  -- root    --                 BST
         (bst1) -- ti       --                 30
         (bst2) -- td       --               /    \
                            --             /        \
                            --           18          40
                            --         /    \      /    \
                            --       15      22   38     45
                            --      / \     / \  / \    /  \
                            --    12   16  20 24 35 39  43  50
                            --                                \
                            --                                60
                            --                                  \
                            --                                  70

nobst1 :: Tree Int -- No cumple la invariante
nobst1 = NodeT 50
          (NodeT 40
            (NodeT 20 EmptyT EmptyT)
            (NodeT 102 EmptyT EmptyT))
          (NodeT 45
            (NodeT 100 EmptyT EmptyT)
            EmptyT)

nobst2 :: Tree Int
nobst2 = NodeT 100
           (NodeT 50 EmptyT 
             (NodeT 77 EmptyT EmptyT))
           (NodeT 105
             (NodeT 100 EmptyT EmptyT)
             (NodeT 106 EmptyT EmptyT))
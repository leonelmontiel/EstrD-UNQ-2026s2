-- import SetV1
import SetV2
-- (Set, emptyS, addS, belongs, sizeS, removeS, unionS, setToList) 

-- LOS COSTOS SON CALCULADO CON SetV1
-- S representa la cant de elems del Set
-- n representa la cant de elems de la Lista
-- t representa la cant de nodos del Arbol

data Tree a = EmptyT | NodeT a (Tree a) (Tree a)
  deriving Show

treeSet :: Tree (Set Int)
treeSet = NodeT conjunto1 (NodeT conjunto2 EmptyT EmptyT) EmptyT

conjunto1 :: Set Int
conjunto1 = addS 10 (addS 7 (addS 10 emptyS))

conjunto2 :: Set Int
conjunto2 = addS 10 (addS 9 emptyS)

{-  COSTOS:
     - belongs: O(S)
     - recursion: O(n) se hace un llamado por cada elemento de la Lista
    PEOR CASO: O(S * n)
-}
losQuePertenecen :: Eq a => [a] -> Set a -> [a] 
losQuePertenecen []     s = []
losQuePertenecen (x:xs) s = if belongs x s
                              then x : losQuePertenecen xs s
                              else losQuePertenecen xs s

{-  COSTOS:
     - listToSet: O(S * n)
     - setToList: O(1)
    PEOR CASO: O(S * n) = O(n^2)
    JUSTIFICACION: S == n, el costo en peor caso de S 
                   es hasta n
-}
sinRepetidos :: Eq a => [a] -> [a] 
sinRepetidos [] = []
sinRepetidos xs = setToList (listToSet xs)

{-  COSTOS:
     - emptyS: O(1)
     - addS: O(S)
     - recursion: O(n) se hace un llamado por cada elemento de la Lista
    PEOR CASO: O(S * n) = O(n^2)
    JUSTIFICACION: S == n, el costo en peor caso de S 
                   es hasta n
-}
listToSet :: Eq a => [a] -> Set a
listToSet []     = emptyS
listToSet (x:xs) = addS x (listToSet xs)

{-  COSTOS:
     - emptyS: O(1)
     - unionS: O(M * N)
     - recursion: O(t) Se hace un llamado por cada sub arbol
    PEOR CASO: O((M * n) * t)
-}
unirTodos :: Eq a => Tree (Set a) -> Set a
unirTodos EmptyT          = emptyS
unirTodos (NodeT s ti td) = unionS s (unionS (unirTodos ti) (unirTodos td))
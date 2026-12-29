module SetV1 
    (Set, emptyS, addS, belongs, sizeS, removeS, unionS, setToList) 
  where

{-  INV.REP: Sea (S xs n)
     - xs No tiene repetidos
     - n es igual a la cantidad de elementos de xs
-}
data Set a = S [a] Int 

                                          -- siendo S la cant de elems del Set
emptyS :: Set a                           -- O(1)
addS :: Eq a => a -> Set a -> Set a       -- O(S)
belongs :: Eq a => a -> Set a -> Bool     -- O(S)
sizeS :: Eq a => Set a -> Int             -- O(1)
removeS :: Eq a => a -> Set a -> Set a    -- O(S)
unionS :: Eq a => Set a -> Set a -> Set a -- O(m * n)
setToList :: Eq a => Set a -> [a]         -- O(1)

emptyS = S [] 0

addS x (S xs n) = if elem x xs
                    then S xs n
                    else S (x:xs) (n + 1)

belongs x (S xs _) = elem x xs

sizeS (S _ n) = n

removeS x (S xs n) = let (ys, flag) = remove x xs 
                      in S ys (if flag then n - 1 else n)

{- COSTOS:
    - Se hacen operaciones constantes en cada 
      llamado recursivo
    PEOR CASO: O(n) siendo n la cantidad de elementos de la lista ys

-}
-- PROP: Retorna la lista y un Bool que indica si el elem fue eliminado o no
remove :: Eq a => a -> [a] -> ([a], Bool)
remove _ []     = ([], False)
remove x (y:ys) = if x == y
                    then (ys, True)
                    else let (zs, b) = remove x ys
                          in (y:zs, b)

{- COSTOS:
    - filtrarNuevos: O(m * n)
    - append (zs ++ ys): O(n)
   PEOR CASO: O(m * n)
-}
unionS (S xs _) (S ys m) = let (zs, j) = filtrarNuevos xs ys
                            in S (zs ++ ys) (j + m)

{- COSTOS:
    - elem O(m), siendo m la cant de elementos de ys
    - recursion: se hace una vez por cada elemento de xs, O(n)
   PEOR CASO: O(m * n)
-}
-- PROP: Retorna un par con los elementos de xs que no pertenecen a ys y su cant
filtrarNuevos :: Eq a => [a] -> [a] -> ([a], Int)
filtrarNuevos []     _  = ([], 0)
filtrarNuevos xs     [] = (xs, length xs)
filtrarNuevos (x:xs) ys = if elem x ys
                            then filtrarNuevos xs ys
                            else let (zs, n) = filtrarNuevos xs ys
                                  in ((x:zs), n + 1)

setToList (S xs _) = xs
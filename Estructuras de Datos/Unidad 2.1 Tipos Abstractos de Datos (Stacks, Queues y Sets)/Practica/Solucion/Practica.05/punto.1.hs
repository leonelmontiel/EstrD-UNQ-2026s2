
head' :: [a] -> a -- O(1)
head' (x:xs) = x

sumar :: Int -> Int -- O(1)
sumar x = x + 1 + 1 + 1 + 1 + 1 + 1 + 1 + 1 + 1

factorial :: Int -> Int -- O(n) siendo n el num dado
factorial 0 = 1
factorial n = n * factorial (n-1)

longitud :: [a] -> Int -- O(n) siendo n la cant de elems en la lista
longitud []     = 0
longitud (x:xs) = 1 + longitud xs

{-  COSTOS:
     - factorial O(n) 
     - recursion O(m) siendo m la cant de elems de la lista
    PEOR CASO: O(n * m) 
    JUSTIFICACION: Se llama a factorial de costo n en cada llamado recursivo m veces
-}
factoriales :: [Int] -> [Int] 
factoriales []     = []
factoriales (x:xs) = factorial x : factoriales xs

pertenece :: Eq a => a -> [a] -> Bool -- O(n) siendo n cant de elems de la lista
pertenece n []     = False
pertenece n (x:xs) = n == x || pertenece n xs

{-  COSTO:
     - pertenece O(n)
     - recursion O(n)
    PEOR CASO: O(n * 2)
-}
sinRepetidos :: Eq a => [a] -> [a]
sinRepetidos []     = []
sinRepetidos (x:xs) = 
    if pertenece x xs
      then sinRepetidos xs
      else x : sinRepetidos xs 

-- equivalente a (++)
append :: [a] -> [a] -> [a] -- O(n) siendo n cant de elems de la lista
append []     ys = ys
append (x:xs) ys = x : append xs ys

concatenar :: [String] -> String -- O(n^2)
concatenar []     = []
concatenar (x:xs) = x ++ concatenar xs

takeN :: Int -> [a] -> [a] -- O(n) siendo n el num dado
takeN 0 xs     = []
takeN n []     = []
takeN n (x:xs) = x : takeN (n-1) xs

dropN :: Int -> [a] -> [a] -- O(n) siendo n el num dado
dropN 0     xs = xs
dropN n     [] = []
dropN n (x:xs) = dropN (n-1) xs

partir :: Int -> [a] -> ([a], [a]) -- (n + n) = O(n)
partir n xs = (takeN n xs, dropN n xs)

minimo :: Ord a => [a] -> a -- O(n) siendo n la cant de elems de la lista
minimo [x] = x
minimo (x:xs) = min x (minimo xs)

sacar :: Eq a => a -> [a] -> [a] -- O(n) siendo n la cant de elems de la lista
sacar n []     = []
sacar n (x:xs) =
    if n == x
      then xs
      else x : sacar n xs

{-  COSTO:
     - minimo O(n)
     - sacar O(n)
     - recursion O(n)
    PEOR CASO: (n + n) * n = (2n) * n = O(n^2)
-}
ordenar :: Ord a => [a] -> [a] 
ordenar [] = []
orderar xs =
    let m = minimo xs
     in m : ordenar (sacar m xs)
module SetV2 
    (Set, emptyS, addS, belongs, sizeS, removeS, unionS, setToList) 
  where

data Set a = S [a] 
{-  obs: Sea (S xs) 
     - xs admite repetidos
-}

                                          -- siendo S la cant de elems del Set
emptyS :: Set a                           -- O(1)
addS :: Eq a => a -> Set a -> Set a       -- O(1)
belongs :: Eq a => a -> Set a -> Bool     -- O(S)
sizeS :: Eq a => Set a -> Int             -- O(S^2)
removeS :: Eq a => a -> Set a -> Set a    -- O(S)
unionS :: Eq a => Set a -> Set a -> Set a -- O(S)
setToList :: Eq a => Set a -> [a]         -- O(S^2)

emptyS = S []

addS x (S xs) = S (x:xs)

belongs x (S xs) = elem x xs

sizeS (S xs) = sizeL xs

sizeL :: Eq a => [a] -> Int -- O(n^2)
sizeL []     = 0
sizeL (x:xs) = if elem x xs
                 then sizeL xs
                 else 1 + sizeL xs

removeS x (S xs) = S (remove x xs)

remove :: Eq a => a -> [a] -> [a] -- O(n) siendo n la cant de elems de la Lista
remove x []     = []
remove x (y:ys) = if x == y 
                    then remove x ys
                    else y : remove x ys

unionS (S xs) (S ys) = S (xs ++ ys)

setToList (S xs) = sinRepetidos xs

sinRepetidos :: Eq a => [a] -> [a] -- O(n^2)
sinRepetidos []     = []
sinRepetidos (x:xs) = if elem x xs
                        then sinRepetidos xs
                        else x : sinRepetidos xs
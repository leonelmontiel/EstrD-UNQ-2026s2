---------------------------------------------------------------------------
-- TIPOS RECURSIVOS SIMPLES
---------------------------------------------------------------------------

data Color = Azul | Rojo
  deriving Show

data Celda = Bolita Color Celda | CeldaVacia
  deriving Show

celda = Bolita Rojo (Bolita Rojo (Bolita Rojo (Bolita Azul CeldaVacia)))

nroBolitas :: Color -> Celda -> Int
nroBolitas _ CeldaVacia      = 0
nroBolitas c (Bolita c' cel) = unoSi(esMismoColor c c') + nroBolitas c cel

unoSi :: Bool -> Int
unoSi b = if b then 1 else 0

esMismoColor :: Color -> Color -> Bool
esMismoColor Azul Azul = True
esMismoColor Rojo Rojo = True
esMismoColor _    _    = False

poner :: Color -> Celda -> Celda
poner c cel = Bolita c cel

sacar :: Color -> Celda -> Celda
sacar _ CeldaVacia      = CeldaVacia
sacar c (Bolita c' cel) = if esMismoColor c c'
                            then cel
                            else Bolita c' (sacar c cel) 

ponerN :: Int -> Color -> Celda -> Celda
ponerN 0 _ cel = cel
ponerN n c cel = poner c (ponerN (n - 1) c cel)

---------------------------------------------------------------------------

data Objeto = Cacharro | Tesoro
  deriving Show

data Camino = Fin | Cofre [Objeto] Camino | Nada Camino
  deriving Show

camino1 = Nada (Nada (Cofre [Cacharro, Tesoro] Fin))
camino2 = Cofre [Tesoro, Tesoro] (Nada Fin)
camino3 = Nada (Cofre [Tesoro, Cacharro] Fin)
camino4 = Nada (Cofre [Cacharro] (Cofre [Cacharro, Tesoro, Tesoro] Fin))

hayTesoro :: Camino -> Bool
hayTesoro Fin           = False
hayTesoro (Nada c)      = hayTesoro c
hayTesoro (Cofre os c) = tieneTesoro os || hayTesoro c

tieneTesoro :: [Objeto] -> Bool
tieneTesoro []     = False
tieneTesoro (o:os) = esTesoro o || tieneTesoro os

esTesoro :: Objeto -> Bool
esTesoro Tesoro = True
esTesoro _      = False

-- PRECOND: Tiene que haber al menos un Tesoro en el Camino
pasosHastaTesoro :: Camino -> Int
pasosHastaTesoro Fin           = error "Debe haber un Tesoro en el Camino"
pasosHastaTesoro (Nada c)      = 1 + pasosHastaTesoro c
pasosHastaTesoro (Cofre os c) = if tieneTesoro os
                                  then 0
                                  else 1 + pasosHastaTesoro c

hayTesoroEn :: Int -> Camino -> Bool
hayTesoroEn 0 c           = hayTesoroEnCaminoActual c
hayTesoroEn n (Nada c)    = hayTesoroEn (n - 1) c
hayTesoroEn n (Cofre _ c) = hayTesoroEn (n - 1) c
hayTesoroEn _ _           = False

hayTesoroEnCaminoActual :: Camino -> Bool
hayTesoroEnCaminoActual (Cofre os _) = tieneTesoro os
hayTesoroEnCaminoActual _            = False 

alMenosNTesoros :: Int -> Camino -> Bool
alMenosNTesoros 0 _ = True
alMenosNTesoros n c = n <= contarTesorosHastaN n c

contarTesorosHastaN :: Int -> Camino -> Int
contarTesorosHastaN 0 _            = 0
contarTesorosHastaN n Fin          = 0
contarTesorosHastaN n (Nada c)     = contarTesorosHastaN n c
contarTesorosHastaN n (Cofre os c) = let cantTesoros = contarObjetosHastaN n os
                                      in if cantTesoros >= n 
                                           then cantTesoros
                                           else cantTesoros + contarTesorosHastaN (n - cantTesoros) c

contarObjetosHastaN :: Int -> [Objeto] -> Int
contarObjetosHastaN 0 _      = 0
contarObjetosHastaN _ []     = 0
contarObjetosHastaN n (o:os) = if esTesoro o
                                 then 1 + contarObjetosHastaN (n - 1) os
                                 else contarObjetosHastaN n os

-- PRECOND: n <= m                                  
cantTesorosEntre :: Int -> Int -> Camino -> Int
cantTesorosEntre 0 n c            = cantTesorosHasta n c
cantTesorosEntre _ _ Fin          = 0
cantTesorosEntre n m (Nada c)     = cantTesorosEntre (n - 1) (m - 1) c
cantTesorosEntre n m (Cofre _ c)  = cantTesorosEntre (n - 1) (m - 1) c

cantTesorosHasta :: Int -> Camino -> Int
cantTesorosHasta 0 c            = cantTesorosEnCaminoActual c
cantTesorosHasta n Fin          = 0
cantTesorosHasta n (Nada c)     = cantTesorosHasta (n - 1) c
cantTesorosHasta n (Cofre os c) = contarTesorosEn os + cantTesorosEntre 0 (n - 1) c

contarTesorosEn :: [Objeto] -> Int
contarTesorosEn []     = 0
contarTesorosEn (o:os) = unoSi(esTesoro o) + contarTesorosEn os

cantTesorosEnCaminoActual :: Camino -> Int
cantTesorosEnCaminoActual (Cofre os _) = contarTesorosEn os
cantTesorosEnCaminoActual _            = 0

---------------------------------------------------------------------------
-- TIPOS ARBOREOS
---------------------------------------------------------------------------

data Tree a = EmptyT | NodeT a (Tree a) (Tree a)
  deriving Show

arbol1 :: Tree Int
arbol1 = NodeT 5 EmptyT EmptyT

arbol2 :: Tree Int
arbol2 = NodeT 5 (NodeT 3 EmptyT EmptyT) 
                 (NodeT 7 EmptyT EmptyT)

arbol3 :: Tree Int
arbol3 = NodeT 10 
                (NodeT 5 
                    (NodeT 3 EmptyT EmptyT) 
                    (NodeT 7 EmptyT EmptyT)) 
                (NodeT 8
                    (NodeT 5 EmptyT EmptyT) 
                    (NodeT 20 EmptyT EmptyT))

arbol4 :: Tree Int
arbol4 = NodeT 2 (arbol3) EmptyT 

sumarT :: Tree Int -> Int
sumarT EmptyT          = 0
sumarT (NodeT n ti td) = n + sumarT ti + sumarT td

sizeT :: Tree a -> Int
sizeT EmptyT          = 0
sizeT (NodeT _ ti td) = 1 + sizeT ti + sizeT td

mapDobleT :: Tree Int -> Tree Int
mapDobleT EmptyT          = EmptyT
mapDobleT (NodeT n ti td) = NodeT (n * 2) (mapDobleT ti) (mapDobleT td)

perteneceT :: Eq a => a -> Tree a -> Bool
perteneceT _ EmptyT          = False
perteneceT x (NodeT y ti td) = x == y 
                            || perteneceT x ti 
                            || perteneceT x td

aparicionesT :: Eq a => a -> Tree a -> Int
aparicionesT _ EmptyT          = 0
aparicionesT x (NodeT y ti td) = unoSi (x == y) 
                               + aparicionesT x ti 
                               + aparicionesT x td 

leaves :: Tree a -> [a]
leaves EmptyT          = []
leaves (NodeT x ti td) = if isEmptyT ti && isEmptyT td
                                   then [x]
                                   else leaves ti ++ leaves td

isEmptyT :: Tree a -> Bool
isEmptyT EmptyT = True
isEmptyT _      = False

heightT :: Tree a -> Int
heightT EmptyT          = 0
heightT (NodeT _ ti td) = 1 + max (heightT ti) 
                                  (heightT td)

mirrorT :: Tree a -> Tree a
mirrorT EmptyT          = EmptyT
mirrorT (NodeT x ti td) = NodeT x (mirrorT td) (mirrorT ti)

toList :: Tree a -> [a]
toList EmptyT          = []
toList (NodeT x ti td) = toList ti ++ [x] ++ toList td

-- n >= 0
levelN :: Int -> Tree a -> [a]
levelN _ EmptyT          = []
levelN 0 (NodeT x _  _)  = [x]
levelN n (NodeT _ ti td) = levelN (n - 1) ti ++ levelN (n - 1) td 

listPerLevel :: Tree a -> [[a]]
listPerLevel EmptyT          = []
listPerLevel (NodeT x ti td) = [x] : juntar (listPerLevel ti) (listPerLevel td)

juntar :: [[a]] -> [[a]] -> [[a]]
juntar []       yss      = yss
juntar xss      []       = xss
juntar (xs:xss) (ys:yss) = (xs ++ ys) : juntar xss yss

ramaMasLarga :: Tree a -> [a]
ramaMasLarga EmptyT          = []
ramaMasLarga (NodeT x ti td) = x : if length (ramaMasLarga ti) > length (ramaMasLarga td)
                                    then ramaMasLarga ti
                                    else ramaMasLarga td

todosLosCaminos :: Tree a -> [[a]]
todosLosCaminos EmptyT          = []
todosLosCaminos (NodeT x ti td) = [x] : consATodos x (todosLosCaminos ti ++ todosLosCaminos td)

consATodos :: a -> [[a]] -> [[a]]
consATodos x []       = []
consATodos x (ys:yss) = (x:ys) : consATodos x yss

todosLosCaminos' :: Tree a -> [[a]]
todosLosCaminos' EmptyT = []
todosLosCaminos' (NodeT x ti td) = raizATodos x (todosLosCaminos' ti ++ todosLosCaminos' td)

raizATodos :: a -> [[a]] -> [[a]]
raizATodos x []       = [[x]]
raizATodos x (ys:yss) = (x:ys) : raizATodos x yss

---------------------------------------------------------------------------
-- EXPRESIONES ARITMETICAS
---------------------------------------------------------------------------

data ExpA = Valor Int
         | Sum  ExpA ExpA
         | Prod ExpA ExpA
         | Neg  ExpA
  deriving Show

expresion1 = Valor 10
expresion2 = Sum (Valor 7) (Valor 0)
expresion3 = Sum (Valor 23) (Prod (Valor 2) (Valor 0))
expresion4 = Prod (Valor 5) (Valor 3)
expresion5 = Neg (Valor 6)
expresion6 = Neg (expresion5)

eval :: ExpA -> Int
eval (Valor n)    = n
eval (Sum e1 e2)  = eval e1 + eval e2
eval (Prod e1 e2) = eval e1 * eval e2
eval (Neg e)      = - (eval e)

simplificar :: ExpA -> ExpA
simplificar (Valor n)    = Valor n
simplificar (Sum e1 e2)  = simplificarSum e1 e2
simplificar (Prod e1 e2) = simplificarProd e1 e2
simplificar (Neg e)      = simplificarNeg e

simplificarSum :: ExpA -> ExpA -> ExpA
simplificarSum (Valor 0) e         = simplificar e
simplificarSum e         (Valor 0) = simplificar e
simplificarSum e1        e2        = Sum (simplificar e1) (simplificar e2)

simplificarProd :: ExpA -> ExpA -> ExpA
simplificarProd (Valor 0) e         = Valor 0
simplificarProd e         (Valor 0) = Valor 0
simplificarProd (Valor 1) e         = simplificar e
simplificarProd e         (Valor 1) = simplificar e
simplificarProd e1        e2        = Prod (simplificar e1) (simplificar e2)

simplificarNeg :: ExpA -> ExpA
simplificarNeg (Neg e) = simplificar e
simplificarNeg e       = Neg (simplificar e)
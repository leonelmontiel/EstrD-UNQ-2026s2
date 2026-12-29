---------------------------------------------------------------------------
-- RECURSION SOBRE NUMEROS
---------------------------------------------------------------------------

data Pizza = Prepizza
           | Capa Ingrediente Pizza
  deriving Show

data Ingrediente = Salsa
                 | Queso
                 | Jamon
                 | Aceitunas Int
  deriving Show

pizza1 = 
    Capa Salsa (
        Capa Queso (
            Capa (Aceitunas 8) Prepizza
        )
    )

pizza2 = 
    Capa Jamon (
        Capa Queso (
            Capa Jamon (
                Capa Jamon pizza1
                )
        )
    )

cantidadDeCapas :: Pizza -> Int
cantidadDeCapas Prepizza   = 0
cantidadDeCapas (Capa _ p) = 1 + cantidadDeCapas p

armarPizza :: [Ingrediente] -> Pizza
armarPizza []     = Prepizza
armarPizza (i:is) = Capa i (armarPizza is)

sacarJamon :: Pizza -> Pizza
sacarJamon Prepizza   = Prepizza
sacarJamon (Capa i p) = if esJamon i
                          then sacarJamon p
                          else Capa i (sacarJamon p)

esJamon :: Ingrediente -> Bool
esJamon Jamon = True
esJamon _     = False

tieneSoloSalsaYQueso :: Pizza -> Bool
tieneSoloSalsaYQueso Prepizza   = True
tieneSoloSalsaYQueso (Capa i p) = (esSalsa i || esQueso i) 
                               && tieneSoloSalsaYQueso p 

esSalsa :: Ingrediente -> Bool
esSalsa Salsa = True
esSalsa _     = False

esQueso :: Ingrediente -> Bool
esQueso Queso = True
esQueso _     = False

duplicarAceitunas :: Pizza -> Pizza
duplicarAceitunas Prepizza   = Prepizza
duplicarAceitunas (Capa i p) = Capa (duplicarSiEsAceituna i) (duplicarAceitunas p)

duplicarSiEsAceituna :: Ingrediente -> Ingrediente
duplicarSiEsAceituna (Aceitunas n) = Aceitunas (n * 2)
duplicarSiEsAceituna i             = i

cantCapasPorPizza :: [Pizza] -> [(Int, Pizza)]
cantCapasPorPizza []     = []
cantCapasPorPizza (p:ps) = (cantidadDeCapas p, p) : cantCapasPorPizza ps

---------------------------------------------------------------------------
-- MAPA DE TESOROS
---------------------------------------------------------------------------

data Dir = Izq | Der
  deriving Show

data Objeto = Tesoro | Chatarra
  deriving Show

data Cofre = Cofre [Objeto]
  deriving Show

data Mapa = Fin Cofre
          | Bifurcacion Cofre Mapa Mapa
  deriving Show

mapa1 = Bifurcacion cofre3 (Fin  cofre1) (Fin (Cofre [Tesoro]))
mapa2 = Bifurcacion cofre3 (Fin (Cofre [])) (Fin (Cofre []))
mapa3 = Bifurcacion cofre3 (Fin (Cofre [])) mapa2
mapa4 = Bifurcacion cofre2 mapa1 mapa3
mapa5 = Bifurcacion cofre3 mapa1 mapa4

cofre1 = Cofre [Chatarra, Tesoro, Tesoro, Chatarra]
cofre2 = Cofre [Chatarra, Tesoro]
cofre3 = Cofre [Chatarra, Chatarra, Chatarra]

hayTesoro :: Mapa -> Bool
hayTesoro (Fin c)               = hayTesoroC c
hayTesoro (Bifurcacion c mi md) = hayTesoroC c || hayTesoro mi || hayTesoro md

hayTesoroC :: Cofre -> Bool
hayTesoroC (Cofre os) = hayTesoroL os

objetosC :: Cofre -> [Objeto]
objetosC (Cofre os) = os

hayTesoroL :: [Objeto] -> Bool
hayTesoroL []     = False
hayTesoroL (o:os) = esTesoro o || hayTesoroL os

esTesoro :: Objeto -> Bool
esTesoro Tesoro = True
esTesoro _      = False

hayTesoroEn :: [Dir] -> Mapa -> Bool
hayTesoroEn []     m                     = hayTesoroC (cofreM m)
hayTesoroEn ds     (Fin _)               = False
hayTesoroEn (d:ds) (Bifurcacion _ mi md) = if esIzq d
                                             then hayTesoroEn ds mi
                                             else hayTesoroEn ds md 

esIzq :: Dir -> Bool
esIzq Izq = True
esIzq _   = False

cofreM :: Mapa -> Cofre
cofreM (Fin c)             = c
cofreM (Bifurcacion c _ _) = c

-- PRECOND: Existe un tesoro y es unico
caminoAlTesoro :: Mapa -> [Dir]
caminoAlTesoro (Fin c)               = if (hayTesoroC c) then [] else error "Debe Haber un Tesoro en el Mapa"
caminoAlTesoro (Bifurcacion c mi md) = 
    if hayTesoroC c
      then []
      else let nextDir = dirAlTesoro mi md
            in fst nextDir : caminoAlTesoro (snd nextDir)

-- PRECOND: Hay un Mapa con un tesoro
dirAlTesoro :: Mapa -> Mapa -> (Dir, Mapa)
dirAlTesoro mi md = if hayTesoro mi 
                      then (Izq, mi)
                      else (Der, md)

caminoDeLaRamaMasLarga :: Mapa -> [Dir]
caminoDeLaRamaMasLarga (Fin _)               = []
caminoDeLaRamaMasLarga (Bifurcacion _ mi md) = 
    if length (caminoDeLaRamaMasLarga mi) >= length (caminoDeLaRamaMasLarga md)
      then Izq : caminoDeLaRamaMasLarga mi
      else Der : caminoDeLaRamaMasLarga md

tesorosPorNivel :: Mapa -> [[Objeto]]
tesorosPorNivel (Fin c)               = tesoros c : []
tesorosPorNivel (Bifurcacion c mi md) = tesoros c : juntar (tesorosPorNivel mi) 
                                                           (tesorosPorNivel md)

tesoros :: Cofre -> [Objeto]
tesoros (Cofre os) = tesorosL os

tesorosL :: [Objeto] -> [Objeto]
tesorosL []     = []
tesorosL (o:os) = if esTesoro o 
                          then o : tesorosL os
                          else tesorosL os

juntar :: [[a]] -> [[a]] -> [[a]]
juntar []       yss      = yss
juntar xss      []       = xss
juntar (xs:xss) (ys:yss) = (xs ++ ys) : juntar xss yss

todosLosCaminos :: Mapa -> [[Dir]]
todosLosCaminos (Fin _)               = []
todosLosCaminos (Bifurcacion _ mi md) = consACada Izq (todosLosCaminos mi) 
                                     ++ consACada Der (todosLosCaminos md)

consACada :: a -> [[a]] -> [[a]]
consACada x []       = [x] : []
consACada x (ys:yss) = (x:ys) : consACada x yss

todosLosCaminosHojas :: Mapa -> [[Dir]]
todosLosCaminosHojas (Fin _)               = [[]]
todosLosCaminosHojas (Bifurcacion _ mi md) = consACada' Izq (todosLosCaminosHojas mi) 
                                          ++ consACada' Der (todosLosCaminosHojas md)

consACada' :: a -> [[a]] -> [[a]]
consACada' _ []       = []
consACada' x (ys:yss) = (x:ys) : consACada' x yss

---------------------------------------------------------------------------
-- NAVE ESPACIAL
---------------------------------------------------------------------------

data Componente = LanzaTorpedos | Motor Int | Almacen [Barril]
  deriving Show

data Barril = Comida | Oxigeno | Torpedo | Combustible
  deriving Show

data Sector = S SectorId [Componente] [Tripulante]
  deriving Show

type SectorId = String
type Tripulante = String

data Tree a = EmptyT | NodeT a (Tree a) (Tree a)
  deriving Show

data Nave = N (Tree Sector)
  deriving Show

componentes1 :: [Componente]
componentes1 = [LanzaTorpedos, Motor 1, Almacen barriles1]
componentes2 = [Motor 2, Almacen barriles2]
componentes3 = [Motor 6, Almacen []]

barriles1 :: [Barril]
barriles1 = [Comida, Oxigeno, Combustible]
barriles2 = [Torpedo, Torpedo, Torpedo]

sector1 :: Sector
sector1 = S "S1" componentes1 ["Tripulante1", "Tripulante2"]
sector2 = S "S2" componentes2 ["Tripulante3", "Tripulante4", "Tripulante2"]
sector3 = S "S3" componentes3 ["Tripulante3", "Tripulante4", "Tripulante2"]

arbolSectores :: Tree Sector
arbolSectores = NodeT sector1 (NodeT sector2 EmptyT EmptyT) (NodeT sector3 EmptyT EmptyT)

nave :: Nave
nave = N arbolSectores

sectores :: Nave -> [SectorId]
sectores (N ts) = sectoresT ts

sectoresT :: Tree Sector -> [SectorId]
sectoresT EmptyT          = []
sectoresT (NodeT s ti td) = idSector s : sectoresT ti ++ sectoresT td

idSector :: Sector -> SectorId
idSector (S id _ _) = id

poderDePropulsion :: Nave -> Int
poderDePropulsion (N ts) = poderDePropulsionT ts

poderDePropulsionT :: Tree Sector -> Int
poderDePropulsionT EmptyT          = 0
poderDePropulsionT (NodeT s ti td) = poderDePropulsionS s 
                                   + poderDePropulsionT ti
                                   + poderDePropulsionT td

poderDePropulsionS :: Sector -> Int
poderDePropulsionS (S _ cs _) = poderDePropulsionC cs

poderDePropulsionC :: [Componente] -> Int
poderDePropulsionC []     = 0
poderDePropulsionC (c:cs) = poderMotor c + poderDePropulsionC cs

poderMotor :: Componente -> Int
poderMotor (Motor n) = n
poderMotor _         = 0

barriles :: Nave -> [Barril]
barriles (N ts) = barrilesT ts

barrilesT :: Tree Sector -> [Barril]
barrilesT EmptyT          = []
barrilesT (NodeT s ti td) = barrilesS s ++ barrilesT ti ++ barrilesT td

barrilesS :: Sector -> [Barril]
barrilesS (S _ cs _) = barrilesC cs 

barrilesC :: [Componente] -> [Barril]
barrilesC []     = []
barrilesC (c:cs) = barrilesAlmacen c ++ barrilesC cs

barrilesAlmacen :: Componente -> [Barril]
barrilesAlmacen (Almacen bs) = bs
barrilesAlmacen _            = []

agregarASector :: [Componente] -> SectorId -> Nave -> Nave
agregarASector cs id (N ts) = N (agregarASectorT cs id ts)

agregarASectorT :: [Componente] -> SectorId -> Tree Sector -> Tree Sector
agregarASectorT cs id EmptyT           = EmptyT
agregarASectorT cs id (NodeT s ti td) = if id == idSector s 
                                          then NodeT (agregarComponentes cs s) ti td
                                          else NodeT s (agregarASectorT cs id ti)
                                                       (agregarASectorT cs id td)

agregarComponentes :: [Componente] -> Sector -> Sector
agregarComponentes cs' (S id cs ts) = S id (cs' ++ cs) ts


-- PRECOND: Todos los IDs de la lista existen en la nave
asignarTripulanteA :: Tripulante -> [SectorId] -> Nave -> Nave
asignarTripulanteA t [] n      = n
asignarTripulanteA t cs (N ts) = N (asignarTripulanteAS t cs ts)

-- PRECOND: la lista no es vacia
asignarTripulanteAS :: Tripulante -> [SectorId] -> Tree Sector -> Tree Sector
asignarTripulanteAS t []       ts = ts
asignarTripulanteAS t (id:ids) ts = asignarTripulanteAS t ids (asignarUnTripulanteAT t id ts)

asignarUnTripulanteAT :: Tripulante -> SectorId -> Tree Sector -> Tree Sector
asignarUnTripulanteAT t id EmptyT          = EmptyT
asignarUnTripulanteAT t id (NodeT s ti td) = if id == idSector s
                                               then NodeT (incorporarASector t s) ti td
                                               else NodeT s (asignarUnTripulanteAT t id ti)
                                                            (asignarUnTripulanteAT t id td)

incorporarASector :: Tripulante -> Sector -> Sector
incorporarASector t (S id cs ts) = S id cs (t:ts)

sectoresAsignados :: Tripulante -> Nave -> [SectorId]
sectoresAsignados t (N ts) = sinRepetir (sectoresAsignadosT t ts)

sectoresAsignadosT :: Tripulante -> Tree Sector -> [SectorId]
sectoresAsignadosT t EmptyT          = []
sectoresAsignadosT t (NodeT s ti td) = agregarSiEstaAsignado t s 
                                    ++ sectoresAsignadosT t ti
                                    ++ sectoresAsignadosT t td

agregarSiEstaAsignado :: Tripulante -> Sector -> [SectorId]
agregarSiEstaAsignado t (S id _ ts) = if elem t ts then [id] else []

sinRepetir :: Eq a => [a] -> [a]
sinRepetir []     = []
sinRepetir (x:xs) = if elem x xs 
                      then sinRepetir xs 
                      else x : sinRepetir xs

tripulantes :: Nave -> [Tripulante]
tripulantes (N ts) = sinRepetir (tripulantesT ts)

tripulantesT :: Tree Sector -> [Tripulante]
tripulantesT EmptyT          = []
tripulantesT (NodeT s ti td) = tripulantesS s 
                            ++ tripulantesT ti
                            ++ tripulantesT td

tripulantesS :: Sector -> [Tripulante]
tripulantesS (S _ _ ts) = ts

---------------------------------------------------------------------------
-- MANADA DE LOBOS
---------------------------------------------------------------------------

type Presa      = String -- nombre de presa
type Territorio = String -- nombre de territorio 
type Nombre     = String -- nombre de lobo

data Lobo = Cazador Nombre [Presa] Lobo Lobo Lobo 
          | Explorador Nombre [Territorio] Lobo Lobo 
          | Cria Nombre 
    deriving Show

data Manada = M Lobo
    deriving Show

cazador1 = Cazador "Apolo" ["Ciervo", "Cebra", "Jirafa", "Hipopotamo"]
                (Cria "Dioniso")
                (Cria "Hefesto")
                (Cria "Demeter")

cazador2 = Cazador "Artemisa" ["Ciervo", "Cebra"] 
                (Explorador "Poseidon" ["Norte", "Sur", "Este"] (Cria "Atenea") (Cria "Afrodita")) 
                (Explorador "Hermes" ["Este"] (Cria "Ares") (Cria "Hera")) 
                (Cria "Zeus")  

manada1 = M cazador2
manada2 = M cazador1
manada3 = M (Cazador "Hades" [] 
                cazador1 
                (Cria "Persefone") 
                cazador2
            )

buenaCaza :: Manada -> Bool
buenaCaza (M ls) = cantCrias ls < cantAlimento ls

cantCrias :: Lobo -> Int
cantCrias (Cazador _ _ l1 l2 l3) = cantCrias l1 + cantCrias l2 + cantCrias l3
cantCrias (Explorador _ _ l1 l2) = cantCrias l1 + cantCrias l2
cantCrias (Cria _)               = 1

cantAlimento :: Lobo -> Int
cantAlimento (Cria _)                = 0
cantAlimento (Explorador _ _ l1 l2) = cantAlimento l1 + cantAlimento l2
cantAlimento (Cazador _ ps l1 l2 l3) = length ps 
                                     + cantAlimento l1 
                                     + cantAlimento l2 
                                     + cantAlimento l3

elAlfa :: Manada -> (Nombre, Int)
elAlfa (M ls) = elAlfaL ls

elAlfaL :: Lobo -> (Nombre, Int)
elAlfaL (Cazador n ps l1 l2 l3) = elAlfaEntre (n, length ps) 
                                              (elAlfaEntre (elAlfaEntre (elAlfaL l1) 
                                                                        (elAlfaL l2)
                                                           ) 
                                                           (elAlfaL l3)
                                              )
elAlfaL (Explorador n _ l1 l2)  = elAlfaEntre (n, 0) 
                                              (elAlfaEntre (elAlfaL l1) (elAlfaL l2))
elAlfaL (Cria n)                = (n, 0)

elAlfaEntre :: (Nombre, Int) -> (Nombre, Int) -> (Nombre, Int) 
elAlfaEntre (n, x) (n', y) = if x > y then (n, x) else (n', y)

losQueExploraron :: Territorio -> Manada -> [Nombre]
losQueExploraron t (M ls) = losQueExploraronL t ls

losQueExploraronL :: Territorio -> Lobo -> [Nombre]
losQueExploraronL _ (Cria _)                   = []
losQueExploraronL t (Cazador _ _ l1 l2 l3)     = losQueExploraronL t l1 
                                              ++ losQueExploraronL t l2 
                                              ++ losQueExploraronL t l3
losQueExploraronL t (Explorador n ts l1 l2) = if elem t ts 
                                                then n : losQueExploraronL t l1 
                                                      ++ losQueExploraronL t l2 
                                                else losQueExploraronL t l1 
                                                  ++ losQueExploraronL t l2 

exploradoresPorTerritorio :: Manada -> [(Territorio, [Nombre])]
exploradoresPorTerritorio (M ls) = territoriosSinRepetir (exploradoresPorTerritorioL ls)

exploradoresPorTerritorioL :: Lobo -> [(Territorio, [Nombre])]
exploradoresPorTerritorioL (Cria _)                = []
exploradoresPorTerritorioL (Cazador _ _ l1 l2 l3)  = exploradoresPorTerritorioL l1 
                                                  ++ exploradoresPorTerritorioL l2 
                                                  ++ exploradoresPorTerritorioL l3
exploradoresPorTerritorioL (Explorador n ts l1 l2) = agregarExploradorATerritorios n ts 
                                                  ++ exploradoresPorTerritorioL l1 
                                                  ++ exploradoresPorTerritorioL l2

agregarExploradorATerritorios :: Nombre -> [Territorio] -> [(Territorio, [Nombre])] 
agregarExploradorATerritorios _ []     = []
agregarExploradorATerritorios n (t:ts) = (t, [n]) : agregarExploradorATerritorios n ts

territoriosSinRepetir :: [(Territorio, [Nombre])] -> [(Territorio, [Nombre])]
territoriosSinRepetir []        = []
territoriosSinRepetir (tn:tns) = agregarTerriorioYNombres tn (territoriosSinRepetir tns)

agregarTerriorioYNombres :: (Territorio, [Nombre]) -> [(Territorio, [Nombre])] -> [(Territorio, [Nombre])]
agregarTerriorioYNombres (t, ns) []            = [(t, ns)]
agregarTerriorioYNombres tns'    ((t, ns):tns) = let (t', ns') = tns'
                                                  in if t' == t 
                                                       then (t, (ns' ++ ns)) : tns
                                                       else (t, ns) : agregarTerriorioYNombres tns' tns

-- PRECOND: Hay un lobo con dicho nombre y es unico
cazadoresSuperioresDe :: Nombre -> Manada -> [Nombre]
cazadoresSuperioresDe n (M ls) = if hayLoboEn n ls 
                                   then cazadoresSuperioresDeL n ls
                                   else error "Debe haber un lobo con el nombre dado"

cazadoresSuperioresDeL :: Nombre -> Lobo -> [Nombre]
cazadoresSuperioresDeL _ (Cria _)                 = []
cazadoresSuperioresDeL n (Explorador _ _ l1 l2)   = if hayLoboEn n l1
                                                      then cazadoresSuperioresDeL n l1
                                                      else cazadoresSuperioresDeL n l2
cazadoresSuperioresDeL n (Cazador n' _ l1 l2 l3) = if n == n' then []
                                                              else if hayLoboEn n l2 then n' : cazadoresSuperioresDeL n l2
                                                              else if hayLoboEn n l1 then n' : cazadoresSuperioresDeL n l1
                                                                                     else n' : cazadoresSuperioresDeL n l3
                                                              
hayLoboEn :: Nombre -> Lobo -> Bool
hayLoboEn n (Cria n')               = n == n'
hayLoboEn n (Explorador n' _ l1 l2) = n == n' || hayLoboEn n l1 || hayLoboEn n l2
hayLoboEn n (Cazador n' _ l1 l2 l3) = n == n' || hayLoboEn n l1 || hayLoboEn n l2 || hayLoboEn n l3

manadaEj = M 
            (Cazador "DienteFiloso" ["Bufalos", "Antilopes"] 
              (Cria "Hopito") 
              (Explorador "Incansable" ["Oeste hasta el rio"] 
                  (Cria "MechonGris") 
                  (Cria "Rabito") 
              ) 
              (Cazador "Garras" ["Antilopes", "Ciervos"] 
                  (Explorador "Zarpado" ["Bosque este"] 
                      (Cria "Osado") 
                      (Cazador "Mandibulas" ["Cerdos", "Pavos"] 
                          (Cria "Desgrenado") 
                          (Cria "Malcriado") 
                          (Cazador "TrituraHuesos" ["Conejos"] 
                              (Cria "Peludo") 
                              (Cria "Largo") 
                              (Cria "Menudo") 
                          ) 
                      ) 
                  ) 
                  (Cria "Garrita") 
                  (Cria "Manchas") 
              )
            )

-- cazadoresSuperioresDe "Mandibulas" manadaEj   = ["DienteFiloso", "Garras"] 
-- cazadoresSuperioresDe "Rabito" manadaEj       = ["DienteFiloso"] 
-- cazadoresSuperioresDe "DienteFiloso" manadaEj = [] 
-- cazadoresSuperioresDe "Peludo" manadaEj       = ["DienteFiloso", "Garras", "Mandibulas", "TrituraHuesos"]
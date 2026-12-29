---------------------------------------------------------------------------
-- RECURSION SOBRE LISTAS
---------------------------------------------------------------------------

sumatoria :: [Int] -> Int
sumatoria []     = 0
sumatoria (n:ns) = n + sumatoria ns

longitud :: [a] -> Int
longitud []     = 0
longitud (_:xs) = 1 + longitud xs

sucesores :: [Int] -> [Int]
sucesores []     = []
sucesores (n:ns) = [n + 1] ++ sucesores ns

conjuncion :: [Bool] -> Bool
conjuncion []     = True
conjuncion (b:bs) = b && conjuncion bs

disyuncion :: [Bool] -> Bool
disyuncion []     = False
disyuncion (b:bs) = b || disyuncion bs

aplanar :: [[a]] -> [a]
aplanar []     = []
aplanar (l:ls) = l ++ aplanar ls

pertenece :: Eq a => a -> [a] -> Bool
pertenece _ []     = False
pertenece e (x:xs) = e == x || pertenece e xs

apariciones :: Eq a => a -> [a] -> Int
apariciones _ []     = 0
apariciones e (x:xs) = unoSi(e == x) + apariciones e xs

unoSi :: Bool -> Int
unoSi b = if b then 1 else 0

losMenoresA :: Int -> [Int] -> [Int]
losMenoresA _ []     = []
losMenoresA m (n:ns) = if n < m 
                         then n : losMenoresA m ns 
                         else losMenoresA m ns

lasDeLongitudMayorA :: Int -> [[a]] -> [[a]]
lasDeLongitudMayorA _ []     = []
lasDeLongitudMayorA n (l:ls) = if longitud l > n
                                 then l : lasDeLongitudMayorA n ls
                                 else lasDeLongitudMayorA n ls

agregarAlFinal :: [a] -> a -> [a]
agregarAlFinal []     e = [e] 
agregarAlFinal (x:xs) e = x : agregarAlFinal xs e

agregar :: [a] -> [a] -> [a]
agregar []     ys     = ys
agregar xs     []     = xs
agregar (x:xs) ys = x : agregar xs ys 

reversa :: [a] -> [a]
reversa []     = []
reversa (x:xs) = reversa xs ++ [x]

zipMaximos :: [Int] -> [Int] -> [Int]
zipMaximos []     _      = []
zipMaximos _      []     = []
zipMaximos (x:xs) (y:ys) = max x y : zipMaximos xs ys

-- PRECOND: La lista no es vacia
elMinimo :: Ord a => [a] -> a
elMinimo (x:[]) = x -- equivalente a [x] = x
elMinimo (x:xs) = min x (elMinimo xs)

elMinimo' :: Ord a => [a] -> a
elMinimo' []     = error "La lista no puede ser vacia"
elMinimo' (x:xs) = if null xs
                     then x
                     else min x (elMinimo' xs)

---------------------------------------------------------------------------
-- RECURSION SOBRE NUMEROS
---------------------------------------------------------------------------

-- PRECOND: n >= 0
factorial :: Int -> Int
factorial 0 = 1
factorial n = n * factorial (n - 1)

cuentaRegresiva :: Int -> [Int]
cuentaRegresiva n = if n <= 0
                      then []
                      else n : cuentaRegresiva (n - 1)

repetir :: Int -> a -> [a]
repetir 0 _ = []
repetir n x = x : repetir (n - 1) x

losPrimeros :: Int -> [a] -> [a]
losPrimeros 0 _      = []
losPrimeros _ []     = []
losPrimeros n (x:xs) = x : losPrimeros (n - 1) xs

sinLosPrimeros :: Int -> [a] -> [a]
sinLosPrimeros 0 xs     = xs
sinLosPrimeros _ []     = []
sinLosPrimeros n (_:xs) = sinLosPrimeros (n - 1) xs

---------------------------------------------------------------------------
-- REGISTROS
---------------------------------------------------------------------------

data Persona = P String Int -- nombre edad
  deriving Show

nombre :: Persona -> String 
nombre (P n _) = n

zeus     = P  "Zeus" 33 
hera     = P "Hera" 27 
ares     = P "Ares" 15 
artemisa = P "Artemisa" 13 
apolo    = P "Apolo" 13  
clan = [zeus, hera, ares, artemisa, apolo]

mayoresA :: Int -> [Persona] -> [Persona]
mayoresA _ []     = []
mayoresA e (p:ps) = if esMayorA e p 
                      then p : mayoresA e ps
                      else mayoresA e ps  

esMayorA :: Int -> Persona -> Bool
esMayorA n (P _ e) = n < e

-- La lista posee al menos una Persona
promedioEdad :: [Persona] -> Int
promedioEdad [] = error "La lista no puede ser vacia"
promedioEdad ps = div (edadTotal ps) (length ps)

edadTotal :: [Persona] -> Int
edadTotal []     = 0
edadTotal (p:ps) = edad p + edadTotal ps

edad :: Persona -> Int
edad (P _ e) = e

-- La lista posee al menos una Persona
elMasViejo :: [Persona] -> Persona
elMasViejo []     = error "La lista no puede ser vacia"
elMasViejo (p:ps) = if null ps
                      then p
                      else elMasViejoEntre p (elMasViejo ps)

elMasViejoEntre :: Persona -> Persona -> Persona
elMasViejoEntre p1 p2 = if edad p1 > edad p2 then p1 else p2

---------------------------------------------------------------------------

data TipoDePokemon = Agua | Fuego | Planta
  deriving Show

data Pokemon = Pk TipoDePokemon Int -- Tipo Energia
  deriving Show

data Entrenador = E String [Pokemon] -- Nombre Pokemones
  deriving Show

pokemones :: Entrenador -> [Pokemon]
pokemones (E _ pks) = pks

charmander = Pk Fuego 50 
squirtle   = Pk Agua 45 
bulbasaur  = Pk Planta 55 
magikarp   = Pk Agua 30 
geodude    = Pk Fuego 40 
ash   = E "Ash" [charmander, squirtle, magikarp] 
brock = E "Brock" [charmander, geodude] 
misty = E "Misty" [geodude, bulbasaur, magikarp] 

cantPokemon :: Entrenador -> Int
cantPokemon e = length (pokemones e)

cantPokemonDe :: TipoDePokemon -> Entrenador -> Int
cantPokemonDe t (E _ pks) = cantPokemonDeL t pks

cantPokemonDeL :: TipoDePokemon -> [Pokemon] -> Int
cantPokemonDeL _ []       = 0
cantPokemonDeL t (pk:pks) = unoSi(esMismoTipo t (tipoDe pk)) + cantPokemonDeL t pks

esMismoTipo :: TipoDePokemon -> TipoDePokemon -> Bool
esMismoTipo Agua   Agua   = True
esMismoTipo Fuego  Fuego  = True
esMismoTipo Planta Planta = True
esMismoTipo _      _      = False

cuantosDeTipo_De_LeGananATodosLosDe_ :: TipoDePokemon -> Entrenador -> Entrenador -> Int
cuantosDeTipo_De_LeGananATodosLosDe_ t e1 e2 = 
  cuantosDeTipo_De_LeGananATodosLosDe_P t (pokemones e1) (pokemones e2)

cuantosDeTipo_De_LeGananATodosLosDe_P :: TipoDePokemon -> [Pokemon] -> [Pokemon] -> Int
cuantosDeTipo_De_LeGananATodosLosDe_P _ []       _    = 0
cuantosDeTipo_De_LeGananATodosLosDe_P t (pk:pks) pks' = 
  unoSi (esDeTipo_YLeGanaATodosLosDe_ t pk pks') + 
  cuantosDeTipo_De_LeGananATodosLosDe_P t pks pks'

esDeTipo_YLeGanaATodosLosDe_ :: TipoDePokemon -> Pokemon -> [Pokemon] -> Bool
esDeTipo_YLeGanaATodosLosDe_ t pk pks = esMismoTipo t (tipoDe pk) && leGanaATodos pk pks

leGanaATodos :: Pokemon -> [Pokemon] -> Bool
leGanaATodos pk  []       = True
leGanaATodos pk' (pk:pks) = superaA pk' pk && leGanaATodos pk' pks

tipoSuperaA :: TipoDePokemon -> TipoDePokemon -> Bool
tipoSuperaA Agua   Fuego  = True
tipoSuperaA Fuego  Planta = True
tipoSuperaA Planta Agua   = True
tipoSuperaA _      _      = False

superaA :: Pokemon -> Pokemon -> Bool
superaA pk1 pk2 = tipoSuperaA (tipoDe pk1) (tipoDe pk2)

tipoDe :: Pokemon -> TipoDePokemon
tipoDe (Pk t _) = t

esMaestroPokemon :: Entrenador -> Bool
esMaestroPokemon (E _ pks) = tieneTodosLosTipos todosLosTipos pks

esMaestroPokemon' :: Entrenador -> Bool
esMaestroPokemon' e = cantPokemonDe Agua   e > 0 &&
                      cantPokemonDe Fuego  e > 0 &&
                      cantPokemonDe Planta e > 0

todosLosTipos :: [TipoDePokemon]
todosLosTipos = [Agua, Fuego, Planta]

-- PRECOND: La Lista de Tipos no puede se vacia
tieneTodosLosTipos :: [TipoDePokemon] -> [Pokemon] -> Bool
tieneTodosLosTipos []     _   = True
tieneTodosLosTipos (t:ts) pks = tieneTipo t pks && tieneTodosLosTipos ts pks

tieneTipo :: TipoDePokemon -> [Pokemon] -> Bool
tieneTipo t []       = False
tieneTipo t (pk:pks) = esMismoTipo t (tipoDe pk) || tieneTipo t pks

---------------------------------------------------------------------------

data Seniority = Junior | SemiSenior | Senior
  deriving Show

data Proyecto = ConsProyecto String
  deriving Show

data Rol = Developer Seniority Proyecto | Management Seniority Proyecto
  deriving Show

data Empresa = ConsEmpresa [Rol]
  deriving Show

-- Proyectos
proyecto1 = ConsProyecto "Alpha"
proyecto2 = ConsProyecto "Beta"
proyecto3 = ConsProyecto "Gamma"

-- Roles
rol1 = Developer Junior proyecto1
rol2 = Developer SemiSenior proyecto2
rol3 = Developer Senior proyecto1
rol4 = Management Senior proyecto3
rol5 = Management SemiSenior proyecto2
rol6 = Developer Junior proyecto3
rol7 = Developer Senior proyecto2

-- Empresas
empresa1 = ConsEmpresa [rol1, rol2, rol3, rol4, rol5]
empresa2 = ConsEmpresa [rol6, rol3, rol1, rol7]
empresa3 = ConsEmpresa []

nombreP :: Proyecto -> String
nombreP (ConsProyecto n) = n

proyectos :: Empresa -> [Proyecto]
proyectos (ConsEmpresa rs) = sinRepetidos (proyectosRoles rs)

sinRepetidos :: [Proyecto] -> [Proyecto]
sinRepetidos []     = []
sinRepetidos (p:ps) = if perteneceProyecto p ps
                        then sinRepetidos ps
                        else p : sinRepetidos ps

perteneceProyecto :: Proyecto -> [Proyecto] -> Bool
perteneceProyecto p  []     = False
perteneceProyecto p' (p:ps) = nombreP p' == nombreP p || perteneceProyecto p' ps

proyectosRoles :: [Rol] -> [Proyecto]
proyectosRoles []     = []
proyectosRoles (r:rs) = proyectoRol r : proyectosRoles rs

proyectoRol :: Rol -> Proyecto
proyectoRol (Developer _ p)  = p
proyectoRol (Management _ p) = p

losDevSenior :: Empresa -> [Proyecto] -> Int
losDevSenior (ConsEmpresa rs) ps = losDevSeniorRoles rs ps

losDevSeniorRoles :: [Rol] -> [Proyecto] -> Int
losDevSeniorRoles []     _  = 0
losDevSeniorRoles (r:rs) ps = unoSi (esDevSenior r && trabajaEnAlgunoDe r ps) + 
                              losDevSeniorRoles rs ps

esDevSenior :: Rol -> Bool
esDevSenior (Developer s _) = esSenior s
esDevSenior _               = False

esSenior :: Seniority -> Bool
esSenior Senior = True
esSenior _      = False

trabajaEnAlgunoDe :: Rol -> [Proyecto] -> Bool
trabajaEnAlgunoDe r []     = False
trabajaEnAlgunoDe r (p:ps) = trabajaEn p r || trabajaEnAlgunoDe r ps

trabajaEn :: Proyecto -> Rol -> Bool
trabajaEn p r = nombreP p == nombreP (proyectoRol r)

cantQueTrabajanEn :: [Proyecto] -> Empresa -> Int
cantQueTrabajanEn [] _                = 0
cantQueTrabajanEn ps (ConsEmpresa rs) = cantRolesQueTrabajanEnProyectos ps rs

cantRolesQueTrabajanEnProyectos :: [Proyecto] -> [Rol] -> Int
cantRolesQueTrabajanEnProyectos _  []     = 0
cantRolesQueTrabajanEnProyectos ps (r:rs) = unoSi (trabajaEnAlgunoDe r ps) 
                                          + cantRolesQueTrabajanEnProyectos ps rs

asignadosPorProyecto :: Empresa -> [(Proyecto, Int)]
asignadosPorProyecto e = cantQueTrabajanPorProyecto (proyectos e) (roles e)

roles :: Empresa -> [Rol]
roles (ConsEmpresa rs) = rs

cantQueTrabajanPorProyecto :: [Proyecto] -> [Rol] -> [(Proyecto, Int)]
cantQueTrabajanPorProyecto _  []     = []
cantQueTrabajanPorProyecto ps (r:rs) = agregarRol r (cantQueTrabajanPorProyecto ps rs)

agregarRol :: Rol -> [(Proyecto, Int)] -> [(Proyecto, Int)]
agregarRol r []       = (proyectoRol r, 1) : []
agregarRol r (pn:pns) = let (p, n) = pn
                         in if nombreP (proyectoRol r) == nombreP p
                              then (p, n + 1) : pns
                              else (p, n) : agregarRol r pns -- 3====D

---------------------------------------------------------------------------

-- Sin repetidos polimorfica

-- sinRepetidos :: Eq a => [a] -> [a]
-- sinRepetidos []     = []
-- sinRepetidos (x:xs) = if esUnDistinto x xs
--                         then x : sinRepetidos xs
--                         else sinRepetidos xs

-- esUnDistinto :: Eq a => a -> [a] -> Bool
-- esUnDistinto x []     = True
-- esUnDistinto x (y:ys) = x /= y && esUnDistinto x ys
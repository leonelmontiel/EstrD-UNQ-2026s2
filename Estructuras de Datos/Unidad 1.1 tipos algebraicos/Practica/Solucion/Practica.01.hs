---------------------------------------------------------------------------
-- NUMEROS ENTEROS
---------------------------------------------------------------------------

sucesor :: Int -> Int
sucesor n = n + 1

sumar :: Int -> Int -> Int
sumar n m = n + m

-- Precondicion: El segundo parametro debe ser distinto de cero (m != 0)
divisionYResto :: Int -> Int -> (Int, Int)
divisionYResto _ 0 = error "No se puede dividir por cero"
divisionYResto n m = (div n m, mod n m)

maxDelPar :: (Int, Int) -> Int
maxDelPar (n, m) = if n > m then n else m

-- 1) maxDelPar (divisionYResto (sucesor 9) (sumar 0 1))
-- 2) sucesor (maxDelPar (divisionYResto (sumar 10 79) 9))
-- 3) sumar 3 (maxDelPar (divisionYResto 7 (sucesor 0)))
-- 4) maxDelPar (divisionYResto (sumar (sucesor 2) 7) 1)

---------------------------------------------------------------------------
-- TIPOS ENUMERATIVOS
--------------------------------------------------------------------------- 

data Dir = Norte | Sur | Este | Oeste
    deriving Show -- para visualizarlo en WinHugs

opuesto :: Dir -> Dir
opuesto Norte = Sur
opuesto Sur   = Norte
opuesto Este  = Oeste
opuesto Oeste = Este

iguales :: Dir -> Dir -> Bool
iguales Norte Norte = True
iguales Sur   Sur   = True
iguales Este  Este  = True
iguales Oeste Oeste = True
iguales _     _     = False

-- siguiente :: Dir -> Dir
-- siguiente Norte = Este
-- siguiente Este  = Sur
-- siguiente Sur   = Oeste
-- siguiente Oeste = Norte

siguiente :: Dir -> Dir
siguiente Norte = Este
siguiente Este  = Sur
siguiente Sur   = Oeste
siguiente _     = error "No existe la direccion proporcionada"

---------------------------------------------------------------------------

data DiaDeSemana = Lunes | Martes | Miercoles | Jueves | Viernes | Sabado | Domingo
    deriving Show

nroDia :: DiaDeSemana -> Int
nroDia Lunes     = 1
nroDia Martes    = 2
nroDia Miercoles = 3
nroDia Jueves    = 4
nroDia Viernes   = 5
nroDia Sabado    = 6
nroDia Domingo   = 7

primeroYUltimoDia :: (DiaDeSemana, DiaDeSemana)
primeroYUltimoDia = (primerDia, ultimoDia)

primerDia :: DiaDeSemana
primerDia = Lunes

ultimoDia :: DiaDeSemana
ultimoDia = Domingo

primeroYUltimoDia' :: (DiaDeSemana, DiaDeSemana)
primeroYUltimoDia' = (Lunes, Domingo)

empiezaConM :: DiaDeSemana -> Bool
empiezaConM Martes    = True
empiezaConM Miercoles = True
empiezaConM _         = False

vieneDespues :: DiaDeSemana -> DiaDeSemana -> Bool
vieneDespues d1 d2 = nroDia d1 > nroDia d2

estaEnElMedio :: DiaDeSemana -> Bool
estaEnElMedio d = not (esPrimerDia d || esUltimoDia d)

estaEnElMedio' :: DiaDeSemana -> Bool
estaEnElMedio' d = nroDia d > 1 && nroDia d < 7

esPrimerDia :: DiaDeSemana -> Bool
esPrimerDia Lunes = True
esPrimerDia _     = False

esUltimoDia :: DiaDeSemana -> Bool
esUltimoDia Domingo = True
esUltimoDia _       = False

---------------------------------------------------------------------------

negar :: Bool -> Bool 
negar True  = False
negar False = True

implica :: Bool -> Bool -> Bool
implica False _ = True
implica _     b = b

yTambien :: Bool -> Bool -> Bool
yTambien False _ = False
yTambien _     b = b

oBien :: Bool -> Bool -> Bool
oBien True _ = True
oBien _    b = b

---------------------------------------------------------------------------
-- REGISTROS
--------------------------------------------------------------------------- 

data Persona = P String Int -- Nombre Edad
    deriving Show

mario = P "Mario" 30
luigi = P "Luigi" 26

nombre :: Persona -> String -- Observador
nombre (P n _) = n

edad :: Persona -> Int -- Observador
edad (P _ e) = e

crecer :: Persona -> Persona
crecer (P n e) = P n (e + 1)

cambioDeNombre :: String -> Persona -> Persona
cambioDeNombre n (P _ e) = P n e

esMayorQueLaOtra :: Persona -> Persona -> Bool
esMayorQueLaOtra p1 p2 = edad p1 > edad p2

laQueEsMayor :: Persona -> Persona -> Persona
laQueEsMayor p1 p2 = if edad p1 > edad p2 then p1 else p2

---------------------------------------------------------------------------

data TipoDePokemon = Agua | Fuego | Planta
    deriving Show

data Pokemon = Pk TipoDePokemon Int -- Tipo Energia
    deriving Show

data Entrenador = E String Pokemon Pokemon -- Nombre Pk Pk
    deriving Show

pikachu    = Pk Fuego  30
charmander = Pk Fuego  27
bulbasaur  = Pk Planta 27
squirtle   = Pk Agua   33

ash   = E "Ash" pikachu      squirtle
misty = E "Misty" bulbasaur  bulbasaur 
brock = E "Brock" charmander squirtle

tipo :: Pokemon -> TipoDePokemon -- Observador
tipo (Pk t _) = t

superaA :: Pokemon -> Pokemon -> Bool -- alt con doble PM
superaA (Pk t1 _) (Pk t2 _) = leGanaA t1 t2

superaA' :: Pokemon -> Pokemon -> Bool
superaA' pk1 pk2 = leGanaA (tipo pk1) (tipo pk2)

leGanaA :: TipoDePokemon -> TipoDePokemon -> Bool
leGanaA Agua   Fuego  = True
leGanaA Fuego  Planta = True
leGanaA Planta Agua   = True
leGanaA _      _      = False

cantidadDePokemonDe :: TipoDePokemon -> Entrenador -> Int
cantidadDePokemonDe t (E _ pk1 pk2) = unoSiEsTipo t (tipo pk1) + unoSiEsTipo t (tipo pk2)

unoSiEsTipo :: TipoDePokemon -> TipoDePokemon -> Int
unoSiEsTipo Fuego  Fuego  = 1
unoSiEsTipo Agua   Agua   = 1
unoSiEsTipo Planta Planta = 1
unoSiEsTipo _      _      = 0

cantidadDePokemonDe' :: TipoDePokemon -> Entrenador -> Int
cantidadDePokemonDe' t (E _ pk1 pk2) = unoSi (esMismoTipo t (tipo pk1)) +
                                       unoSi (esMismoTipo t (tipo pk2))

unoSi :: Bool -> Int
unoSi True = 1
unoSi _    = 0

esMismoTipo :: TipoDePokemon -> TipoDePokemon -> Bool
esMismoTipo Agua   Agua   = True
esMismoTipo Fuego  Fuego  = True
esMismoTipo Planta Planta = True
esMismoTipo _      _      = False

juntarPokemon :: (Entrenador, Entrenador) -> [Pokemon]
juntarPokemon (e1, e2) = pokemones e1 ++ pokemones e2 

pokemones :: Entrenador -> [Pokemon]
pokemones (E _ pk1 pk2) = [pk1, pk2]

---------------------------------------------------------------------------
-- FUNCIONES POLIMORFICAS
--------------------------------------------------------------------------- 

loMismo :: a -> a
loMismo x = x

siempreSiete :: a -> Int
siempreSiete _ = 7

swap :: (a,b) -> (b, a)
swap (x, y) = (y, x)

---------------------------------------------------------------------------
-- PATTERN MATCHING SOBRE LISTAS
--------------------------------------------------------------------------- 

estaVacia :: [a] -> Bool
estaVacia [] = True
estaVacia _  = False

-- Precondicion: La lista dada no es vacia
elPrimero :: [a] -> a -- PARCIAL
elPrimero []    = error "La lista no puede ser vacia"
elPrimero (x:_) = x

-- Precondicion: La lista dada no es vacia
sinElPrimero :: [a] -> [a] -- PARCIAL
sinElPrimero []     = error "La lista no puede ser vacia"
sinElPrimero (_:xs) = xs

-- Precondicion: La lista dada no es vacia
splitHead :: [a] -> (a, [a]) -- PARCIAL
splitHead []     = error "La lista no puede ser vacia"
splitHead (x:xs) = (x, xs)
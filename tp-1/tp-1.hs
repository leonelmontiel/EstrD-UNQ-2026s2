--2.1_
--a)
sucesor :: Int -> Int
-- Dado un número devuelve su sucesor. 
sucesor n = n+1

--b)
sumar :: Int -> Int -> Int
-- Dados dos números devuelve su suma utilizando la operación +.
sumar n m = n + m

--c)
divisionYResto :: Int -> Int -> (Int, Int)
{- Dados dos números, devuelve un par donde la primera componente es la división del primero por el segundo, y la segunda componente es el resto de dicha división. -}
divisionYResto _ 0 = error "No se puede dividir por cero"
divisionYResto n m = (div n m, mod n m)

--d)
maxDelPar :: (Int, Int) -> Int
-- Dado un par de números devuelve el mayor de estos.
maxDelPar (n,m) = if n > m then n else m

{- 2_
1- maxDelPar (divisionYResto 20 (sucesor (sumar 0 1)))
2- sucesor (maxDelPar (divisionYResto (sumar 73 17) 10))
3- sumar (sucesor (-1)) (maxDelPar (divisionYResto 50 5))
4- maxDelPar (divisionYResto (sumar (sucesor 7) 12) (sucesor 1))
-}

{- 3_ TIPOS ENUMERATIVOS
1. -}
data Dir = Norte | Sur | Este | Oeste deriving Show

--a)
opuesto :: Dir -> Dir
-- Dada una dirección devuelve su opuesto.
opuesto Norte = Sur
opuesto Sur = Norte
opuesto Este = Oeste
opuesto Oeste = Este

--b)
iguales :: Dir -> Dir -> Bool
-- Dadas dos direcciones, indica si son la misma.
iguales Norte Norte = True
iguales Sur Sur = True
iguales Este Este = True
iguales Oeste Oeste = True
iguales _ _ = False

--c)
siguiente :: Dir -> Dir
{- Dada una dirección devuelve su siguiente, en sentido horario, y suponiendo que no existe la siguiente dirección a Oeste.
Precondición: No existe una dirección a Oeste. -}
siguiente Norte = Este
siguiente Este = Sur
siguiente Sur = Oeste
siguiente Oeste = error "No existe una dirección siguiente a Oeste."

--2.
data DiaDeSemana = Lunes | Martes | Miercoles | Jueves | Viernes | Sabado | Domingo deriving Show

--a)
primeroYUltimoDia :: (DiaDeSemana, DiaDeSemana)
{- Devuelve un par donde la primera componente es el primer día de la semana, y la segunda componente es el último día de la semana. -}
primeroYUltimoDia = (Lunes, Domingo)

--b)
empiezaConM :: DiaDeSemana -> Bool
-- Dado un día de la semana indica si comienza con la letra M.
empiezaConM Martes = True
empiezaConM Miercoles = True
empiezaConM _ = False

--c)
vieneDespues :: DiaDeSemana -> DiaDeSemana -> Bool
-- Dados dos días de semana, indica si el primero viene después del segundo.
vieneDespues dia1 dia2 = cardinalDe dia1 > cardinalDe dia2

cardinalDe :: DiaDeSemana -> Int
-- Dado un día de la semana devuelve su cardinal.
cardinalDe Lunes = 1
cardinalDe Martes = 2
cardinalDe Miercoles = 3
cardinalDe Jueves = 4
cardinalDe Viernes = 5
cardinalDe Sabado = 6
cardinalDe Domingo = 7

--d)
estaEnElMedio :: DiaDeSemana -> Bool
-- Dado un día de la semana indica si no es ni el primer ni el último día.
estaEnElMedio Lunes = False
estaEnElMedio Domingo = False
estaEnElMedio _ = True

{-3_
a) -}
negar :: Bool -> Bool
-- Dado un booleano, si es True dwevuelve False, y si es False devuelve True.
negar True = False
negar _ = True

--b)
implica :: Bool -> Bool -> Bool
{- Dados dos booleanos, si el primero es True y el segundo es False, devuelve False, sino devuelve True. -}
implica b False = negar b
implica _ _ = True

--c)
yTambien :: Bool -> Bool -> Bool
-- Dados dos booleanos, si ambos son True devuelve True, sino devuelve False.
yTambien False _ = False
yTambien _ False = False
yTambien _ _ = True

--d)
-- Dados dos booleanos, si alguno de ellos es True devuelve True, sino devuelve False.
oBien True _ = True
oBien _ True = True
oBien _ _ = False

{-4_ REGISTROS
1. -}
data Persona = P String Int deriving Show
            -- nombre edad
p1 = P "Leo" 30
p2 = P "Ari" 23

--a)
nombre :: Persona -> String
-- Devuelve el nombre de una persona.
nombre (P n _) = n

--b)
edad :: Persona -> Int
-- Devuelve la edad de una persona.
edad (P _ e) = e

--c)
crecer :: Persona -> Persona
-- Aumenta en uno la edad de una persona.
crecer (P n e) = P n (e + 1)

--d)
cambioDeNombre :: String -> Persona -> Persona
{- Dados un nombre y una persona, devuelve una persona con la edad de la persona y el nuevo nombre. -}
cambioDeNombre nombre (P _ e) = P nombre e

--e)
esMayorQueLaOtra :: Persona -> Persona -> Bool
-- Dadas dos personas, indica si la primera es mayor que la segunda.
esMayorQueLaOtra p1 p2 = edad p1 > edad p2

--f)
laQueEsMayor :: Persona -> Persona -> Persona
-- Dadas dos personas devuelve a la persona que sea mayor.
laQueEsMayor p1 p2 = if esMayorQueLaOtra p1 p2 then p1 else p2

-- 2.
data TipoDePokemon = Agua | Fuego | Planta deriving Show
data Pokemon = PK TipoDePokemon Int deriving Show
            -- tipo de pokemon, nivel
data Entrenador = E String Pokemon Pokemon deriving Show
            -- nombre, pokemon1, pokemon2

pk1 = PK Agua 10
pk2 = PK Fuego 20
pk3 = PK Planta 30
e1 = E "Leo" pk1 pk2
e2 = E "Ari" pk2 pk3
e3 = E "Elias" pk1 pk1

--a)
superaA :: Pokemon -> Pokemon -> Bool
{- Dados dos pokemones, indica si el primero, en base al tipo, es superior al segundo. Agua supera a Fuego, Fuego supera a Planta, y Planta supera a Agua. Y cualquier otro caso es falso. -}
superaA pk1 pk2 = leGanaA (tipoDe pk1) (tipoDe pk2)

tipoDe :: Pokemon -> TipoDePokemon
-- Dado un pokemon devuelve su tipo.
tipoDe (PK t _) = t

leGanaA :: TipoDePokemon -> TipoDePokemon -> Bool
-- Dados dos tipos de pokemon, indica si el primero le gana al segundo.
leGanaA Agua Fuego = True
leGanaA Fuego Planta = True
leGanaA Planta Agua = True
leGanaA _ _ = False

--b)
cantidadDePokemonDe :: TipoDePokemon -> Entrenador -> Int
-- Devuelve la cnatidad de pokemones de determinado tipo que posee el entrenador.
cantidadDePokemonDe tipo (E _ pk1 pk2) = unoSi(esMismoTipoQue tipo (tipoDe pk1)) + unoSi(esMismoTipoQue tipo (tipoDe pk2))

esMismoTipoQue :: TipoDePokemon -> TipoDePokemon -> Bool
-- Dados dos tipos de pokemon, indica si son del mismo tipo.
esMismoTipoQue Agua Agua = True
esMismoTipoQue Fuego Fuego = True
esMismoTipoQue Planta Planta = True
esMismoTipoQue _ _ = False

unoSi :: Bool -> Int
-- Dado un booleano devuelve 1 si es True, y 0 si es False.
unoSi True = 1
unoSi _ = 0

--c)
juntarPokemon :: (Entrenador, Entrenador) -> [Pokemon]
-- Dado un par de entrenadores, devuelve a sus Pokemon en una lista.
juntarPokemon (e1, e2) = pokemonesDe e1 ++ pokemonesDe e2

pokemonesDe :: Entrenador -> [Pokemon]
-- Dado un entrenador, develve a sus pokemones en una lista.
pokemonesDe (E _ pk1 pk2) = [pk1, pk2]

{-5. FUNCIONES POLIMÓRFICAS
1.
a) -}
loMismo :: a -> a
-- Dado un elemento de algún tipo devuelve el mismo elemento.
loMismo x = x

--b) 
siempreSiete :: a -> Int
-- Dado un elemento de algún tipo devuelve el número 7.
siempreSiete _ = 7

--c)
swap :: (a, b) -> (b, a)
-- Dada una tupla, invierte sus componentes.
swap (x, y) = (y, x)

{- 6. PATTERN MATCHING SOBRE LISTAS
2_ -}
estaVacia :: [a] -> Bool
-- Dada una lista de elementos, si es vacía devuelve True, sino devuelve False.
estaVacia [] = True
estaVacia _ = False

--3_
elPrimero :: [a] -> a
-- Dada una lista de elementos, devuelve el primer elemento de la lista.
elPrimero [] = error "La lista no puede estar vacía"
elPrimero (x:_) = x
-- elPrimero xs = head xs

--4_
sinElPrimero :: [a] -> [a]
-- Dada una lista de elementos, devuelve la lista sin el primer elemento.
sinElPrimero [] = error "La lista no puede estar vacía"
sinElPrimero (_:xs) = xs
-- sinElPrimero xs = tail xs

--5_
splitHead :: [a] -> (a, [a])
{- Dada una lista devuelve un par, donde la primera componente es el primer elemento de la lista, y la segunda componente es la lista sin el primer elemento. -}
splitHead [] = error "La lista no puede estar vacía"
splitHead xs = (elPrimero xs, sinElPrimero xs)
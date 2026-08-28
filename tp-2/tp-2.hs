{- 1. RECURSIÓN ESTRUCTURAL SOBRE LISTAS
1_ -}
sumatoria :: [Int] -> Int
-- Dada una lista de enteros devuelve la suma de todos sus elementos.
sumatoria [] = 0
sumatoria (n:ns) = n + sumatoria ns

--2_
longitud :: [a] -> Int
{- Dada una lista de elementos de algún tipo devuelve el largo de esa lista, es decir, la cantidad de elementos que posee. -}
longitud [] = 0
longitud (x:xs) = 1 + longitud xs

--3_
sucesores :: [Int] -> [Int]
{- Dada una lista de enteros, devuelve la lista de los sucesores de cada entero. -}
sucesores [] = []
sucesores (n:ns) = (n + 1) : sucesores ns

--4_
conjuncion :: [Bool] -> Bool
-- Dada una lista de booleanos devuelve True si todos sus elementos son True.
conjuncion [] = True
conjuncion (b:bs) = b && conjuncion bs

--5_
disyuncion :: [Bool] -> Bool
-- Dada una lista de booleanos devuelve True si alguno de sus elementos es True.
disyuncion [] = False
disyuncion (b:bs) = b || disyuncion bs

--6_
aplanar :: [[a]] -> [a]
{- Dada una lista de listas, devuelve una única lista con todos sus elementos. -}
aplanar [] = []
aplanar (xs:xss) = xs ++ aplanar xss

--7_
pertenece :: Eq a => a-> [a] -> Bool
{- Dados un elemento e y una lista xs, devuelve True si existe un elemento en xs que sea igual a e. -}
pertenece _ [] = False
pertenece e (x:xs) = (e == x) || pertenece e xs

--8_
apariciones :: Eq a => a -> [a] -> Int
{- Dado s un elemento e y una lista xs, cuenta la cantidad de apariciones de e en xs. -}
apariciones _ [] = 0
apariciones e (x:xs) = unoSi(e==x) + apariciones e xs

unoSi :: Bool -> Int
unoSi True = 1
unoSi _ = 0

--9_
losMenoresA :: Int -> [Int] -> [Int]
{- Dados un número n y una lista xs, devuelve todos los elementos de xs que son menores a n. -}
losMenoresA _ [] = []
losMenoresA n (m:ms) = if m < n then m : losMenoresA n ms else losMenoresA n ms

--10_
losDeLongitudMayorA :: Int -> [[a]] -> [[a]]
{- Dados un número n y una lista de listas, devuelve la lista de aquellas listas que tienen más de n elementos.
Precondición: n debe ser un número no negativo. -}
losDeLongitudMayorA _ [] = []
losDeLongitudMayorA n xs = if n < 0 then error "n debe ser un número no negativo" else losDeLongitudMayorA n xs
losDeLongitudMayorA n (xs:xss) = if longitud xs > n then xs : losDeLongitudMayorA n xss else losDeLongitudMayorA n xss

--11_
agregarAlFinal :: [a] -> a -> [a]
{- Dados una lista y un elemento, devuelve una lista con ese elemento agregado al final de la lista. -}
agregarAlFinal xs e = xs ++ [e]

--12_
agregar :: [a] -> [a] -> [a]
{- Dadas dos listas devuelve la lista con todos los elementos de la primera y todos de la segunda a continuación. -}
agregar [] ys = ys
agregar (x:xs) ys = x : agregar xs ys

--13_
reversa :: [a] -> [a]
{- Dada una lista devuelve la lista con los mismos elementos de atrás para adelante. -}
reversa [] = []
reversa (x:xs) = reversa xs ++ [x]

--14_
zipMaximos :: [Int] -> [Int] -> [Int]
{- Dadas dos listas de enteros, devuelve una lista donde el elemento en la posición n es el máximo entre el elemento n de la primera lista y de la segunda lista, teniendo en cuenta que las listas no necesariamente tienen la misma longitud. -}
zipMaximos ns [] = ns
zipMaximos [] ms = ms
zipMaximos (n:ns) (m:ms) = max n m : zipMaximos ns ms

--15_
elMinimo :: Ord a => [a] -> a
{- Dada una lista devuelve el mínimo elemento de la lista.
Precondición: La lista no debe estar vacía. -}
elMinimo [] = error "La lista no debe estar vacía"
elMinimo [x] = x
elMinimo (x:xs) = min x (elMinimo xs)

{- 2. RECURSIÓN SOBRE NÚMEROS
1_ -}
factorial :: Int -> Int
{- Dado un número n se devuelve la multiplicación de este número y todos sus anteriores hasta llegar a 0. Si n es 0 devuelve 1. La función es parcial si n es negativo. -}
factorial 0 = 1
factorial n = if n < 0 then error "La función es parcial si n es negativo" else n * factorial (n - 1)

--2_
cuentaRegresiva :: Int -> [Int]
{- Dado un número n devuelve una lista cuyos elementos sean los números comprendidos entre n y 1 (incluidos). Si el número es inferior a 1, devuelve una lista vacía. -}
cuentaRegresiva n = if n < 1 then [] else n : cuentaRegresiva (n - 1)

--3_
repetir :: Int -> a -> [a]
{- Dado un número n y un elemento e, devuelve una lista en la que el elemento e repite n veces.
Precondición: n no puede ser negativo. -}
repetir n e = if n < 0 then error "n no puede ser negativo"else repetirAux n e

repetirAux :: Int -> a -> [a]
{- Dado un número n y un elemento e, devuelve una lista en la que el elemento e repite n veces. -}
repetirAux 0 _ = []
repetirAux n e = e : repetirAux (n - 1) e

--4_
losPrimeros :: Int -> [a] -> [a]
{- Dado un número n y una lista xs, devuelve una lista con los n primeros elementos de xs. Si la lista es vacía, devuelve una lista vacía.
Precondición: n no puede ser negativo. -}
losPrimeros n xs = if n < 0 then error "n no puede ser negativo" else losPrimerosAux n xs

losPrimerosAux :: Int -> [a] -> [a]
{- Dado un número n y una lista xs, devuelve una lista con los n primeros elementos de xs. Si la lista es vacía, devuelve una lista vacía. -}
losPrimerosAux 0 _ = []
losPrimerosAux _ [] = []
losPrimerosAux n (x:xs) = x : losPrimerosAux (n - 1) xs

--5_
sinLosPrimeros :: Int -> [a] -> [a]
{- Dados un número n y una lista xs, devuelve una lista sin los primeros n elementos de la lista. Si n es cero, devuelve la lista completa.
Precondición: n no puede ser negativo. xs no puede ser vacía. -}
sinLosPrimeros n xs = if n < 0 then error "n no puede ser negativo" else sinLosPrimerosAux n xs

sinLosPrimerosAux :: Int -> [a] -> [a]
{- Dados un número n y una lista xs, devuelve una lista sin los primeros n elementos de la lista. Si n es cero, devuelve la lista completa. -}
sinLosPrimerosAux 0 xs = xs
sinLosPrimerosAux _ [] = error "la lista no puede ser vacía"
sinLosPrimerosAux n (x:xs) = sinLosPrimerosAux (n - 1) xs

{- 3. REGISTROS 
1_ -}
data Persona = P String Int deriving Show
              -- nombre, edad

--a)
mayoresA :: Int -> [Persona] -> [Persona]
{- Dados una edad y una lista de personas devuelve a las personas mayores a esa edad.
Precondición: la edad no puede ser negativa. -}
mayoresA _ [] = []
mayoresA edad ps = if edad < 0 then error "la edad no puede ser negativa" else mayoresAAux edad ps

mayoresAAux :: Int -> [Persona] -> [Persona]
{- Dados una edad y una lista de personas devuelve a las personas mayores a esa edad. -}
mayoresAAux ed (p:ps) = if ed < edad p then p : mayoresAAux ed ps else mayoresAAux ed ps

--b)
promedioEdad :: [Persona] -> Int
{- Dada una lista de personas devuelve la suma de todas sus edades.
Precondición: la lista debe poseer al menos una persona. -}
promedioEdad [] = error "la lista debe poseer al menos una persona"
promedioEdad ps = div (sumaDeEdades ps) (longitud ps)

sumaDeEdades :: [Persona] -> Int
{- Dada una lista de personas devuelve la suma de todas sus edades. -}
sumaDeEdades [] = 0
sumaDeEdades (p:ps) = edad p + sumaDeEdades ps

-- TP1
edad :: Persona -> Int
-- Devuelve la edad de una persona.
edad (P _ e) = e

--c)
elMasViejo :: [Persona] -> Persona
{- Dada una lista de personas devuelve a la persona más vieja de la lista.
Precondición: la lista debe poseer al menos una persona. -}
elMasViejo [] = error "la lista debe poseer al menos una persona"
elMasViejo [p] = p
elMasViejo (p:ps) = if edad p > edad (elMasViejo ps) then p else elMasViejo ps

-- 2.
data TipoDePokemon = Agua | Fuego | Planta deriving Show
data Pokemon = ConsPokemon TipoDePokemon Int deriving Show
                        -- tipo,        nivel
data Entrenador = ConsEntrenador String [Pokemon] deriving Show
                        -- nombre,     pokemones

-- a)
cantPokemon :: Entrenador -> Int
-- Devuelve la cantidad de Pokemon que posee el entrenador.
cantPokemon (ConsEntrenador _ pks) = longitud pks

--b)
cantPokemonDe :: TipoDePokemon -> Entrenador -> Int
{- Devuelve la cantidad de Pokemon del determinado tipo que posee el entrenador -}
cantPokemonDe tipo (ConsEntrenador _ pks) = cantPokemonDeAux tipo pks

cantPokemonDeAux :: TipoDePokemon -> [Pokemon] -> Int
-- Devuelve la cantidad de Pokemon de la lista del determinado tipo.
cantPokemonDeAux _ [] = 0
cantPokemonDeAux tipo (pk:pks) = unoSi(esMismoTipoQue tipo (tipoDe pk)) + cantPokemonDeAux tipo pks

-- del tp1
esMismoTipoQue :: TipoDePokemon -> TipoDePokemon -> Bool
-- Dados dos tipos de pokemon, indica si son del mismo tipo.
esMismoTipoQue Agua Agua = True
esMismoTipoQue Fuego Fuego = True
esMismoTipoQue Planta Planta = True
esMismoTipoQue _ _ = False

tipoDe :: Pokemon -> TipoDePokemon
-- Dado un pokemon devuelve su tipo.
tipoDe (ConsPokemon t _) = t

--c)
cuantosDeTipo_De_LeGananATodosLosDe_ :: TipoDePokemon -> Entrenador -> Entrenador -> Int
{- Dados dos entrenadores, indica la cantidad de Pokemon de cierto tipo pertenecientes al
primer entrenador, que le ganaran a todos los Pokemon del segundo entrenador. -}
cuantosDeTipo_De_LeGananATodosLosDe_ tipo (ConsEntrenador _ pks) ent = 
    cantidadQueLeGananATodosLosDe (losDeTipoDeEn tipo pks) (pokemonesDe ent)

losDeTipoDeEn :: TipoDePokemon -> [Pokemon] -> [Pokemon]
losDeTipoDeEn tipo (p:pk) = if esMismoTipoQue tipo (tipoDe p) then p : losDeTipoDeEn tipo pk else losDeTipoDeEn tipo pk

cantidadQueLeGananATodosLosDe :: [Pokemon] -> [Pokemon] -> Int
{- Dadas dos listas de Pokemones, indica la cantidad de pokemones que le ganan a todos los pokemones del segundo entrenador. -}
cantidadQueLeGananATodosLosDe [] _ = 0
cantidadQueLeGananATodosLosDe pks1 pks2 = if leGanaATodos (head pks1) pks2 then longitud pks1 else 0

leGanaATodos :: Pokemon -> [Pokemon] -> Bool
-- Dado un pokemon, indica si le gana a todos los pokemones de la lista.
leGanaATodos _ [] = True
leGanaATodos pk1 (pk2:pks2) = leGanaA (tipoDe pk1) (tipoDe pk2) && leGanaATodos pk1 pks2

-- TP1
leGanaA :: TipoDePokemon -> TipoDePokemon -> Bool
-- Dados dos tipos de pokemon, indica si el primero le gana al segundo.
leGanaA Agua Fuego = True
leGanaA Fuego Planta = True
leGanaA Planta Agua = True
leGanaA _ _ = False

pokemonesDe :: Entrenador -> [Pokemon]
-- Dado un entrenador, devuelve los pokemones que posee.
pokemonesDe (ConsEntrenador _ pks) = pks

-- d)
esMaestroPokemon :: Entrenador-> Bool
-- Dado un entrenador, devuelve True si posee al menos un Pokemon de cada tipo posible.
esMaestroPokemon (ConsEntrenador _ pks) = let tipos = [Agua, Fuego, Planta] in hayDeTodosLosTipos tipos pks

hayDeTodosLosTipos :: [TipoDePokemon] -> [Pokemon] -> Bool
-- Dada una lista de tipo de pokemon y una lista de pokemones, indica si existen pokemones de todos los tipos dados.
hayDeTodosLosTipos [] _ = True
hayDeTodosLosTipos (t:ts) pks = existeDeTipo t pks && hayDeTodosLosTipos ts pks

existeDeTipo :: TipoDePokemon -> [Pokemon] -> Bool
existeDeTipo _ [] = False
existeDeTipo tipo (pk:pks) = esMismoTipoQue tipo (tipoDe pk) || existeDeTipo tipo pks

--3.
data Seniority = Junior | SemiSenior | Senior deriving Show
data Proyecto = ConsProyecto String deriving Show
                        -- nombre
data Rol = Developer Seniority Proyecto | Management Seniority Proyecto deriving Show
data Empresa = ConsEmpresa [Rol] deriving Show

--a)
proyectos :: Empresa-> [Proyecto]
--Dada una empresa denota la lista de proyectos en los que trabaja, sin elementos repetidos.
proyectos (ConsEmpresa rs) = sinProyectosRepetidos (proyectosDe rs)

proyectosDe :: [Rol] -> [Proyecto]
-- Dada una lista de roles denota la lista de proyectos en los que trabajen.
proyectosDe [] = []
proyectosDe (r:rs) = proyectoDe r : proyectosDe rs

proyectoDe :: Rol -> Proyecto
-- Dado un rol devuelve el proyecto al que está asignado.
proyectoDe (Developer _ p) = p
proyectoDe (Management _ p) = p

sinProyectosRepetidos :: [Proyecto] -> [Proyecto]
-- Dada una lista de proyectos, la devuelve sin elementos repetidos.
sinProyectosRepetidos [] = []
sinProyectosRepetidos [p] = [p]
sinProyectosRepetidos (p:ps) = 
    if esMismoProyecto p (head ps)
    then sinProyectosRepetidos ps
    else p : sinProyectosRepetidos ps

esMismoProyecto :: Proyecto -> Proyecto -> Bool
-- indica si los proyectos dados por parámetro coinciden.
esMismoProyecto p1 p2 = nombreProyecto p1 == nombreProyecto p2

nombreProyecto :: Proyecto -> String
-- Dado un proyecto devuelve su nombre
nombreProyecto (ConsProyecto n) = n

--b)
losDevSenior :: Empresa -> [Proyecto]-> Int
-- Dada una empresa indica la cantidad de desarrolladores senior que posee, que pertecen además a los proyectos dados por parámetro.
losDevSenior _ [] = 0
losDevSenior (ConsEmpresa roles) ps = losDevSeniorAux roles ps

losDevSeniorAux :: [Rol] -> [Proyecto] -> Int
-- Dada una lista de roles, indica la cantidad de desarrolladores Senior que pertenecen a los proyectos dados por parámetro.
losDevSeniorAux [] _ = 0
losDevSeniorAux (r:rs) ps = unoSi(existeSeniorEn r ps) + losDevSeniorAux rs ps

existeSeniorEn :: Rol -> [Proyecto] -> Bool
-- Dado un rol indica si es un Senior que pertenece a alguno de los proyectos dados por parámetro.
existeSeniorEn (Developer Senior p) ps = existeProyectoEn p ps
existeSeniorEn _ _ = False

existeProyectoEn :: Proyecto -> [Proyecto] -> Bool
-- Dado un proyecto, indica si pertenece a la lista de proyectos dados por parámetro.
existeProyectoEn _ [] = False
existeProyectoEn p (p':ps) = esMismoProyecto p p' || existeProyectoEn p ps

--c)
cantQueTrabajanEn :: [Proyecto]-> Empresa-> Int
-- Indica la cantidad de empleados que trabajan en alguno de los proyectos dados.
cantQueTrabajanEn [] _ = 0
cantQueTrabajanEn ps (ConsEmpresa roles) = cantQueTrabajanEnAux ps roles

cantQueTrabajanEnAux :: [Proyecto] -> [Rol] -> Int
-- Indica la cantidad de empleados de la lista que trabajan en alguno de los proyectos dados.
cantQueTrabajanEnAux _ [] = 0
cantQueTrabajanEnAux ps (r:rs) = unoSi(trabajaEn ps r) + cantQueTrabajanEnAux ps rs

trabajaEn :: [Proyecto] -> Rol -> Bool
-- Indica si el empleado trabaja en alguno de los proyectos dados.
trabajaEn ps (Developer _ p) = existeProyectoEn p ps
trabajaEn ps (Management _ p) = existeProyectoEn p ps

--d)
asignadosPorProyecto :: Empresa-> [(Proyecto, Int)]
-- Devuelve una lista de pares que representa a los proyectos (sin repetir) junto con su cantidad de personas involucradas.
asignadosPorProyecto (ConsEmpresa roles) = asignadosPorProyectoAux roles

asignadosPorProyectoAux :: [Rol] -> [(Proyecto, Int)]
-- Devuelve una lista de pares que representa a los proyectos (sin repetir) justo con su cantidad de personas involucradas según la lista dada.
asignadosPorProyectoAux [] = []
asignadosPorProyectoAux (r:rs) = agregarProyectoA r (asignadosPorProyectoAux rs)

agregarProyectoA :: Rol -> [(Proyecto, Int)] -> [(Proyecto, Int)]
-- Dado un rol agrega el proyecto a la lista de proyectos con sus personas involucradas, pero si existe le suma uno.
agregarProyectoA r [] = [(proyectoDe r, 1)]
agregarProyectoA r ((p,c):tps) =
    if esMismoProyecto(proyectoDe r) p
        then (p,c+1) : tps
        else (p,c) : agregarProyectoA r tps
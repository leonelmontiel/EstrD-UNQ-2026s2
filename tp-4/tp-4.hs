{- 1. Pizzas
Tenemos los siguientes tipos de datos: -}
data Pizza = Prepizza | Capa Ingrediente Pizza deriving Show
data Ingrediente = Salsa | Queso | Jamon | Aceitunas Int deriving Show
-- Definir las siguientes funciones:

cantidadDeCapas :: Pizza -> Int
-- Dada una pizza devuelve la cantidad de ingredientes
cantidadDeCapas Prepizza = 0
cantidadDeCapas (Capa _ pizza) = 1 + cantidadDeCapas pizza

armarPizza :: [Ingrediente]-> Pizza
-- Dada una lista de ingredientes construye una pizza
armarPizza [] = Prepizza
armarPizza (ing:ings) = Capa ing (armarPizza ings)

sacarJamon :: Pizza-> Pizza
-- Le saca los ingredientes que sean jamn a la pizza
sacarJamon Prepizza = Prepizza
sacarJamon (Capa ing pizza) = case ing of
    Jamon -> sacarJamon pizza
    _     -> Capa ing (sacarJamon pizza)

tieneSoloSalsaYQueso :: Pizza-> Bool
{- Dice si una pizza tiene solamente salsa y queso (o sea, no tiene de otros ingredientes. En
particular, la prepizza, al no tener ning�n ingrediente, debera dar verdadero.) -}
tieneSoloSalsaYQueso Prepizza = True
tieneSoloSalsaYQueso (Capa ing pizza) = case ing of
    Salsa -> tieneSoloSalsaYQueso pizza
    Queso -> tieneSoloSalsaYQueso pizza
    _     -> False

duplicarAceitunas :: Pizza-> Pizza
-- Recorre cada ingrediente y si es aceitunas duplica su cantidad
duplicarAceitunas Prepizza = Prepizza
duplicarAceitunas (Capa ing pizza) = case ing of
    Aceitunas n -> Capa (Aceitunas (2 * n)) (duplicarAceitunas pizza)
    _           -> Capa ing (duplicarAceitunas pizza)

cantCapasPorPizza :: [Pizza]-> [(Int, Pizza)]
{- Dada una lista de pizzas devuelve un par donde la primera componente es la cantidad de
ingredientes de la pizza, y la respectiva pizza como segunda componente. -}
cantCapasPorPizza [] = []
cantCapasPorPizza (pizza:pizzas) = (cantidadDeCapas pizza, pizza) : cantCapasPorPizza pizzas

{- 2. Mapa de tesoros (con bifurcaciones)
Un mapa de tesoros es un �rbol con bifurcaciones que terminan en cofres. Cada bifurcaci n y
cada cofre tiene un objeto, que puede ser chatarra o un tesoro. -}
data Dir = Izq | Der deriving Show
data Objeto = Tesoro | Chatarra deriving Show
data Cofre = Cofre [Objeto] deriving Show
data Mapa = Fin Cofre | Bifurcacion Cofre Mapa Mapa deriving Show

hayTesoro :: Mapa-> Bool
-- Indica si hay un tesoro en alguna parte del mapa.
hayTesoro (Fin c) = existeTesoroEn c
hayTesoro (Bifurcacion c mi md) = existeTesoroEn c || hayTesoro mi || hayTesoro md

existeTesoroEn :: Cofre-> Bool
-- Indica si hay un tesoro en el cofre.
existeTesoroEn (Cofre objetos) = contieneTesoro objetos

contieneTesoro :: [Objeto]-> Bool
-- Indica si hay un tesoro en la lista de objetos.
contieneTesoro [] = False
contieneTesoro (obj:objs) = case obj of
    Tesoro -> True
    _      -> contieneTesoro objs

hayTesoroEn :: [Dir]-> Mapa-> Bool
{- Indica si al final del camino hay un tesoro. Nota: el final de un camino se representa con una
lista vaca de direcciones. -}
hayTesoroEn [] m = existeTesoroEn (cofreDe m)
hayTesoroEn (d:ds) m = hayTesoroEn ds (bifurcacionDe d m)

cofreDe :: Mapa-> Cofre
-- Devuelve el cofre del mapa.
cofreDe (Fin c) = c
cofreDe (Bifurcacion c _ _) = c

bifurcacionDe :: Dir-> Mapa-> Mapa
-- Devuelve la bifurcacion del mapa seg�n la direcci�n.
bifurcacionDe _ (Fin _) = error "No hay bifurcacion porque es el Fin"
bifurcacionDe Izq (Bifurcacion _ mi _) = mi
bifurcacionDe Der (Bifurcacion _ _ md) = md

caminoAlTesoro :: Mapa-> [Dir]
-- Indica el camino al tesoro. Precondici�n: existe un tesoro y es �nico.
caminoAlTesoro (Fin c) = if existeTesoroEn c then [] else error "No hay tesoro en este camino"
caminoAlTesoro (Bifurcacion c mi md) = if existeTesoroEn c then [] 
    else if hayTesoro mi then Izq : caminoAlTesoro mi 
    else Der : caminoAlTesoro md

-- Variables de prueba: pizzas
pizzaVacia = Prepizza
pizzaDeSalsa = Capa Salsa Prepizza
pizzaDeQueso = Capa Queso Prepizza
pizzaConJamon = Capa Salsa (Capa Jamon (Capa Queso Prepizza))
pizzaConAceitunas = Capa (Aceitunas 3) (Capa Queso (Capa (Aceitunas 0) Prepizza))
pizzaCompleta = Capa Salsa (Capa Queso (Capa Jamon (Capa (Aceitunas 2) Prepizza)))

listaIngredientesVacia = []
listaIngredientes = [Salsa, Queso, Jamon, Aceitunas 4]
listaPizzasVacia = []
listaPizzas = [pizzaVacia, pizzaConJamon, pizzaConAceitunas]

-- Variables de prueba: cofres y mapas
cofreVacio = Cofre []
cofreConChatarra = Cofre [Chatarra, Chatarra]
cofreConTesoro = Cofre [Chatarra, Tesoro, Chatarra]

mapaSinTesoros = Bifurcacion cofreConChatarra
    (Fin cofreVacio)
    (Fin cofreConChatarra)
mapaTesoroEnElFin = Fin cofreConTesoro
mapaTesoroEnLaIzquierda = Bifurcacion cofreConChatarra
    (Fin cofreConTesoro)
    (Fin cofreVacio)
mapaTesoroEnLaDerecha = Bifurcacion cofreConChatarra
    (Fin cofreVacio)
    (Fin cofreConTesoro)
mapaTesoroEnDosPasos = Bifurcacion cofreConChatarra
    (Bifurcacion cofreConChatarra (Fin cofreVacio) (Fin cofreConTesoro))
    (Fin cofreVacio)
mapaTesoroEnLaRaiz = Bifurcacion cofreConTesoro
    (Fin cofreVacio)
    (Fin cofreVacio)

caminoVacio = []
caminoIzquierda = [Izq]
caminoDerecha = [Der]
caminoIzquierdaIzquierda = [Izq, Izq]
caminoDerechaDerecha = [Der, Der]

{- 4. Manada de lobos
Modelaremos una manada de lobos, como un tipo Manada, que es un simple registro compuesto
de una estructura llamada Lobo, que representa una jerarqua entre estos animales.
Los diferentes casos de lobos que forman la jerarqua son los siguientes:
Los cazadores poseen nombre, una lista de especies de presas cazadas y 3 lobos a cargo.
Los exploradores poseen nombre, una lista de nombres de territorio explorado (nombres de
bosques, ros, etc.), y poseen 2 lobos a cargo.
Las cras poseen s lo un nombre y no poseen lobos a cargo.
La estructura es la siguiente: -}
type Presa = String-- nombre de presa
type Territorio = String-- nombre de territorio
type Nombre = String-- nombre de lobo
data Lobo = Cazador Nombre [Presa] Lobo Lobo Lobo| Explorador Nombre [Territorio] Lobo Lobo| Cria Nombre
data Manada = M Lobo
{- 1. Construir un valor de tipo Manada que posea 1 cazador, 2 exploradores y que el resto sean
cras. Resolver las siguientes funciones utilizando recursi n estructural sobre la estructura
que corresponda en cada caso: -}
lobo0 = Cria "Ignacio"
lobo1 = Cria "Olivia"
lobo2 = Cria "Gordo"
lobo3 = Cria "Bandido"
lobo4 = Explorador "Braian" ["Patio", "Bosque"] lobo0 lobo1
lobo5 = Cazador "Jennifer" ["Conejo", "Zorro", "Rata"] lobo4 lobo2 lobo6
lobo6 = Cazador "Kira" ["Conejo", "Zorro", "Rata", "Liebre", "Venado"] lobo4 lobo2 lobo3

buenaCaza :: Manada -> Bool
{-Propósito: dada una manada, indica si la cantidad de alimento cazado es mayor a la can
tidad de crías. -}
buenaCaza (M lobo) = cantidadAlimento lobo > cantidadCrias lobo

cantidadAlimento :: Lobo -> Int
-- Propósito: dada un lobo, indica la cantidad de alimento cazado por él y sus subordinados.
cantidadAlimento (Cria _) = 0
cantidadAlimento (Explorador _ _ l1 l2) = cantidadAlimento l1 + cantidadAlimento l2
cantidadAlimento (Cazador _ presas l1 l2 l3) = length presas + cantidadAlimento l1 + cantidadAlimento l2 + cantidadAlimento l3

cantidadCrias :: Lobo -> Int
-- Propósito: dada un lobo, indica la cantidad de crías que tiene él y sus subordinados.
cantidadCrias (Cria _) = 1
cantidadCrias (Explorador _ _ l1 l2) = cantidadCrias l1 + cantidadCrias l2
cantidadCrias (Cazador _ _ l1 l2 l3) = cantidadCrias l1 + cantidadCrias l2 + cantidadCrias l3

elAlfa :: Manada-> (Nombre, Int)
-- Propósito: dada una manada, devuelve el nombre del lobo con más presas cazadas, junto
-- con su cantidad de presas. Nota: se considera que los exploradores y cras tienen cero presas
-- cazadas, y que podrán formar parte del resultado si es que no existen cazadores con más de
-- cero presas.
elAlfa (M lobo) = elAlfaAux lobo

elAlfaAux :: Lobo -> (Nombre, Int)
elAlfaAux (Cria nombre) = (nombre, 0)
elAlfaAux (Explorador nombre _ l1 l2) = elAlfaEntre (nombre, 0) (elAlfaEntre (elAlfaAux l1) (elAlfaAux l2))
elAlfaAux (Cazador nombre presas l1 l2 l3) = elAlfaEntre (nombre, length presas) (elAlfaEntre (elAlfaAux l1) (elAlfaEntre (elAlfaAux l2) (elAlfaAux l3)))

elAlfaEntre :: (Nombre, Int) -> (Nombre, Int) -> (Nombre, Int)
-- Propósito: dado un par de lobos, devuelve el que tenga más presas cazadas. En caso de empate, devuelve el primero.
elAlfaEntre (nombre1, presas1) (nombre2, presas2) = 
    if presas1 >= presas2 
    then (nombre1, presas1) 
    else (nombre2, presas2)

sinRepetidos :: Eq a => [a] -> [a]
-- Propósito: dada una lista, devuelve la misma lista sin elementos repetidos.
sinRepetidos [] = []
sinRepetidos (x:xs) = 
    if elem x xs
    then sinRepetidos xs
    else x : sinRepetidos xs

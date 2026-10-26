
{- 2. Map (diccionario)
Ejercicio 3
La interfaz del tipo abstracto Map es la siguiente:-}
module Map (Map, emptyM, assocM, lookupM, deleteM, keys) where

data Map k v = M [(k,v)] deriving Show
-- INV. REP: la claves no se repiten

m0 = emptyM
m1 = assocM 1 "Leo" m0
m2 = assocM 2 "Ari" m1
m3 = assocM 1 "Elias" m2

emptyM :: Map k v
-- Prop sito: devuelve un map vaco 
emptyM = M []
-- solo crea un Map vacío, su costo es O(1)

assocM :: Eq k => k-> v-> Map k v-> Map k v
-- Prop sito: agrega una asociaci n clave-valor al map.
assocM k v (M kvs) = M (actualizarTupla k v kvs)
-- siendo n la cantidad de elementos de la lista de claves y valores, se retorna el Map con la clave actualizada. Se delega el costo a actualizarTupla => O(n)

actualizarTupla :: Eq k => k -> v -> [(k,v)] -> [(k,v)]
actualizarTupla k v [] = [(k,v)]
actualizarTupla k v ((x,y):kvs) =
    if k == x then (x,v) : kvs else (x,y) : actualizarTupla k v kvs
{- siendo n la cantidad de elementos de la lista,
(==), (:) -> O(1)
en el peor caso, se recorren los n elementos de la lista de claves y valores, para actualizar la clave y el valor deseados. Su costo es (O(1) + O(1)) * O(n) -> O(1) * O(n) => O(n) -}

lookupM :: Eq k => k-> Map k v-> Maybe v
-- Prop sito: encuentra un valor dado una clave.
lookupM k (M kvs) = getValueM k kvs
-- Siendo n la cantidad de claves y valores del map, se delega la operación de búsqueda a getValueM, siendo su costo O(n)

getValueM :: Eq k => k -> [(k,v)] -> Maybe v
getValueM _ [] = Nothing
getValueM k ((x,v):kvs) = if k == x then Just v else getValueM k kvs
{- siendo n la cantidad de elementos de claves y valores de la lista,
(==) y Just -> O(1)
E el peor caso, se recorren los n elementos de la lista para obtener, o no, el valor de la clave dada. Su costo es O(1) * O(n) => O(n) -}

deleteM :: Eq k => k-> Map k v-> Map k v
-- Prop sito: borra una asociaci n dada una clave.
deleteM k (M kvs) = M (borrarAsoc k kvs)
{- siendo n la cantidad de elementos del map, se delega a borrarAsoc la operación de quitar la asociacion con la clave dada. Su costo es O(n) -}

borrarAsoc :: Eq k => k -> [(k,v)] -> [(k,v)]
borrarAsoc  _ [] = []
borrarAsoc k ((x,v):kvs) =
    if k == x then kvs else (x,v) : borrarAsoc k kvs
{- siendo n la cantidad de elementos de clave y valor de la lista,
(==), (:) -> O(1)
En el peor caso, se recorren los n elementos de la lista hasta encontrar la clave que coincide para borrar la asociación. Su costo es (O(1) + O(1)) * O(n) -> O(1) * O(n) => O(n) -}

keys :: Map k v-> [k]
-- Prop sito: devuelve las claves del map.
keys (M kvs) = getKeys kvs
{- siendo n la cantidad de asociaciones del map, se delega la obtención de las claves a getKeys => O(n) -}

getKeys :: [(k,v)] -> [k]
getKeys [] = []
getKeys ((k,_):kvs) = k : getKeys kvs
{- siendo n la cantidad de elementos de clave y valor de la lista,
(:) -> O(1)
se recorren las n asociaciones para obtener las n claves. Su costo es O(n) -}
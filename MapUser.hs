import Map

m0 = emptyM
m1 = assocM 1 "Leo" m0
m2 = assocM 2 "Ari" m1
m3 = assocM 1 "Elias" m2

-- Implementar como usuario del tipo abstracto Map las siguientes funciones:
valuesM :: Eq k => Map k v-> [Maybe v]
-- Prop sito: obtiene los valores asociados a cada clave del map.
valuesM map = getValuesM (keys map) map
{- siendo n la cantidad de asociaciones del map y m la cantidad de keys, n es igual a m,
keys -> O(n)
getValuesM -> O(m) + O(n^2)
se delega el costo operacional a getValuesM obteniendo antes las keys, su costo eso O(n) + O(n^2) + O(n) => O(n^2) -}

getValuesM :: Eq k => [k] -> Map k v -> [Maybe v]
getValuesM [] _ = []
getValuesM (k:ks) map = lookupM k map : getValuesM ks (deleteM k map)
{- siendo n la cantidad de claves y m la cantidad de asociaciones de map,
(:) -> O(1)
lookupM, deleteM -> O(m) 
se recorren los n elementos de la lista de claves para obtener los valores que coincidan en el map. Por eso su costo es (O(m) + O(n) + O(m)) * O(n) -> O(n+m) * O(n) = O(m) + O(n^2) -}
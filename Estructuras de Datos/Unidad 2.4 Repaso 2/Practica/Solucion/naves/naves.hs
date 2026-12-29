data Componente = LanzaTorpedos | Motor Int | Almacen [Barril]
data Barril = Comida | Oxigeno | Torpedo | Combustible
data Nave = N (Map SectorId Sector) (Map Nombre Tripulante) (MaxHeap Tripulante)
{-
	INV.REP: Sea (N ms mt ht)
		* Si un tripulante esta en ms, entonces esta en mt y ht.
		* Si un tripulante esta en mt entonces esta en ht.
		* Si un tripulante esta en ht entonces esta en mt.
		* Si un un tripulante esta en un sector, dicho 
		  sector debe estar en ms.
		* Para cada Nombre en mt se relaciona con el tripulante
		  de mismo nombre
		* No hay dos sectores en ms que se relacionen con el mismo SectorId
-}

-- T es la cantidad de tripulantes
-- S es la cantidad de sectores

construir :: [SectorId] -> Nave 								-- O(S log S)
ingresarT :: Nombre -> Rango -> Nave -> Nave 					-- O(log T)
sectoresAsignados :: Nombre -> Nave -> Set SectorId 			-- O(log T)
datosDeSector :: SectorId -> Nave -> (Set Nombre, [Componente]) -- O(log S)
tripulantesN :: Nave -> [Tripulante] 							-- O(T log T)
agregarASector :: [Componente] -> SectorId -> Nave -> Nave		-- O(C + log S)
asignarASector :: Nombre -> SectorId -> Nave -> Nave			-- O(...) ...

{-
	Definicion:
		* emptyM O(1) x2
		* emptyH O(1)
		* agregarSector O(log S)
		* recursion * S 
	Justificacion:
		* Se utiliza la funcion agregarSector por cada
   		  Sector de la lista
	Peor caso: O(log S) * O(S) = O(S log S)
-}
construir []       = N emptyM emptyM emptyH
construir (id:ids) = agregarSector id (construir ids)

{-
	Definicion:
		* crearS O(1)
		* assocM O(log S)
	Justificacion:
		* Se utiliza la funcion crearS y la funcion assocM
		  en los Sectores
	Peor caso: O(1) + O(log S) = O(log S)
-}
agregarSector :: SectorId -> Nave -> Nave -- O(log S) 
agregarSector id (N ms mt mh) = let crearSector = crearS id
								 in N (assocM id crearSector ms) mt mh

{-
	Definicion:
		* crearT O(1)
		* assocM O(log T) 
		* insertH O(log T)
	Justificacion:
		* Se utiliza la funcion crearT,assocM e insertH 
		  en eL tripulante
	Peor caso: O (1) + O(log T) + O(log T) = O(log T)
-}
ingresarT n r (N ms mt mh) = let crearTripulante = crearT n r
							  in N ms (assocM n crearTripulante) (insertH crearTripulante mh)

{-
	Definicion:
		* lookupM O(log T)
		* fromJust O(1)
		* sectoresT O(1)
	Justificacion:
		* Se utilizan las funciones lookupM, fromJust y sectoresT
		  en los Tripulantes
	Peor caso: O(log T) + O(1) + O(1) = O(log T) 
-}
-- PRECOND: Existe un tripulante con dicho nombre
sectoresAsignados n (N _ mt _) = let tripulante = fromJust (lookupM n mt)
								  in sectoresT tripulante

{-
	Definicion:
		* lookupM O(log S)
		* fromJust O(1)
		* tripulantesS O(1)
		* componentesS O(1)
	Justificacion:
		* Se utilizan las funciones lookupM, fromJust, tripulantesS
		  y componentesS en Sectores
	Peor caso: O(log S) + O(1) + O(1) + O(1) = O(log S)
-}
-- PRECOND: Existe un sector con dicho id
datosDeSector id (N ms mt _) = let sector = fromJust (lookupM id ms)
								in (tripulantesS sector, componentesS sector)

{-
	Definicion:
		* tripulantesH O(T log T)
	Peor caso: O(T log T)
-}
tripulantesN (N _ _ mh) = tripulantesH mh

{-
	Definicion:
		* isEmptyH O(1)
		* maxH O(1)
		* deleteMaxH O(log M)
		* recursion * T veces
	Peor caso: O(T log T)
-}
tripulantesH :: MaxHeap Tripulante -> [Tripulante]
tripulantesH mh =
  if isEmptyH mh
    then []
    else maxH mh : tripulantesH (deleteMaxH mh)

{-
	Definicion:
		* lookupM O(log S)
		* isJust O(1)
		* fromJust O(1)
		* agregarComponentesA O(C)
		* assocM O(log S)
	Justificacion:
		* Se utilizan las funciones lookupM, isJust, fromJust, 
		  agregarComponentesA, assocM en Sectores
	Peor caso: log S + log S + C = 2 log + C = O(C + log S)
-}
agregarASector cs id (N ms mt mh) = 
	let sector = lookupM id ms
	 in if isJust sector
	      then let ms' = assocM id (agregarComponentesA cs (fromJust sector)) ms
		  		in N ms' mt mh
		  else N ms mt mh 

{-
	Definicion:
		* agregarC O(1)
		* recursion * C veces
	Justificacion:
		* Se utiliza la funcion agregarC por cada componente
		  de la lista
	Peor caso: O(1) * O(C) = O(C)
-}
agregarComponentesA :: [Componente] -> Sector -> Sector
agregarComponentesA []     s = s
agregarComponentesA (c:cs) s = agregarComponentesA cs (agregarC c s)

{- 
	Definicion:
		* lookupM O(log T)
		* fromJust O(1)
		* lookupM O(log S)
		* fromJust O(1)
		* asignarS O(log S)
		* agregarT O(log T)
		* assocM O(log S)
		* assocM O(log T)
		* reemplazarEnHeap O(T log T)
	Justificacion:
		* Se busca el tripulante y el sector.
		* Se actualiza el tripulante asignandole el sector.
		* Se actualiza el sector agregandole el nombre del tripulante.
		* Se actualizan ambos maps.
		* Se reconstruye la heap reemplazando el tripulante viejo
		  por el nuevo.
	Peor caso: O(log T + log S + log S + log T + log S + log T + T log T)
			  = O(log S + log T + T log T)
-}
-- PRECOND: El tripulante y el sector existen
asignarASector n sid (N ms mt mh) =
	let tripulante      = fromJust (lookupM n mt)
		sector          = fromJust (lookupM sid ms)
		nuevoTripulante = asignarS sid tripulante
		nuevoSector     = agregarT n sector
		ms'             = assocM sid nuevoSector ms
		mt'             = assocM n nuevoTripulante mt
		mh'             = reemplazarEnHeap tripulante nuevoTripulante mh
	 in N ms' mt' mh'

{-
	Definicion:
		* isEmptyH O(1)
		* maxH O(1)
		* deleteMaxH O(log T)
		* insertH O(log T)
		* mismoTripulante O(1)
		* recursion * T veces
	Justificacion:
		* Se recorre toda la heap una vez.
		* Por cada tripulante se lo elimina de la heap original y se lo
		  inserta en la nueva heap.
		* Si es el tripulante que hay que reemplazar, se inserta el nuevo;
		  en caso contrario, se inserta el mismo.
	Peor caso: O(T log T)
-}
reemplazarEnHeap :: Tripulante -> Tripulante -> MaxHeap Tripulante -> MaxHeap Tripulante
reemplazarEnHeap viejo nuevo mh =
	if isEmptyH mh
		then emptyH
		else let t   = maxH mh
				 mh' = deleteMaxH mh
				 resto = reemplazarEnHeap viejo nuevo mh'
			  in if mismoTripulante t viejo
					then insertH nuevo resto
					else insertH t resto

{-
	Definicion:
		* nombre O(1) x2
	Justificacion:
		* Se comparan los nombres de ambos tripulantes.
	Peor caso: O(1)
-}
mismoTripulante :: Tripulante -> Tripulante -> Bool
mismoTripulante t1 t2 = nombre t1 == nombre t2

-- BONUS

{- INV.REP:
	* El SectorId identifica univocamente al sector.
	* La lista contiene los componentes asignados al sector.
	* El Set contiene los nombres de los tripulantes asignados al sector.
-}
data Sector = S SectorId [Componente] (Set Nombre)

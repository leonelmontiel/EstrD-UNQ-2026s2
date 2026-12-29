{-
	Definicion:
		* tripulantesN O(T log T)
		* sectoresDeTripulantes O(A log A)
	Justificacion:
		* Se utiliza la funcion tripulantesN para obtener los tripulantes
		  de la nave y luego se recorren para unir sus sectores asignados.
	Peor caso: O(T log T + A log A)
-}
sectores :: Nave -> Set SectorId
sectores n = sectoresDeTripuntes (tripulantesN n)

{-
	Definicion:
		* emptyS O(1)
		* sectoresT O(1)
		* recursion * T veces
		* unionS O(A log A)
	Justificacion:
		* Se utiliza la funcion unionS por cada tripulante para unir
		  sus sectores asignados al acumulado.
	Peor caso: O(A log A)
-}
sectoresDeTripuntes :: [Tripulante] -> Set SectorId	
sectoresDeTripuntes []     = emptyS
sectoresDeTripuntes (t:ts) = unionS (sectoresT t) (sectoresDeTripuntes ts) 

-- alt 
sectoresDeTripuntes :: [Tripulante] -> Nave -> Set SectorId	
sectoresDeTripuntes []      _ = emptyS
sectoresDeTripuntes (t:ts)  n = unionS (sectoresAsignados (nombre t) n) (sectoresDeTripuntes ts n) 

{-
	Definicion:
		* tripulantesN O(T log T)
		* tripulantesSinSectores O(T)
	Justificacion:
		* Se utiliza la funcion tripulantesN para obtener los tripulantes
		  y luego se filtran aquellos que no tienen sectores asignados.
	Peor caso: O(T log T)
-}
sinSectoresAsignados :: Nave ->[Tripulante]
sinSectoresAsignados n = let tripulantes = tripulantesN n
						  in tripulantesSinSectores tripulantes

{-
	Definicion:
		* tieneSectores O(1)
		* recursion * T veces
	Justificacion:
		* Se recorre la lista de tripulantes y para cada uno se verifica
		  si tiene sectores asignados.
	Peor caso: O(T)
-}						
tripulantesSinSectores :: [Tripulante] -> [Tripulante]
tripulantesSinSectores []     = []
tripulantesSinSectores (t:ts) = if not (tieneSectores t)
								  then t : tripulantesSinSectores ts
								  else tripulantesSinSectores ts

{-
	Definicion:
		* sectoresT O(1)
		* sizeS O(1)
	Justificacion:
		* Se obtiene el set de sectores del tripulante y se consulta
		  si su tamaño es distinto de cero.
	Peor caso: O(1)
-}				  
tieneSectores :: Tripulante -> Bool 
tieneSectores t = sizeS (sectoresT t) /= 0

{-
	Definicion:
		* sectores O(T log T + A log A)
		* setToList O(S)
		* todosLosComponentes O(K^2 + S log S)
		* todosLosBarriles O(C^2 + B)
	Justificacion:
		* Se obtienen los sectores no vacios de la nave, luego sus componentes
		  y finalmente los barriles contenidos en los almacenes.
	Peor caso: O(T log T + A log A + K^2 + C^2 + B + S log S)
-}
barriles :: Nave -> [Barril] 
barriles n = let sec = setToList (sectores n) 
			  in todosLosBarriles (todosLosComponentes sec n) 

{-
	Definicion:
		* datosDeSector O(log S)
		* snd O(1)
		* (++) O(K)
		* recursion * S veces
	Justificacion:
		* Se utiliza la funcion datosDeSector para cada sector y se concatenan
		  las listas de componentes obtenidas.
	Peor caso: O(K^2 + S log S)
-}
todosLosComponentes :: [SectorId] -> Nave -> [Componente] 
todosLosComponentes []       _ = []
todosLosComponentes (id:ids) n = snd (datosDeSector id n) ++ todosLosComponentes ids n

{-
	Definicion:
		* barril O(1)
		* (++) O(B)
		* recursion * C veces
	Justificacion:
		* Se aplica la funcion barril a cada componente y se concatenan
		  las listas de barriles resultantes.
	Peor caso: O(C^2 + B)
-}
todosLosBarriles :: [Componente] -> [Barril]
todosLosBarriles []     = []
todosLosBarriles (c:cs) = barril c ++ todosLosBarriles cs

{-
	Definicion:
		* pattern matching O(1)
	Justificacion:
		* Se distingue si el componente es un Almacen y en ese caso
		  se devuelve su lista de barriles.
	Peor caso: O(1)
-}
barril :: Componente -> [Barril]
barril (Almacen bs) = bs
barril _            = []
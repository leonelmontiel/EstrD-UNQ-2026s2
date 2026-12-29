module Empresa
    (Empresa, consEmpresa, buscarPorCUIL, empleadosDelSector, todosLosCUIL, todosLosSectores, agregarSector, agregarEmpleado, agregarASector, borrarEmpleado) where

type SectorId = Int 
type CUIL = Int 

data Empresa = ConsE (Map SectorId (Set Empleado)) 
                     (Map CUIL Empleado)
{-  INV.REP: Sea (ConsE ms me)
     - Si un empleado esta en el set de ms, entonces esta como valor en me
     - Si un empleado esta asignado a un sector, el sector debe existir como clave en ms
     - Si un Empleado esta asociado en el Map de ms, este debe tener asociado dicho sector.
     - Todo Empleado en me tiene su CUIL como clave
-}

-- import Map      -- | Map, emptyM, assocM, lookupM, deleteM, keys |
-- import Set      -- | Set, emptyS, addS, belongs, removeS, set2list |
-- import Empleado -- | Empleado, consEmpleado, cuil, incorporarSector, sectores |

-- S es la cantidad de sectores de la empresa
-- E es la cantidad de empleados.
-- S' es la cantidad de Sectores del Empleado

consEmpresa :: Empresa                                      -- O(1)
buscarPorCUIL :: CUIL -> Empresa -> Empleado                -- O(log E)
empleadosDelSector :: SectorId -> Empresa -> [Empleado]     -- O(log S + E)
todosLosCUIL :: Empresa -> [CUIL]                           -- O(E)
todosLosSectores :: Empresa -> [SectorId]                   -- O(S)
agregarSector :: SectorId -> Empresa -> Empresa             -- O(log S)
agregarEmpleado :: [SectorId] -> CUIL -> Empresa -> Empresa -- O(S (log S + log E))
agregarASector :: SectorId -> CUIL -> Empresa -> Empresa    -- O(log S + log E)
borrarEmpleado :: CUIL -> Empresa -> Empresa                -- O(S' (log S + log E))

consEmpresa = ConsE emptyM emptyM

-- PRECOND: El CUIL es de un empleado de la empresa
buscarPorCUIL c (ConsE _ me) = fromJust (lookupM c me)

-- PRECOND: El sector existe
empleadosDelSector id (ConsE ms _) = set2list (fromJust (lookupM id ms))

todosLosCUIL (ConsE _ me) = keys me

todosLosSectores (ConsE ms _) = keys ms

agregarSector id (ConsE ms me) = case lookupM id ms of
                                    Nothing -> ConsE (assocM id emptyS ms) me
                                    Just _  -> error "El Sector ya existe"

{-  COSTO:
     - lookupM O(log E)
     - incorporarASectores O(S log S)
     - agregarEmpleadoEnSectores O(S (log S + log E))
     - assocM O(log E)
    COSTO FINAL: (log E + S log S + (S (log S + log E)) + log E) = O(S (log S + log E))
-}
agregarEmpleado ids c (ConsE ms me) = 
    let e = case lookupM c me of 
                Nothing  -> incorporarASectores ids (consEmpleado c)
                Just emp -> incorporarASectores ids emp
     in ConsE (agregarEmpleadoEnSectores ids e ms) (assocM c e me)

{-  COSTOS:
     - agregarEmpleadoMap O(log S + log E)
     - agregarEmpleadoEnSectores Se llama por cada Sector de La lista
    COSTO FINAL: (log S + log E) * S = O(S (log S + log E))
-}
agregarEmpleadoEnSectores :: [SectorId] -> Empleado -> Map SectorId (Set Empleado) -> Map SectorId (Set Empleado)
agregarEmpleadoEnSectores []       e ms = ms
agregarEmpleadoEnSectores (id:ids) e ms = agregarEmpleadoMap id e (agregarEmpleadoEnSectores ids e ms)

{-  COSTOS:
     - incorporarSector O(log S)
     - incorporarASectores Se llama por cada Sector de la lista
    COSTO FINAL: O(S log S)
-}
incorporarASectores :: [SectorId] -> Empleado -> Empleado
incorporarASectores []       e = e
incorporarASectores (id:ids) e = incorporarSector id (incorporarASectores ids e)

{-  COSTOS:
     - lookupM O(log E)
     - consEmpleado O(1)
     - incorporarSector O(log S)
     - agregarEmpleadoMap O(log S + log E)
     - assocM O(log E)
    COSTO FINAL: (log E + log S + (log S + log E) + log E) = O(log S + log E)
-}
agregarASector id c (ConsE ms me) = let e = case lookupM c me of
                                                Nothing  -> consEmpleado c
                                                Just emp -> emp
                                        incE = incorporarSector id e
                                     in ConsE (agregarEmpleadoMap id e ms) (assocM c e me)

{-  COSTOS:
     - lookupM O(log S)
     - assocM O(log S)
     - emptyS O(1)
     - addS O(log E)
    COSTO FINAL: (log S + log S + log E) = O(log S + log E)
-}
agregarEmpleadoMap :: SectorId -> Empleado -> Map SectorId (Set Empleado) -> Map SectorId (Set Empleado)
agregarEmpleadoMap id e ms = case lookupM id ms of
    Nothing   -> assocM id (addS e emptyS) ms
    Just setE -> assocM id (addS e setE) ms

{-  COSTOS:
     - lookupM O(log E)
     - sectores O(S')
     - deleteM O(log E)
     - borrarEmpleadoEnSectores O(S (log S + log E))
    COSTO FINAL: (2 log E + S' + (S' (log S + log E))) = O(S' (log S + log E))
-}
borrarEmpleado c (ConsE ms me) = case lookupM c me of
                                    Nothing  -> ConsE ms me
                                    Just emp -> ConsE (borrarEmpleadoEnSectores (sectores emp) emp ms) 
                                                      (deleteM c me)

{-  COSTO:
     - fromJust O(1)
     - lookupM O(log S)
     - assocM O(log S)
     - removeS O(log E)
     - borrarEmpleadoEnSectores Se llama por cada Sector de la lista
    COSTO FINAL: (2 log S + log E) * S' = O(S' (log S + log E))
-}
borrarEmpleadoEnSectores :: [SectorId] -> Empleado -> Map SectorId (Set Empleado) -> Map SectorId (Set Empleado)
borrarEmpleadoEnSectores []       _ ms = ms
borrarEmpleadoEnSectores (id:ids) e ms = let set = fromJust (lookupM id ms)
                                          in assocM id (removeS e set) (borrarEmpleadoEnSectores ids e ms)
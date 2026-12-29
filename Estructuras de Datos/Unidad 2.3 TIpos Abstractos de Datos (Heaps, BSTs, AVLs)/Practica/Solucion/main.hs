import Empresa

{-  COSTOS:
     - agregarEmpleados O(C * S (log S + log E)))
     - agregarSector O(log S)
     - comenzarCon * S
    PEOR CASO: log S * S + (C * S (log S + log E))) = O(C * S (log S + log E)))
-}
comenzarCon :: [SectorId] -> [CUIL] -> Empresa
comenzarCon []       c = agregarEmpleados c consEmpresa
comenzarCon (id:ids) c = agregarSector id (comenzarCon ids c)

{-  COSTOS:
     - agregarEmpleado O(S (log S + log E))
     - agregarEmpleados * C (C representa la cantidad de CUILS)
    PEOR CASO: (S (log S + log E)) * C = O(C * S (log S + log E)))
-}
agregarEmpleados :: [CUIL] -> Empresa -> Empresa
agregarEmpleados []     e = e
agregarEmpleados (c:cs) e = agregarEmpleado [] c (agregarEmpleados cs e)

{-  COSTOS:
     - todosLosCUIL O(E)
     - length O(E)
     - eliminarNEmpleados O(n * S' (log S + log E))
    PEOR CASO: O(E * S (log S + log E))
    JUSTIFICACION:
     - eliminarNEmpleados elimina E/2 empleados
     - Cada llamada a borrarEmpleado cuesta O(S' (log S + log E)) en el peor caso
     - Asumiendo S' ≤ S (empleado en todos los sectores)
-}
recorteDePersonal :: Empresa -> Empresa 
recorteDePersonal e = let empleados = todosLosCUIL e
                       in eliminarNEmpleados (length empleados `div` 2) empleados e

{-  COSTOS:
     - borrarEmpleado O(S' (log S + log E))
     - eliminarNEmpleados * n
    PEOR CASO: O(n * S' (log S + log E))

-}
-- PRECOND: Hay al menos n elementos en la lista
eliminarNEmpleados :: Int -> [CUIL] -> Empresa -> Empresa
eliminarNEmpleados 0 _      e = e
eliminarNEmpleados _ []     e = e
eliminarNEmpleados n (c:cs) e = borrarEmpleado c (eliminarNEmpleados (n - 1) cs e)

{-  COSTOS:
     - todosLosSectores O(S)
     - agregarEmpleado O(S (log S + log E))
    PEOR CASO: S + S (log S + log E) = O(S (log S + log E))
-}
convertirEnComodin :: CUIL -> Empresa -> Empresa
convertirEnComodin c e = let s = todosLosSectores e
                          in agregarEmpleado s c e

-- sectores :: Empleado -> [SectorId] INTERFAZ DE EMPLEADO

{-  COSTOS:
     - todosLosSectores O(S)
     - buscarPorCUIL O(log E)
     - sectores O(S')
     - todosEstanEn O(S' * S)
    PEOR CASO: S + log E + S' + (S' + S) = (S' + S + log e)
-}
esComodin :: CUIL -> Empresa -> Bool
esComodin c e = let s   = todosLosSectores e
                    emp = buscarPorCUIL c e
                 in todosEstanEn s (sectores emp)

{-  COSTOS:
     - elem O(S') (sectores del Empleado)
     - todosEstanEn * S (sectores de la Empresa)
    PEOR CASO: O(S' * S)
-}
todosEstanEn :: [SectorId] -> [SectorId] -> Bool
todosEstanEn []       _ = True
todosEstanEn (id:ids) s = elem id s && todosEstanEn ids s
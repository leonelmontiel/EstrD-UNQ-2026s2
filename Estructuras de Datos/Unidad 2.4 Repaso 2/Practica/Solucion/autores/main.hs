-- Propósito: denota los programas en comun entre dos personas
{-
    Definicion:
        * programasDe O(log P)
        * intersection O(C log C)

    Justificacion:
        * Se obtienen los programas de cada persona y se intersectan.

    Peor caso:
        O(log P + C log C)
-}
programasEnComun :: Persona -> Persona -> Organizador -> Set Checksum
programasEnComun p1 p2 o =
    intersection (programasDe o p1) (programasDe o p2)


-- Propósito: indica si una persona participa en todos los programas
{-
    Definicion:
        * todosLosProgramas O(C)
        * programasDe O(log P)
        * sizeS O(1)

    Justificacion:
        * Se comparan la cantidad total de programas con los programas
          de la persona.

    Peor caso:
        O(C + log P)
-}
esUnGranHacker :: Organizador -> Persona -> Bool
esUnGranHacker o p =
    let todos = todosLosProgramas o
        progs = programasDe o p
     in length todos == sizeS progs
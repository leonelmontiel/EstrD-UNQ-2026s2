data Queue a = Q [a] deriving Show
-- Invariante de representación: el primer elemento en agregarse es el primero en quitarse.
{- Una Queue es un tipo abstracto de datos de naturaleza FIFO (first in, first out). Esto significa que los elementos salen en el orden con el que entraron, es decir, el que se agrega primero es el primero en salir (como la cola de un banco). Su interfaz es la siguiente: -}

emptyQ :: Queue a
-- Crea una cola vacía.
emptyQ = Q []
-- Solo retorna una Queue vacía. => O(1).

isEmptyQ :: Queue a -> Bool
-- Dada una cola indica si la cola está vacía.
isEmptyQ (Q xs) = null xs
-- Solo consulta si existe al menos un elemento en la lista. => O(1).

enqueue :: a -> Queue a -> Queue a
-- Dados un elemento y una cola, agrega ese elemento a la cola.
enqueue x (Q xs) = Q (xs ++ [x])
-- Agrega el elemento al final de la lista. => O(1).

firstQ :: Queue a -> a
-- Dada una cola describe el primer elemento de la cola.
firstQ (Q xs) = if null xs then error "Cola vacía" else head xs
-- No importa el tamaño de la lista, ya que null y head son O(1). => O(1) + O(1) => O(1).

dequeue :: Queue a -> Queue a
-- Dada una cola la describe sin su primer elemento.
dequeue (Q xs) = if null xs then error "Cola vacía" else Q (tail xs)
-- No importa el tamaño de la lista, ya que null y tail son O(1). => O(1) + O(1) => O(1).

---------
data Queue3 a = Q3 [a] [a] deriving Show
                  -- fs  bs
-- bs se guarda en orden inverso al de llegada, para agregar elementos en O(1).
-- Invariante de representación: si fs está vacía, entonces bs también está vacía.

q30 = emptyQ3
q31 = enqueue3 1 q30
q32 = enqueue3 2 q31
q33 = enqueue3 3 q32

emptyQ3 :: Queue3 a
emptyQ3 = Q3 [] []
-- Solo retorna una Queue vacía. => O(1).

isEmptyQ3 :: Queue3 a -> Bool
isEmptyQ3 (Q3 fs bs) = null fs -- Por invariante.
-- No hago (Q3 [] []) porque es doble pattern matching, si se podría hacer esto (Q3 fs1 bs1) (Q3 fs2 bs2) si se tuvieran dos colas.
-- Solo consulta si existe al menos un elemento en fs. => O(1).

enqueue3 :: a -> Queue3 a -> Queue3 a
enqueue3 x (Q3 fs bs) = if null fs then Q3 [x] bs else Q3 fs (x:bs)
-- Si fs está vacía, por el invariante bs también está vacía.
-- null y (:) cuestan O(1), así que enqueue cuesta O(1).

firstQ3 :: Queue3 a -> a
firstQ3 (Q3 fs _) = if null fs then error "Cola vacía" else head fs
-- No importa el tamaño de fs, ya que null y head son O(1). => O(1) + O(1) => O(1).

dequeue3 :: Queue3 a -> Queue3 a
dequeue3 (Q3 fs bs) = 
    if null fs 
    then error "Cola vacía" 
    else if null (tail fs) 
        then Q3 (reverse bs) [] 
        else Q3 (tail fs) bs
{- Siendo:
M -> el tamaño de bs.
null y tail cuestan O(1). Si quedan elementos en fs, dequeue cuesta O(1).
Si fs queda vacía, invierte bs, por lo que esa operación cuesta O(M).
Amortizadamente dequeue cuesta O(1): cada elemento de bs se invierte una sola vez al pasar a fs. -}
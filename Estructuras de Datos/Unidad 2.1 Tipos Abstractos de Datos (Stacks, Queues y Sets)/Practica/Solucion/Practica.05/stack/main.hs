-- import StackV1
import StackV2
-- (Stack, emptyS, isEmptyS, push, top, pop, lenS)

-- COSTOS CALCULADOS CON StackV1

stack :: Stack Int
stack = push 1 (push 2 (push 3 emptyS))

-- l representa la cantidad de elementos de la lista
-- S representa la cantidad de elementos en el Stack
-- n representa un numero

apilar :: [a] -> Stack a -- O(l)
apilar []     = emptyS
apilar (x:xs) = push x (apilar xs)

desapilar :: Stack a -> [a] -- O(S)
desapilar s = if isEmptyS s
                then []
                else top s : desapilar (pop s)

-- PRECOND: La pos es valida 
insertarEnPos :: Int -> a -> Stack a -> Stack a -- O(n)
insertarEnPos 0 x s = push x s
insertarEnPos n x s = if n <= lenS s
                        then push (top s) (insertarEnPos (n - 1) x (pop s))
                        else error "La posicion no es valida"
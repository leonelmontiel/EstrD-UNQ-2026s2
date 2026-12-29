# Repaso guiado: balanceos y rotaciones AVL

Esta guía acompaña al [modelo de parcial](./Modelo%20BST%20y%20AVL.md) y a su
[implementación en Haskell](./ModeloBSTAVL.hs).

## 1. Primero: ¿qué significa estar balanceado?

La altura de un árbol vacío es `0`; la de una hoja, `1`. Para cada nodo:

```text
factor de balance = altura(subárbol izquierdo) - altura(subárbol derecho)
```

Un nodo está balanceado si su factor es `-1`, `0` o `1`. Para que un árbol sea
AVL, esto debe cumplirse **en todos sus nodos**, además de mantener la propiedad
BST.

- Factor positivo: el lado izquierdo es más alto.
- Factor negativo: el lado derecho es más alto.
- `+2` o `-2`: ese nodo necesita reequilibrarse.

La idea clave: después de insertar o borrar, se vuelve desde el lugar del cambio
hacia la raíz, actualizando alturas y revisando cada nodo de ese camino.

## 2. Cómo elegir la rotación

Primero mirá cuál es el lado más alto del nodo desbalanceado; después, el lado
más alto de su hijo. El camino hacia el elemento que produjo el desbalance da
el nombre:

| Desbalance | Forma del camino | Reparación |
|---|---|---|
| izquierda-izquierda (LL) | izquierda, luego izquierda | rotación derecha |
| derecha-derecha (RR) | derecha, luego derecha | rotación izquierda |
| izquierda-derecha (LR) | izquierda, luego derecha | izquierda en el hijo; derecha en el nodo |
| derecha-izquierda (RL) | derecha, luego izquierda | derecha en el hijo; izquierda en el nodo |

### Caso LL: rotación derecha

Insertamos `30, 20, 10`, en ese orden:

1. Con `30`, el árbol es una hoja: altura `1`, factor `0`.
2. Al insertar `20`, el nodo `30` tiene subárboles de alturas `1` y `0`;
   su factor es `+1`. Sigue balanceado.
3. Al insertar `10`, antes de rebalancear, el árbol queda:

   ```text
       30
      /
     20
    /
   10
   ```

   En `30`, las alturas son `2` y `0`, así que su factor es `+2`. Su hijo
   izquierdo `20` tiene factor `+1`. El camino es izquierda-izquierda (LL):
   hacemos una rotación derecha en `30`.

   ```text
       30                 20
      /                  /  \
     20       ==>       10  30
    /
   10
   ```

   Después, `10` y `30` tienen altura `1`; `20` tiene altura `2` y factor `0`.

En Haskell, partimos del árbol de dos elementos y luego insertamos `10`. La
llamada a `insertAVL` detecta y repara el caso:

```haskell
antesLL :: AVL Int
antesLL = insertAVL 20 (insertAVL 30 EmptyA)

resultadoLL :: AVL Int
resultadoLL = insertAVL 10 antesLL
```

Al evaluar `resultadoLL` se obtiene:

```haskell
NodeA 20 2
  (NodeA 10 1 EmptyA EmptyA)
  (NodeA 30 1 EmptyA EmptyA)
```

### Caso RR: rotación izquierda

Insertamos `10, 20, 30`, en ese orden:

1. Con `10`, el árbol es una hoja: altura `1`, factor `0`.
2. Al insertar `20`, el nodo `10` tiene factor `-1`. Sigue balanceado.
3. Al insertar `30`, antes de rebalancear:

   ```text
   10
     \
      20
        \
         30
   ```

   En `10`, las alturas son `0` y `2`, así que su factor es `-2`. Su hijo
   derecho `20` tiene factor `-1`. El camino es derecha-derecha (RR): hacemos
   una rotación izquierda en `10`.

   ```text
   10                     20
     \                   /  \
      20       ==>      10  30
        \
         30
   ```

   El árbol final tiene raíz `20`, altura `2` y factor `0`.

En este caso insertamos `30` en el árbol que ya contiene `10` y `20`:

```haskell
antesRR :: AVL Int
antesRR = insertAVL 20 (insertAVL 10 EmptyA)

resultadoRR :: AVL Int
resultadoRR = insertAVL 30 antesRR
```

El resultado es:

```haskell
NodeA 20 2
  (NodeA 10 1 EmptyA EmptyA)
  (NodeA 30 1 EmptyA EmptyA)
```

### Caso LR: rotación izquierda y luego derecha

Insertamos `30, 10, 20`, en ese orden:

1. Con `30`, el árbol es una hoja.
2. Al insertar `10`, el factor de `30` es `+1`. Sigue balanceado.
3. Al insertar `20`, antes de rebalancear:

   ```text
       30
      /
     10
       \
        20
   ```

   En `30`, las alturas son `2` y `0`, así que su factor es `+2`. El hijo
   izquierdo `10` tiene factor `-1`: el camino va a la izquierda y luego a la
   derecha (LR).
4. Primero rotamos a la izquierda el hijo `10`:

   ```text
       30
      /
     20
    /
   10
   ```

   Ahora el factor de `30` todavía es `+2`; falta la segunda rotación.
5. Rotamos a la derecha `30`:

   ```text
       30                 20
      /                  /  \
     20       ==>       10  30
    /
   10
   ```

   El resultado tiene altura `2` y todos sus nodos tienen factor entre `-1` y
   `1`.

En Haskell, se inserta `20` en el árbol que contiene `30` y `10`:

```haskell
antesLR :: AVL Int
antesLR = insertAVL 10 (insertAVL 30 EmptyA)

resultadoLR :: AVL Int
resultadoLR = insertAVL 20 antesLR
```

`insertAVL` aplica una rotación izquierda en el hijo y luego una derecha en la
raíz. El resultado es:

```haskell
NodeA 20 2
  (NodeA 10 1 EmptyA EmptyA)
  (NodeA 30 1 EmptyA EmptyA)
```

### Caso RL: rotación derecha y luego izquierda

Insertamos `10, 30, 20`, en ese orden:

1. Con `10`, el árbol es una hoja.
2. Al insertar `30`, el factor de `10` es `-1`. Sigue balanceado.
3. Al insertar `20`, antes de rebalancear:

   ```text
   10
     \
      30
     /
    20
   ```

   En `10`, las alturas son `0` y `2`, así que su factor es `-2`. El hijo
   derecho `30` tiene factor `+1`: el camino va a la derecha y luego a la
   izquierda (RL).
4. Primero rotamos a la derecha el hijo `30`:

   ```text
   10
     \
      20
        \
         30
   ```

   El factor de `10` todavía es `-2`; falta la segunda rotación.
5. Rotamos a la izquierda `10`:

   ```text
   10              20
     \            /  \
      20   ==>   10  30
        \
         30
   ```

   El resultado tiene altura `2` y todos sus nodos tienen factor entre `-1` y
   `1`.

En Haskell, se inserta `20` en el árbol que contiene `10` y `30`:

```haskell
antesRL :: AVL Int
antesRL = insertAVL 30 (insertAVL 10 EmptyA)

resultadoRL :: AVL Int
resultadoRL = insertAVL 20 antesRL
```

`insertAVL` aplica una rotación derecha en el hijo y luego una izquierda en la
raíz. El resultado vuelve a ser:

```haskell
NodeA 20 2
  (NodeA 10 1 EmptyA EmptyA)
  (NodeA 30 1 EmptyA EmptyA)
```

## 3. Regla práctica para decidir en código

Sea `f` el factor del nodo que se está revisando:

```text
f > 1:
  factor del hijo izquierdo >= 0  -> LL: rotar a la derecha
  factor del hijo izquierdo <  0  -> LR: izquierda en el hijo, derecha aquí

f < -1:
  factor del hijo derecho <= 0    -> RR: rotar a la izquierda
  factor del hijo derecho >  0    -> RL: derecha en el hijo, izquierda aquí
```

Los `>=` y `<=` son importantes al **eliminar**. Después de una eliminación,
el hijo más alto puede tener factor `0`; en ese caso se usa una sola rotación.
Por ejemplo, si el factor del nodo es `+2` y el hijo izquierdo tiene factor
`0`, corresponde LL.

### ¿Qué hace `rebalance`?

`rebalance` recibe un árbol cuyo nodo raíz puede haber quedado desbalanceado
después de una inserción o eliminación. Sus subárboles ya fueron procesados
recursivamente. Primero reconstruye la raíz para recalcular su altura; después
mira su factor y el del hijo más alto para elegir una rotación:

```haskell
rebalance :: AVL a -> AVL a
rebalance EmptyA = EmptyA
rebalance (NodeA x _ ti td) =
  if factor > 1
    then
      if balanceFactor ti >= 0
        then rotateRight node
        else rotateRight (mkNodeAVL x (rotateLeft ti) td)
    else if factor < -1
      then
        if balanceFactor td <= 0
          then rotateLeft node
          else rotateLeft (mkNodeAVL x ti (rotateRight td))
      else node
  where
    node = mkNodeAVL x ti td
    factor = balanceFactor node
```

Leámosla de arriba hacia abajo:

1. `node = mkNodeAVL x ti td` conserva el valor y los subárboles, pero calcula
   de nuevo la altura que corresponde a sus hijos actuales. No conviene usar
   la altura vieja del nodo: la inserción o eliminación pudo cambiarla.
2. `factor = balanceFactor node` calcula
   `altura izquierda - altura derecha`.
3. Si `factor` está entre `-1` y `1`, `otherwise = node`: no hace falta rotar.
4. Si `factor > 1`, pesa demasiado la izquierda:
   - Si el hijo izquierdo tiene factor `>= 0`, es LL; `rotateRight node`.
   - Si tiene factor `< 0`, es LR; primero `rotateLeft ti`, se rearma el nodo
     con `mkNodeAVL` y luego `rotateRight`.
5. Si `factor < -1`, pesa demasiado la derecha:
   - Si el hijo derecho tiene factor `<= 0`, es RR; `rotateLeft node`.
   - Si tiene factor `> 0`, es RL; primero `rotateRight td`, se rearma el nodo
     y luego `rotateLeft`.

Por ejemplo, en el borrado del ejercicio completo, al volver a la raíz queda
`factor = -2` y el factor de su hijo derecho es `0`. Se cumple
`factor < -1 && balanceFactor td <= 0`, así que se ejecuta
`rotateLeft node` (una rotación simple).

`rebalance` arregla la raíz que recibe; no recorre por sí sola todo el árbol.
`insertAVL` y `deleteAVL` la invocan en cada nodo del camino recursivo al volver
hacia la raíz. Así se revisan todos los ancestros afectados.

## 4. ¿Por qué las rotaciones conservan el BST?

Una rotación cambia la forma, pero no el orden inorder. En la rotación derecha:

```text
       x                 y
      / \               / \
     y   C     ==>     A   x
    / \                   / \
   A   B                 B   C
```

Antes y después, el orden de los elementos es `A < y < B < x < C`. Por eso se
conserva la propiedad BST.

## 5. Alturas en la representación Haskell

En esta representación, cada nodo guarda su altura:

```haskell
data AVL a = EmptyA | NodeA a Int (AVL a) (AVL a)
```

Estas son las funciones auxiliares que consultan y actualizan las alturas:

```haskell
heightAVL :: AVL a -> Int
heightAVL EmptyA = 0
heightAVL (NodeA _ height _ _) = height

mkNodeAVL :: a -> AVL a -> AVL a -> AVL a
mkNodeAVL x ti td =
  NodeA x (1 + max (heightAVL ti) (heightAVL td)) ti td

balanceFactor :: AVL a -> Int
balanceFactor EmptyA = 0
balanceFactor (NodeA _ _ ti td) =
  heightAVL ti - heightAVL td
```

- `heightAVL` devuelve la altura guardada en el nodo; para el árbol vacío
  devuelve `0`.
- `mkNodeAVL` crea un nodo y calcula su altura a partir de las alturas actuales
  de sus hijos. Se usa al reconstruir árboles para no conservar alturas viejas.
- `balanceFactor` devuelve altura izquierda menos altura derecha. Así, un
  resultado positivo indica que pesa más la izquierda y uno negativo que pesa
  más la derecha.

Las rotaciones también reconstruyen los nodos con `mkNodeAVL`, empezando por
el que queda abajo:

```haskell
rotateRight :: AVL a -> AVL a
rotateRight (NodeA x _ (NodeA y _ a b) c) =
  mkNodeAVL y a (mkNodeAVL x b c)
rotateRight tree = tree

rotateLeft :: AVL a -> AVL a
rotateLeft (NodeA x _ a (NodeA y _ b c)) =
  mkNodeAVL y (mkNodeAVL x a b) c
rotateLeft tree = tree
```

En una rotación derecha, el hijo izquierdo `y` sube y el nodo `x` baja a la
derecha de `y`; en una rotación izquierda ocurre lo simétrico. Los casos
generales devuelven el árbol sin cambios; cuando `rebalance` las llama en un
caso de desbalance, la forma del árbol garantiza que existe el hijo necesario.

## 6. Ejercicio completo: insertar varios elementos y borrar

Queremos insertar `10, 20, 30, 40, 50` y después borrar `10`. Usamos estas
llamadas, en el mismo orden:

```haskell
arbol0 :: AVL Int
arbol0 = EmptyA

arbol1 = insertAVL 10 arbol0
arbol2 = insertAVL 20 arbol1
arbol3 = insertAVL 30 arbol2
arbol4 = insertAVL 40 arbol3
arbol5 = insertAVL 50 arbol4

resultado = deleteAVL 10 arbol5
```

### ¿Qué hace `insertAVL`?

Su definición es:

```haskell
insertAVL :: Ord a => a -> AVL a -> AVL a
insertAVL x EmptyA = mkNodeAVL x EmptyA EmptyA
insertAVL x tree@(NodeA y _ ti td) =
  if x == y
    then tree
    else if x < y
      then rebalance (mkNodeAVL y (insertAVL x ti) td)
      else rebalance (mkNodeAVL y ti (insertAVL x td))
```

La función baja recursivamente por una sola rama, como en un BST. Cuando llega
a `EmptyA`, crea una hoja. Al volver de la recursión, reconstruye cada nodo
del camino con `mkNodeAVL` (para guardar su altura actualizada) y llama a
`rebalance`.

Veamos el recorrido:

1. `arbol1`: insertar `10` en vacío crea una hoja.
2. `arbol2`: `20 > 10`, así que se inserta en la rama derecha de `10`. El
   factor de `10` queda en `-1`, sin rotación.
3. `arbol3`: `30 > 10` y `30 > 20`, así que se inserta a la derecha de `20`.
   Al volver, `20` queda con factor `-1`; `10` queda con factor `-2`. El hijo
   derecho de `10` tiene factor `-1`, así que se aplica RR: rotación izquierda
   en `10`.

   ```text
   10                 20
     \               /  \
      20     ==>    10  30
        \
         30
   ```

4. `arbol4`: `40` baja por las ramas derechas de `20` y `30`. Ningún factor
   supera `1` en valor absoluto, así que no hay rotación.
5. `arbol5`: `50` se inserta a la derecha de `40`. Al volver, `30` queda con
   factor `-2` y su hijo derecho `40` tiene factor `-1`: se hace una rotación
   izquierda en `30`. La raíz `20` queda con factor `-1`.

   ```text
          20
         /  \
       10    40
            /  \
           30  50
   ```

### Ahora borramos `10`

La operación también baja como en un BST y rebalancea al volver:

```haskell
deleteAVL :: Ord a => a -> AVL a -> AVL a
deleteAVL _ EmptyA = EmptyA
deleteAVL x (NodeA y _ ti td) =
  if x < y
    then rebalance (mkNodeAVL y (deleteAVL x ti) td)
    else if x > y
      then rebalance (mkNodeAVL y ti (deleteAVL x td))
      else
        case (ti, td) of
          (EmptyA, _) -> td
          (_, EmptyA) -> ti
          _ ->
            let (successor, td') = splitMinAVL td
             in rebalance (mkNodeAVL successor ti td')

splitMinAVL :: AVL a -> (a, AVL a)
splitMinAVL (NodeA x _ EmptyA td) = (x, td)
splitMinAVL (NodeA x _ ti td) =
  let (minimumValue, ti') = splitMinAVL ti
   in (minimumValue, rebalance (mkNodeAVL x ti' td))
splitMinAVL EmptyA = error "splitMinAVL: árbol vacío"
```

En este ejemplo, `10` está en una hoja, así que al encontrarlo se aplica el
caso `(ti, td) = (EmptyA, EmptyA)` y se devuelve `EmptyA`. La rama recursiva
que buscó el valor reconstruye el nodo `20` y ejecuta `rebalance`.

La llamada es:

```haskell
resultado = deleteAVL 10 arbol5
```

1. `10 < 20`, por eso `deleteAVL` busca en la rama izquierda.
2. Encuentra la hoja `10` y la reemplaza por `EmptyA`.
3. Al volver a `20`, recalcula las alturas. El subárbol izquierdo tiene altura
   `0` y el derecho altura `2`: el factor de `20` es `-2`.
4. El hijo derecho `40` tiene factor `0`. En una eliminación, este caso usa
   una rotación izquierda simple (caso RR).

   ```text
          20                    40
            \                  /  \
             40      ==>      20  50
            /  \                \
           30  50                30
   ```

El árbol final, incluyendo las alturas almacenadas, es:

```haskell
NodeA 40 3
  (NodeA 20 2 EmptyA (NodeA 30 1 EmptyA EmptyA))
  (NodeA 50 1 EmptyA EmptyA)
```

Podés comprobarlo evaluando `resultado` en GHCi. También podés verificar la
invariante con `esAVL resultado`, que debe dar `True`.

## 7. ¿Qué cambia al eliminar?

La elección de rotación usa los mismos factores que al insertar. Lo distinto es
que el cambio de altura puede propagarse por varios ancestros: hay que seguir
revisando hasta la raíz, no detenerse necesariamente después de la primera
rotación.

Al eliminar un nodo con dos hijos, primero se reemplaza por su sucesor inorder
(el mínimo del subárbol derecho), se elimina ese mínimo y se reequilibran los
nodos del camino afectado.

## 8. Una rutina para resolver ejercicios

1. Marcá el nodo donde se insertó o eliminó el elemento.
2. Subí hacia la raíz, recalculando alturas.
3. En cada nodo, calculá `altura izquierda - altura derecha`.
4. Si el factor es `+2` o `-2`, mirá el factor del hijo pesado.
5. Elegí una rotación simple o doble según la tabla.
6. Volvé a calcular las alturas empezando por los nodos de abajo.
7. Comprobá dos cosas: el recorrido inorder sigue ordenado y cada factor queda
   entre `-1` y `1`.

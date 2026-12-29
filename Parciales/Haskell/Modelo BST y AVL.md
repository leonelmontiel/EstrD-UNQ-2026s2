# Modelo de parcial: BST y AVL

**Estructuras de Datos — Haskell**  
**Duración sugerida:** 2 horas  
**Puntaje total:** 100 puntos

## Contexto y tipos

Un árbol BST almacena elementos sin repetir. Para cada nodo, todos los elementos
del subárbol izquierdo son menores que el elemento del nodo, y todos los del
subárbol derecho son mayores.

```haskell
data BST a = EmptyB | NodeB a (BST a) (BST a)
  deriving (Show, Eq)
```

Un AVL es un BST que además mantiene balanceada la altura y guarda en cada nodo
su altura (altura del árbol vacío: 0; altura de una hoja: 1).

```haskell
data AVL a = EmptyA | NodeA a Int (AVL a) (AVL a)
  deriving (Show, Eq)
```

En ambos tipos, insertar un elemento que ya existe no modifica el árbol y
eliminar uno ausente tampoco. Las funciones deben preservar estas propiedades.
No se permite convertir los árboles a listas para implementar inserción o
eliminación, ni usar estructuras de datos de bibliotecas externas.

## Ejercicio 1 — Recorridos y propiedades (20 puntos)

1. Implemente `toListBST`, que devuelve los elementos en orden creciente.
2. Implemente `esBST`, que verifica la propiedad de búsqueda en todo el árbol.
   No alcanza con comparar cada nodo únicamente con sus hijos.
3. Implemente `esAVL`, que verifica la propiedad BST, el balance AVL en todos
   los nodos y que el campo de altura guardado sea correcto. Intente resolverlo
   recorriendo cada árbol una sola vez.

```haskell
toListBST :: BST a -> [a]
esBST     :: Ord a => BST a -> Bool
esAVL     :: Ord a => AVL a -> Bool
```

## Ejercicio 2 — Operaciones sobre BST (25 puntos)

Implemente búsqueda, inserción y eliminación. Para eliminar un nodo con dos
hijos, puede reemplazarlo por el máximo del subárbol izquierdo o por el mínimo
del derecho.

```haskell
belongsBST :: Ord a => a -> BST a -> Bool
insertBST  :: Ord a => a -> BST a -> BST a
deleteBST  :: Ord a => a -> BST a -> BST a
```

Explique cómo se preserva el invariante BST en los tres casos de eliminación:
sin hijos, con un hijo y con dos hijos.

## Ejercicio 3 — Operaciones sobre AVL (40 puntos)

Implemente búsqueda, inserción y eliminación, manteniendo las alturas
almacenadas y reequilibrando el árbol cuando sea necesario.

```haskell
belongsAVL :: Ord a => a -> AVL a -> Bool
insertAVL  :: Ord a => a -> AVL a -> AVL a
deleteAVL  :: Ord a => a -> AVL a -> AVL a
```

Para inserción y eliminación:

1. Recalcule la altura de los nodos afectados.
2. Use el factor de balance `altura izquierda - altura derecha`.
3. Resuelva los cuatro casos: izquierda-izquierda, izquierda-derecha,
   derecha-derecha y derecha-izquierda.
4. En la eliminación de un nodo con dos hijos, reemplace el valor por su
   sucesor inorder (el mínimo del subárbol derecho).

Puede definir funciones auxiliares para construir nodos con altura correcta,
calcular factores de balance, rotar y extraer el mínimo.

Para repasar el criterio paso a paso antes de resolver, consulte la
[guía de rotaciones AVL](./Guia%20rotaciones%20AVL.md).

## Ejercicio 4 — Traza y costos (15 puntos)

1. Para cada secuencia, parta de un árbol vacío y anote el primer nodo que queda
   desbalanceado, su factor de balance, el factor de su hijo pesado y la
   rotación que corresponde. Dibuje el resultado (8 puntos):
   - `30, 20, 10`
   - `10, 20, 30`
   - `30, 10, 20`
   - `10, 30, 20`
2. Explique qué rotación corresponde al borrar un elemento si el nodo queda con
   factor `+2` y su hijo izquierdo tiene factor `0`. ¿Por qué no se debe elegir
   LR? (4 puntos)
3. Indique el orden de complejidad de búsqueda, inserción y eliminación en un
   BST y en un AVL. Distinga el peor caso del BST del costo garantizado del AVL.
   (3 puntos)

## Criterios de corrección

- Se preservan las invariantes tras cada operación.
- Se contemplan árbol vacío, elemento ausente y elemento repetido.
- Las rotaciones mantienen el orden BST y actualizan correctamente las alturas.
- Las complejidades se justifican según la altura del árbol.

> **Solución:** consultar [ModeloBSTAVL.hs](./ModeloBSTAVL.hs) después de
> intentar resolver los ejercicios.

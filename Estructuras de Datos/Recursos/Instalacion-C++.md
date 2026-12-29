# Instalar y configurar entorno

Se recomienda utilizar Visual Studio Code junto con un compilador como `g++`.

La siguiente guía explica cómo instalar y configurar el entorno para C++ (extensiones, compilador y ejecución):

[Configuración de C++ en VS Code](https://code.visualstudio.com/docs/languages/cpp)

### ⚙️ Cómo configurar `PATH` en Windows

Si al ejecutar `g++ --version` el sistema no reconoce el comando, es necesario agregar el compilador a la variable de entorno `PATH`.

#### Paso a paso

1. Abrir el menú **Inicio**
2. Buscar **"variables de entorno"**
3. Seleccionar **"Editar las variables de entorno del sistema"**
4. En la ventana que se abre, hacer click en **"Variables de entorno..."**
5. En la sección **Variables del sistema**, buscar la variable **`Path`**
6. Seleccionarla y hacer click en **"Editar..."**
7. En la ventana de edición, hacer click en **"Nuevo"**
8. Agregar la ruta a la carpeta `bin` donde se encuentra `g++.exe`
9. Cerrar la terminal y volver a abrirla

Ejemplos comunes:

```text
C:\mingw64\bin

C:\msys64\mingw64\bin
```

## Crear ejecutable

```bash
g++ main.cpp Persona.cpp -o programa
```

## Ejecutar en consola

```bash
./programa # parado en el mismo directorio
```

## ⚠️ Nota sobre los ejecutables

Los ejecutables generados en C++ (por ejemplo `.exe`) pueden no funcionar en otras computadoras, ya que dependen del sistema operativo, la arquitectura y las librerías instaladas en la máquina donde se ejecutan.

Por este motivo, se recomienda compilar el código fuente en la computadora destino.

### Cómo ejecutar

1. Descargar el código fuente
2. Crea ejecutable nuevamente
3. Ejecutar

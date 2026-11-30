#import "@preview/rubber-article:0.5.2": *

#set text(lang: "es")
#show: article
#show link: set text(fill: rgb("#0000ee"))
#show link: underline

#let frame(stroke) = (x, y) => (
  left: 0pt,
  right: 0pt,
  top: if y < 2 { stroke } else { 0pt },
  bottom: stroke,
)
#set table(stroke: frame(1pt + rgb("21222C")), inset: 6pt)
#show table: set par(justify: false)

#show raw.where(block: true): it => block(
  width: 100%,
  fill: rgb("F6F8FA"),
  stroke: 0.5pt + rgb("D0D7DE"),
  radius: 4pt,
  inset: (x: 12pt, y: 10pt),
  text(size: 9pt, it),
)

#show raw.where(block: false): it => box(
  fill: rgb("F0F0F0"),
  inset: (x: 3pt, y: 0pt),
  outset: (y: 3pt),
  radius: 2pt,
  it,
)

#let nota(cuerpo) = block(
  width: 100%,
  inset: 10pt,
  stroke: (left: 2pt + rgb("21222C")),
  fill: rgb("F2F2F2"),
  cuerpo,
)

#let captura(ruta, pie) = block(width: 100%, breakable: false)[
  #image(ruta, width: 100%)
  #align(center, text(size: 9pt, style: "italic", pie))
]

#maketitle(
  title: "Tarea 4: Strings y punteros",
  authors: ("Tomas Santana",),
  date: "Noviembre 2026",
)

= Descripción

Resolver cuatro problemas en C++ con `std::string` (recorrido, conteo, búsqueda, `getline`) y punteros (`&x`, `*p`, `nullptr`, `->`). Cada ejercicio es un programa independiente.

#table(
  columns: (auto, 2fr, 3fr),
  table.header([*\#*], [*Archivo*], [*Practica*]),
  [0], [`00_ejemplo.cpp`], [Ejemplo resuelto: no se entrega.],
  [1], [`01_clave.cpp`], [Recorrer un string, contar por rangos de caracteres, comparar con el carácter anterior.],
  [2], [`02_mensaje.cpp`], [`getline` y `cin.ignore`, contar, buscar, modificar un string por referencia.],
  [3], [`03_carrera.cpp`], [Funciones con punteros: devolver dos resultados, el arreglo como `int*`.],
  [4], [`04_robots.cpp`], [Punteros a `struct`, `->`, buscar devolviendo un puntero o `nullptr`, puntero al mejor.],
)

= Evaluación

La nota es la implementación, de 0 a 20. Cada ejercicio vale 5 puntos:

#table(
  columns: (5fr, 1fr),
  align: (left, center),
  table.header([*Criterio (por ejercicio)*], [*Puntos*]),
  [Casos de prueba: los públicos, que se entregan con la tarea, y otros que no se publican. Los puntos son proporcionales a los casos aprobados.], [4],
  [Interfaz y legibilidad: un mensaje claro antes de cada lectura, resultados con su etiqueta, nombres descriptivos, indentación y las funciones obligatorias con la firma indicada.], [1],
  [*Total por ejercicio*], [*5*],
)

Un ejercicio que no compila tiene 0. Superar las pruebas públicas no garantiza superar todas las pruebas de evaluación. Esta tarea no tiene explicación en clase.

#nota[
  *Honestidad académica:* realiza la tarea por tu cuenta. *No se permite usar herramientas de IA generativa* (ChatGPT, Copilot, Gemini, Claude…) para escribir o corregir el código, ni copiar código de otros estudiantes o de Internet. Cualquier violación se considera deshonestidad académica y puede resultar en una nota de 0 en la tarea.
]

= Etiquetas

Como en las tareas anteriores, el evaluador solo lee los resultados con forma `Etiqueta: valor`, con la etiqueta exacta del enunciado y sin tildes. Todo lo demás (encabezados, mensajes, menús) se ignora, así que *no uses una etiqueta en un mensaje de lectura*. Los valores de texto, como `Segura: si` o `Censurada: l* c*s*`, se comparan sin distinguir mayúsculas.

= Restricciones

- Conserva los nombres de los archivos. Las funciones obligatorias deben tener exactamente la firma de la plantilla.
- *Strings:* solo `s[i]`, `.size()`, `+`, `==`, `!=`, `std::cin >>` y `std::getline`. Recorre con `int n = s.size();` antes del ciclo.
- *Punteros:* el puntero nulo es solo `nullptr`.
- *Prohibido:* `<cctype>` (`toupper`, `isdigit`…), `substr`, `find` y cualquier otro método de `string`, `new`/`delete`, `NULL`, `sizeof`, `std::vector` y la recursividad.
- Los arreglos se declaran con una constante de capacidad máxima, como en la Tarea 3.
- Las entradas no tienen tildes ni ñ y siempre cumplen las restricciones del enunciado.

= Ejercicios

Cada plantilla `.cpp` trae el enunciado completo, las funciones obligatorias y un ejemplo. Aquí va el resumen.

== Ejercicio 0: Vocales y consonantes (ejemplo resuelto)

Lee una palabra y cuenta vocales y consonantes con `void contarLetras(std::string s, int* vocales, int* consonantes)`: recorre el string y devuelve dos resultados por puntero. Si el evaluador muestra `OK` en el ejercicio 0, el compilador está bien instalado.

== Ejercicio 1: Contraseña segura

Lee una contraseña. Es segura si tiene 8 caracteres o más, al menos una mayúscula, una minúscula y un dígito, y ningún carácter repetido seguido.

*Etiquetas:* `Largo`, `Mayusculas`, `Minusculas`, `Digitos`, `Otros`, `Seguidos`, `Segura` (`si`/`no`).

*Funciones:*
- `int contarEnRango(std::string s, char desde, char hasta)`
- `int contarSeguidos(std::string s)`
- `bool esSegura(std::string s)`

#table(
  columns: (1fr, 3fr),
  table.header([*Entrada*], [*Resultados*]),
  [`Uru2026Sol!`], [11, 2, 4, 4, 1, 0, `si`],
  [`Arroz2026`], [9, 1, 4, 4, 0, 1, `no` (por la `rr`)],
)

== Ejercicio 2: Censurar una letra

Lee una letra y, en la línea siguiente, una frase con palabras separadas por un solo espacio.

*Etiquetas:* `Largo`, `Palabras`, `Apariciones`, `Primera` (posición desde 0, o −1), `Censurada` (la frase con la letra cambiada por `*`).

*Funciones:*
- `int contarLetra(std::string s, char c)`
- `int buscarLetra(std::string s, char c)`
- `int contarPalabras(std::string s)`
- `void censurar(std::string& s, char c)`

```
Entrada:  a
          la casa de mi abuela
Largo: 20
Palabras: 5
Apariciones: 5
Primera: 1
Censurada: l* c*s* de mi *buel*
```

*Cuidado:* entre el `cin >>` de la letra y el `getline` de la frase va `std::cin.ignore(1000, '\n');`.

== Ejercicio 3: Tiempos de carrera

Lee N tiempos en segundos (N entre 1 y 100).

*Etiquetas:* `Mejor`, `Peor`, `Diferencia` (una por corredor, su tiempo menos el mejor), `Cerca` (cuántos quedaron a 10 segundos o menos del mejor).

*Funciones:*
- `void extremos(int* t, int n, int* menor, int* mayor)`
- `void restarMejor(int* t, int n, int mejor)`
- `int contarCerca(int* t, int n, int limite)`

Con `5  61 55 70 58 55` deben aparecer `Mejor: 55`, `Peor: 70`, `Diferencia` 6, 0, 15, 3 y 0, y `Cerca: 4`.

*Cuidado:* la llamada es `extremos(tiempos, n, &mejor, &peor)`. `restarMejor` modifica el arreglo de `main` sin `&` porque `int* t` es su dirección.

== Ejercicio 4: Robots del almacén

N robots, cada uno con código, posición `x y` y batería, reciben M órdenes `codigo direccion pasos` (`N` sube `y`, `S` baja `y`, `E` sube `x`, `O` baja `x`). Cada paso gasta 1 de batería. Se valida en orden: `Error: robot inexistente`, `Error: direccion invalida`, `Error: bateria insuficiente`; un error no cambia nada. Si no hay error, se imprimen `X`, `Y` y `Bateria`. Al final, `Mas lejano` (código) y `Distancia` (|x| + |y|; en un empate, el primero).

La plantilla trae el registro, que no se debe cambiar:

```
struct Robot {
    std::string codigo;
    int x;
    int y;
    int bateria;
};
```

*Funciones:*
- `Robot* buscarRobot(Robot r[], int n, std::string codigo)`: puntero al robot o `nullptr`.
- `bool mover(Robot* r, char dir, int pasos)`
- `int distancia(Robot r)`
- `Robot* masLejano(Robot r[], int n)`

#table(
  columns: (1fr, 3fr),
  table.header([*Orden*], [*Resultado*]),
  [], [Robots: `R1 0 0 10`, `R2 3 -2 4`, `R3 -1 5 0`],
  [`R1 N 3`], [`X: 0`, `Y: 3`, `Bateria: 7`],
  [`R2 E 5`], [`Error: bateria insuficiente`],
  [`R9 S 1`], [`Error: robot inexistente`],
  [`R1 Q 1`], [`Error: direccion invalida`],
  [`R2 O 4`], [`X: -1`, `Y: -2`, `Bateria: 0`],
  [al final], [`Mas lejano: R3`, `Distancia: 6`],
)

= Ejecutar las pruebas públicas

Igual que en las tareas anteriores (si hace falta, revisa `SETUP.pdf`). En *Windows*, copia la carpeta `w64devkit` de la tarea anterior dentro de `tarea-04`.

*Desde VS Code:* abre la carpeta `tarea-04` con *File > Open Folder…*, luego *Terminal > Run Task…* y elige *Probar un ejercicio* o *Probar todos los ejercicios*. Empieza por el *0*. El atajo `Ctrl+Shift+B` (`Cmd+Shift+B` en macOS) prueba todos.

#captura("imagenes/vscode_4_elegir_tarea.png", [Lista de tareas con Probar un ejercicio resaltado.])

*Desde la terminal,* en la carpeta de la tarea:

```
g++ -std=c++17 -O2 evaluar.cpp -o evaluar
./evaluar 0        # macOS       .\evaluar.exe 0    # Windows
./evaluar          # todos       .\evaluar.exe
```

Cada caso se muestra como `OK` o `FALLO`; un fallo muestra la entrada, los resultados esperados, los encontrados y la primera diferencia. Un `error de ejecución` en esta tarea suele ser un puntero `nullptr` usado con `->` o un índice fuera del string.

= Entrega

Entrega `01_clave.cpp`, `02_mensaje.cpp`, `03_carrera.cpp` y `04_robots.cpp`, con esos nombres, en la fecha y por el medio indicados.

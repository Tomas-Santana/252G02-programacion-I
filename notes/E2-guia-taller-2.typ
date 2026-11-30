#set text(lang: "es")
#import "@preview/minimal-note:0.10.1": *
#import "@preview/codly:1.3.0": *

#show: minimal-note.with(
  title: [Programación I: Guía de estudio para el Taller 2],
  author: [Arreglos, funciones, structs, strings y punteros],
  date: [Noviembre, 2026],
  show-outline: false,
)

// ===== Elementos visuales para los diagramas =====
#let c-azul = rgb("#DCEBFA")
#let c-verde = rgb("#D5F0E0")
#let c-naranja = rgb("#FFE3C7")
#let c-rojo = rgb("#C0392B")
#let c-gris = luma(240)
#let borde = 0.8pt + luma(80)

#let celda(c, fill: white, w: 1.4cm, h: 0.8cm) = box(
  width: w, height: h, fill: fill, stroke: borde,
  align(center + horizon, c),
)

// Fila de casillas de memoria.
// celdas: lista de diccionarios (val, nom, dir, fill, sep)
// flechas: lista de (desde, hasta, nivel)
#let memoria(celdas, flechas: (), w: 1.4cm, h: 0.8cm, gap: 0.5cm) = {
  let xs = ()
  let x = 0cm
  for (i, c) in celdas.enumerate() {
    if i > 0 { x = x + w + c.at("sep", default: gap) }
    xs.push(x)
  }
  let ancho = xs.last() + w
  let hay-dir = celdas.any(c => "dir" in c)
  let hdir = if hay-dir { 0.5cm } else { 0cm }
  let hnom = 0.55cm
  let niveles = flechas.fold(0, (m, f) => calc.max(m, f.at(2, default: 1)))
  let hfle = niveles * 0.35cm + if niveles > 0 { 0.15cm } else { 0cm }
  align(center, box(width: ancho, height: hdir + h + hnom + hfle, {
    for (i, c) in celdas.enumerate() {
      if "dir" in c {
        place(dx: xs.at(i), box(width: w, align(center, text(size: 8pt, fill: luma(110), c.dir))))
      }
      place(dx: xs.at(i), dy: hdir, celda(raw(c.val), fill: c.at("fill", default: white), w: w, h: h))
      if "nom" in c {
        place(dx: xs.at(i), dy: hdir + h + 0.1cm, box(width: w, align(center, text(size: 9pt, raw(c.nom)))))
      }
    }
    for f in flechas {
      let (a, b) = (f.at(0), f.at(1))
      let nivel = f.at(2, default: 1)
      let xa = xs.at(a) + w / 2
      let xb = xs.at(b) + w / 2
      let y0 = hdir + h + hnom
      let y1 = y0 + nivel * 0.35cm
      place(curve(stroke: 1.1pt + c-rojo,
        curve.move((xa, y0)), curve.line((xa, y1)),
        curve.line((xb, y1)), curve.line((xb, y0 + 0.12cm))))
      place(polygon(fill: c-rojo, (xb - 0.09cm, y0 + 0.16cm), (xb + 0.09cm, y0 + 0.16cm), (xb, y0)))
    }
  }))
}

// Flecha horizontal hacia la izquierda
#let flecha-izq(largo: 1.6cm) = box(width: largo, height: 0.4cm, {
  place(dy: 0.2cm, line(start: (0.15cm, 0cm), end: (largo, 0cm), stroke: 1.1pt + c-rojo))
  place(polygon(fill: c-rojo, (0cm, 0.2cm), (0.18cm, 0.1cm), (0.18cm, 0.3cm)))
})

// Contenedor de diagrama
#let figura(body) = block(
  fill: luma(250), stroke: 0.5pt + luma(210), inset: 12pt, radius: 4pt,
  width: 100%, breakable: false, body,
)


#set par(justify: true)

// ===== Preguntas de selección múltiple =====
#let num-pregunta = counter("pregunta")
#let pregunta(enunciado, codigo: none, opciones: (), cols: 2) = block(
  breakable: false, width: 100%, below: 1.3em,
)[
  #num-pregunta.step()
  #context num-pregunta.display(). #enunciado
  #if codigo != none {
    block(fill: luma(245), inset: 6pt, radius: 3pt, width: 100%, no-codly(codigo))
  }
  #pad(left: 0.6em, grid(columns: (1fr,) * cols, row-gutter: 0.6em, column-gutter: 0.5em,
    ..opciones.enumerate().map(((i, o)) => [#("abcd".at(i))) #o])))
]
#let preguntas(body) = {
  set text(size: 10pt)
  body
}

= Arreglos

== Qué es un arreglo

Un arreglo guarda muchos datos del mismo tipo bajo un solo nombre. Los datos están uno al lado del otro, y cada uno se identifica por su posición, llamada índice.

```cpp
const int N = 5;
int notas[N] = {15, 18, 9, 20, 12};
```

El tamaño es fijo: se decide al declarar el arreglo y no cambia. Conviene guardarlo en una constante (`const int N`), para cambiarlo en un solo lugar si hace falta.

== Índices

El primer índice es 0 y el último es `N - 1`. En el ejemplo, `notas[2]` es el tercer elemento y vale 9.

#figura[
  #memoria((15, 18, 9, 20, 12).enumerate().map(((i, v)) => (val: str(v), nom: str(i), fill: c-azul)),
    w: 1cm, h: 0.75cm, gap: 0cm)
  #align(center, text(size: 9.5pt)[Índices válidos: de `0` a `N - 1 = 4`. `notas[5]` está fuera del arreglo.])
]

Cada elemento se comporta como una variable normal: se puede leer, modificar, sumar o usar en un `if`.

```cpp
notas[2] = 11;                 // reemplaza el 9 por 11
notas[1] = notas[1] + 1;       // 18 pasa a 19
```

Hay que distinguir dos usos de los corchetes. En la declaración `int notas[5]`, el 5 es el tamaño. En el uso `notas[4]`, el 4 es un índice.

== Formas de inicializar

#table(
  columns: (auto, 1fr),
  inset: 6pt,
  table.header([Declaración], [Contenido]),
  [`int a[5] = {15, 18, 9, 20, 12};`], [Los cinco valores dados],
  [`int a[5] = {7, 3};`], [`{7, 3, 0, 0, 0}`: los que faltan quedan en 0],
  [`int a[5] = {0};`], [`{0, 0, 0, 0, 0}`],
  [`int a[5];`], [Valores basura (desconocidos)],
  [`double p[] = {2.5, 10.0, 7.25};`], [El compilador cuenta los valores: tamaño 3],
)

== Recorrido

Para visitar todos los elementos se usa este `for`:

```cpp
for (int i = 0; i < N; i++) {
    std::cout << notas[i] << " ";
}
```

`i` empieza en 0 porque el primer índice es 0. La condición es `i < N` porque el último índice es `N - 1`.

== Errores de índice

En C++, salirse del arreglo normalmente no produce un mensaje de error. El programa puede imprimir un valor extraño o funcionar por casualidad. Por eso hay que revisar los límites con cuidado.

#table(
  columns: (auto, 1fr),
  inset: 6pt,
  table.header([Código], [Problema]),
  [`for (int i = 1; i <= N; i++)`], [Se salta `notas[0]` y usa `notas[N]`, que no existe],
  [`for (int i = 0; i <= N; i++)`], [La última vuelta usa `notas[N]`],
  [`notas[-1]`], [Índice negativo: fuera del arreglo],
)

= Funciones

== Partes de una función

Una función es un bloque de código con nombre que recibe datos, hace un cálculo y puede devolver un resultado.

```cpp
int cuadrado(int x) {
    return x * x;
}
```

- `int`, antes del nombre, es el tipo de retorno: lo que la función devuelve.
- `int x` es el parámetro: una variable que recibe el dato.
- `return` entrega el resultado y termina la función.

Al llamar `cuadrado(7)`, el 7 es el argumento: el valor concreto que se envía. Los argumentos se asignan a los parámetros en orden.

Una función `void` no devuelve nada; por ejemplo, una que solo imprime. Una función con tipo de retorno siempre debe terminar con un `return`.

== Paso por valor

Un parámetro como `int x` recibe una copia del argumento. Si la función cambia la copia, la variable original no cambia.

```cpp
void duplicar(int x) {
    x = x * 2;                 // cambia solo la copia
}

int numero = 5;
duplicar(numero);
std::cout << numero;           // 5
```

Si se necesita el resultado, la función debe devolverlo con `return`.

== Funciones que reciben arreglos

El parámetro arreglo se escribe `int a[]`, sin tamaño. El tamaño se pasa aparte, porque la función no sabe cuántos elementos tiene el arreglo.

```cpp
int sumar(int a[], int n) {
    int suma = 0;
    for (int i = 0; i < n; i++) {
        suma = suma + a[i];
    }
    return suma;
}
```

Al llamar la función se pasa el nombre del arreglo sin corchetes: `sumar(notas, N)`. Escribir `sumar(notas[], N)` o `sumar(notas[N], N)` es un error.

A diferencia de un `int`, un arreglo sí se modifica dentro de la función. La razón se explica en las notas de punteros.

== Patrones con arreglos

#table(
  columns: (auto, 1fr),
  inset: 6pt,
  table.header([Patrón], [Idea clave]),
  [Suma], [`suma = 0;` y en cada vuelta `suma = suma + a[i];`],
  [Promedio], [`static_cast<double>(suma) / n`. Sin la conversión, `suma / n` es una división entera y pierde los decimales.],
  [Máximo], [Empezar con `max = a[0];` y recorrer desde `i = 1`. Si se empieza con `max = 0`, falla cuando todos los valores son negativos.],
  [Mínimo], [Igual que el máximo, cambiando `>` por `<`.],
  [Contar], [`c = 0;` y `c++` cuando se cumple la condición. No confundir con el acumulador.],
  [Búsqueda], [`pos = -1;` significa "no encontrado". El ciclo termina al encontrar la primera aparición.],
)

```cpp
int buscar(int a[], int n, int x) {
    int pos = -1;
    for (int i = 0; i < n && pos == -1; i++) {
        if (a[i] == x) {
            pos = i;
        }
    }
    return pos;
}
```

= Estructuras (`struct`)

== Definir y usar un `struct`

Un `struct` agrupa varios datos relacionados, que pueden ser de tipos distintos, bajo un solo nombre. Cada dato se llama campo.

```cpp
struct Estudiante {
    std::string nombre;
    int nota;
};
```

Esta definición crea un tipo nuevo, `Estudiante`. Después se declaran variables de ese tipo y se accede a cada campo con un punto.

```cpp
Estudiante luis = {"Luis", 9};
luis.nota = 11;
std::cout << luis.nombre << " " << luis.nota;   // Luis 11
```

Al asignar un `struct` a otro, se copian todos los campos. Las dos variables quedan independientes.

== Arreglos de `struct`

Un arreglo puede guardar varios registros del mismo tipo. Para llegar a un campo, primero se elige el elemento con el índice y luego el campo con el punto: `curso[i].nota`.

#figura[
  #memoria((
    (val: "\"Ana\", 15", nom: "curso[0]", fill: c-azul),
    (val: "\"Luis\", 9", nom: "curso[1]", fill: c-azul),
    (val: "\"Maria\", 18", nom: "curso[2]", fill: c-azul),
  ), w: 2.6cm, h: 0.8cm, gap: 0cm)
  #align(center, text(size: 9.5pt)[`curso[1].nota` vale 9. Escribir `curso.nota[1]` es un error.])
]

```cpp
const int N = 3;
Estudiante curso[N] = {{"Ana", 15}, {"Luis", 9}, {"Maria", 18}};

int aprobados = 0;
for (int i = 0; i < N; i++) {
    if (curso[i].nota >= 10) {
        aprobados++;
    }
}
```

== Paso por referencia

Un `struct` pasado como `Estudiante e` se copia, igual que un `int`. Para que la función modifique el original, el parámetro se escribe con `&`: `Estudiante& e`.

```cpp
void subirNota(Estudiante& e, int puntos) {
    e.nota = e.nota + puntos;
}

subirNota(luis, 3);            // luis.nota cambia
```

#table(
  columns: 2,
  inset: 6pt,
  table.header([Parámetro], [¿La función cambia el original?]),
  [`int x`, `Estudiante e`, `std::string s`], [No (recibe una copia)],
  [`int& x`, `Estudiante& e`, `std::string& s`], [Sí (recibe el original)],
  [`int a[]`], [Sí],
)

= Strings

== Qué es un string

Un `std::string` guarda un texto. Por dentro, es una secuencia de caracteres puestos uno detrás de otro, muy parecida a un arreglo de `char`.

La diferencia importante es que el string conoce su propio tamaño. No hace falta guardarlo aparte: se obtiene con `s.size()`.

#figura[
  #memoria("programa".clusters().enumerate().map(((i, c)) => (val: c, nom: str(i), fill: c-azul)),
    w: 0.85cm, h: 0.75cm, gap: 0cm)
  #align(center, text(size: 9.5pt)[`s.size()` vale 8; los índices van de `0` a `7`. `s[3]` es `'g'`.])
]

== Operaciones básicas

- `+` une dos textos: `"Hola, " + nombre`.
- `s.size()` devuelve la cantidad de caracteres. El espacio también cuenta.
- `==` compara dos strings.

```cpp
std::string nombre = "Pedro";
std::string completo = nombre + " " + "Perez";
std::cout << completo.size();          // 11
```

== `char` frente a `std::string`

Un `char` guarda un solo carácter y se escribe con comillas simples: `'a'`. Un string se escribe con comillas dobles: `"a"`.

`s[i]` es un `char`. Por eso se compara con comillas simples: `s[0] == 'p'` es correcto, y `s[0] == "p"` no compila.

== Leer texto

`std::cin >> s` lee una sola palabra: se detiene en el primer espacio. Para leer una línea completa se usa `std::getline(std::cin, s)`.

Si antes de un `getline` hubo un `std::cin >>`, hay que escribir `std::cin.ignore(1000, '\n');` entre los dos. Si no, `getline` toma lo que quedó en la entrada y no espera al usuario.

== Recorrer, contar y buscar

Se usan los mismos patrones que con arreglos. El tamaño se guarda primero en `int n`.

```cpp
std::string s = "banana";
int n = s.size();
int c = 0;
for (int i = 0; i < n; i++) {
    if (s[i] == 'a') {
        c++;
    }
}
// c vale 3
```

Los caracteres están en orden, así que se pueden comparar por rangos: `s[i] >= '0' && s[i] <= '9'` indica un dígito.

== Strings en funciones

Un string pasado como `std::string s` se copia, como un `int`. Para modificar el original, el parámetro lleva `&`: `std::string& s`.

Para construir un string nuevo, se empieza con `""` y se agregan caracteres con `+`:

```cpp
std::string invertir(std::string s) {
    int n = s.size();
    std::string r = "";
    for (int i = n - 1; i >= 0; i--) {
        r = r + s[i];
    }
    return r;
}
```

= Punteros

== Direcciones

Cada variable se guarda en un lugar de la memoria, identificado por un número llamado dirección. Escribir `&x` significa "la dirección de `x`".

Un puntero es una variable que guarda una dirección. Se declara con `int*`, que se lee "puntero a `int`".

```cpp
int x = 10;
int* p = &x;        // p apunta a x
```

== Leer y modificar con `*`

Escribir `*p` significa "lo que hay donde apunta `p`". Si se asigna un valor a `*p`, se modifica la variable a la que apunta.

#figura[
  #grid(columns: (1fr, auto), align: horizon, column-gutter: 14pt,
    memoria((
      (dir: "1000", val: "10", nom: "x", fill: c-azul),
      (dir: "1004", val: "1000", nom: "p", fill: c-naranja),
    ), flechas: ((1, 0),)),
    table(columns: 2, stroke: 0.5pt + luma(180), inset: 5pt,
      [`&x`], [1000: la dirección de `x`],
      [`p`], [1000: lo que guarda `p`],
      [`*p`], [10: lo que hay donde apunta `p`],
    ),
  )
]

```cpp
*p = 20;            // x pasa a valer 20
```

`nullptr` significa que el puntero no apunta a nada. Antes de usar `*p`, si el puntero puede ser nulo, se verifica con `if (p != nullptr)`.

== Los dos usos de `&` y de `*`

#table(
  columns: 3,
  inset: 6pt,
  table.header([Símbolo], [En una declaración], [Delante de un nombre]),
  [`&`], [`int& r = x;` (referencia)], [`&x`: la dirección de `x`],
  [`*`], [`int* p = &x;` (puntero)], [`*p`: lo que hay donde apunta `p`],
)

== Punteros en funciones

Si el parámetro es un puntero, la llamada envía la dirección con `&`, y dentro de la función se usa `*`.

```cpp
void duplicar(int* p) {
    *p = *p * 2;
}

int n = 5;
duplicar(&n);       // n pasa a 10
```

== Punteros y arreglos

El nombre de un arreglo es la dirección de su primer elemento. Por eso el parámetro `int a[]` es, en realidad, un `int*`. Esto explica dos cosas:

+ La función recibe el arreglo original, no una copia. Por eso lo puede modificar.
+ La función no sabe dónde termina el arreglo. Por eso siempre se pasa el tamaño.

== Punteros a `struct`

Para llegar a un campo a través de un puntero se usa la flecha `->`. Escribir `p->nota` es lo mismo que `(*p).nota`.

```cpp
Estudiante luis = {"Luis", 9};
Estudiante* p = &luis;
p->nota = 11;       // modifica a luis
```

Con una variable se usa punto (`luis.nota`). Con un puntero se usa flecha (`p->nota`).

#set page(columns: 2)
#set columns(gutter: 1.2em)

= Preguntas de práctica

Marcar una sola opción por pregunta.

== Arreglos

#preguntas[
#pregunta([¿Qué contiene el arreglo?], codigo: ```cpp
int a[5] = {4, 2};
```, opciones: ([`{4, 2, 0, 0, 0}`], [`{4, 2, 4, 2, 4}`], [`{0, 0, 0, 4, 2}`], [`{4, 2}` y tres valores basura]), cols: 1)

#pregunta([En `double temp[7];`, ¿cuál es el índice del último elemento?],
  opciones: ([7], [0], [6], [8]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
int v[5] = {3, 8, 1, 6, 4};
for (int i = 0; i < 5; i += 2) {
    std::cout << v[i] << " ";
}
```, opciones: ([`3 8 1 6 4`], [`8 6`], [`1 4`], [`3 1 4`]))

#pregunta([El arreglo `a` tiene 10 elementos. ¿Qué problema tiene este ciclo?], codigo: ```cpp
for (int i = 1; i <= 10; i++) {
    a[i] = 0;
}
```, opciones: ([No tiene ningún problema], [Se salta `a[0]` y escribe en `a[10]`, fuera del arreglo], [No compila], [Solo pone en cero la mitad del arreglo]), cols: 1)

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
int n[4] = {5, 2, 7, 1};
n[1] = n[0] + n[3];
n[3] = n[1] * 2;
std::cout << n[1] << " " << n[3];
```, opciones: ([`7 2`], [`6 2`], [`3 6`], [`6 12`]))
]

== Funciones

#preguntas[
#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
int doble(int x) {
    return x * 2;
}
// En main:
std::cout << doble(doble(3));
```, opciones: ([6], [9], [12], [18]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
void sumarUno(int x) {
    x = x + 1;
}
// En main:
int a = 5;
sumarUno(a);
std::cout << a;
```, opciones: ([5], [6], [Error de compilación], [Un valor basura]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
int notas[4] = {7, 8, 6, 8};
int suma = 0;
for (int i = 0; i < 4; i++) {
    suma = suma + notas[i];
}
double p = suma / 4;
std::cout << p;
```, opciones: ([7.25], [7], [8], [7.5]))

#pregunta([Si la función `maximo` empieza con `int max = 0;`, ¿qué devuelve para el arreglo `{-4, -2, -9}`?],
  opciones: ([-2], [-9], [-4], [0]))

#pregunta([¿Qué valor tiene `pos` al terminar?], codigo: ```cpp
int v[6] = {4, 9, 2, 9, 5, 9};
int pos = -1;
for (int i = 0; i < 6 && pos == -1; i++) {
    if (v[i] == 9) {
        pos = i;
    }
}
```, opciones: ([3], [5], [1], [-1]))

#pregunta([Con `int sumar(int a[], int n)` y el arreglo `int notas[N]`, ¿cuál es la llamada correcta?],
  opciones: ([`sumar(notas, N)`], [`sumar(notas[], N)`], [`sumar(notas[N], N)`], [`sumar(int notas[], N)`]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
void cambiar(int a[], int x) {
    a[0] = 0;
    x = 0;
}
// En main:
int v[3] = {5, 6, 7};
int t = 5;
cambiar(v, t);
std::cout << v[0] << " " << t;
```, opciones: ([`5 5`], [`0 5`], [`0 0`], [`5 0`]))
]

== Structs

Estas preguntas usan `struct Estudiante { std::string nombre; int nota; };`.

#preguntas[
#pregunta([Con `Estudiante curso[3];`, ¿cómo se accede a la nota del segundo estudiante?],
  opciones: ([`curso.nota[1]`], [`curso[2].nota`], [`curso[1].nota`], [`nota.curso[1]`]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
Estudiante a = {"Ana", 15};
Estudiante b = a;
b.nota = 20;
std::cout << a.nota << " " << b.nota;
```, opciones: ([`20 20`], [`15 20`], [`15 15`], [`20 15`]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
void subir(Estudiante e) {
    e.nota = e.nota + 2;
}
void subirRef(Estudiante& e) {
    e.nota = e.nota + 2;
}
// En main:
Estudiante luis = {"Luis", 10};
subir(luis);
subirRef(luis);
std::cout << luis.nota;
```, opciones: ([10], [14], [Error de compilación], [12]))

#pregunta([Las preguntas 16 y 17 usan este arreglo. ¿Qué imprime el fragmento?], codigo: ```cpp
Estudiante curso[4] = {{"Ana", 15},
    {"Luis", 8}, {"Maria", 18},
    {"Pedro", 9}};
int c = 0;
for (int i = 0; i < 4; i++) {
    if (curso[i].nota >= 10) {
        c++;
    }
}
std::cout << c;
```, opciones: ([2], [4], [3], [1]))

#pregunta([Con el mismo arreglo, ¿qué imprime el fragmento?], codigo: ```cpp
int mejor = 0;
for (int i = 1; i < 4; i++) {
    if (curso[i].nota >
        curso[mejor].nota) {
        mejor = i;
    }
}
std::cout << curso[mejor].nombre;
```, opciones: ([Ana], [Pedro], [Maria], [18]))
]

== Strings

#preguntas[
#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
std::string s = "programa";
std::cout << s.size() << " " << s[3];
```, opciones: ([`8 r`], [`8 g`], [`7 g`], [`9 o`]))

#pregunta([¿Cuál condición verifica correctamente si el primer carácter de `s` es la letra a?],
  opciones: ([`s[0] == "a"`], [`s == 'a'`], [`s[1] == 'a'`], [`s[0] == 'a'`]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
std::string s = "banana";
int c = 0;
int n = s.size();
for (int i = 0; i < n; i++) {
    if (s[i] == 'a') {
        c++;
    }
}
std::cout << c;
```, opciones: ([2], [6], [3], [1]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
std::string s = "hola";
std::string r = "";
for (int i = 3; i >= 0; i--) {
    r = r + s[i];
}
std::cout << r;
```, opciones: ([`aloh`], [`hola`], [`alo`], [Error de compilación]))

#pregunta([El usuario escribe `Ana Perez` y presiona Enter. ¿Qué queda guardado en `nombre` después de `std::cin >> nombre;`?],
  opciones: ([`"Ana Perez"`], [`"Perez"`], [`"Ana"`], [`" Perez"`]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
void cambiar(std::string s) {
    s[0] = 'X';
}
// En main:
std::string p = "gato";
cambiar(p);
std::cout << p;
```, opciones: ([`Xato`], [`gato`], [`X`], [Error de compilación]))
]

== Punteros

#preguntas[
#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
int x = 10;
int* p = &x;
*p = 25;
std::cout << x;
```, opciones: ([10], [La dirección de `x`], [25], [Error de compilación]), cols: 1)

#pregunta([La variable `int x = 10;` está en la dirección 1000. Después de `int* p = &x;`, ¿qué valor guarda `p`?],
  opciones: ([10], [1000], [1004], [Un valor basura]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
int a = 3, b = 7;
int* p = &a;
p = &b;
*p = *p + a;
std::cout << a << " " << b;
```, opciones: ([`6 7`], [`3 7`], [`10 10`], [`3 10`]))

#pregunta([Con `void intercambiar(int* a, int* b)` y las variables `int x, y;`, ¿cuál es la llamada correcta?],
  opciones: ([`intercambiar(&x, &y)`], [`intercambiar(x, y)`], [`intercambiar(*x, *y)`], [`intercambiar(&x, y)`]))

#pregunta([Con `Estudiante* p = &luis;`, ¿cuál expresión NO accede a la nota de `luis`?],
  opciones: ([`p->nota`], [`(*p).nota`], [`p.nota`], [`luis.nota`]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
int v[4] = {2, 4, 6, 8};
int* p = v;
p[2] = 1;
std::cout << v[2] << " " << *(v + 1);
```, opciones: ([`6 4`], [`1 4`], [`1 2`], [`6 2`]))
]

== Preguntas integradas

Estas preguntas combinan varios temas, como en el taller. Usan el mismo `struct Estudiante` y este arreglo:

#block(fill: luma(245), inset: 6pt, radius: 3pt, width: 100%, no-codly(```cpp
Estudiante curso[4] = {
    {"Ana", 15}, {"Luis", 8},
    {"Andres", 18}, {"Alberto", 14}};
```))

#preguntas[
#pregunta([¿Qué devuelve `contarInicial(curso, 4, 'A')`?], codigo: ```cpp
int contarInicial(Estudiante c[],
                  int n, char letra) {
    int k = 0;
    for (int i = 0; i < n; i++) {
        if (c[i].nombre[0] == letra) {
            k++;
        }
    }
    return k;
}
```, opciones: ([2], [4], [1], [3]))

#pregunta([¿Qué imprime el siguiente fragmento?], codigo: ```cpp
void bonificar(Estudiante* e, int p) {
    e->nota = e->nota + p;
    if (e->nota > 20) {
        e->nota = 20;
    }
}
// En main:
Estudiante m = {"Maria", 18};
bonificar(&m, 5);
std::cout << m.nota;
```, opciones: ([23], [18], [20], [5]))

#pregunta([La función `buscar` devuelve un puntero al estudiante con ese nombre, o `nullptr` si no existe. ¿Qué imprime el fragmento?], codigo: ```cpp
Estudiante* e =
    buscar(curso, 4, "Luis");
if (e != nullptr) {
    e->nota = 12;
}
std::cout << curso[1].nota;
```, opciones: ([12], [8], [0], [Error de compilación]))

#pregunta([¿Qué valor tiene `largos` al terminar?], codigo: ```cpp
int largos = 0;
for (int i = 0; i < 4; i++) {
    int t = curso[i].nombre.size();
    if (t > 4) {
        largos++;
    }
}
```, opciones: ([3], [2], [4], [1]))

#pregunta([¿Qué ocurre con el siguiente código?], codigo: ```cpp
1  void subir(Estudiante* e) {
2      e.nota = e.nota + 1;
3  }
4  // En main:
5  Estudiante x = {"Ana", 10};
6  subir(&x);
```, opciones: ([Compila, y `x.nota` queda en 11], [Compila, pero `x.nota` sigue en 10], [Error en la línea 2: con un puntero se usa `->`], [Error en la línea 6: sobra el `&`]), cols: 1)

#pregunta([¿Qué devuelve `promedioNotas(curso, 4)`?], codigo: ```cpp
double promedioNotas(Estudiante c[],
                     int n) {
    int s = 0;
    for (int i = 0; i < n; i++) {
        s = s + c[i].nota;
    }
    return static_cast<double>(s) / n;
}
```, opciones: ([13], [14], [55], [13.75]))
]

#set page(columns: 1)

= Respuestas

#set text(size: 9.5pt)
#table(
  columns: (auto, auto, 1fr),
  inset: 5pt,
  fill: (x, y) => if y == 0 { c-gris },
  table.header([N.º], [Resp.], [Explicación]),
  [1], [a], [Los elementos que no se indican quedan en 0.],
  [2], [c], [Con tamaño 7, los índices van de 0 a 6.],
  [3], [d], [`i` toma los valores 0, 2 y 4.],
  [4], [b], [Los índices válidos son 0 a 9. El ciclo empieza en 1 y llega a 10.],
  [5], [d], [`n[1]` pasa a 5 + 1 = 6; luego `n[3]` pasa a 6 × 2 = 12.],
  [6], [c], [`doble(3)` es 6 y `doble(6)` es 12.],
  [7], [a], [Paso por valor: la función cambia una copia.],
  [8], [b], [`suma / 4` es una división entera: 29 / 4 = 7. Faltó `static_cast<double>`.],
  [9], [d], [Ningún valor es mayor que 0, así que `max` nunca cambia. Debe empezar con `a[0]`.],
  [10], [c], [La búsqueda se detiene en la primera aparición.],
  [11], [a], [Se pasa el nombre del arreglo, sin corchetes.],
  [12], [b], [El arreglo se modifica en la función; el `int` es una copia.],
  [13], [c], [El segundo elemento tiene índice 1; primero el índice y luego el campo.],
  [14], [b], [`b = a` copia los campos; `a` y `b` quedan independientes.],
  [15], [d], [`subir` cambia una copia; `subirRef` cambia el original: 10 + 2 = 12.],
  [16], [a], [Solo Ana (15) y Maria (18) tienen nota mayor o igual a 10.],
  [17], [c], [La nota más alta es 18, de Maria. Se imprime el nombre, no la nota.],
  [18], [b], ["programa" tiene 8 caracteres; `s[3]` es la cuarta letra: g.],
  [19], [d], [`s[0]` es un `char` y se compara con comillas simples.],
  [20], [c], [b-a-n-a-n-a tiene tres letras a.],
  [21], [a], [Se recorre de la posición 3 a la 0, y se agrega cada letra al final de `r`.],
  [22], [c], [`std::cin >>` se detiene en el primer espacio.],
  [23], [b], [Sin `&`, la función recibe una copia del string.],
  [24], [c], [`*p = 25` cambia la variable a la que apunta `p`, que es `x`.],
  [25], [b], [Un puntero guarda una dirección, no el valor.],
  [26], [d], [`p` pasa a apuntar a `b`, así que `b` = 7 + 3 = 10; `a` no cambia.],
  [27], [a], [Los parámetros son punteros: se envían las direcciones.],
  [28], [c], [Con un puntero se usa `->` o `(*p).`; el punto solo no compila.],
  [29], [b], [`p` apunta al mismo arreglo: `p[2] = 1` cambia `v[2]`. `*(v + 1)` es `v[1]`.],
  [30], [d], [Ana, Andres y Alberto empiezan con A.],
  [31], [c], [18 + 5 = 23, pero el `if` lo limita a 20.],
  [32], [a], [El puntero apunta a `curso[1]`, así que el cambio se ve en el arreglo.],
  [33], [b], [Solo Andres (6) y Alberto (7) tienen más de 4 letras.],
  [34], [c], [`e` es un puntero: debe escribirse `e->nota`.],
  [35], [d], [Suma 55; con la conversión a `double`, 55 / 4 = 13.75.],
)

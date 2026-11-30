#set text(lang: "es")
#import "@preview/minimal-note:0.10.1": *
#import "@preview/codly:1.3.0": *

#show: minimal-note.with(
  title: [Programación I: Punteros],
  author: [Notas de estudio],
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

= Idea central

Cada variable de un programa se guarda en un lugar de la memoria. Ese lugar tiene un número que lo identifica, llamado dirección.

Un puntero es una variable especial: en lugar de guardar un número común, guarda una dirección. Es decir, un puntero "señala" a otra variable.

Esta idea permite entender dos comportamientos que, a primera vista, parecen extraños:

- Por qué un arreglo se modifica dentro de una función aunque no se use `&`.
- En qué se parecen una referencia y un puntero.

= Memoria y direcciones

== La memoria como casillas

La memoria puede imaginarse como una fila muy larga de casillas numeradas. Cada variable ocupa una casilla, y el número de esa casilla es su dirección.

== El operador `&`

Escribir `&` delante de una variable significa "la dirección de". Así, `&x` se lee "la dirección de `x`".

```cpp
int x = 10;
std::cout << x << '\n';     // 10 (el valor)
std::cout << &x << '\n';    // por ejemplo 0x7ffd5e8a1b2c (la dirección)
```

Las direcciones reales se muestran en hexadecimal y cambian cada vez que se ejecuta el programa. No hace falta leerlas. Basta con saber que cada variable tiene una.

Para estudiar a mano se usan direcciones inventadas y fáciles de leer, como 1000, 1004 y 1008. Avanzan de 4 en 4 porque un `int` ocupa 4 bytes.

= Declarar y usar punteros

== Declarar un puntero

Un puntero a entero se declara con `int*`, que se lee "puntero a `int`". Para que apunte a una variable, se le asigna la dirección de esa variable.

```cpp
int x = 10;
int* p = &x;        // p guarda la dirección de x
```

Desde ese momento se dice que `p` apunta a `x`. En los diagramas, esta relación se dibuja como una flecha.

== Leer a través del puntero: el operador `*`

Escribir `*` delante de un puntero significa "lo que hay en la dirección que guarda". A esta operación se le llama desreferenciar.

Es importante distinguir tres expresiones distintas:

#figura[
  #grid(columns: (1fr, auto), align: horizon, column-gutter: 14pt,
    memoria((
      (dir: "1000", val: "10", nom: "x", fill: c-azul),
      (dir: "1004", val: "25", nom: "y", fill: c-azul),
      (dir: "1008", val: "1000", nom: "p", fill: c-naranja),
    ), flechas: ((2, 0),)),
    table(columns: 2, stroke: 0.5pt + luma(180), inset: 5pt,
      [`&x`], [1000: la dirección de `x`],
      [`p`], [1000: lo que guarda `p`],
      [`*p`], [10: lo que hay donde apunta `p`],
    ),
  )
]

== Modificar a través del puntero

Si se asigna un valor a `*p`, se modifica la variable a la que `p` apunta. Se puede pensar como "seguir la flecha y cambiar lo que hay allí".

```cpp
*p = 20;            // x pasa a valer 20
```

== Cambiar a dónde apunta

Un puntero puede dejar de apuntar a una variable y pasar a apuntar a otra. Para eso se le asigna otra dirección. Desde ese momento, `*p` se refiere a la nueva variable.

```cpp
p = &y;             // ahora p apunta a y
*p = *p + 1;        // y pasa de 25 a 26; x sigue en 20
```

== El puntero nulo: `nullptr`

`nullptr` es un valor especial que significa "no apunta a nada". Un puntero que vale `nullptr` no se puede desreferenciar. Por eso, si un puntero puede ser nulo, hay que verificarlo antes de usar `*p`.

```cpp
int* q = nullptr;
if (q != nullptr) {
    std::cout << *q << '\n';
}
```

Un puntero nunca debe usarse sin inicializar. Si se declara `int* r;` sin darle valor, apunta a una dirección desconocida, y escribir `*r = 5;` puede hacer fallar el programa. Siempre inicializar con una dirección válida o con `nullptr`.

= Los dos usos de `&` y de `*`

Los símbolos `&` y `*` cambian de significado según el lugar donde aparecen. Esta es una de las confusiones más comunes.

- En una declaración, después de un tipo, forman un tipo nuevo.
- Delante del nombre de una variable, son operaciones.

#table(
  columns: 3,
  inset: 6pt,
  table.header([Símbolo], [En una declaración], [Delante de un nombre]),
  [`&`], [`int& r = x;` \ `r` es otro nombre de `x` (referencia)], [`&x` \ la dirección de `x`],
  [`*`], [`int* p = &x;` \ `p` es un puntero a `int`], [`*p` \ lo que hay donde apunta `p`],
)

= Punteros en funciones

== Tres formas de pasar un dato

Una función puede recibir un dato de tres formas. El siguiente ejemplo las compara con la misma tarea: duplicar un número.

```cpp
void duplicarCopia(int x) { x = x * 2; }     // por valor
void duplicarRef(int& x)  { x = x * 2; }     // por referencia
void duplicarPtr(int* p)  { *p = *p * 2; }   // por puntero

int main() {
    int n = 5;
    duplicarCopia(n);   // n sigue en 5
    duplicarRef(n);     // n pasa a 10
    duplicarPtr(&n);    // n pasa a 20
    return 0;
}
```

- Por valor, la función recibe una copia. Duplica la copia y `n` no cambia.
- Por puntero, la llamada envía la dirección de `n` (`&n`). Dentro de la función, `*p` sigue esa dirección y modifica `n`.
- Por referencia, el resultado es el mismo que con puntero. La diferencia es que la referencia oculta las direcciones: no hay `&` en la llamada ni `*` dentro de la función.

== Ejemplo clásico: intercambiar

Se quiere escribir una función que intercambie los valores de dos variables de `main`. Si la función recibiera copias, solo intercambiaría las copias. Con punteros, recibe las direcciones de las variables originales.

```cpp
void intercambiar(int* a, int* b) {
    int temp = *a;
    *a = *b;
    *b = temp;
}

int main() {
    int x = 3;
    int y = 9;
    intercambiar(&x, &y);   // x = 9, y = 3
    return 0;
}
```

El diagrama muestra a qué apunta cada parámetro, y la tabla sigue los valores paso a paso:

#figura[
  #grid(columns: (1fr, auto), align: horizon, column-gutter: 14pt,
    memoria((
      (dir: "1000", val: "3", nom: "x", fill: c-azul),
      (dir: "1004", val: "9", nom: "y", fill: c-azul),
      (val: "1000", nom: "a", fill: c-naranja, sep: 0.9cm),
      (val: "1004", nom: "b", fill: c-naranja),
    ), flechas: ((2, 0, 1), (3, 1, 2))),
    table(columns: 4, stroke: 0.5pt + luma(180), inset: 5pt, align: center,
      fill: (x, y) => if y == 0 { c-gris },
      [Instrucción], [`temp`], [`x`], [`y`],
      [inicio], [], [3], [9],
      [`int temp = *a;`], [3], [3], [9],
      [`*a = *b;`], [3], table.cell(fill: c-verde)[9], [9],
      [`*b = temp;`], [3], [9], table.cell(fill: c-verde)[3],
    ),
  )
]

= Punteros y arreglos

Esta es la relación más importante del tema, porque explica el comportamiento de los arreglos en las funciones.

== El nombre del arreglo es una dirección

El nombre de un arreglo, escrito solo, es la dirección de su primer elemento. Por eso `a` y `&a[0]` son lo mismo.

Como `a` es una dirección, se puede guardar en un puntero. Ese puntero se usa con corchetes exactamente igual que el arreglo.

```cpp
int a[5] = {10, 20, 30, 40, 50};
int* p = a;                 // p apunta al primer elemento
std::cout << p[2] << '\n';  // 30, igual que a[2]
```

#figura[
  #memoria((
    (dir: "2000", val: "1000", nom: "p", fill: c-naranja),
    (dir: "1000", val: "10", nom: "a[0]", fill: c-azul, sep: 1.2cm),
    (dir: "1004", val: "20", nom: "a[1]", fill: c-azul, sep: 0cm),
    (dir: "1008", val: "30", nom: "a[2]", fill: c-azul, sep: 0cm),
    (dir: "1012", val: "40", nom: "a[3]", fill: c-azul, sep: 0cm),
    (dir: "1016", val: "50", nom: "a[4]", fill: c-azul, sep: 0cm),
  ), flechas: ((0, 1),))
  #align(center, text(size: 9.5pt)[`a` vale 1000, y con `int* p = a;` también `p`. Por eso `a[2]`, `p[2]` y `*(a + 2)` valen 30.])
]

Los corchetes son, en realidad, una forma corta de escribir otra cosa: `a[i]` equivale a `*(a + i)`. Se lee "avanzar `i` elementos desde el inicio y mirar ahí".

== El parámetro `int a[]` es un `int*`

Para el compilador, estas dos declaraciones son idénticas:

```cpp
int sumar(int a[], int n);
int sumar(int* a, int n);
```

Es decir, cuando una función recibe un arreglo, en realidad recibe un puntero a su primer elemento. De aquí salen dos consecuencias:

+ La función recibe la dirección del arreglo original, no una copia. Por eso puede modificarlo sin usar `&`.
+ La función solo conoce la dirección donde empieza el arreglo, no dónde termina. Por eso siempre hay que pasarle el tamaño.

```cpp
void ponerEnCero(int* a, int n) {
    for (int i = 0; i < n; i++) {
        a[i] = 0;
    }
}

int main() {
    int a[5] = {10, 20, 30, 40, 50};
    ponerEnCero(a, 3);      // a queda: 0 0 0 40 50
    return 0;
}
```

= Punteros a `struct`

== El operador `->`

Un puntero también puede guardar la dirección de un registro. Para llegar a un campo a través de ese puntero hay dos pasos: primero desreferenciar (`*p`) y luego usar el punto (`.nota`).

```cpp
Estudiante luis = {"Luis", 9};
Estudiante* p = &luis;
std::cout << (*p).nota;    // 9
```

Los paréntesis de `(*p).nota` son obligatorios. Como esta forma se usa mucho, C++ ofrece una forma corta equivalente: `p->nota`.

```cpp
std::cout << p->nota;      // 9, lo mismo que (*p).nota
p->nota = 11;              // modifica a luis
```

#figura[
  #let etiqueta(t) = text(size: 8pt, fill: luma(110), t)
  #align(center, grid(columns: 3, align: horizon, column-gutter: 8pt,
    stack(spacing: 4pt, etiqueta[3000],
      box(stroke: borde, fill: c-azul, inset: 8pt, [`nombre: "Luis"` \ `nota: 9`]), raw("luis")),
    flecha-izq(),
    stack(spacing: 4pt, etiqueta[3100], celda(raw("3000"), fill: c-naranja), raw("p")),
  ))
  #align(center, text(size: 9.5pt)[`luis.nota`, `(*p).nota` y `p->nota` llegan al mismo campo.])
]

#green-box("Regla")[
Con una variable se usa punto (`luis.nota`). Con un puntero se usa flecha (`p->nota`).
]

== Función que recibe un puntero a `struct`

La función recibe la dirección del registro y modifica sus campos con `->`. En la llamada se envía la dirección con `&`.

```cpp
void subirNota(Estudiante* e, int puntos) {
    e->nota = e->nota + puntos;
    if (e->nota > 20) {
        e->nota = 20;
    }
}
// Llamada: subirNota(&luis, 3);  con nota 11 queda en 14
```

== Función que devuelve un puntero

Una función de búsqueda puede devolver un puntero al elemento encontrado. Si no lo encuentra, devuelve `nullptr`.

Quien llama a la función primero verifica que el resultado no sea `nullptr`. Después puede usar el puntero para modificar directamente el elemento del arreglo.

```cpp
Estudiante* buscar(Estudiante c[], int n, std::string nombre) {
    Estudiante* encontrado = nullptr;
    for (int i = 0; i < n && encontrado == nullptr; i++) {
        if (c[i].nombre == nombre) {
            encontrado = &c[i];
        }
    }
    return encontrado;
}

// En main:
Estudiante* e = buscar(curso, N, "Pedro");
if (e != nullptr) {
    e->nota = e->nota + 2;
}
```

= Valor, referencia y puntero

La tabla resume todas las formas de pasar datos a una función estudiadas hasta ahora.

#table(
  columns: 5,
  inset: 6pt,
  table.header([Forma], [Parámetro], [Llamada], [Dentro], [¿Cambia el original?]),
  [Por valor], [`int x`], [`f(n)`], [`x`], [No],
  [Por referencia], [`int& x`], [`f(n)`], [`x`], [Sí],
  [Por puntero], [`int* p`], [`f(&n)`], [`*p`], [Sí],
  [Arreglo], [`int a[]`], [`f(a, n)`], [`a[i]`], [Sí (es un `int*`)],
  [`struct` con puntero], [`Estudiante* e`], [`f(&luis)`], [`e->nota`], [Sí],
)

Todas sirven para enviar datos a una función. Solo el paso por valor protege el original.

= Errores frecuentes

- Usar punto con un puntero. Si `p` es un puntero, `p.nota` no compila; debe escribirse `p->nota`.
- Olvidar el `&` en la llamada. Si la función recibe `Estudiante* e`, se llama `f(&luis)`.
- Asignar una variable a un puntero sin `&`. Debe escribirse `int* c = &cantidad;`.
- Usar un puntero sin inicializar, o uno que vale `nullptr`.
- Confundir `p` (la dirección) con `*p` (el valor que hay en esa dirección).

= Resumen

#table(columns: (auto, 1fr), stroke: 0.5pt + luma(180), inset: 5pt,
  fill: (x, y) => if y == 0 { c-gris },
  table.header([Escribir], [Significa]),
  [`&x`], [La dirección de `x`],
  [`int* p = &x;`], [`p` es un puntero a `int` y guarda la dirección de `x`],
  [`*p`], [Lo que hay donde apunta `p`],
  [`p->campo`], [Un campo de un `struct` a través de un puntero; igual a `(*p).campo`],
  [`nullptr`], [No apunta a nada; verificar con `if (p != nullptr)`],
  [`f(int* p)`], [Se llama `f(&n)`],
  [`int a[]`], [Es un `int*`; `a[i]` funciona igual en el puntero],
)

= Ejercicios de práctica

== Ejercicio 1: tabla de memoria

Suponer que `x` está en la dirección 1000 y `y` en la 1004. Seguir los valores línea por línea y decir qué imprime el programa.

```cpp
int x = 4;
int y = 12;
int* p = &x;
*p = *p + 3;
p = &y;
*p = *p + x;
std::cout << x << " " << y << " " << *p << '\n';
```

Respuesta:

+ Al principio `p` apunta a `x`, así que `*p = *p + 3` cambia `x` de 4 a 7.
+ Luego `p = &y` hace que `p` apunte a `y` (dirección 1004).
+ `*p = *p + x` cambia `y` a 12 + 7 = 19.

El programa imprime `7 19 19`.

== Ejercicio 2: cuenta bancaria

Dado el registro `struct Cuenta { std::string titular; int saldo; };`, escribir la función `bool retirar(Cuenta* c, int monto)`. La función descuenta el monto solo si hay saldo suficiente, y devuelve `true` si pudo hacerlo.

Resultado esperado: con saldo 150, retirar 200 falla y el saldo no cambia; retirar 30 deja el saldo en 120.

```cpp
bool retirar(Cuenta* c, int monto) {
    bool ok = false;
    if (monto <= c->saldo) {
        c->saldo = c->saldo - monto;
        ok = true;
    }
    return ok;
}
// Llamada: retirar(&cuenta, 30);
```
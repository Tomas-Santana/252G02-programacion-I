#set text(lang: "es")
#set outline(depth: 1)
#import "@preview/minimal-note:0.10.1": *
#import "@preview/codly:1.3.0": *

#show: minimal-note.with(
  title: [Clase 10: Cadenas de caracteres (`std::string`)],
  author: [Tomas Santana],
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

Un `std::string` guarda un texto. Por dentro, ese texto es una secuencia de caracteres puestos uno detrás de otro.

Un string se parece mucho a un arreglo de `char`:

- Cada carácter ocupa una posición.
- Las posiciones empiezan en 0.
- Se accede a cada posición con corchetes, por ejemplo `s[0]`.

La diferencia importante es que el string conoce su propio tamaño. Con un arreglo, el tamaño hay que guardarlo aparte y pasarlo a cada función. Con un string, basta con preguntárselo.

Gracias a este parecido, los patrones ya conocidos con arreglos (recorrer, contar y buscar) funcionan con strings casi sin cambios. Lo único que cambia es el tipo de dato.

= Operaciones básicas

== Declarar, leer, imprimir y comparar

Para usar strings hay que incluir la biblioteca `<string>` al inicio del programa.

```cpp
#include <iostream>
#include <string>
```

Un string se declara como cualquier otra variable. Se imprime con `std::cout <<` y se compara con `==`, igual que un número.

```cpp
std::string nombre = "Pedro";
std::cout << nombre << '\n';           // Pedro

if (nombre == "Pedro") {
    std::cout << "Es Pedro\n";
}
```

También se puede leer con `std::cin >>`. Sin embargo, `std::cin >>` lee una sola palabra: se detiene en el primer espacio. Para leer una frase completa se usa `getline`, que se explica más adelante.

== Concatenar con `+`

El operador `+` une dos textos y produce un string nuevo. A esta operación se le llama concatenar. Con arreglos no existe nada parecido.

```cpp
std::string nombre = "Pedro";
std::string completo = nombre + " " + "Perez";
std::cout << completo << '\n';         // Pedro Perez
```

Al concatenar, al menos uno de los dos operandos debe ser un `std::string`. Por eso `"ab" + "cd"` no compila: los dos son textos entre comillas, no variables de tipo string.

== Obtener el tamaño con `.size()`

La función `.size()` devuelve la cantidad de caracteres del string. Es importante recordar que el espacio también es un carácter, así que también se cuenta.

```cpp
std::cout << nombre.size() << '\n';    // 5
std::cout << completo.size() << '\n';  // 11 (el espacio cuenta)
```

Un string puede estar vacío. El string vacío se escribe `""` y su tamaño es 0.

```cpp
std::string vacio = "";
std::cout << vacio.size() << '\n';     // 0
```

= Leer una línea completa con `getline`

== El problema de `cin >>`

Si el usuario escribe `Pedro Perez`, la instrucción `std::cin >> nombre` solo guarda `Pedro`. La lectura termina en el primer espacio.

== La solución: `getline`

Para leer toda la línea, incluidos los espacios, se usa `std::getline`. Esta función lee hasta que el usuario presiona Enter. El Enter no queda guardado dentro del string.

```cpp
std::string frase;
std::getline(std::cin, frase);        // el usuario escribe: Pedro Perez
std::cout << frase.size() << '\n';    // 11
```

== Cuidado al mezclar `cin >>` con `getline`

Cuando se lee con `std::cin >>`, lo que el usuario escribió después de la palabra no desaparece. Se queda esperando en la entrada, junto con el Enter.

Si a continuación se llama a `getline`, esta función encuentra ese resto y lo toma de inmediato. No espera a que el usuario escriba una línea nueva. El siguiente diagrama muestra el problema y su solución.

#figura[
  #set text(size: 9.5pt)
  #align(center)[El usuario escribe `Pedro Perez` y presiona Enter. La entrada queda así:]
  #v(2pt)
  #memoria(
    ("P", "e", "d", "r", "o").map(c => (val: c, fill: c-verde))
      + ("␣", "P", "e", "r", "e", "z", "\\n").map(c => (val: c, fill: c-naranja)),
    w: 0.7cm, h: 0.7cm, gap: 0cm)
  #table(columns: (auto, 1fr), stroke: 0.5pt + luma(180), inset: 5pt, align: horizon,
    [`std::cin >> nombre;`], [Toma `Pedro` (verde). El resto (naranja) queda esperando en la entrada.],
    [`std::cin.ignore(1000, '\n');`], [Descarta la parte naranja, hasta el `\n`.],
    [`std::getline(std::cin, s);`], [Espera una línea nueva y la toma entera: `s = "Pedro Perez"`.],
    text(fill: c-rojo)[Sin `ignore`], [`getline` toma la parte naranja sin esperar: `s = " Perez"`.],
  )
]

La instrucción `std::cin.ignore(1000, '\n')` descarta lo que quedó en la entrada, hasta encontrar el salto de línea. Así, el `getline` siguiente empieza limpio.

#green-box("Regla")[
Si antes de un `getline` hubo un `std::cin >>`, escribir `std::cin.ignore(1000, '\n');` entre los dos. Si solo se usa `getline`, no hace falta.
]

= Caracteres: `char` frente a `std::string`

== Dos tipos distintos

Un `char` guarda un solo carácter y se escribe con comillas simples. Un `std::string` guarda una secuencia de caracteres y se escribe con comillas dobles.

#table(
  columns: 3,
  inset: 6pt,
  table.header([], [`char`], [`std::string`]),
  [Qué guarda], [Un solo carácter], [Una secuencia de caracteres],
  [Comillas], [Simples: `'g'`], [Dobles: `"gato"`],
  [Ejemplo], [`char letra = 'g';`], [`std::string palabra = "gato";`],
)

Aunque se vean parecidos, `'g'` y `"g"` no son lo mismo. El primero es un `char`. El segundo es un string que tiene un solo carácter.

== Leer un carácter con `s[i]`

Al escribir `s[i]` se obtiene el carácter que está en la posición `i`. El resultado es un `char`.

Los índices van de `0` a `size() - 1`, igual que en los arreglos. Por eso el último carácter es `s[s.size() - 1]`.

```cpp
std::string palabra = "gato";
std::cout << palabra[0] << '\n';                    // g
std::cout << palabra[palabra.size() - 1] << '\n';   // o
```

== Modificar un carácter

Un carácter del string se puede cambiar. Basta con asignar un nuevo `char` en esa posición.

```cpp
palabra[0] = 'p';
std::cout << palabra << '\n';    // pato
```

== Error frecuente: comparar un `char` con un string

Como `palabra[0]` es un `char`, debe compararse con otro `char`, es decir, con comillas simples. Si se compara con comillas dobles, el programa no compila.

```cpp
if (palabra[0] == 'p') { }     // correcto: char con char
// if (palabra[0] == "p") { }  // no compila: char con string
```

== Tildes y la letra ñ

Las letras con tilde y la `ñ` ocupan más de un carácter dentro de un string. Por ejemplo, `"María"` tiene 5 letras, pero `size()` devuelve 6. Esto altera los índices, así que para practicar conviene usar palabras sin tildes.

= Recorrer un string

== El patrón

Recorrer un string es visitar sus caracteres uno por uno. Se hace con el mismo `for` que se usa con arreglos.

```cpp
int n = palabra.size();
for (int i = 0; i < n; i++) {
    // aquí se usa palabra[i]
}
```

Antes del ciclo, el tamaño se guarda en una variable `int n`. Esta variable cumple el mismo papel que el tamaño `N` de un arreglo.

¿Por qué no escribir directamente `i < palabra.size()`? Porque `size()` devuelve un número sin signo, y compararlo con un `int` produce una advertencia del compilador. Guardar el tamaño en `int n` evita la advertencia.

#figura[
  #memoria("programa".clusters().enumerate().map(((i, c)) => (val: c, nom: str(i), fill: c-azul)),
    w: 0.85cm, h: 0.75cm, gap: 0cm)
  #align(center, text(size: 9.5pt)[`n = palabra.size()` vale 8; los índices van de `0` a `n - 1 = 7`.])
]

== Recorrer al revés

Para recorrer desde el final, el ciclo empieza en la última posición (`n - 1`) y baja hasta 0.

```cpp
std::string palabra = "programa";
int n = palabra.size();
for (int i = n - 1; i >= 0; i--) {
    std::cout << palabra[i];
}
std::cout << '\n';                      // amargorp
```

= Contar caracteres

== El patrón del contador

Contar es el mismo patrón que se usa con arreglos:

+ Crear una variable contador que empieza en 0.
+ Recorrer el string.
+ Aumentar el contador cada vez que se cumple una condición.

Por ejemplo, para contar las vocales de una palabra:

```cpp
int vocales = 0;
for (int i = 0; i < n; i++) {
    char c = palabra[i];
    if (c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u') {
        vocales++;
    }
}
std::cout << vocales << '\n';           // 3 en "programa"
```

Guardar `palabra[i]` en la variable `char c` no es obligatorio. Solo sirve para que la condición sea más corta y fácil de leer.

== Rangos de caracteres

Los caracteres también se pueden comparar con `<`, `>`, `<=` y `>=`. Esto funciona porque los dígitos y las letras están guardados en orden: después de `'0'` viene `'1'`, después de `'A'` viene `'B'`, y así sucesivamente.

Gracias a ese orden, para saber si un carácter es un dígito basta con preguntar si está entre `'0'` y `'9'`. Es la misma idea que verificar si una nota está entre 0 y 20.

#figura[
  #let rango(vals, f) = memoria(vals.map(v => (val: v, fill: f)), w: 0.75cm, h: 0.65cm, gap: 0cm)
  #set text(size: 9.5pt)
  #grid(columns: (1fr, 1fr, 1fr), align: center, row-gutter: 2pt,
    rango(("'0'", "'1'", "…", "'9'"), c-verde),
    rango(("'A'", "'B'", "…", "'Z'"), c-azul),
    rango(("'a'", "'b'", "…", "'z'"), c-naranja),
    [`c >= '0' && c <= '9'` \ es un dígito],
    [`c >= 'A' && c <= 'Z'` \ es una mayúscula],
    [`c >= 'a' && c <= 'z'` \ es una minúscula],
  )
]

El siguiente ejemplo cuenta los dígitos y las mayúsculas de una clave:

```cpp
std::string clave = "Clave2026X";
int m = clave.size();
int digitos = 0;
int mayusculas = 0;
for (int i = 0; i < m; i++) {
    if (clave[i] >= '0' && clave[i] <= '9') {
        digitos++;
    }
    if (clave[i] >= 'A' && clave[i] <= 'Z') {
        mayusculas++;
    }
}
// digitos = 4, mayusculas = 2
```

= Buscar un carácter

Buscar también es el mismo patrón de los arreglos:

+ La variable `pos` empieza en `-1`, que significa "no encontrado".
+ Se recorre el string mientras no se haya encontrado nada.
+ Al encontrar el carácter, se guarda su posición en `pos` y el ciclo termina.

```cpp
int buscarLetra(std::string s, char c) {
    int n = s.size();
    int pos = -1;
    for (int i = 0; i < n && pos == -1; i++) {
        if (s[i] == c) {
            pos = i;
        }
    }
    return pos;
}
```

`buscarLetra("programa", 'r')` devuelve 1. Hay otra `r` en la posición 4, pero la función se detiene en la primera. Si la letra no aparece, por ejemplo `'z'`, devuelve `-1`.

La siguiente tabla compara la búsqueda en un arreglo con la búsqueda en un string. Solo cambian tres detalles.

#table(
  columns: 3,
  inset: 6pt,
  table.header([], [Arreglo], [String]),
  [Parámetros], [`int a[], int n, int x`], [`std::string s, char c`],
  [Tamaño], [Se pasa aparte], [`int n = s.size();` dentro],
  [Comparación], [`a[i] == x`], [`s[i] == c`],
  [Recorrido y bandera], [Igual], [Igual],
)

= Funciones con strings

== Devolver un string

Una función puede devolver un string. Para construirlo se usa la idea del acumulador, pero con texto:

+ Empezar con un string vacío, `""`.
+ Recorrer el string original.
+ Agregar caracteres al resultado con `+`.

```cpp
std::string invertir(std::string s) {
    int n = s.size();
    std::string resultado = "";
    for (int i = n - 1; i >= 0; i--) {
        resultado = resultado + s[i];
    }
    return resultado;
}
```

`invertir("programa")` devuelve `"amargorp"`.

== Paso por valor

Cuando el parámetro se escribe `std::string s`, la función recibe una copia del string. Puede cambiar la copia, pero el original queda igual.

== Paso por referencia

Cuando el parámetro se escribe `std::string& s`, la función trabaja directamente sobre el original. Los cambios se ven fuera de la función.

En el siguiente ejemplo, la función necesita modificar el string, por eso lleva `&`:

```cpp
void reemplazarLetra(std::string& s, char vieja, char nueva) {
    int n = s.size();
    for (int i = 0; i < n; i++) {
        if (s[i] == vieja) {
            s[i] = nueva;
        }
    }
}

int main() {
    std::string fruta = "banana";
    reemplazarLetra(fruta, 'a', 'o');
    std::cout << fruta << '\n';      // bonono
    return 0;
}
```

Si se quitara el `&`, la función cambiaría una copia y `fruta` seguiría diciendo `"banana"`.

== ¿Cuándo se copia el parámetro?

Un string se comporta como un `int` o un `struct`: si no lleva `&`, se copia. Los arreglos son la excepción, y la razón se estudia en el tema de punteros.

#table(
  columns: 2,
  inset: 6pt,
  table.header([Parámetro], [¿La función cambia el original?]),
  [`int x`, `Estudiante e`, `std::string s`], [No (recibe una copia)],
  [`std::string& s`, `Estudiante& e`], [Sí (recibe el original)],
  [`int a[]`], [Sí (se explica con punteros)],
)

#green-box("Regla")[
Usar `&` cuando la función debe modificar el string. Si solo necesita leerlo, pasarlo por valor.
]

= Errores frecuentes

- Usar comillas dobles para un carácter. `s[i] == "e"` no compila; debe escribirse `s[i] == 'e'`.
- Recorrer con `i <= n`. La última posición válida es `n - 1`.
- Olvidar inicializar el contador. Debe escribirse `int c = 0;`, no `int c;`.
- Esperar que una función sin `&` modifique el string original.
- Usar `getline` después de `cin >>` sin `std::cin.ignore(1000, '\n');`.

= Resumen

#table(columns: (auto, 1fr), stroke: 0.5pt + luma(180), inset: 5pt,
  fill: (x, y) => if y == 0 { c-gris },
  table.header([Para], [Escribir]),
  [Un carácter / un texto], [`'a'` es `char`; `"a"` es `std::string`],
  [Tamaño e índices], [`s.size()`; índices de `0` a `s.size() - 1`; `s[i]` es un `char`],
  [Recorrer], [`int n = s.size();` y `for (int i = 0; i < n; i++)`],
  [Contar], [`if (s[i] == 'a') c++;`],
  [Buscar], [`int pos = -1;` y `if (s[i] == c) pos = i;`],
  [Rango], [`s[i] >= 'a' && s[i] <= 'z'`],
  [String nuevo], [`std::string r = "";` y `r = r + s[i];`],
  [Leer una línea], [`std::getline(std::cin, s);` (después de un `cin >>`, usar `std::cin.ignore(1000, '\n');`)],
  [Modificar el original], [`void f(std::string& s)`],
)

= Ejercicios de práctica

== Ejercicio 1: ¿Qué imprime?

Predecir la salida antes de leer la respuesta.

```cpp
std::string a = "sol";
std::string b = a;
b[0] = 'X';
std::cout << a << " " << b << '\n';

std::string u = std::string("ab") + "ab";
std::cout << u.size() << " " << u[3] << '\n';
```

Respuesta: la primera línea imprime `sol Xol`, porque `b` es una copia de `a` y cambiar `b` no afecta a `a`. La segunda imprime `4 b`, porque `u` vale `"abab"`.

== Ejercicio 2: palíndromo

Una palabra es palíndromo si se lee igual de izquierda a derecha que de derecha a izquierda. Escribir la función `bool esPalindromo(std::string s)`.

Resultado esperado: `"reconocer"` da `true` y `"programa"` da `false`.

Pista: comparar el primer carácter con el último, el segundo con el penúltimo, y así hasta la mitad. Desde el final, la posición que corresponde a `i` es `n - 1 - i`.

```cpp
bool esPalindromo(std::string s) {
    int n = s.size();
    bool es = true;
    for (int i = 0; i < n / 2 && es; i++) {
        if (s[i] != s[n - 1 - i]) {
            es = false;
        }
    }
    return es;
}
```
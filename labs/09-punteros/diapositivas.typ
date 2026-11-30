#import "@preview/cetz:0.5.2"

// Colores solo para dibujos y código (los mismos de las notas de clase)
#let c-azul = rgb("#DCEBFA")     // variables normales
#let c-naranja = rgb("#FFE3C7")  // punteros
#let c-verde = rgb("#D5F0E0")    // valor que acaba de cambiar
#let c-gris = luma(240)
#let c-rojo = rgb("#C0392B")     // flechas
#let c-amarillo = rgb("#FFF2A8") // línea de código actual
#let mono = "DejaVu Sans Mono"

#set document(title: "Lab 9: Punteros")
#set text(lang: "es", font: "Libertinus Serif", size: 26pt)
#set page(width: 33.867cm, height: 19.05cm, margin: (x: 1.8cm, y: 1.4cm))
#set par(leading: 0.6em)
#set list(spacing: 0.8em)
#set table(stroke: 0.6pt, inset: 9pt)
#show raw: set text(font: mono)
#show raw.where(block: false): set text(size: 0.9em)

#let slide(titulo, body) = {
  pagebreak(weak: true)
  block(below: 1em, text(size: 34pt, weight: "bold", titulo))
  body
}

#let codigo(src, hl: (), size: 17pt) = {
  set text(size: size + 3pt)
  show raw.line: it => if it.number in hl {
    box(fill: c-amarillo, outset: (y: 4pt, x: 6pt), radius: 2pt, it)
  } else { it }
  block(
    fill: luma(247), stroke: 0.6pt + luma(215), inset: 14pt, radius: 6pt, width: 100%,
    raw(src, lang: "cpp", block: true),
  )
}

#let dos-col(izq, der, cols: (1fr, 1fr)) = grid(
  columns: cols, column-gutter: 1cm, align: horizon, izq, der,
)

// ===== Elementos de los diagramas (cetz) =====
#let diagrama(body, s: 150%) = align(center, scale(s, reflow: true, cetz.canvas(length: 1cm, body)))

// Casilla de memoria: nombre debajo, dirección encima.
#let celda(id, pos, nombre, valor, dir: none, fill: c-azul, w: 2.4, h: 1.2, cambio: false, arriba: false) = {
  let relleno = fill
  import cetz.draw: *
  let (x, y) = pos
  rect((x, y), (x + w, y + h), name: id, radius: 0.08,
    fill: if cambio { c-verde } else { relleno },
    stroke: if cambio { 2.5pt + rgb("#27AE60") } else { 1pt + luma(70) })
  content(id + ".center", text(font: mono, size: 19pt, valor))
  let yn = if arriba { y + h + 0.4 } else { y - 0.4 }
  let yd = if arriba { y + h + 0.95 } else { y + h + 0.35 }
  content((x + w / 2, yn), text(font: mono, size: 16pt, weight: "bold", nombre))
  if dir != none {
    content((x + w / 2, yd), text(size: 13pt, fill: luma(120), dir))
  }
}

// Flecha de puntero: recibe los puntos del recorrido.
#let flecha(..pts) = {
  import cetz.draw: *
  line(..pts, stroke: 2.2pt + c-rojo, mark: (end: "stealth", fill: c-rojo, scale: 1.4))
}

// Marco de una función (su espacio en la memoria).
#let marco(pos, tam, titulo, fill: luma(252)) = {
  let relleno = fill
  import cetz.draw: *
  let (x, y) = pos
  let (w, h) = tam
  rect((x, y), (x + w, y + h), radius: 0.15, fill: relleno,
    stroke: (paint: luma(140), thickness: 1pt, dash: "dashed"))
  content((x + 0.25, y + h - 0.3), anchor: "west",
    text(size: 14pt, weight: "bold", fill: luma(100), font: mono, titulo))
}

// Registro (struct) con varios campos.
#let registro(id, pos, nombre, campos, w: 4.4, fila: 0.75, dir: none, resaltar: none, fill: c-azul, arriba: false) = {
  let relleno = fill
  import cetz.draw: *
  let (x, y) = pos
  let h = campos.len() * fila
  rect((x, y), (x + w, y + h), name: id, fill: relleno, stroke: 1pt + luma(70), radius: 0.08)
  for (i, (campo, valor)) in campos.enumerate() {
    let yy = y + h - (i + 0.5) * fila
    if resaltar == campo {
      rect((x + 0.08, yy - fila / 2 + 0.06), (x + w - 0.08, yy + fila / 2 - 0.06),
        fill: c-verde, stroke: 2pt + rgb("#27AE60"), radius: 0.05)
    }
    content((x + 0.25, yy), anchor: "west", text(font: mono, size: 15pt, campo + ": " + valor))
  }
  let yn = if arriba { y + h + 0.4 } else { y - 0.4 }
  content((x + w / 2, yn), text(font: mono, size: 16pt, weight: "bold", nombre))
  if dir != none {
    content((x + w / 2, y + h + 0.35), text(size: 13pt, fill: luma(120), dir))
  }
}

#let etiqueta(pos, body, size: 15pt, fill: luma(90), anchor: "center") = {
  let color = fill
  let ancla = anchor
  import cetz.draw: *
  content(pos, anchor: ancla, text(size: size, fill: color, body))
}

// =====================================================================

#page(align(center + horizon, text(size: 50pt, weight: "bold")[Lab 9: Punteros]))

// ---------------------------------------------------------------------
#slide[El problema del Lab 7][
  #dos-col(
    codigo(
      "void sumarPuntosCopia(Estudiante e, double puntos) {
    e.nota += puntos;
}

int main() {
    Estudiante luis = {1034, \"Luis\", 47};
    sumarPuntosCopia(luis, 10);
    // luis.nota sigue en 47
}",
      hl: (2,), size: 12pt,
    ),
    diagrama({
      marco((0, 2.4), (6.6, 3.6), "main")
      registro("luis", (0.8, 3.3), "luis", (("nombre", "\"Luis\""), ("nota", "47")), w: 4.9)
      marco((0, -1.8), (6.6, 3.6), "sumarPuntosCopia")
      registro("e", (0.8, -0.9), "e (copia)", (("nombre", "\"Luis\""), ("nota", "57")), w: 4.9, resaltar: "nota")
    }, s: 120%),
    cols: (1.5fr, 1fr),
  )
  #v(0.6em)
  La función cambia una copia de `luis`, no a `luis`.
]

// ---------------------------------------------------------------------
#slide[Memoria y direcciones][
  #v(0.5em)
  #diagrama({
    celda("a", (0, 0), "edad", "20", dir: "1000")
    celda("b", (2.4, 0), "nota", "85", dir: "1004")
    celda("c", (4.8, 0), "anio", "2026", dir: "1008")
    celda("d", (7.2, 0), "", "...", dir: "1012", fill: c-gris)
    celda("e", (9.6, 0), "", "...", dir: "1016", fill: c-gris)
    etiqueta((-1.4, 1.55), [dirección], size: 14pt)
    etiqueta((-1.4, 0.6), [valor], size: 14pt)
    etiqueta((-1.4, -0.4), [nombre], size: 14pt)
  })
  #v(1em)
  - Cada variable ocupa una casilla; su número es la *dirección*.
  - Un `int` ocupa 4 bytes: 1000, 1004, 1008...
]

// ---------------------------------------------------------------------
#slide[El operador `&`][
  #dos-col(
    codigo("int edad = 20;

std::cout << edad;   // 20
std::cout << &edad;  // 1000", size: 19pt),
    diagrama({
      celda("x", (0, 0), "edad", "20", dir: "1000")
      etiqueta((5.2, 2.5), [`&edad`: dirección], anchor: "west", size: 16pt, fill: black)
      etiqueta((5.2, 0.1), [`edad`: valor], anchor: "west", size: 16pt, fill: black)
      flecha((5.1, 2.5), (1.9, 1.85))
      flecha((5.1, 0.1), (2.5, 0.5))
    }),
  )
  #v(1em)
  `&edad` se lee "la dirección de `edad`".
]

// ---------------------------------------------------------------------
#let paso-puntero(n) = slide[Declarar y usar un puntero][
  #dos-col(
    [
      #codigo("int edad = 20;
int* p = &edad;

*p = 21;", hl: (if n == 1 { 1 } else if n < 4 { 2 } else { 4 },), size: 20pt)
      #v(0.6em)
      #if n == 2 [`p` guarda la dirección de `edad`.]
      #if n == 3 [Se dibuja como una flecha: `p` apunta a `edad`.]
      #if n == 4 [`*p` es lo que hay donde apunta `p`.]
    ],
    diagrama({
      celda("x", (0, 0), "edad", if n == 4 { "21" } else { "20" }, dir: "1000", cambio: n == 4)
      if n >= 2 { celda("p", (6, 0), "p", "1000", dir: "2000", fill: c-naranja) }
      if n >= 3 { flecha("p.west", "x.east") }
    }),
    cols: (1fr, 1.1fr),
  )
]
#paso-puntero(1)
#paso-puntero(2)
#paso-puntero(3)
#paso-puntero(4)

// ---------------------------------------------------------------------
#slide[`&x`, `p` y `*p`][
  #dos-col(
    diagrama({
      celda("x", (0, 0), "edad", "20", dir: "1000")
      celda("p", (5, 0), "p", "1000", dir: "2000", fill: c-naranja)
      flecha("p.west", "x.east")
    }),
    table(
      columns: 3, align: (center, center, left),
      table.header([*Expresión*], [*Valor*], [*Significado*]),
      [`&edad`], [1000], [dirección de `edad`],
      [`p`], [1000], [lo que guarda `p`],
      [`*p`], [20], [lo que hay donde apunta `p`],
    ),
    cols: (1fr, 1.2fr),
  )
]

// ---------------------------------------------------------------------
#slide[Los dos usos de `*` y `&`][
  #table(
    columns: (auto, 1fr, 1fr), align: horizon,
    table.header([], [*En una declaración*], [*Delante de un nombre*]),
    [`*`], [`int* p = &edad;` \ `p` es un puntero a `int`], [`*p = 21;` \ lo que hay donde apunta `p`],
    [`&`], [`int& r = edad;` \ `r` es una referencia], [`&edad` \ la dirección de `edad`],
  )
]

// ---------------------------------------------------------------------
#slide[Inicializar siempre][
  #dos-col(
    [
      #codigo("int* r;    // sin dirección
*r = 5;    // error", size: 17pt)
      #diagrama({
        celda("r", (0, 0), "r", "???", fill: c-naranja)
        flecha("r.east", (4.2, 0.6))
        etiqueta((5.3, 0.6), text(size: 30pt, fill: c-rojo)[?])
      })
    ],
    [
      #codigo("int* q = nullptr;

if (q != nullptr) {
    std::cout << *q;
}", size: 17pt)
      #diagrama({
        celda("q", (0, 0), "q", "nullptr", fill: c-naranja, w: 3)
        etiqueta((4.4, 0.6), text(size: 24pt, fill: luma(120))[∅])
      })
    ],
  )
  #v(0.4em)
  `nullptr`: no apunta a nada. Se verifica antes de usar `*p` o `->`.
]

// ---------------------------------------------------------------------
#slide[Ejercicio: ¿qué imprime?][
  #dos-col(
    codigo("int x = 4;
int y = 12;
int* p = &x;
*p = *p + 3;
p = &y;
*p = *p + x;
std::cout << x << \" \" << y << \" \" << *p;", size: 15pt),
    diagrama({
      celda("x", (0, 0), "x", "4", dir: "1000")
      celda("y", (2.4, 0), "y", "12", dir: "1004")
      celda("p", (6.4, 0), "p", "?", dir: "2000", fill: c-naranja)
    }),
  )
]

#slide[Ejercicio: solución][
  #dos-col(
    codigo("int x = 4;
int y = 12;
int* p = &x;
*p = *p + 3;     // x = 7
p = &y;          // p apunta a y
*p = *p + x;     // y = 19
std::cout << x << \" \" << y << \" \" << *p;", size: 15pt, hl: (4, 5, 6)),
    [
      #diagrama({
        celda("x", (0, 0), "x", "7", dir: "1000", cambio: true)
        celda("y", (2.4, 0), "y", "19", dir: "1004", cambio: true)
        celda("p", (6.4, 0), "p", "1004", dir: "2000", fill: c-naranja)
        flecha("p.west", "y.east")
      })
      #v(0.8em)
      #align(center)[Salida: `7 19 19`]
    ],
  )
]

// ---------------------------------------------------------------------
#slide[Funciones: paso por valor][
  #dos-col(
    codigo("void intercambiarCopias(int a, int b) {
    int aux = a;
    a = b;
    b = aux;
}

int main() {
    int x = 3;
    int y = 8;
    intercambiarCopias(x, y);
    // x = 3, y = 8
}", size: 16pt, hl: (10,)),
    diagrama({
      marco((0, 2.4), (8, 2.6), "main")
      celda("x", (1.6, 2.9), "x", "3", arriba: true)
      celda("y", (4.8, 2.9), "y", "8", arriba: true)
      marco((0, -1.6), (8, 3.0), "intercambiarCopias")
      celda("a", (1.6, -0.8), "a", "8", cambio: true)
      celda("b", (4.8, -0.8), "b", "3", cambio: true)
    }, s: 120%),
    cols: (1.15fr, 1fr),
  )
]

#let paso-swap(n) = {
  let vx = if n >= 3 { "8" } else { "3" }
  let vy = if n >= 4 { "3" } else { "8" }
  let aux = if n >= 2 { "3" } else { "?" }
  slide[Funciones: paso por puntero][
    #dos-col(
      codigo("void intercambiar(int* a, int* b) {
    int aux = *a;
    *a = *b;
    *b = aux;
}

int main() {
    int x = 3;
    int y = 8;
    intercambiar(&x, &y);
}", size: 16pt, hl: ((10, 2, 3, 4).at(n - 1),)),
      diagrama({
        marco((0, 2.4), (8.6, 3.6), "main")
        celda("x", (1, 2.9), "x", vx, dir: "1000", cambio: n == 3, arriba: true)
        celda("y", (4.6, 2.9), "y", vy, dir: "1004", cambio: n == 4, arriba: true)
        marco((0, -1.7), (8.6, 3.3), "intercambiar")
        celda("a", (0.6, -0.8), "a", "1000", fill: c-naranja)
        celda("b", (3.2, -0.8), "b", "1004", fill: c-naranja)
        celda("aux", (5.8, -0.8), "aux", aux, cambio: n == 2)
        flecha("a.north", "x.south")
        flecha("b.north", (4.4, 1.2), (5.8, 1.2), "y.south")
      }, s: 120%),
      cols: (1.1fr, 1fr),
    )
  ]
}
#paso-swap(1)
#paso-swap(2)
#paso-swap(3)
#paso-swap(4)

// ---------------------------------------------------------------------
#slide[Parámetro, llamada y uso][
  #table(
    columns: (auto, 1fr), align: horizon,
    [Parámetro], [`void duplicar(int* p)`],
    [Llamada], [`duplicar(&n);`],
    [Dentro], [`*p = *p * 2;`],
  )
  #v(0.6em)
  Si ya se tiene un puntero, se pasa sin `&`:
  #codigo("void duplicarDos(int* a, int* b) {
    duplicar(a);
    duplicar(b);
}", size: 17pt, hl: (2, 3))
]

// ---------------------------------------------------------------------
#let paso-minmax(n) = slide[Varios resultados][
  #dos-col(
    codigo("void minimoMaximo(int numeros[], int n,
                  int* minimo, int* maximo) {
    *minimo = numeros[0];
    *maximo = numeros[0];
    for (int i = 1; i < n; i++) {
        if (numeros[i] < *minimo) {
            *minimo = numeros[i];
        }
        if (numeros[i] > *maximo) {
            *maximo = numeros[i];
        }
    }
}
// En main, con numeros = {7, 2, 9, 4, 6}:
int menor;
int mayor;
minimoMaximo(numeros, N, &menor, &mayor);", size: 14pt, hl: if n == 1 { (17,) } else { (7, 10) }),
    [
      #diagrama({
        marco((0, 2.4), (9, 2.6), "main")
        celda("men", (1.8, 2.9), "menor", if n == 1 { "?" } else { "2" }, cambio: n == 2, arriba: true)
        celda("may", (5.8, 2.9), "mayor", if n == 1 { "?" } else { "9" }, cambio: n == 2, arriba: true)
        marco((0, -1.6), (9, 3.0), "minimoMaximo")
        celda("mi", (1.8, -0.8), "minimo", "", fill: c-naranja)
        celda("ma", (5.8, -0.8), "maximo", "", fill: c-naranja)
        flecha("mi.north", "men.south")
        flecha("ma.north", "may.south")
      }, s: 120%)
      #v(0.6em)
      `return` devuelve un solo valor; los punteros indican dónde guardar cada resultado.
    ],
    cols: (1.15fr, 1fr),
  )
]
#paso-minmax(1)
#paso-minmax(2)

// ---------------------------------------------------------------------
#slide[Punteros a structs][
  #dos-col(
    [
      #codigo("Estudiante luis = {1034, \"Luis\", 47};
Estudiante* p = &luis;

p->nota = 90;   // igual a (*p).nota", size: 15pt, hl: (4,))
      #v(0.4em)
      #table(
        columns: 2, align: horizon,
        [variable], [`luis.nota`],
        [puntero], [`p->nota`],
      )
    ],
    diagrama({
      registro("luis", (0, 0), "luis", (("carnet", "1034"), ("nombre", "\"Luis\""), ("nota", "90")), w: 4.6, dir: "3000", resaltar: "nota")
      celda("p", (7, 0.5), "p", "3000", dir: "3100", fill: c-naranja)
      flecha("p.west", (4.6, 1.1))
    }),
    cols: (1.2fr, 1fr),
  )
]

// ---------------------------------------------------------------------
#let paso-struct(n) = slide[Modificar un struct en una función][
  #dos-col(
    codigo("void sumarPuntos(Estudiante* e, double puntos) {
    e->nota += puntos;
}

int main() {
    Estudiante luis = {1034, \"Luis\", 47};
    sumarPuntos(&luis, 10);
    // luis.nota vale 57
}", size: 15pt, hl: if n == 1 { (7,) } else { (2,) }),
    diagrama({
      marco((0, 2.5), (6.8, 3.5), "main")
      registro("luis", (1.2, 3.0), "luis", (("nombre", "\"Luis\""), ("nota", if n == 1 { "47" } else { "57" })), w: 4.9, resaltar: if n == 2 { "nota" }, arriba: true)
      marco((0, -1.4), (6.8, 3.2), "sumarPuntos")
      celda("e", (1, -0.6), "e", "&luis", fill: c-naranja)
      celda("pts", (4.4, -0.6), "puntos", "10")
      flecha("e.north", (2.2, 3.0))
    }, s: 120%),
    cols: (1.25fr, 1fr),
  )
]
#paso-struct(1)
#paso-struct(2)

// ---------------------------------------------------------------------
#let paso-buscar(n) = slide[Devolver un puntero][
  #dos-col(
    [
      #codigo("Estudiante* buscarCarnet(Estudiante est[],
                         int n, int carnet) {
    for (int i = 0; i < n; i++) {
        if (est[i].carnet == carnet) {
            return &est[i];
        }
    }
    return nullptr;
}", size: 13pt, hl: if n == 1 { (5,) } else { (8,) })
      #codigo(if n == 1 { "Estudiante* encontrado =
    buscarCarnet(estudiantes, N, 1034);" } else { "Estudiante* encontrado =
    buscarCarnet(estudiantes, N, 9999);" }, size: 13pt)
    ],
    diagrama({
      let datos = (("1021", "\"Ana\""), ("1034", "\"Luis\""), ("1047", "\"Maria\""))
      for (i, (c, nom)) in datos.enumerate() {
        registro("r" + str(i), (i * 5.3, 3), "est[" + str(i) + "]",
          (("carnet", c), ("nombre", nom)), w: 5, arriba: true,
          fill: if n == 1 and i == 1 { c-verde } else { c-azul })
      }
      if n == 1 {
        celda("enc", (6.1, -0.6), "encontrado", "&est[1]", fill: c-naranja, w: 3.4)
        flecha("enc.north", "r1.south")
      } else {
        celda("enc", (6.1, -0.6), "encontrado", "nullptr", fill: c-naranja, w: 3.4)
        etiqueta((10.4, 0), text(size: 24pt, fill: luma(120))[∅])
      }
    }, s: 100%),
    cols: (1fr, 1fr),
  )
]
#paso-buscar(1)
#paso-buscar(2)

#slide[Verificar `nullptr` antes de `->`][
  #codigo("Estudiante* encontrado = buscarCarnet(estudiantes, N, carnet);

if (encontrado != nullptr) {
    encontrado->nota += 1;
    std::cout << encontrado->nombre;
} else {
    std::cout << \"Carnet no encontrado\";
}", size: 17pt, hl: (3,))
]


// ---------------------------------------------------------------------
#slide[Ejercicios][
  #set text(size: 22pt)
  #table(
    columns: (auto, 1fr, 1fr), align: horizon,
    table.header([*Archivo*], [*Completar*], [*Conceptos*]),
    [`01-ordenar-tres.cpp`], [`intercambiar`, `ordenarTres`], [`*p`, punteros como parámetros],
    [`02-cuenta.cpp`], [`depositar`, `retirar`], [puntero a struct, `->`],
    [`03-biblioteca.cpp`], [`buscarLibro`, `prestarLibro`], [devolver puntero, `nullptr`],
    [`04-estadisticas.cpp` (opcional)], [`estadisticas`], [varios resultados],
  )
]

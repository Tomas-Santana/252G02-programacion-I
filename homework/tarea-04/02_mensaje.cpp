/*
Ejercicio 2: Censurar una letra
Nombre: TU NOMBRE AQUI

Se lee una letra y, en la línea siguiente, una frase. La frase no empieza
ni termina con espacio, sus palabras están separadas por un solo espacio y
no tiene tildes.

Etiquetas obligatorias, en este orden:
    Largo        cantidad de caracteres de la frase (los espacios cuentan)
    Palabras     cantidad de palabras
    Apariciones  cuántas veces aparece la letra
    Primera      posición (desde 0) de la primera aparición, o -1
    Censurada    la frase con cada aparición de la letra cambiada por *

Ejemplo. Con la letra  a  y la frase  la casa de mi abuela  deben aparecer:
    Largo: 20
    Palabras: 5
    Apariciones: 5
    Primera: 1
    Censurada: l* c*s* de mi *buel*

Con  z  y  hola mundo : 10, 2, 0, -1, hola mundo.

Cuidado: la letra se lee con cin >> y la frase con getline. Entre los dos
va std::cin.ignore(1000, '\n'); si no, la frase queda vacía.
*/

#include <iostream>
#include <string>

// Devuelve cuántas veces aparece c en s.
int contarLetra(std::string s, char c) {
    // TODO: completa esta función.
    return 0;
}

// Devuelve la posición de la primera aparición de c en s, o -1.
int buscarLetra(std::string s, char c) {
    // TODO: completa esta función.
    return -1;
}

// Devuelve la cantidad de palabras. Pista: ¿cuántos espacios hay entre
// 3 palabras?
int contarPalabras(std::string s) {
    // TODO: completa esta función.
    return 0;
}

// Cambia por '*' cada aparición de c en s. Con el &, cambia el original.
void censurar(std::string& s, char c) {
    // TODO: completa esta función.
}

int main() {
    // Lee la letra (char) con cin >>, luego cin.ignore, luego la frase con
    // std::getline(std::cin, frase).

    // Imprime Largo, Palabras, Apariciones y Primera.

    // Llama a censurar al final (modifica la frase) e imprime Censurada.

    return 0;
}

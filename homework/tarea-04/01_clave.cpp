/*
Ejercicio 1: Contraseña segura
Nombre: TU NOMBRE AQUI

Se lee una contraseña (una palabra, sin espacios ni tildes). Es segura si
cumple todo esto: tiene 8 caracteres o más, al menos una mayúscula, al
menos una minúscula, al menos un dígito y ningún carácter repetido seguido.

Etiquetas obligatorias, en este orden:
    Largo        cantidad de caracteres
    Mayusculas   cuántos caracteres están entre 'A' y 'Z'
    Minusculas   cuántos caracteres están entre 'a' y 'z'
    Digitos      cuántos caracteres están entre '0' y '9'
    Otros        los demás caracteres (! . - _ ...)
    Seguidos     cuántas veces un carácter es igual al anterior
    Segura       si o no

Ejemplo. Con  Uru2026Sol!  deben aparecer: Largo 11, Mayusculas 2,
Minusculas 4, Digitos 4, Otros 1, Seguidos 0, Segura si.
Con  Arroz2026  : 9, 1, 4, 4, 0, 1, no (por la "rr").
Con  aaBB11..x  : Seguidos 4 (aa, BB, 11 y ..).

Cuidado: para comparar con el anterior se usa s[i - 1], así que ese ciclo
empieza en i = 1.
*/

#include <iostream>
#include <string>

// Devuelve cuántos caracteres de s están entre desde y hasta (inclusive).
// Se usa tres veces: con 'A' y 'Z', con 'a' y 'z', y con '0' y '9'.
int contarEnRango(std::string s, char desde, char hasta) {
    // TODO: completa esta función.
    return 0;
}

// Devuelve cuántas posiciones i cumplen s[i] == s[i - 1].
int contarSeguidos(std::string s) {
    // TODO: completa esta función.
    return 0;
}

// Devuelve true si s cumple las cinco condiciones. Usa las dos funciones
// de arriba.
bool esSegura(std::string s) {
    // TODO: completa esta función.
    return false;
}

int main() {
    // Lee la contraseña con std::cin >>.

    // Imprime los siete resultados con sus etiquetas. Otros se calcula
    // restando al largo las otras tres cuentas.

    return 0;
}

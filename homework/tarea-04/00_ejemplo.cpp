/*
Ejercicio 0: Vocales y consonantes (EJEMPLO RESUELTO, no se entrega)

Este ejemplo junta los dos temas de la tarea: recorre un string carácter
por carácter y devuelve DOS resultados desde una función usando punteros.
También sirve para comprobar que el compilador funciona: si el evaluador
muestra "OK" en el ejercicio 0, todo está bien instalado.

Se lee una palabra en minúsculas, sin tildes. Cuenta sus vocales y sus
consonantes.

Etiquetas obligatorias, en este orden: Vocales, Consonantes.

Ejemplo de ejecución:

    ==============================
       VOCALES Y CONSONANTES
    ==============================
    Palabra: programa
    ------------------------------
    Vocales: 3
    Consonantes: 5
*/

#include <iostream>
#include <string>

// Una función solo puede devolver UN valor con return. Para devolver dos,
// recibe la DIRECCIÓN de dos variables de main y escribe en ellas con *.
void contarLetras(std::string s, int* vocales, int* consonantes) {
    *vocales = 0;        // *vocales es la variable de main, no una copia
    *consonantes = 0;

    int n = s.size();    // el tamaño se guarda en un int antes del ciclo
    for (int i = 0; i < n; i++) {
        char c = s[i];   // s[i] es un char: se compara con comillas simples
        if (c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u') {
            *vocales = *vocales + 1;
        } else if (c >= 'a' && c <= 'z') {   // rango: es una letra minúscula
            *consonantes = *consonantes + 1;
        }
    }
}

int main() {
    std::cout << "==============================\n";
    std::cout << "   VOCALES Y CONSONANTES\n";
    std::cout << "==============================\n";

    std::string palabra;
    std::cout << "Palabra: ";
    std::cin >> palabra;

    // Se envían las direcciones (&) para que la función pueda cambiarlas.
    int vocales, consonantes;
    contarLetras(palabra, &vocales, &consonantes);

    std::cout << "------------------------------\n";
    std::cout << "Vocales: " << vocales << "\n";
    std::cout << "Consonantes: " << consonantes << "\n";

    return 0;
}

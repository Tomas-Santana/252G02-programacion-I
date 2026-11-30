/*
Ejercicio 3: Tiempos de carrera
Nombre: TU NOMBRE AQUI

Se leen los tiempos, en segundos, de N corredores. El programa muestra el
mejor y el peor tiempo, y luego cuánto le sacó el ganador a cada uno.

Entrada: N, entre 1 y 100, y luego N enteros entre 1 y 10000.

Etiquetas obligatorias, en este orden:
    Mejor        el tiempo más bajo
    Peor         el tiempo más alto
    Diferencia   una por corredor, en orden: su tiempo menos el mejor
    Cerca        cuántos quedaron a 10 segundos o menos del mejor
                 (el ganador cuenta)

Ejemplo. Con la entrada  5  61 55 70 58 55  deben aparecer:
    Mejor: 55
    Peor: 70
    Diferencia: 6
    Diferencia: 0
    Diferencia: 15
    Diferencia: 3
    Diferencia: 0
    Cerca: 4

Cuidado: extremos recibe direcciones, así que se llama con
extremos(tiempos, n, &mejor, &peor). Dentro, *menor empieza en t[0].
*/

#include <iostream>

const int MAX = 100;   // capacidad máxima del arreglo

// Guarda en *menor el tiempo más bajo y en *mayor el más alto.
void extremos(int* t, int n, int* menor, int* mayor) {
    // TODO: completa esta función.
}

// Cambia cada t[i] por t[i] - mejor. Como int* t es la dirección del
// arreglo de main, el cambio queda en el original (sin &).
void restarMejor(int* t, int n, int mejor) {
    // TODO: completa esta función.
}

// Devuelve cuántos t[i] son menores o iguales que limite.
int contarCerca(int* t, int n, int limite) {
    // TODO: completa esta función.
    return 0;
}

int main() {
    // Declara el arreglo con capacidad MAX, lee N y los N tiempos.

    // Llama a extremos e imprime Mejor y Peor.

    // Llama a restarMejor e imprime cada Diferencia con un for.

    // Llama a contarCerca (después de restarMejor) e imprime Cerca.

    return 0;
}

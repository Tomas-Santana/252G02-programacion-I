/*
Ejercicio 4: Robots del almacén
Nombre: TU NOMBRE AQUI

Un almacén tiene N robots en una cuadrícula. Cada uno tiene un código, una
posición (x, y) y una batería. Se leen M órdenes  codigo direccion pasos :

    N  y sube        S  y baja        E  x sube        O  x baja

Cada paso gasta 1 de batería. Por cada orden se valida en este orden, y un
error no cambia nada:
    el código no existe              Error: robot inexistente
    la dirección no es N, S, E ni O  Error: direccion invalida
    la batería es menor que pasos    Error: bateria insuficiente
Si no hay error, el robot se mueve y se imprime  X: x,  Y: y,  Bateria: b.

Al final se imprime el robot más lejos de la base (0, 0), con  Mas lejano
y  Distancia . La distancia es |x| + |y|. Si hay empate, el primero.

Entrada: N, entre 1 y 20; N robots como  codigo x y bateria ; M, entre 1 y
100; M órdenes. Los pasos están entre 1 y 100.

Ejemplo, con los robots  R1 0 0 10,  R2 3 -2 4,  R3 -1 5 0:
    R1 N 3    X: 0, Y: 3, Bateria: 7
    R2 E 5    Error: bateria insuficiente
    R9 S 1    Error: robot inexistente
    R1 Q 1    Error: direccion invalida
    R2 O 4    X: -1, Y: -2, Bateria: 0
    al final  Mas lejano: R3, Distancia: 6

Cuidado: X, Y y Bateria son etiquetas; en los mensajes de lectura usa otras
palabras. Variable usa punto (r.x); puntero usa flecha (r->x).
*/

#include <iostream>
#include <string>

const int MAX = 20;   // capacidad máxima del arreglo

// Un robot del almacén. No cambies esta definición.
struct Robot {
    std::string codigo;
    int x;
    int y;
    int bateria;
};

// Devuelve un puntero al robot con ese código (&r[i]), o nullptr.
Robot* buscarRobot(Robot r[], int n, std::string codigo) {
    // TODO: completa esta función.
    return nullptr;
}

// Si la batería alcanza, mueve el robot con un switch sobre dir, descuenta
// la batería y devuelve true. Si no alcanza, no cambia nada y devuelve false.
bool mover(Robot* r, char dir, int pasos) {
    // TODO: completa esta función.
    return false;
}

// Devuelve |x| + |y|. Recibe una copia: solo lee.
int distancia(Robot r) {
    // TODO: completa esta función.
    return 0;
}

// Devuelve un puntero al robot más lejano. Empieza con &r[0].
Robot* masLejano(Robot r[], int n) {
    // TODO: completa esta función.
    return &r[0];
}

int main() {
    Robot almacen[MAX];

    // Lee N y los N robots, campo por campo: std::cin >> almacen[i].codigo

    // Lee M. Por cada orden lee codigo, dir (char) y pasos, y:
    //     Robot* rob = buscarRobot(almacen, n, codigo);
    //     valida en orden; si mover(rob, dir, pasos) da true, imprime
    //     rob->x, rob->y y rob->bateria.

    // Llama a masLejano e imprime su código y su distancia.

    return 0;
}

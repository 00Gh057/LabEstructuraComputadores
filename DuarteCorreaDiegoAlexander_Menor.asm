.data
    cantNumComparar: .asciiz "Ingrese la cantidad de numeros enteros a comparar (3-5): " # Texto para solicitar la cantidad total de números a ingresar
    ingresoNumeros: .asciiz "Ingrese un numero: "                                 # Texto que se muestra repetidamente para pedir cada número individual
    numeroMenor: .asciiz "El numero menor es: "                                   # Mensaje que antecede al resultado final
    array: .word 0:5                                                              # Reserva espacio para 5 números en memoria, inicializados en 0
    msgError: .asciiz "Error: Los numeros a comparar deben ser entre 3 y 5.\n"    # Mensaje de error para valores fuera del rango permitido

.text
.globl main   

main: # Pedir la cantidad de números
    li $v0, 4                   # Carga el código 4 en $v0 para preparar el servicio "imprimir string"
    la $a0, cantNumComparar     # Carga la dirección de memoria del mensaje "cantNumComparar" en $a0 (argumento)
    syscall                     # Ejecuta la llamada al sistema: muestra el mensaje en consola

    li $v0, 5                   # Carga el código 5 en $v0 para preparar el servicio "leer entero"
    syscall                     # Ejecuta la llamada: pausa el programa y espera que el usuario ingrese un número
    move $s0, $v0               # Mueve el valor ingresado desde $v0 a $s0 (registro preservado) para almacenarlo

    li $t0, 3                   # Carga el valor 3 en el registro temporal $t0 (límite inferior)
    blt $s0, $t0, error         # Si la cantidad ($s0) es menor que 3 ($t0), salta a 'error'
    li $t0, 5                   # Carga el valor 5 en el registro temporal $t0 (límite superior)
    bgt $s0, $t0, error         # Si la cantidad ($s0) es mayor que 5 ($t0), salta a 'error'

    la $s1, array               # Carga la dirección de inicio del array en $s1 (será nuestro puntero)
    li $t0, 0                   # Inicializa un contador ($t0) en 0 para llevar la cuenta de números ingresados

ingresoCiclo:
    bge $t0, $s0, encontrarMinimo # Si el contador ($t0) es >= cantidad deseada ($s0), termina ingreso y salta
    li $v0, 4                   # Prepara servicio 4 (imprimir string)
    la $a0, ingresoNumeros      # Carga dirección del mensaje "Ingrese un numero: "
    syscall                     # Ejecuta: muestra el mensaje en pantalla

    li $v0, 5                   # Prepara servicio 5 (leer entero)
    syscall                     # Ejecuta: espera que usuario ingrese un número
    sw $v0, 0($s1)              # Almacena el número ingresado ($v0) en la posición actual del array ($s1)

    addi $s1, $s1, 4            # Suma 4 al puntero $s1 para apuntar a la siguiente posición del array
    addi $t0, $t0, 1            # Incrementa el contador de números ingresados en 1
    j ingresoCiclo              # Salta al inicio del ciclo para repetir el proceso

encontrarMinimo:
    la $s1, array               # Reinicia el puntero $s1 al inicio del array (primer elemento)
    lw $s2, 0($s1)              # Carga el primer número del array en $s2 como mínimo inicial
    li $t0, 0                   # Inicializa contador de comparación en 0

ciclo_comparacion:
    addi $t0, $t0, 1            # Incrementa el contador al inicio del ciclo
    bge $t0, $s0, imprimirResultado # Si el contador ($t0) es >= cantidad total ($s0), salta a imprimir
    addi $s1, $s1, 4            # Avanza el puntero $s1 a la siguiente posición del array (4 bytes)
    lw $t1, 0($s1)              # Carga el número actual del array (nueva posición) en $t1
    bge $t1, $s2, noEsMenor     # Si el número actual ($t1) es >= mínimo actual ($s2), salta (no es menor)
    move $s2, $t1               # Si no saltó, este número es menor. Actualiza el mínimo ($s2 = $t1)

noEsMenor:
    j ciclo_comparacion         # Salta al inicio del ciclo para procesar el siguiente número

imprimirResultado:
    # [IMPRIMIR RESULTADO FINAL]
    li $v0, 4                   # Prepara servicio 4 (imprimir string)
    la $a0, numeroMenor         # Carga dirección del mensaje "El numero menor es: "
    syscall                     # Ejecuta: imprime el mensaje en pantalla

    li $v0, 1                   # Prepara servicio 1 (imprimir entero)
    move $a0, $s2               # Mueve el valor mínimo encontrado ($s2) a $a0 para imprimirlo
    syscall                     # Ejecuta: imprime el número menor

    j salir                     # Salta a la salida ordenada del programa

error:
    # [MANEJO DE ERROR]
    li $v0, 4                   # Prepara servicio 4 (imprimir string)
    la $a0, msgError            # Carga dirección del mensaje de error
    syscall                     # Ejecuta: imprime el mensaje de error

salir:
    # [FINALIZACIÓN]
    li $v0, 10                  # Prepara servicio 10 (terminar programa)
    syscall                     # Ejecuta: cierra el programa completamente
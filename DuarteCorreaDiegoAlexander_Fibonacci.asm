.data
    msgCantidad: .asciiz "¿Cúantos números de la serie Fibonacci desea generar? : " # Pregunta al usuario la longitud de la serie
    msgEspacio: .asciiz " "                                       # Espacio en blanco para separar los números al imprimir
    msgSuma: .asciiz "\nLa suma de la serie es: "                 # Muestra el total de la suma
    msgErrorFib: .asciiz "Error: El numero debe ser mayor a 0.\n" # Mensaje si ingresa un número no válido

.text
.globl main

main:
    # Pedir cuántos números de la serie generar
    li $v0, 4                   # Servicio 4: imprimir string
    la $a0, msgCantidad         # Cargamos la dirección del mensaje que pregunta la cantidad
    syscall                     # Ejecutamos: se imprime el mensaje

    li $v0, 5                   # Servicio 5: leer entero
    syscall                     # Ejecutamos: el sistema espera la entrada del usuario
    move $s0, $v0               # Guardamos la cantidad total deseada en un registro seguro $s0
    move $s1, $v0               # Hacemos una copia en $s1 para usar como contador de términos restantes

    # Verificar que el número sea mayor a 0
    blez  $s0, errorFib # Si el número ingresado es menor o igual a cero (blez), salta a mostrar error

    # Inicializar los primeros valores de la serie y la suma
    li $t0, 0                   # Inicializamos F(0) = 0 en el registro $t0
    li $t1, 1                   # Inicializamos F(1) = 1 en el registro $t1
    li $t3, 0                   # Inicializamos el acumulador de la suma ($t3) en 0

    # Imprimir el primer número de la serie (0)
    li $v0, 1                   # Servicio 1: imprimir entero
    move $a0, $t0               # Cargamos el primer término (0) para imprimirlo
    syscall                     # Ejecutamos: se imprime "0"
    add $t3, $t3, $t0           # Sumamos este primer término (0) al acumulador de la suma ($t3)

    # Verificar si solo quería un número
    beq $s0, 1, imprimirSuma    # Si el usuario sólo quería 1 número ($s0 == 1), salta a imprimir la suma y terminar

    # Imprimir un espacio y el segundo número de la serie (1)
    li $v0, 4                   # Servicio 4: imprimir string
    la $a0, msgEspacio          # Cargamos la dirección del string que es un espacio " "
    syscall                     # Ejecutamos: se imprime el espacio

    li $v0, 1                   # Servicio 1: imprimir entero
    move $a0, $t1               # Cargamos el segundo término (1) para imprimirlo
    syscall                     # Ejecutamos: se imprime "1"
    add $t3, $t3, $t1           # Sumamos este segundo término (1) al acumulador de la suma ($t3)
    addi $s1, $s1, -2           # Restamos 2 a nuestro contador de términos restantes ($s1) porque ya imprimimos 2

    # Verificar si solo quería dos números
    beqz $s1, imprimirSuma      # Si el contador de términos restantes es cero, salta a imprimir la suma

ciclo_fibonacci:                # Calcular el siguiente número de la serie
    add $t2, $t0, $t1           # El nuevo término F(n) es la suma de los dos anteriores: $t2 = $t0 + $t1

    # Imprimir un espacio antes del número
    li $v0, 4                   # Servicio 4: imprimir string
    la $a0, msgEspacio          # Cargamos el espacio
    syscall                     # Ejecutamos: se imprime un espacio

    # Imprimir el número calculado
    li $v0, 1                   # Servicio 1: imprimir entero
    move $a0, $t2               # Cargamos el nuevo término de Fibonacci calculado
    syscall                     # Ejecutamos: se imprime el número

    # Actualizar la suma total y los valores anteriores de la serie
    add $t3, $t3, $t2           # Agregamos este nuevo número al acumulador de la suma total
    move $t0, $t1               # Para la siguiente iteración, F(n-2) debe ser el antiguo F(n-1) ($t1)
    move $t1, $t2               # Para la siguiente iteración, F(n-1) debe ser el nuevo término que calculamos ($t2)

    # Disminuir el contador y verificar si debemos continuar
    addi $s1, $s1, -1           # Restamos 1 al contador de términos restantes por imprimir
    bgtz $s1, ciclo_fibonacci   # Si el contador es aún mayor que cero, repetimos el ciclo (branch if greater than zero)

imprimirSuma:                   # Imprimir el mensaje de la suma
    li $v0, 4                   # Servicio 4: imprimir string
    la $a0, msgSuma             # Cargamos el mensaje "La suma de la serie es: "
    syscall                     # Ejecutamos: se imprime el mensaje

    # Imprimir el valor de la suma
    li $v0, 1                   # Servicio 1: imprimir entero
    move $a0, $t3               # Cargamos el valor total de la suma acumulada
    syscall                     # Ejecutamos: se imprime la suma

    j salir                     # Saltamos a la salida ordenada del programa

errorFib:
    li $v0, 4                   # Servicio 4: imprimir string
    la $a0, msgErrorFib         # Cargamos el mensaje de error
    syscall                     # Ejecutamos: se imprime el error

salir:
    li $v0, 10                  # Servicio 10: terminar programa
    syscall                     # Ejecutamos: el programa finaliza
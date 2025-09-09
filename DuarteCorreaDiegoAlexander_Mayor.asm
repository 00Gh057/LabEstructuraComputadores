.data
    cantNumComparar: .asciiz "Ingrese la cantidad de numeros enteros a comparar (3-5): "# Mensaje para pedir la cantidad
    ingresoNumeros: .asciiz "Ingrese un numero: "                                 # Mensaje para pedir cada número
    numeroMayor: .asciiz "El numero mayor es: "                                   # Mensaje para mostrar el resultado
    array: .word 0:5                                                              # Reserva de 5 casilleros para los números,
    msgError: .asciiz "Error: Los números a comparar deben ser entre 3 y 5.\n"    # Mensaje de error si la cantidad no es válida

.text
.globl main                                                                 

main: # Pedir la cantidad de números
    li $v0, 4                   # Prepara el sistema para imprimir un texto (servicio 4)
    la $a0, cantNumComparar     # Carga la dirección del mensaje que pide la cantidad
    syscall                     # Ejecuta: se muestra "Ingrese la cantidad..."

    li $v0, 5                   # Prepara el sistema para leer un entero (servicio 5)
    syscall                     # Ejecuta: el sistema espera que escriba un número y presione Enter
    move $s0, $v0               # Guarda el número ingresado (la cantidad) en $s0 para usarlo después

    # Validación (3 <= n <= 5)
    li $t0, 3                   # Carga el número 3 en un registro temporal para comparar
    blt $s0, $t0, error         # Si la cantidad es menor que 3, salta a la etiqueta 'error'
    li $t0, 5                   # Carga el número 5 en el mismo registro temporal
    bgt $s0, $t0, error         # Si la cantidad es mayor que 5, salta a la etiqueta 'error'

    # Llenar el array con números del usuario
    la $s1, array               # Carga la dirección del primer casillero (array) en $s1
    li $t0, 0                   # Inicializa un contador (i=0) en $t0

loop_input:
    bge $t0, $s0, encontrarMaximo# Si el contador ya es >= a la cantidad, terminamos de pedir números y saltamos a 'encontrarMaximo'
    li $v0, 4                   # Prepara para imprimir texto
    la $a0, ingresoNumeros      # Carga el mensaje "Ingrese un numero: "
    syscall                     # Ejecuta: se muestra el mensaje

    li $v0, 5                   # Prepara para leer un número entero
    syscall                     # Ejecuta: esperamos el número
    sw $v0, 0($s1)              # Guarda el número ingresado en el casillero actual del array

    addi $s1, $s1, 4            # Se mueve el puntero al siguiente casillero (cada número ocupa 4 bytes)
    addi $t0, $t0, 1            # Le suma 1 a nuestro contador (i++)
    j loop_input                # Salta de vuelta al inicio del ciclo para pedir el próximo número

encontrarMaximo:
    la $s1, array               # Se vuelve a apuntar al primer casillero del array
    lw $s2, 0($s1)              # Carga el primer número del array como el máximo provisional
    li $t0, 1                   # Inicializa un nuevo contador para comparar, empezando en el segundo número (índice 1)

cicloComparacion:
    bge $t0, $s0, print_numeroMayor  # Si ya comparamos todos los números, salta a mostrar el resultado
    lw $t1, 0($s1)              # Carga el número actual del array en $t1 para compararlo
    ble $t1, $s2, noEsMayor     # Si el número actual es menor o igual al máximo, saltamos a 'noEsMayor'
    move $s2, $t1               # Si no, este número es mayor. Lo hacemos nuestro nuevo máximo

noEsMayor:
    addi $s1, $s1, 4            # Mueve el puntero al siguiente número en el array
    addi $t0, $t0, 1            # Incrementa el contador de números comparados
    j cicloComparacion          # Repite el ciclo de comparación

print_numeroMayor:
    li $v0, 4                   # Se prepara para imprimir el texto
    la $a0, numeroMayor         # Carga el mensaje "El numero mayor es: "
    syscall                     # Ejecuta: muestra el mensaje

    li $v0, 1                   # Se prepara para imprimir un entero
    move $a0, $s2               # Carga el número máximo que encontró
    syscall                     # Ejecuta: muestra el número mayor

    j exit                      # Saltamos a la salida limpia del programa

error:
    li $v0, 4                   # Se prepara para imprimir texto
    la $a0, msgError            # Carga el mensaje de error
    syscall                     # Ejecuta: muestra el error

exit:
    li $v0, 10                  # Se prepara para terminar el programa (servicio 10)
    syscall                     # Ejecuta: se cierra el programa
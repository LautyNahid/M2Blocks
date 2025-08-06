# Informe de la Resolución del Proyecto
*M2 Blocks - Lógica para Cs. de la Computación - 2025*

**Comisión `[7]`**:
- `[Nahid Lautaro]`
- `[Mammoni Franco]`
---
## Sobre la implementacion de la logica del juego: 
- Efecto del disparo de un bloque: La estrategia que utilizamos para resolver este requierimiento es la siguiente: Primero intentamos insertar el bloque en la columna, si el tope de la columna esta disponible, el bloque se inserta en la columna, caso contrario, si el bloque del tope es igual al bloque a insertar, se realiza la combinacion en el tope, en caso de que sea diferente, el juego no permite insertarlo. Luego se aplica la gravedad en toda la grilla, se busca la posicion en la que cayó el bloque y se realizan las combinaciones a partir del bloque lanzado (solo se realizan combinaciones en el caso de que el bloque lanzado genere una). Finalmente, en caso de que alguina combinacion genere un nuevo bloque maximo, se evalua si hay que eliminar un bloque, y si esto sucede, se eliminan todas las apariciones de dicho bloque en la grilla.

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_1.png" alt="Captura 1" width="320" height="400"/>
  <img src="/docs/images/screenshot_m2blocks_2.png" alt="Captura 2" width="320" height="400"/>
</p>

- Avisos “Combo x N”: Se recorre la lista de efectos recibida luego de la consulta y, por cada bloque que se crea en la misma, se incrementa el contador de combo. El mensaje de "combo x N" se comienza a mostrar a partir de contador >= 2.

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_3.png" alt="Captura del juego M2 Blocks previo al shoot" width="320" height="400"/>
  <img src="/docs/images/screenshot_m2blocks_4.png" alt="Captura del juego M2 Blocks posterior al shoot, donde se ve el combo alcanzado" width="320" height="400"/>
</p>

- Avisos de nuevo bloque máximo logrado: Se guarda registro del bloque maximo actual de la grilla, luego de efectuar todas las combinaciones, la grilla resultante es recorrida buscando su bloque maximo, en caso de que dicho bloque sea mayor al bloque maximo, se actualiza el valor del mismo y se muestra en pantalla el cartel de "Nuevo bloque maximo: X" y, en caso de que sucedan elminaciones, se muestra el cartel de "Se han eliminado los bloques X".

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_5.png" alt="Captura del juego M2 Blocks previo al shoot" width="320" height="400"/>
  <img src="/docs/images/screenshot_m2blocks_6.png" alt="Captura del juego M2 Blocks posterior al shoot, donde se ve el nuevo bloque maximo disponible" width="320" height="400"/>
</p>
  
- Limpieza de bloques retirados: Esta limpieza se realiza en la ultima etapa del efecto de disparo. Con la ultima grilla de la lista de efectos, se busca el bloque de mayor valor, el cual determina que bloque sera eliminado, por ejemplo, el bloque 1024 elimina al bloque 2. Luego, se recorre dicha grilla eliminando las apariciones del bloque a retirar. Finalmente, se aplica la gravedad y se realizan las combinaciones.

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_7.png" alt="Captura del juego M2 Blocks previo al shoot" width="320" height="400"/>
  <img src="/docs/images/screenshot_m2blocks_8.png" alt="Captura del juego M2 Blocks posterior al shoot, donde se muestra el cartel del bloque eliminado, notese ademas que se eliminaron las apariciones del bloque 2 de la grilla" width="320" height="400"/>
</p>

- Booster Hint jugada: Primero se simulan N disparos (siendo N la cantidad de columnas en la grilla), a partir de cada disparo se obtienen N listas de efectos, donde para cada una se buscan: La cantidad de combos que se efectuan y el bloque de mayor valor resultante en la ultima grilla de efectos (esto ultimo sucede en caso de que se realicen combinaciones en la columna). Finalmente se muestran, sobre cada columna, un cartel con dicho bloque y el combo alcanzado.

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_9.png" alt="Captura del juego M2 Blocks previo al shoot, donde se visualizan las pistas sobre las columnas" width="320" height="400"/>
</p>

- Booster Bloque siguiente: En la consulta principal del disparo se pregunta por un nuevo randomBlock, el mismo es almacenado y mostrado en pantalla. Finalmente, cuando se realiza un nuevo disparo, dicho bloque se convierte en el proximo bloque a ser disparado. 

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_10.png" alt="Captura del juego M2 Blocks previo al shoot, donde se visualiza la pista del bloque proximo (32) al actual" width="320" height="400"/>
</p>

## Aspectos destacados de la implementación en React:
A través del componente principal Game, se gestionaron los estados de los componentes del juego, sus estilos mediente el uso de css y la comunicación con la logica implementada en Prolog. Algunos aspectos a destacar son:

- Se implementaron animaciones de movimiento para los carteles.
- Se realiza un correcto manejo de las interacciones del usuario con los botones del juego.
- Los efectos y transiciones del juego se vizualizan de forma fluida.
  
Desafios encontrados: 

- En caso de que suceda una combinacion que elimine cierto bloque, y este sea el proximo bloque a disparar, el juego se congelaba y no permitia seguir jugando. La estrategia que utilizamos para solucionar este problema fue evaluar que el proximo bloque a disparar sea valido en la grilla actual, en caso de que no lo fuese, se vuelve a generar un nuevo bloque a disparar. 
- Otro desafio que encotramos a la hora de elaborar el frontend fue la distribucion de los elementos, ya que la posicion de los mismos debia variar segun el tamaño de la ventana del usuario. La solución adoptada para definir los valores de márgenes y rellenos (padding) fue utilizar unidades relativas a la altura de la ventana del navegador, específicamente vh (viewport height). En esta unidad, 1vh equivale al 1% de la altura visible del viewport, mientras que 100vh representa el total de la altura disponible en pantalla, independientemente del contenido del sitio. Esto nos permitió lograr un diseño más responsivo que se adapta a las distintas resoluciones de pantalla.
- Una de las principales dificultades en la logica del juego fueron las combinaciones, ya que en un principio el manejo de las mismas era incorrecto, existian casos en los que una combinacion de dos bloques se superponia a una de cuatro bloques. Nuestra solucion fue implementar un sistema de prioridades para cada combinacion posible, en el cual las combinaciones que implican una mayor cantidad de bloques (maximo cuatro bloques) tienen mayor prioridad a la hora de realizarse que el resto, por ejemplo, la combinacion en forma de ⊥ (implica cuatro bloques) tiene prioridad sobre las combinaciones triples y dobles.
## Observaciones: 
- Cuando se activa la pista de bloque siguiente, el mismo tiene una posicion absoluta con un margen a izquierda fijo. Esta solucion se debe a que no conseguimos alinear dicho bloque con los demas botones. Esto es un problema pues, cuando se disminuye de manera significativa el ancho de la pantalla, el mismo queda superpuesto con los demas elementos del footer.
- Otro problema que presenta el juego es que, cuando la columna esta llena y se combina el bloque del tope, no logramos aumentar el puntaje.
## Otros casos de prueba:
- Caso 1: Grilla llena, se puede insertar un bloque.

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_11.png" alt="Captura del juego M2 Blocks previo al shoot, con la grilla llena" width="320" height="400"/>
  <img src="/docs/images/screenshot_m2blocks_12.png" alt="Captura del juego M2 Blocks posterior al shoot con grilla llena, en el cual se combinan los bloques 4s, luego con el 8 formando un bloque 16" width="320" height="400"/>
</p>

- Caso 2: Grilla llena, no se puede insertar un bloque.

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_13.png" alt="Captura del juego M2 Blocks previo al shoot, la grilla esta llena y no se pueden realizar combinaciones, se muestra el mensaje de Game Over" width="320" height="400"/>
</p>

- Caso 3: Combinacion especifica que imita el comportamiento del juego original. Al disparar el bloque 2 en la columna 3, se combina con el otro bloque 2, formando un 4. Luego con el bloque 4 formando un 8, y finalmente, se forma la combinacion de cuatro bloques en forma de ⊥, resultando en el bloque 64.

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_14.png" width="320" height="400"/>
  <img src="/docs/images/screenshot_m2blocks_15.png" width="320" height="400"/>
</p>

- Caso 4: Combinacion de tres bloques en vertical, esta combinacion solo se da en caso de que se eliminen bloques y por gravedad queden tres bloques iguales alineados verticalmente. En este ejemplo, se elminan los bloques 2, y se combinan los tres bloques 4 en un bloque 16.

<p align="center">
  <img src="/docs/images/screenshot_m2blocks_16.png" width="320" height="400"/>
  <img src="/docs/images/screenshot_m2blocks_17.png" width="320" height="400"/>
</p>

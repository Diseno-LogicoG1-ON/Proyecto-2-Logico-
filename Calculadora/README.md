# Proyecto II: Diseño digital sincrónico en HDL

**Escuela de Ingeniería Electrónica — Instituto Tecnológico de Costa Rica**  
**EL-3307 Diseño Lógico | II Semestre de 2026**  
**Proyecto Corto 2**  
**Integrantes:** Luis Gabriel, Óscar y Nathan  
**Fecha límite según el enunciado:** 22 de octubre de 2026.


## 1. Abreviaturas y definiciones

| Término | Significado |
|---|---|
| **FPGA** | *Field-Programmable Gate Array*: circuito integrado reconfigurable para implementar lógica digital. |
| **HDL** | *Hardware Description Language*: lenguaje de descripción de hardware. |
| **SystemVerilog** | Lenguaje empleado para describir y verificar los módulos digitales del proyecto. |
| **RTL** | *Register-Transfer Level*: descripción de transferencias entre registros y lógica asociada. |
| **FSM** | *Finite-State Machine*: máquina de estados finitos. |
| **BCD** | *Binary-Coded Decimal*: cada cifra decimal se representa mediante cuatro bits. |
| **ROM** | *Read-Only Memory*: memoria de consulta utilizada aquí para convertir binario a BCD. |
| **GPIO** | *General-Purpose Input/Output*: terminal configurable de entrada o salida. |
| **LUT** | *Look-Up Table*: recurso lógico programable de la FPGA. |
| **PnR** | *Place and Route*: colocación y ruteo del diseño en la FPGA. |
| **VCD** | *Value Change Dump*: archivo de transiciones lógicas que puede visualizarse en GTKWave. |
| **Testbench** | Banco de pruebas que genera estímulos y comprueba el comportamiento de un módulo. |
| **Antirrebote (debounce)** | Tratamiento de las transiciones mecánicas de una tecla para evitar múltiples eventos no deseados. |
| **Multiplexación de displays** | Técnica mediante la cual varios dígitos comparten líneas de segmentos y se habilitan secuencialmente. |
| **RCO** | *Ripple Carry Output*: salida de acarreo terminal de un contador integrado. |

## 2. Introducción

El diseño digital sincrónico permite implementar sistemas secuenciales cuyo comportamiento se organiza alrededor de una señal de reloj. Los lenguajes de descripción de hardware y las herramientas de diseño electrónico asistido por computadora facilitan la especificación, simulación, síntesis y posterior implementación de estos sistemas en dispositivos programables.

Este proyecto desarrolla una **calculadora digital** sobre una FPGA **Tang Nano 9K**. El sistema solicitado debe capturar dos números decimales positivos de al menos tres cifras a través de un teclado hexadecimal, realizar su resta mediante operaciones de suma y complemento a la base y desplegar los operandos y el resultado, incluido el signo, en cuatro dígitos de siete segmentos. El reloj de referencia de la FPGA es de **27 MHz**.

El diseño se organiza en tres subsistemas: lectura del teclado mecánico, control y operación aritmética, y visualización multiplexada. Su verificación comprende simulaciones a nivel RTL y, según el enunciado, comprobaciones de temporizado posteriores a síntesis y a colocación y ruteo.

Adicionalmente, el proyecto contempla tres ejercicios con circuitos integrados: contadores sincrónicos en cascada, contadores de cuatro bits en configuraciones sincrónica y asincrónica, y cerrojos SR y D. Estos experimentos permiten relacionar el comportamiento de los dispositivos secuenciales con mediciones realizadas mediante un osciloscopio con capacidad de analizador lógico.

## 3. Objetivos

### 3.1. Objetivo general

Desarrollar y verificar un sistema digital sincrónico descrito en SystemVerilog e implementable en una FPGA, integrando captura de datos, control aritmético y visualización multiplexada.

### 3.2. Objetivos específicos

- Describir e integrar los subsistemas de teclado, control aritmético y visualización.
- Capturar y sincronizar entradas externas, contemplando el rebote de un teclado mecánico.
- Implementar una resta aritmética mediante suma en complemento a la base, sin emplear el operador `-` en el bloque aritmético.
- Convertir datos binarios a BCD con el código basado en ROM proporcionado en el curso.
- Controlar cuatro displays de siete segmentos mediante un sistema de refresco basado en el código obligatorio de referencia.
- Elaborar bancos de pruebas y recopilar evidencias RTL, post-síntesis y post-PnR.
- Construir y evaluar los circuitos de los ejercicios 5.1, 5.2 y 5.3 con instrumentos de laboratorio.
- Coordinar el desarrollo del grupo mediante un repositorio y control de versiones.

## 4. Desarrollo

En esta sección se presentan los requisitos, la organización del equipo y la arquitectura de la calculadora. Se distinguen los módulos ya verificados de aquellos cuyos resultados todavía deben incorporarse.

### 4.1. Requerimientos y alcance

| Requisito | Especificación del enunciado | Estado documentado |
|---|---|---|
| Plataforma | Tang Nano 9K | Seleccionada |
| Lenguaje | SystemVerilog | Utilizado en visualización |
| Reloj del sistema | 27 MHz, reloj único | Implementación integral pendiente de verificar |
| Entrada | Teclado hexadecimal para dos números decimales positivos de al menos tres dígitos | Integración pendiente de documentar |
| Operación | Resta mediante complemento a la base, sin operador `-` | Pendiente de documentar por Óscar |
| Salida | Cuatro displays de siete segmentos, resultado con signo | Subsistema probado en RTL |
| Antirrebote | Bloque proporcionado por el curso, obligatorio | Pendiente de confirmar integración |
| Conversión BCD | Código proporcionado en EDA Playground, obligatorio | Utilizado y probado en RTL |
| Refresco | Diseño proporcionado como referencia en el curso, obligatorio | Adaptado y probado en RTL |
| Verificación | RTL, post-síntesis y post-PnR por subsistema | RTL de visualización realizado; resto pendiente |
| Experimentos | Ejercicios 5.1, 5.2 y 5.3 | Documentación experimental pendiente |

> **Nota sobre el enunciado:** aunque en algunos pasajes del apartado 4 se emplea el término «suma» para describir el subsistema aritmético, la operación requerida explícitamente en el problema y en el apartado 4.2 es la **resta** por complemento a la base.

La evaluación indicada en el documento oficial asigna **75 %** a la sección de diseño y **25 %** a los ejercicios prácticos. Los requisitos de reutilización del bloque antirrebote, el conversor BCD y el diseño de refresco son obligatorios y tienen penalizaciones descritas en el enunciado si se incumplen.

### 4.2. Organización y responsabilidades

#### 4.2.1. Distribución del trabajo

| Integrante | Responsabilidad de la calculadora | Ejercicios prácticos |
|---|---|---|
| **Luis Gabriel** | Lectura del teclado, barrido, sincronización, antirrebote y decodificación de teclas. | Principal responsable del 5.3: cerrojos SR y D. |
| **Óscar** | FSM, registros de operandos, aritmética por complemento e integración general. | Contador asincrónico del 5.2. |
| **Nathan** | Conversor BCD, decodificación, multiplexación, displays y coordinación del flujo de síntesis/PnR. | Contador sincrónico del 5.2. |
| **Equipo** | Integración, distribución de GPIO, pruebas de sistema, documentación y defensa. | Ejercicio 5.1 y revisión de mediciones y respuestas. |

#### 4.2.2. Estructura del repositorio

Estructura de trabajo acordada; los archivos de los demás subsistemas podrán incorporarse o ajustarse durante la integración:

```text
Calculadora/
├── README.md
├── doc/
├── imagenes/
│   ├── diagramas/
│   ├── simulaciones/
│   ├── sintesis/
│   └── montaje/
└── src/
    ├── build/
    │   ├── Makefile
    │   └── bcdtable.txt
    ├── constr/
    │   └── calculadora.cst
    ├── design/
    │   ├── rom_reg.sv
    │   ├── bcd_converter.sv
    │   ├── disp_hex_mux.sv
    │   ├── seven_seg_defs.sv
    │   ├── display_top.sv
    │   └── ... otros módulos del grupo
    └── sim/
        ├── bcd_converter_tb.sv
        ├── disp_hex_mux_tb.sv
        ├── display_top_tb.sv
        └── ... otros bancos de pruebas
```

> **Pendiente:** verificar nombres de todos los archivos antes de publicar la estructura definitiva. Las carpetas de imágenes pueden estar vacías hasta que se incorporen las evidencias.

### 4.3. Descripción general del funcionamiento y ruta de datos

La arquitectura global propuesta se organiza de la siguiente manera:

```text
Teclado hexadecimal
        |
        v
Captura / sincronización / antirrebote (Luis Gabriel)
        |
        v
Control FSM + registros de operandos (Óscar)
        |
        v
Resta mediante suma en complemento a la base (Óscar)
        |
        v
Selección del dato a desplegar y signo (integración)
        |
        v
Conversor ROM binario -> BCD (Nathan)
        |
        v
Preparación de signo, centenas, decenas y unidades (Nathan)
        |
        v
Multiplexor y decodificador de segmentos (Nathan)
        |
        v
Cuatro dígitos de siete segmentos
```

Este esquema representa la **interfaz prevista**, no una afirmación de que el sistema completo ya haya sido integrado o medido físicamente.

<!-- PENDIENTE - GRUPO: agregar el diagrama definitivo de bloques y la ruta de datos; guardar imagen en imagenes/diagramas/. -->

### 4.4. Subsistema de lectura del teclado — Luis Gabriel

**Estado:** pendiente de incorporar evidencias e información técnica del responsable.

**Requisitos del curso:** matriz hexadecimal; tratamiento de rebotes y sincronización de entradas; reconocimiento de teclas; registro de operandos conforme a la interfaz del controlador; reutilización del módulo antirrebote proporcionado.

**Completar en esta sección:**

- Topología real del teclado y resistencias pull-up/pull-down verificadas.
- Algoritmo de barrido, identificación de fila/columna y asignación de teclas de función.
- Diagrama de bloques y puertos (`key_valid`, `key_code` u otros nombres realmente utilizados).
- Política para teclas sostenidas y pulsaciones sucesivas.
- Referencia del código obligatorio de antirrebote empleado.
- Testbench, capturas GTKWave, resultados, incidencias y estado del montaje.

<!-- PENDIENTE - LUIS GABRIEL: insertar descripción del código definitivo y evidencias; no afirmar resultados sin registros. -->

### 4.5. Subsistema de control y aritmética — Óscar

**Estado:** pendiente de incorporar evidencias e información técnica del responsable.

El enunciado establece que la resta debe ejecutarse mediante suma en complemento a la base. Debe existir control sincrónico del ingreso del primer operando, el segundo operando y la presentación del resultado, incluyendo su signo.

**Completar en esta sección:**

- Diagrama de estados de la FSM, estados y condiciones de transición.
- Ruta de datos: registros A/B, almacenamiento, selección del dato a mostrar y resultado.
- Representación numérica y anchura de los operandos y del resultado.
- Procedimiento real de resta por complemento, sin utilizar `-` en el bloque aritmético.
- Manejo de magnitud y signo, incluido el caso del cero.
- Puertos y protocolo de comunicación con teclado y display.
- Pruebas de control, cálculos de referencia y evidencia de integración.

<!-- PENDIENTE - ÓSCAR: diagramas FSM, datapath, código, simulaciones, mediciones y resultados. -->

### 4.6. Subsistema de visualización — Nathan

**Estado:** simulación RTL y síntesis de `display_top` realizadas; integración física, PnR y temporizado pendientes.

El subsistema recibe una **magnitud binaria de 10 bits** (`valor_bin[9:0]`) y una señal independiente de signo (`signo`). Esta interfaz se empleó en las pruebas del módulo y deberá conciliarse con el controlador final. Para representar números decimales de tres cifras, se utiliza una salida **BCD de 12 bits**, separada en centenas, decenas y unidades.

#### 4.6.1. Conversión binaria a BCD

Se utilizó la arquitectura proporcionada en EDA Playground, compuesta por:

- `rom_reg.sv`: ROM de consulta inicializada con `$readmemh`.
- `bcd_converter.sv`: módulo parametrizable que conecta la entrada binaria con la ROM.
- `bcdtable.txt`: tabla ampliada a 1024 posiciones de 12 bits; los valores de 0 a 999 corresponden a sus representaciones BCD. Las posiciones de 1000 a 1023 quedaron reservadas con valor cero en la tabla de trabajo.

La instancia del conversor del subsistema usa `N = 10` y `M = 12`, **sin reemplazar la arquitectura ROM del profesor**. Por ejemplo, 123 decimal se representa en BCD como `0001 0010 0011`.

#### 4.6.2. Preparación de los cuatro símbolos

La visualización se organiza de izquierda a derecha como: **D3 = signo**, **D2 = centenas**, **D1 = decenas** y **D0 = unidades**. Se suprimen los ceros iniciales no significativos y se conserva el cero de unidades cuando el valor es 0.

| Valor representado | `hex3` | `hex2` | `hex1` | `hex0` |
|---|---|---|---|---|
| 123 | F | 1 | 2 | 3 |
| 45 | F | F | 4 | 5 |
| −78 | A | F | 7 | 8 |
| 0 | F | F | F | 0 |
| −999 | A | 9 | 9 | 9 |

En la adaptación del decodificador, el código hexadecimal `A` se utiliza para **signo negativo** y `F` para **posición apagada**.

#### 4.6.3. Refresco y multiplexación

El módulo `disp_hex_mux.sv` conserva el contador y la selección mediante los dos bits más significativos, a partir de la referencia proporcionada por el curso. Su versión adaptada permite configurar el ancho del contador como parámetro. En las simulaciones se utilizó `N = 5` y para la implementación se definió `N = 18`.

A 27 MHz, con `N = 18`, el barrido completo de las cuatro posiciones se repite aproximadamente **103 veces por segundo**. Los códigos originales `an` y `sseg` son activos en bajo; el módulo de integración invierte las señales necesarias para obtener `dig_sel[3:0]` y `seg[6:0]` activos en alto, previstos para displays de cátodo común con transistores NPN de selección.

#### 4.6.4. Hardware de visualización

Se identificó físicamente un display de cuatro dígitos modelo **5643AS-1**, de cátodo común. El montaje previsto utiliza cuatro transistores NPN **2N2222** para seleccionar los cátodos individuales y resistencias limitadoras en las siete líneas compartidas de segmentos.

| Señal | Segmento / posición | Pin del display según el diagrama aportado |
|---|---|---:|
| `seg[6]` | a | 11 |
| `seg[5]` | b | 7 |
| `seg[4]` | c | 4 |
| `seg[3]` | d | 2 |
| `seg[2]` | e | 1 |
| `seg[1]` | f | 10 |
| `seg[0]` | g | 5 |
| `dig_sel[3]` | D3 / dígito izquierdo / signo | 12 |
| `dig_sel[2]` | D2 / centenas | 9 |
| `dig_sel[1]` | D1 / decenas | 8 |
| `dig_sel[0]` | D0 / unidades, dígito derecho | 6 |

**Montaje pendiente:** la tabla relaciona las señales con las terminales identificadas en la imagen del datasheet aportado por el equipo; debe verificarse la orientación del componente y la identificación eléctrica de terminales antes de energizarlo. Se propusieron inicialmente resistencias de **390 Ω por segmento** y **1.2 kΩ por base**; estos valores todavía requieren validación de corriente, tensión y brillo en el circuito real.

<!-- PENDIENTE - NATHAN: insertar foto del display, diagrama eléctrico revisado y foto del montaje verificado. -->

## 5. Simulación funcional del sistema

### 5.1. Resultados RTL confirmados — visualización

Las siguientes pruebas fueron ejecutadas en el entorno de trabajo y registradas mediante salidas de terminal y capturas de GTKWave:

| Módulo o etapa | Casos / verificaciones | Errores | Resultado |
|---|---:|---:|---|
| Decodificador independiente de siete segmentos | 16 | 0 | Pruebas RTL superadas |
| Conversor binario a BCD | 1000 | 0 | Pruebas RTL superadas para entradas 0–999 |
| Multiplexor `disp_hex_mux.sv` | 5 | 0 | Selección y patrones comprobados |
| Integración `display_top.sv` | 192 | 0 | Seis valores de visualización comprobados |

Para la prueba integrada se utilizaron las magnitudes **123, 45, 78, 0, 999 y 999**, con la señal de signo configurada para mostrar `123`, `45`, `−78`, `0`, `−999` y `999`. La simulación integrada concluyó a **2011 ns** de tiempo simulado.

En las formas de onda se verificó que la ROM entregó los valores BCD esperados y que el selector `dig_sel[3:0]` recorrió las posiciones `0001`, `0010`, `0100` y `1000`. Los patrones de segmentos cambiaron conforme al símbolo seleccionado.

<!-- PENDIENTE: copiar las capturas reales del equipo e insertar, por ejemplo:
![Conversión BCD en GTKWave](imagenes/simulaciones/bcd_converter.png)
![Barrido de cuatro dígitos en GTKWave](imagenes/simulaciones/disp_hex_mux.png)
![Integración display_top en GTKWave](imagenes/simulaciones/display_top.png)
-->

### 5.2. Verificaciones pendientes

- **Luis Gabriel:** pruebas del teclado, eventos de tecla, sincronización y antirrebote.
- **Óscar:** pruebas de FSM, almacenamiento de operandos, resta y control del resultado.
- **Equipo:** secuencias completas desde el teclado hasta la visualización.
- **Cada subsistema:** simulación con información de temporizado post-síntesis y post-PnR, según el enunciado.
- **Visualización:** validación de cambio de dato en funcionamiento real, temporizado y montaje físico.

> Las simulaciones RTL satisfactorias no sustituyen las verificaciones temporizadas ni las mediciones físicas.

## 6. Análisis de recursos e implementación en FPGA

### 6.1. Herramientas utilizadas

| Herramienta | Uso |
|---|---|
| Icarus Verilog (`iverilog`, `vvp`) | Compilación y simulación RTL. |
| GTKWave | Visualización de archivos VCD. |
| Yosys | Síntesis para FPGA Gowin. |
| nextpnr-gowin | Colocación y ruteo; aún pendiente de documentar para el sistema final. |
| gowin_pack | Empaquetado del bitstream; pendiente. |
| openFPGALoader | Programación de la Tang Nano 9K; pendiente. |
| Git / GitHub | Control de versiones y documentación compartida. |

### 6.2. Comandos de simulación

Los siguientes comandos se ejecutan desde `src/build`, utilizando el Makefile del equipo y configurando sus variables según el banco de pruebas:

```powershell
make test TESTBENCH=../sim/bcd_converter_tb.sv TOP_TB=bcd_converter_tb
make wv VCD_FILE=bcd_converter_tb.vcd

make test TESTBENCH=../sim/disp_hex_mux_tb.sv TOP_TB=disp_hex_mux_tb
make wv VCD_FILE=disp_hex_mux_tb.vcd

make test TESTBENCH=../sim/display_top_tb.sv TOP_TB=display_top_tb
make wv VCD_FILE=display_top_tb.vcd
```

La disponibilidad de `seven_seg_defs.sv` para el preprocesador se resolvió mediante la ruta de inclusión `-I../design` al compilar desde `src/build`.

### 6.3. Síntesis con Yosys

Se ejecutó `make synth` con **`display_top` como módulo principal**. El registro generado por Yosys reportó:

| Magnitud de síntesis | Resultado |
|---|---:|
| Celdas totales | 748 |
| Flip-flops (`DFFC`) | 18 |
| Celdas ALU | 18 |
| Señales (*wires*) | 691 |
| Bits de señales | 950 |
| Problemas del paso CHECK | 0 |
| Memorias después del mapeo | 0 |

El resultado de **cero memorias después del mapeo** es compatible con una ROM implementada mediante lógica combinacional, pero no demuestra por sí solo equivalencia funcional posterior a síntesis. Esa verificación sigue pendiente.

<!-- PENDIENTE: añadir captura del resumen Yosys en imagenes/sintesis/ y evidencia post-síntesis. -->

### 6.4. Incidencia de lectura de ROM

La primera síntesis falló porque Yosys intentó leer el nombre de archivo predeterminado `dataFile` definido en `rom_reg.sv`. Durante las pruebas RTL, la instancia parametrizada utilizaba `bcdtable.txt` correctamente. Sin editar el HDL proporcionado, se creó una copia de la tabla en el directorio de construcción con el nombre predeterminado:

```powershell
Copy-Item .\bcdtable.txt .\dataFile
make synth
```

Tras esta operación, Yosys completó la síntesis. Esta solución es **una medida de compatibilidad del flujo de construcción**: la tabla utilizada y la especialización de la ROM deberán continuar verificándose en el netlist resultante. También debe mantenerse la copia sincronizada si cambia la tabla original.

### 6.5. Restricciones y montaje

El grupo acordó una propuesta común de distribución de GPIO para teclado, display y reset, con reloj de **27 MHz en el pin 52**. Los pines de segmentos y selección del display se reservaron para Nathan; los demás, para el teclado y el control general. Antes de declarar el `.cst` definitivo, se deben comprobar los nombres de puertos del `top` integrado, la accesibilidad y tensión de cada GPIO, y el resultado de nextpnr.

**Reset de la calculadora:** se utiliza el botón integrado **S1**, conectado al pin FPGA **3**, con `LVCMOS18` y pull-up. La entrada externa `reset` vale 0 al presionar y 1 al soltar; `top_calculadora` la invierte antes del sincronizador de dos etapas. El reset interno sigue siendo activo en alto y los registros lo atienden en el reloj de 27 MHz. El pin 69 deja de utilizarse para reset. No se requiere pulsador externo ni cablear S1 a 3,3 V. Después de cargar el bitstream, presionar y soltar S1 para inicializar la calculadora.

**Pendiente:** archivo `.cst` final validado, resultado PnR, reporte de temporizado, bitstream, pruebas físicas, fotografías y mediciones.

## 7. Ejercicios prácticos

El enunciado requiere el uso de un osciloscopio **Keysight DSO-X2002A** con puntas para analizador lógico de ocho canales digitales. Los apartados experimentales se dejan **pendientes de completar con evidencias**, según el estado confirmado para este README. Esto no presupone que no se haya trabajado previamente en alguno de ellos.

### 7.1. Ejercicio 5.1 — Contadores sincrónicos integrados

**Estado:** pendiente de documentar y verificar con evidencias actuales.  
**Responsabilidad:** trabajo del equipo, de acuerdo con el cronograma.

El ejercicio solicita conectar dos contadores **74LS163** (o alternativa aceptada indicada por el profesor) en cascada, generar su reloj desde la FPGA y comprobar el comportamiento mediante medición, incluyendo la salida RCO.

**Espacio para incorporar:**

- Fotografía y diagrama del montaje según la figura 2 del enunciado.
- Frecuencia de reloj empleada y justificación.
- Capturas del analizador lógico, propagación desde el flanco positivo y medida del retardo.
- Análisis de RCO, entradas T/P (ENT/ENP), conexión en cascada y posibles fallas transitorias de acarreo.
- Respuestas razonadas a los incisos **a–e** del apartado 5.1.

<!-- PENDIENTE - EQUIPO: tablas de medidas, imágenes, respuestas y conclusiones verificadas de 5.1. -->

### 7.2. Ejercicio 5.2 — Contadores construidos con circuitos integrados

**Estado general:** pendiente de desarrollo y medición.  
**Componentes especificados:** flip-flops **74HC74** y sumador **74HC283**.  
**Requisito:** contador de cuatro bits en ambas modalidades y señal lógica de paso por el máximo de cuenta.

#### 7.2.1. Contador asincrónico — Óscar

##### Diseño y funcionamiento

El contador asincrónico de cuatro bits permite representar una secuencia binaria de 16 estados, desde **0000 hasta 1111**. Después del valor máximo, el conteo retorna a **0000**.

En esta configuración, el reloj externo controla únicamente la primera etapa. Las etapas siguientes reciben su señal de reloj de una salida de la etapa anterior. Por ello, los cambios se propagan sucesivamente a través de los flip-flops.

Para implementar el conteo con flip-flops tipo D, cada etapa puede configurarse para alternar su estado conectando su entrada D a su salida complementada. En una configuración ascendente con flip-flops de flanco positivo, el reloj de cada etapa posterior se conecta a la salida complementada de la etapa anterior. Esta conexión permite que el siguiente bit cambie cuando el bit anterior pasa de uno a cero.

##### División de frecuencia

Cada etapa divide entre dos la frecuencia recibida. Por tanto, las frecuencias esperadas son:

| Salida | Frecuencia |
|---|---|
| Q0 | fCLK / 2 |
| Q1 | fCLK / 4 |
| Q2 | fCLK / 8 |
| Q3 | fCLK / 16 |

Si se utiliza un reloj de **1 kHz**, los períodos teóricos son **2 ms, 4 ms, 8 ms y 16 ms**, respectivamente. Estos valores son referencias de cálculo y deben compararse con las mediciones del circuito.

##### Retardos de propagación

Los cambios de las salidas no ocurren simultáneamente. Cada flip-flop introduce un retardo entre el flanco recibido y la actualización de su salida, por lo que el tiempo necesario para estabilizar la cuenta depende de cuántas etapas deban cambiar.

Por ejemplo, durante la transición de **0111 a 1000**, pueden aparecer momentáneamente los estados **0110**, **0100** y **0000**, antes de alcanzarse el valor final. Estos estados transitorios son consecuencia de la propagación entre etapas y no representan cuentas adicionales estables.

Para observar este efecto se requiere ampliar la escala temporal alrededor de una transición. Una vista general permite comprobar la secuencia de conteo, pero puede ocultar los retardos entre bits.

##### Detección del máximo de cuenta

El valor máximo corresponde al estado **1111**. Su condición lógica se expresa como:

**MAX = Q3 · Q2 · Q1 · Q0**

Esta expresión indica que la señal de máximo debe activarse cuando los cuatro bits están en uno. La implementación utilizada para obtener esta señal debe identificarse en el esquema del circuito.

Debido a los retardos del contador y de la lógica de detección, también debe comprobarse si aparecen pulsos transitorios durante los cambios de cuenta.

##### Análisis

El contador asincrónico permite realizar el conteo binario mediante etapas conectadas en cascada. Su principal limitación es la acumulación de retardos de propagación, que produce estados intermedios antes de estabilizar las salidas.

Por esta razón, la comprobación debe incluir tanto la secuencia estable de 0 a 15 como el comportamiento temporal durante las transiciones. También deben verificarse el reinicio y la señal de máximo de cuenta.

### 7.2.2. Contador sincrónico — Nathan

Para el desarrollo de este apartado se diseñó un contador binario sincrónico de cuatro bits, utilizando dos circuitos integrados 74HC74 y un sumador binario 74HC283. El circuito permite generar una secuencia ascendente de 0 a 15, regresando posteriormente a cero para repetir el conteo.


#### 7.2.2.1. Diseño y funcionamiento del circuito

Cada integrado 74HC74 contiene dos flip-flops tipo D, por lo que se utilizaron dos integrados para almacenar los cuatro bits del contador, identificados como **Q3**, **Q2**, **Q1** y **Q0**.

Las salidas de los flip-flops se conectaron a las entradas del sumador 74HC283, configurado para incrementar en una unidad el valor almacenado. Las salidas del sumador se realimentaron hacia las entradas D de los flip-flops, permitiendo actualizar la cuenta en cada flanco positivo del reloj.

El comportamiento del circuito se expresa mediante:

**Q<sub>siguiente</sub> = (Q<sub>actual</sub> + 1) mod 16**


Los cuatro flip-flops se conectaron a una misma señal de reloj de 1 kHz, garantizando que sus estados se actualicen a partir del mismo flanco. Esta característica permite clasificar el circuito como un contador sincrónico.

**Figura 1. Circuito del contador sincrónico de cuatro bits.**

<img width="1047" height="347" alt="image" src="https://github.com/user-attachments/assets/eeeb0d6f-7d73-4536-a27c-3a02324b52b3" />



#### 7.2.2.2. Secuencia de conteo y conexiones

El contador dispone de cuatro bits de salida, por lo que puede representar 2⁴ = 16 estados distintos. La secuencia comienza en **0000**, aumenta una unidad por cada pulso de reloj y alcanza su máximo en **1111**.

| Cuenta decimal | Q3 | Q2 | Q1 | Q0 |
|:---:|:---:|:---:|:---:|:---:|
| 0 | 0 | 0 | 0 | 0 |
| 1 | 0 | 0 | 0 | 1 |
| 2 | 0 | 0 | 1 | 0 |
| 3 | 0 | 0 | 1 | 1 |
| 4 | 0 | 1 | 0 | 0 |
| 5 | 0 | 1 | 0 | 1 |
| 6 | 0 | 1 | 1 | 0 |
| 7 | 0 | 1 | 1 | 1 |
| 8 | 1 | 0 | 0 | 0 |
| 9 | 1 | 0 | 0 | 1 |
| 10 | 1 | 0 | 1 | 0 |
| 11 | 1 | 0 | 1 | 1 |
| 12 | 1 | 1 | 0 | 0 |
| 13 | 1 | 1 | 0 | 1 |
| 14 | 1 | 1 | 1 | 0 |
| 15 | 1 | 1 | 1 | 1 |

Para la implementación se conectaron las cuatro salidas Q a las entradas A del sumador 74HC283. Las entradas B se establecieron en **0001** y el acarreo de entrada en cero, con el objetivo de realizar una suma constante de una unidad.

Las salidas de suma se conectaron a las entradas D de los flip-flops, mientras que las entradas de reloj recibieron una señal común de 1 kHz. De igual forma, se conectaron las entradas de borrado asíncrono a una señal de reinicio. Al colocarla en nivel lógico bajo, las cuatro salidas se establecen en cero; al regresar al nivel alto, se habilita nuevamente el conteo.

#### 7.2.2.3. Señal de detección del máximo de cuenta

Para detectar el máximo valor del contador se utilizó la salida de acarreo C<sub>4</sub> del sumador 74HC283.

Cuando la cuenta alcanza el valor **1111**, equivalente a 15 en decimal, se realiza la siguiente operación:

**1111₂ + 0001₂ = 1 0000₂**


Debido a que el contador almacena únicamente cuatro bits, el siguiente valor corresponde a **0000**. El bit adicional generado por la suma activa la salida de acarreo C<sub>4</sub>, indicando que se ha alcanzado el máximo de cuenta y que el siguiente flanco positivo provocará el retorno a cero.

Esta señal se incorporó al analizador lógico para observar su activación durante la verificación del circuito.

#### 7.2.2.4. Cálculos y mediciones temporales

Para analizar las señales del contador se estableció una frecuencia de reloj de 1 kHz. El procedimiento de medición se planteó tomando como referencia el uso de los canales digitales y cursores temporales del osciloscopio Keysight DSO-X2002A.

El período de la señal de reloj se calcula mediante:

**T<sub>CLK</sub> = 1 / f**
**T<sub>CLK</sub> = 1 / 1000 = 1 ms**

Como el contador posee cuatro bits, cada salida presenta una frecuencia equivalente a la mitad de la frecuencia de la salida anterior.

| Salida | Frecuencia teórica | Período teórico |
|:---:|:---:|:---:|
| Q0 | 500 Hz | 2 ms |
| Q1 | 250 Hz | 4 ms |
| Q2 | 125 Hz | 8 ms |
| Q3 | 62,5 Hz | 16 ms |

Para comprobar el comportamiento del bit más significativo Q<sub>3</sub>, se utilizaron los cursores temporales del analizador lógico virtual de Multisim. Se obtuvieron las siguientes lecturas:

- Cursor T<sub>1</sub> = 33,103 ms.
- Cursor T<sub>2</sub> = 41,103 ms.

La diferencia temporal se determina mediante:

**ΔT = T<sub>2</sub> − T<sub>1</sub>**

**ΔT = 41,103 − 33,103 = 8,000 ms**

Este intervalo representa el tiempo durante el cual Q<sub>3</sub> permanece en nivel lógico alto.

El valor teórico corresponde a ocho períodos de reloj:

**t<sub>alto,Q3</sub> = 8 × T<sub>CLK</sub>**

**t<sub>alto,Q3</sub> = 8 × (1 ms) = 8 ms**

Al comparar el resultado calculado con el obtenido mediante los cursores, se observó una coincidencia de 8 ms.

**Figura 2. Formas de onda y medición temporal del contador sincrónico.**

<!-- Insertar captura del analizador lógico con los cursores T1 y T2 y la medición de 8 ms. -->

#### 7.2.2.5. Análisis del comportamiento sincrónico

Durante la verificación funcional se observó que las salidas del contador cambiaban de estado siguiendo una secuencia binaria ascendente, de acuerdo con los flancos positivos del reloj.

Las señales presentaron períodos progresivamente mayores desde **Q0** hasta **Q3**, comportamiento que coincide con la división de frecuencia característica de los contadores binarios.

La medición del estado alto de **Q3** permitió comprobar la relación entre la frecuencia del reloj y el período de salida, obteniéndose un intervalo de 8 ms que coincide con el cálculo teórico.

Por otra parte, se verificó el funcionamiento de la señal de reinicio, que mantiene las salidas en cero cuando se activa el borrado asíncrono. También se observó la activación de la señal de acarreo **C<sub>4</sub>** cuando el contador alcanzó su valor máximo.

Los resultados obtenidos mediante la simulación respaldan el funcionamiento del contador sincrónico diseñado con los integrados 74HC74 y 74HC283.

<!-- PENDIENTE - NATHAN: incorporar diseño, esquema, mediciones y resultados reales. -->

#### 7.2.3. Comparación de las dos modalidades — Óscar y Nathan

##### a) Diferencias en las salidas observadas del conteo

La principal diferencia entre ambos contadores se encuentra en la forma en que cambian sus salidas. En el contador asíncrono, los flip-flops no cambian de estado al mismo tiempo, como se pudo comprobar anteriormente; ya que cada uno depende de la salida del anterior, provocando pequeños retardos entre los cambios de los bits, lo que puede generar estados intermedios durante la cuenta. Mientras que, en el contador síncrono, todos los flip-flops reciben la misma señal de reloj, por lo que sus salidas cambian prácticamente al mismo tiempo, permitiendo obtener una cuenta más estable y reduciendo la aparición de estados intermedios no deseados.

##### b) Problemas que puede presentar la opción asincrónica.

El principal problema del contador asíncrono es la acumulación de retardos de propagación, debido a que cada flip-flop depende del cambio de estado del anterior. Esto puede provocar que aparezcan valores incorrectos de manera momentánea durante las transiciones de la cuenta. Además, estos retardos pueden generar señales falsas al utilizar compuertas para detectar determinados valores, como el máximo de cuenta. También limitan la velocidad máxima de funcionamiento del contador, por lo que esta configuración puede resultar menos conveniente en circuitos que requieren mayor rapidez y precisión.


### 7.3. Ejercicio 5.3 — Cerrojos SR y D — Luis Gabriel

<img width="288" height="199" alt="image" src="https://github.com/user-attachments/assets/05a3173a-b555-4e3d-bf6e-16495befc315" />

El cerrojo Set-Reset es un circuito capaz de almacenar un bit de manera secuencial. Donde este tiene dos entradas siendo estas S (Set) y R (Reset). El Set es la que define la salida en 1 y el Reset define la salida en 0. La salida es conocida como Q. 

Para la construcción propuesta se necesitan 4 compuertas NAND del dispositivo 74HC00.
<img width="500" height="266" alt="image" src="https://github.com/user-attachments/assets/794b02d9-9bb9-4a3e-9b8c-388aff70e326" />

Tenemos la tabla de verdad de este circuito que nos dice como funciona:
| CLK | S | R | Q |
|---|---|---|---|
| 0 | X | X | Q (Anterior) |
| 1 | 0 | 0 | Q (Anterior) |
| 1 | 0 | 1 | 0 |
| 1 | 1 | 0 | 1 |
| 1 | 1 | 1 | Indeterminado |

Este circuito tiene la característica que puede mantener su estado anterior sin necesidad de que sus entradas cambien a 1. Sí es necesario usar una señal de CLK debido a que si se encuentra esta en 0 las entradas no importan y se queda en su estado anterior. En el proyecto puede servir para formar circuitos de memoria ya que estos sirven para lógicas más complejas. 
Si S y R están en alto se produce una condición prohibida ya que ambas salidas toman el mismo valor mientras que sus entradas están activas, lo que provoca que no se pueda saber el estado final de Q. 

Para la transformación de un SR a un cerrojo D:
Lo que se debería hacer es evitar la combinación prohibida agregando un inversor, haciendo que S y R sean sus complementos. Estos convirtiéndose en la variable D, donde si se desea el Set, D=1 y si se desea el Reset, D = 0. Quedando así la tabla de verdad. 

| CLK | D (Set = 1, Reset = 0) | Q |
|---|---|---|
| 0 | X | Q (Anterior) |
| 1 | 0 | 0 |
| 1 | 1 | 1 | 

Usando una quinta NAND conectando sus entradas a D podemos conseguir hacer la inversión. Por último, se puede ver muy claro como al momento que D cambia se pone modo Set o Reset, lo que verifica que se consiguió cambiar a un cerrojo D.

## 8. Dificultades y problemas durante el trabajo

| Incidencia | Causa observada | Acción y resultado |
|---|---|---|
| `make test` no encontraba el objetivo | Ejecución desde una carpeta sin el Makefile pertinente | Se ejecutaron los comandos desde `src/build`. |
| Error de inclusión de `seven_seg_defs.sv` | Icarus Verilog no encontraba el archivo de macros | Se añadió la ruta de inclusión `-I../design` al comando de compilación; prueba del multiplexor completada. |
| GTKWave no encontraba el VCD esperado | `VCD_FILE` aún apuntaba a otro banco de pruebas | Se seleccionó el archivo correcto con `make wv VCD_FILE=...`. |
| Primer `make synth` falló | Yosys no podía abrir el nombre predeterminado `dataFile` para `$readmemh` | Se creó copia de `bcdtable.txt` como `dataFile`; síntesis completada. |
| Advertencias de Icarus | Avisos sobre `always_*` y `$readmemh` | Las simulaciones RTL concluyeron sin errores en los casos comprobados; no se ha demostrado por ello equivalencia post-síntesis. |

<!-- PENDIENTE - GRUPO: registrar otras incidencias del teclado, FSM, integración, PnR y experimentos cuando existan evidencias. -->

## 9. Conclusiones

### 9.1. Conclusiones parciales sustentadas por las pruebas disponibles

El subsistema de visualización presentó el comportamiento esperado en las pruebas funcionales RTL realizadas. El conversor basado en ROM superó los **1000 casos** para valores de 0 a 999, mientras que las pruebas del multiplexor y de la integración permitieron comprobar la selección de dígitos, los espacios en blanco y la representación del signo negativo.

La síntesis de `display_top` se completó mediante Yosys con **748 celdas** y **cero problemas reportados por CHECK**. El proceso también permitió detectar una incidencia asociada a la lectura de la tabla de inicialización de la ROM, solucionada en el entorno de construcción sin reemplazar los módulos originales proporcionados por el profesor.

Estos resultados respaldan el avance del **subsistema de visualización**, pero **no permiten concluir todavía que la calculadora completa cumple los requisitos del proyecto**. La integración con el teclado y la operación aritmética, las verificaciones temporizadas, el PnR y las pruebas de hardware permanecen pendientes de documentación.

### 9.2. Conclusiones finales del equipo

<!-- PENDIENTE - EQUIPO:
Incorporar conclusiones sobre captura de teclado, FSM, resta, integración total,
resultados post-síntesis y post-PnR, montaje físico y ejercicios 5.1–5.3.
Cada conclusión debe derivarse de pruebas, medidas u observaciones concretas.
-->

## 10. Referencias

### 10.1. Bibliografía y recursos indicados en el enunciado

1. Chacón-Rodríguez, A., y Chinchilla Quesada, J. (2026). *Proyecto corto 2: Diseño digital sincrónico en HDL*. EL-3307 Diseño Lógico, Escuela de Ingeniería Electrónica, Instituto Tecnológico de Costa Rica. [Documento del curso].
2. Chu, P. P. (2018). *FPGA Prototyping by SystemVerilog Examples: Xilinx MicroBlaze MCS SoC Edition*. Wiley.
3. House, A. (2009). *Hex Keypad Explanation*. https://www-ug.eecg.toronto.edu/msl/nios_devices/datasheets/hex_expl.pdf
4. Medina, D. (2024). *Video tutorial para principiantes: flujo abierto para Tang Nano 9K*. https://www.youtube.com/watch?v=AKO-SaOM7BA
5. Medina, D. (2024). *Wiki tutorial sobre el uso de la Tang Nano 9K y el flujo abierto de herramientas*. https://github.com/DJosueMM/open_source_fpga_environment/wiki
6. Dally, W. J., y Harting, R. C. (2012). *Digital Design: A Systems Approach*. Cambridge University Press.

### 10.2. Material técnico utilizado por el grupo

- Ejemplos `rom_reg.sv`, `bcd_converter.sv`, `disp_hex_mux.sv` y `seven_seg_defs.sv`, proporcionados como material de referencia del curso a través de EDA Playground. **Pendiente:** añadir URL o identificación concreta de los ejemplos.
- Hoja de datos del display **5643AS-1** consultada por el equipo. **Pendiente:** incorporar fabricante, URL del documento y revisión utilizados para confirmar el pinout.
- Documentación de la **Tang Nano 9K** y de la familia FPGA Gowin. **Pendiente:** anotar las versiones de documentos empleadas para validar el archivo CST y las corrientes de GPIO.
- Manual del **Keysight DSO-X2002A** compartido en TEC Digital. **Pendiente:** citar la edición utilizada y asociar las mediciones reales.

---

**Estado:** borrador de trabajo; completar apartados y evidencias pendientes antes de entregar.  
**Nota editorial:** actualizar los estados de avance y sustituir los comentarios `PENDIENTE` por evidencias verificadas antes de la entrega del proyecto.

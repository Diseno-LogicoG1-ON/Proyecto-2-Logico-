# Ejecucion conjunta de los testbenches

Desde `Calculadora/src/build`, con OSS CAD Suite activado:

```sh
make test
make wv
```

`top_tb` incluye 13 bancos activos del equipo. Cada banco tiene el parametro
`FINALIZAR`: en 0 informa `pruebas_terminadas` sin terminar el simulador; por
defecto es 1 para conservar la ejecucion independiente. El top espera a todos,
emite `PASS GLOBAL` y cierra la simulacion. Cualquier comprobacion fallida usa
`$fatal`; existe un timeout global de 1 ms simulado. Se genera un unico `top_tb.vcd`.

| Bit en terminadas | Banco |
|---|---|
| 0 | tb_DeBounce |
| 1 | tb_barrido_teclado |
| 2 | tb_generador_pulsos |
| 3 | bcd_converter_tb |
| 4 | disp_hex_mux_tb |
| 5 | display_top_tb |
| 6 | tb_registros_operandos |
| 7 | tb_restador |
| 8 | tb_control_fsm |
| 9 | tb_selector_visualizacion |
| 10 | tb_sincronizador_reset |
| 11 | tb_pulso_tecla |
| 12 | tb_nucleo_oscar |

Ejemplo de ejecucion independiente:

```sh
make test TESTBENCH=../sim/tb_restador.sv TOP_TB=tb_restador
```

No compilar simultaneamente el top y los archivos que ya incluye como fuentes
separadas. Los ejemplos antiguos `ordisp_hex_mux_tb.sv` y `tb_orbcd_converter.sv`
se conservan como referencias, fuera del top: ambos declaran `testbench` y existen
bancos actuales para esos mismos bloques. `invsseg.sv` es un auxiliar, no un banco.

Se conservan los casos originales del equipo, incluidos los 1000 valores del BCD.
Los casos de Oscar siguen siendo dirigidos. Este top ejecuta pruebas de bloques
en paralelo; no sustituye un banco del circuito completo `top_calculadora` ni
verifica el montaje fisico, post-sintesis o post-PnR. El decodificador del teclado
todavia no tiene un banco propio en esta coleccion.

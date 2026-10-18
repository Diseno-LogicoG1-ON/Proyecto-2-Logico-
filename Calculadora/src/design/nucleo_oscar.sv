module nucleo_oscar #(
    parameter logic [3:0] TECLA_CONFIRMAR = 4'hA,
    parameter logic [3:0] TECLA_CALCULAR  = 4'hB,
    parameter logic [3:0] TECLA_LIMPIAR   = 4'hC
) (
    input logic clk,
    input logic rst,

    // Eventos del teclado, ya sincronizados y sin rebote.
    input logic       tecla_valida,
    input logic [3:0] tecla,

    // Datos para el bloque de visualizacion de Nathan.
    output logic [9:0] valor_mostrar,
    output logic       signo_mostrar,
    output logic       mostrando_resultado,

    // Señales de observacion para simulacion e integracion.
    output logic [9:0] operando_a,
    output logic [9:0] operando_b,
    output logic [1:0] cantidad_a,
    output logic [1:0] cantidad_b,
    output logic [2:0] estado_debug
);

    logic guardar_digito;
    logic seleccionar_b;
    logic limpiar;
    logic solicitar_resta;

    logic salida_valida;
    logic negativo;
    logic [9:0] magnitud;
    logic signed [10:0] resultado;

    logic [1:0] seleccion_display;
    logic rst_aritmetica;

    // Limpiar tambien cancela una resta pendiente.
    assign rst_aritmetica = rst | limpiar;

    // 1. Control de la calculadora.
    control_fsm #(
        .TECLA_CONFIRMAR (TECLA_CONFIRMAR),
        .TECLA_CALCULAR  (TECLA_CALCULAR),
        .TECLA_LIMPIAR   (TECLA_LIMPIAR)
    ) u_control (
        .clk               (clk),
        .rst               (rst),
        .tecla_valida      (tecla_valida),
        .tecla             (tecla),

        .cantidad_a        (cantidad_a),
        .cantidad_b        (cantidad_b),
        .resultado_valido  (salida_valida),

        .guardar_digito    (guardar_digito),
        .seleccionar_b     (seleccionar_b),
        .limpiar           (limpiar),
        .solicitar_resta   (solicitar_resta),
        .seleccion_display (seleccion_display),
        .estado_debug      (estado_debug)
    );

    // 2. Almacenamiento de los operandos.
    registros_operandos u_operandos (
        .clk             (clk),
        .rst             (rst),
        .limpiar         (limpiar),
        .guardar_digito  (guardar_digito),
        .seleccionar_b   (seleccionar_b),
        .digito          (tecla),

        .operando_a      (operando_a),
        .operando_b      (operando_b),
        .cantidad_a      (cantidad_a),
        .cantidad_b      (cantidad_b)
    );

    // 3. Operacion aritmetica.
    restador u_restador (
        .clk             (clk),
        .rst             (rst_aritmetica),
        .entrada_valida  (solicitar_resta),
        .operando_a      (operando_a),
        .operando_b      (operando_b),

        .salida_valida   (salida_valida),
        .resultado       (resultado),
        .negativo        (negativo),
        .magnitud        (magnitud)
    );

    // 4. Seleccion del numero que debe mostrarse.
    selector_visualizacion u_selector (
        .clk                  (clk),
        .rst                  (rst),
        .limpiar              (limpiar),
        .seleccion            (seleccion_display),

        .operando_a           (operando_a),
        .operando_b           (operando_b),
        .magnitud_resultado   (magnitud),
        .negativo_resultado   (negativo),

        .valor_mostrar        (valor_mostrar),
        .signo_mostrar        (signo_mostrar),
        .mostrando_resultado  (mostrando_resultado)
    );

endmodule
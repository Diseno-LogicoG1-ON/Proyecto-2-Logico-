
module top_calculadora (
    input  logic       clk,
    input  logic       reset, // S1: 0 al presionar, 1 al soltar (pin 3).
    input  logic [3:0] columna,

    output logic [3:0] fila,
    output logic [3:0] dig_sel,
    output logic [6:0] seg
);

    // ==========================================
    // SENALES INTERNAS
    // ==========================================

    logic reset_sincronizado;
    logic pulso_barrido;

    logic tecla_presionada;
    logic [1:0] fila_detectada;
    logic [1:0] columna_detectada;

    logic [3:0] codigo_decodificado;
    logic codigo_valido;

    logic tecla_filtrada;
    logic tecla_valida;
    logic [3:0] tecla;

    logic [9:0] valor_mostrar;
    logic signo_mostrar;
    logic mostrando_resultado;

    logic [9:0] operando_a;
    logic [9:0] operando_b;
    logic [1:0] cantidad_a;
    logic [1:0] cantidad_b;
    logic [2:0] estado_debug;

    // ==========================================
    // 1. SINCRONIZADOR DE RESET
    // ==========================================

    sincronizador_reset u_reset (
        .clk(clk),
        .reset_externo(~reset), // Convertir S1 a reset interno activo en alto.
        .reset_sincronizado(reset_sincronizado)
    );

    // ==========================================
    // 2. GENERADOR DE PULSOS
    // ==========================================

    generador_pulsos #(
        .CLK_HZ(27_000_000),
        .BARRIDO_HZ(1_000)
    ) u_pulsos (
        .clk(clk),
        .rst(reset_sincronizado),
        .pulso_barrido(pulso_barrido)
    );

    // ==========================================
    // 3. BARRIDO DEL TECLADO
    // ==========================================

    barrido_teclado u_barrido (
        .clk(clk),
        .rst_n(~reset_sincronizado),
        .pulso_barrido(pulso_barrido),
        .columnas_entrada(columna),

        .filas_activas(fila),
        .tecla_presionada(tecla_presionada),
        .fila_detectada(fila_detectada),
        .columna_detectada(columna_detectada)
    );

    // ==========================================
    // 4. DECODIFICADOR DEL TECLADO
    // ==========================================

    decodificador_teclado u_decodificador (
        .tecla_presionada(tecla_presionada),
        .fila_detectada(fila_detectada),
        .columna_detectada(columna_detectada),

        .tecla(codigo_decodificado),
        .codigo_valido(codigo_valido)
    );

    // ==========================================
    // 5. ELIMINADOR DE REBOTE
    // ==========================================

    DeBounce u_antirrebote (
        .clk(clk),
        .n_reset(~reset_sincronizado),
        .button_in(codigo_valido),
        .DB_out(tecla_filtrada)
    );

    // ==========================================
    // 6. PULSO POR TECLA
    // ==========================================

    pulso_tecla u_evento_tecla (
        .clk(clk),
        .rst(reset_sincronizado),

        .tecla_filtrada(tecla_filtrada),
        .codigo_tecla(codigo_decodificado),

        .tecla_valida(tecla_valida),
        .tecla(tecla)
    );

    // ==========================================
    // 7. NUCLEO DE LA CALCULADORA
    // ==========================================

    nucleo_oscar u_nucleo (
        .clk(clk),
        .rst(reset_sincronizado),

        .tecla_valida(tecla_valida),
        .tecla(tecla),

        .valor_mostrar(valor_mostrar),
        .signo_mostrar(signo_mostrar),
        .mostrando_resultado(mostrando_resultado),

        .operando_a(operando_a),
        .operando_b(operando_b),
        .cantidad_a(cantidad_a),
        .cantidad_b(cantidad_b),
        .estado_debug(estado_debug)
    );

    // ==========================================
    // 8. VISUALIZACION EN 7 SEGMENTOS
    // ==========================================

    display_top u_display (
        .clk(clk),
        .reset(reset_sincronizado),

        .valor_bin(valor_mostrar),
        .signo(signo_mostrar),

        .dig_sel(dig_sel),
        .seg(seg)
    );

endmodule

`timescale 1ns/1ps

module tb_registros_operandos #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);

    logic clk = 1'b0;
    logic rst;
    logic limpiar;
    logic guardar_digito;
    logic seleccionar_b;
    logic [3:0] digito;

    logic [9:0] operando_a;
    logic [9:0] operando_b;
    logic [1:0] cantidad_a;
    logic [1:0] cantidad_b;

    // Reloj de aproximadamente 27 MHz.
    always #18.5185 clk = ~clk;

    registros_operandos dut (
        .clk            (clk),
        .rst            (rst),
        .limpiar        (limpiar),
        .guardar_digito (guardar_digito),
        .seleccionar_b  (seleccionar_b),
        .digito         (digito),
        .operando_a     (operando_a),
        .operando_b     (operando_b),
        .cantidad_a     (cantidad_a),
        .cantidad_b     (cantidad_b)
    );

    // Presenta un digito durante un flanco ascendente.
    task automatic ingresar (
        input logic       destino_b,
        input logic [3:0] valor
    );
        @(negedge clk);
        seleccionar_b  = destino_b;
        digito         = valor;
        guardar_digito = 1'b1;

        @(negedge clk);
        guardar_digito = 1'b0;
    endtask

    // Comprueba operandos y cantidades de cifras.
    task automatic comprobar (
        input string      nombre,
        input logic [9:0] a_esperado,
        input logic [9:0] b_esperado,
        input logic [1:0] ca_esperada,
        input logic [1:0] cb_esperada
    );
        $display("[registros_operandos] %s | esperado: A=%0d B=%0d cifras_A=%0d cifras_B=%0d | obtenido: A=%0d B=%0d cifras_A=%0d cifras_B=%0d",
                 nombre, a_esperado, b_esperado, ca_esperada, cb_esperada,
                 operando_a, operando_b, cantidad_a, cantidad_b);
        if (operando_a !== a_esperado ||
            operando_b !== b_esperado ||
            cantidad_a !== ca_esperada ||
            cantidad_b !== cb_esperada) begin

            $display(
                "Esperado: A=%0d B=%0d cifras_A=%0d cifras_B=%0d",
                a_esperado, b_esperado,
                ca_esperada, cb_esperada
            );

            $fatal(
                1,
                "FALLO %s: A=%0d B=%0d cifras_A=%0d cifras_B=%0d",
                nombre, operando_a, operando_b,
                cantidad_a, cantidad_b
            );

        end else begin
            $display("PASS: %s", nombre);
        end
    endtask

    initial begin
        if (FINALIZAR) begin
    $dumpfile("registros_operandos.vcd");
            $dumpvars(0, tb_registros_operandos);
        end

        rst            = 1'b1;
        limpiar        = 1'b0;
        guardar_digito = 1'b0;
        seleccionar_b  = 1'b0;
        digito         = 4'd0;

        // Caso 1: reset.
        @(posedge clk);
        #1;
        comprobar("1. Reset", 10'd0, 10'd0, 2'd0, 2'd0);

        @(negedge clk);
        rst = 1'b0;

        // Caso 2: ingresar 123 en A.
        ingresar(1'b0, 4'd1);
        ingresar(1'b0, 4'd2);
        ingresar(1'b0, 4'd3);

        comprobar("2. Guardar A", 10'd123, 10'd0, 2'd3, 2'd0);

        // Caso 3: ingresar 045 en B sin modificar A.
        ingresar(1'b1, 4'd0);
        ingresar(1'b1, 4'd4);
        ingresar(1'b1, 4'd5);

        comprobar("3. Guardar B", 10'd123, 10'd45, 2'd3, 2'd3);

        // Caso 4: intentar ingresar una cuarta cifra en A.
        ingresar(1'b0, 4'd4);

        comprobar("4. Limite de cifras", 10'd123, 10'd45, 2'd3, 2'd3);

        // Caso 5: limpiar ambos operandos.
        @(negedge clk);
        limpiar = 1'b1;

        @(posedge clk);
        #1;
        comprobar("5. Limpiar", 10'd0, 10'd0, 2'd0, 2'd0);

        $display("LAS CINCO PRUEBAS PASARON");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end

    // Detiene la simulacion si ocurre un bloqueo.
    initial begin
        #10000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end

endmodule
`timescale 1ns/1ps
module tb_sincronizador_reset #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);
    logic clk = 0;
    always #18.5185 clk = ~clk; // Aproximadamente 27 MHz.

    logic reset_externo = 0;
    logic reset_sincronizado;

    sincronizador_reset dut (.*);
    // Estimulos en flanco negativo; comprobaciones tras actualizar registros.
    task automatic ciclo;
        @(posedge clk); #1;
    endtask
    integer verificaciones = 0;
    task automatic comprobar(input logic condicion, input string mensaje,
                              input string esperado);
        verificaciones = verificaciones + 1;
        $display("[%s][sincronizador_reset][%0d] t=%0t | esperado: %s | obtenido: reset_externo=%b reset_sincronizado=%b",
                 (condicion === 1'b1) ? "PASS" : "FAIL", verificaciones,
                 $time, esperado, reset_externo, reset_sincronizado);
        if (condicion !== 1'b1) $fatal(1, "[sincronizador_reset] %s", mensaje);
    endtask
    initial begin
        if (FINALIZAR) begin
    $dumpfile("sincronizador_reset.vcd");
            $dumpvars(0, tb_sincronizador_reset);
        end

        // 1. Inicializacion: este modulo no tiene reset propio.
        repeat (2) ciclo();
        comprobar(reset_sincronizado == 0, "Inicializacion tras dos flancos", "reset_sincronizado == 0");
        // 2. Activacion fuera del flanco: llega tras dos flancos positivos.
        @(negedge clk); #3; reset_externo = 1;
        #1; comprobar(reset_sincronizado == 0, "Cambio combinacional indebido", "reset_sincronizado == 0");
        ciclo(); comprobar(reset_sincronizado == 0, "Activacion prematura", "reset_sincronizado == 0");
        ciclo(); comprobar(reset_sincronizado == 1, "No llega activacion", "reset_sincronizado == 1");
        // 3. Nivel sostenido.
        repeat (3) begin
            ciclo(); comprobar(reset_sincronizado == 1, "Nivel no sostenido", "reset_sincronizado == 1");
        end
        // 4. Desactivacion tambien requiere dos flancos.
        @(negedge clk); #3; reset_externo = 0;
        ciclo(); comprobar(reset_sincronizado == 1, "Desactivacion prematura", "reset_sincronizado == 1");
        ciclo(); comprobar(reset_sincronizado == 0, "No llega desactivacion", "reset_sincronizado == 0");
        // La simulacion digital no modela ni demuestra ausencia de metastabilidad.

        $display("[RESUMEN][sincronizador_reset] verificaciones=%0d fallidas=0", verificaciones);
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
    initial begin
        #100000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end
endmodule

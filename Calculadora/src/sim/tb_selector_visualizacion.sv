`timescale 1ns/1ps
module tb_selector_visualizacion #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);
    logic clk = 0;
    always #18.5185 clk = ~clk; // Aproximadamente 27 MHz.

    logic rst = 1, limpiar = 0;
    logic [1:0] seleccion = 0;
    logic [9:0] operando_a = 123, operando_b = 45, magnitud_resultado = 78;
    logic negativo_resultado = 1;
    logic [9:0] valor_mostrar;
    logic signo_mostrar, mostrando_resultado;

    selector_visualizacion dut (.*);
    // Estimulos en flanco negativo; comprobaciones tras actualizar registros.
    task automatic ciclo;
        @(posedge clk); #1;
    endtask
    integer verificaciones = 0;
    task automatic comprobar(input logic condicion, input string mensaje,
                              input string esperado);
        verificaciones = verificaciones + 1;
        $display("[%s][selector_visualizacion][%0d] t=%0t | esperado: %s | obtenido: valor=%0d signo=%b mostrando_resultado=%b",
                 (condicion === 1'b1) ? "PASS" : "FAIL", verificaciones,
                 $time, esperado, valor_mostrar, signo_mostrar, mostrando_resultado);
        if (condicion !== 1'b1) $fatal(1, "[selector_visualizacion] %s", mensaje);
    endtask
    initial begin
        if (FINALIZAR) begin
    $dumpfile("selector_visualizacion.vcd");
            $dumpvars(0, tb_selector_visualizacion);
        end

        // 1. Reset.
        ciclo();
        comprobar({valor_mostrar, signo_mostrar, mostrando_resultado} == 0, "Reset", "{valor_mostrar, signo_mostrar, mostrando_resultado} == 0");
        // 2. A se publica en el flanco; nunca lleva signo.
        @(negedge clk); rst = 0;
        #1; comprobar(valor_mostrar == 0, "Salida no registrada", "valor_mostrar == 0");
        ciclo();
        comprobar(valor_mostrar == 123 && !signo_mostrar && !mostrando_resultado, "Mostrar A", "valor_mostrar == 123 && !signo_mostrar && !mostrando_resultado");
        // 3. Seleccionar B no modifica la salida antes del reloj.
        @(negedge clk); seleccion = 1;
        #1; comprobar(valor_mostrar == 123, "B aparecio antes del reloj", "valor_mostrar == 123");
        ciclo();
        comprobar(valor_mostrar == 45 && !signo_mostrar && !mostrando_resultado, "Mostrar B", "valor_mostrar == 45 && !signo_mostrar && !mostrando_resultado");
        // 4. Resultado con signo y marca de resultado.
        @(negedge clk); seleccion = 2;
        ciclo();
        comprobar(valor_mostrar == 78 && signo_mostrar && mostrando_resultado, "Resultado negativo", "valor_mostrar == 78 && signo_mostrar && mostrando_resultado");
        // 5. Limpiar tiene prioridad incluso con resultado seleccionado.
        @(negedge clk); limpiar = 1;
        ciclo();
        comprobar({valor_mostrar, signo_mostrar, mostrando_resultado} == 0, "Limpiar", "{valor_mostrar, signo_mostrar, mostrando_resultado} == 0");
        // 6. Seleccion no usada produce cero y ninguna marca.
        @(negedge clk); limpiar = 0; seleccion = 3;
        ciclo();
        comprobar({valor_mostrar, signo_mostrar, mostrando_resultado} == 0, "Seleccion invalida", "{valor_mostrar, signo_mostrar, mostrando_resultado} == 0");

        $display("[RESUMEN][selector_visualizacion] verificaciones=%0d fallidas=0", verificaciones);
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
    initial begin
        #100000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end
endmodule

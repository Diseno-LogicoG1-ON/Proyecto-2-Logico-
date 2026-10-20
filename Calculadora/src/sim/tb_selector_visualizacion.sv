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
    task automatic comprobar(input logic condicion, input string mensaje);
        if (condicion !== 1'b1) $fatal(1, "%s", mensaje);
    endtask
    initial begin
        if (FINALIZAR) begin
    $dumpfile("selector_visualizacion.vcd");
            $dumpvars(0, tb_selector_visualizacion);
        end

        // 1. Reset.
        ciclo();
        comprobar({valor_mostrar, signo_mostrar, mostrando_resultado} == 0, "Reset");
        // 2. A se publica en el flanco; nunca lleva signo.
        @(negedge clk); rst = 0;
        #1; comprobar(valor_mostrar == 0, "Salida no registrada");
        ciclo();
        comprobar(valor_mostrar == 123 && !signo_mostrar && !mostrando_resultado, "Mostrar A");
        // 3. Seleccionar B no modifica la salida antes del reloj.
        @(negedge clk); seleccion = 1;
        #1; comprobar(valor_mostrar == 123, "B aparecio antes del reloj");
        ciclo();
        comprobar(valor_mostrar == 45 && !signo_mostrar && !mostrando_resultado, "Mostrar B");
        // 4. Resultado con signo y marca de resultado.
        @(negedge clk); seleccion = 2;
        ciclo();
        comprobar(valor_mostrar == 78 && signo_mostrar && mostrando_resultado, "Resultado negativo");
        // 5. Limpiar tiene prioridad incluso con resultado seleccionado.
        @(negedge clk); limpiar = 1;
        ciclo();
        comprobar({valor_mostrar, signo_mostrar, mostrando_resultado} == 0, "Limpiar");
        // 6. Seleccion no usada produce cero y ninguna marca.
        @(negedge clk); limpiar = 0; seleccion = 3;
        ciclo();
        comprobar({valor_mostrar, signo_mostrar, mostrando_resultado} == 0, "Seleccion invalida");

        $display("PASS: tb_selector_visualizacion");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
    initial begin
        #100000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end
endmodule

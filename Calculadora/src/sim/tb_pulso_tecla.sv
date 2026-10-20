`timescale 1ns/1ps
module tb_pulso_tecla #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);
    logic clk = 0;
    always #18.5185 clk = ~clk; // Aproximadamente 27 MHz.

    logic rst = 1, tecla_filtrada = 0;
    logic [3:0] codigo_tecla = 5;
    logic tecla_valida;
    logic [3:0] tecla;

    pulso_tecla dut (.*);
    // Estimulos en flanco negativo; comprobaciones tras actualizar registros.
    task automatic ciclo;
        @(posedge clk); #1;
    endtask
    integer verificaciones = 0;
    task automatic comprobar(input logic condicion, input string mensaje,
                              input string esperado);
        verificaciones = verificaciones + 1;
        $display("[%s][pulso_tecla][%0d] t=%0t | esperado: %s | obtenido: tecla_valida=%b tecla=%h",
                 (condicion === 1'b1) ? "PASS" : "FAIL", verificaciones,
                 $time, esperado, tecla_valida, tecla);
        if (condicion !== 1'b1) $fatal(1, "[pulso_tecla] %s", mensaje);
    endtask
    initial begin
        if (FINALIZAR) begin
    $dumpfile("pulso_tecla.vcd");
            $dumpvars(0, tb_pulso_tecla);
        end

        // 1. Reset y reposo: no hay eventos.
        ciclo();
        comprobar(!tecla_valida && tecla == 0, "Reset", "!tecla_valida && tecla == 0");
        @(negedge clk); rst = 0;
        ciclo(); comprobar(!tecla_valida, "Evento en reposo", "!tecla_valida");
        // 2. Primera pulsacion: codigo capturado durante un ciclo.
        @(negedge clk); tecla_filtrada = 1;
        ciclo(); comprobar(tecla_valida && tecla == 5, "Primera pulsacion", "tecla_valida && tecla == 5");
        // 3. Mantener la tecla no repite ni cambia el codigo capturado.
        @(negedge clk); codigo_tecla = 9;
        repeat (6) begin
            ciclo();
            comprobar(!tecla_valida && tecla == 5, "Repeticion por tecla sostenida", "!tecla_valida && tecla == 5");
        end
        // 4. Soltar no genera evento; volver a pulsar si.
        @(negedge clk); tecla_filtrada = 0;
        ciclo(); comprobar(!tecla_valida, "Evento al soltar", "!tecla_valida");
        @(negedge clk); tecla_filtrada = 1;
        ciclo(); comprobar(tecla_valida && tecla == 9, "Segunda pulsacion", "tecla_valida && tecla == 9");
        ciclo(); comprobar(!tecla_valida, "Pulso mayor a un ciclo", "!tecla_valida");
        // 5. Reset tiene prioridad sobre una nueva pulsacion.
        @(negedge clk); tecla_filtrada = 0;
        ciclo();
        @(negedge clk); rst = 1; tecla_filtrada = 1;
        ciclo(); comprobar(!tecla_valida && tecla == 0, "Prioridad de reset", "!tecla_valida && tecla == 0");

        $display("[RESUMEN][pulso_tecla] verificaciones=%0d fallidas=0", verificaciones);
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
    initial begin
        #100000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end
endmodule

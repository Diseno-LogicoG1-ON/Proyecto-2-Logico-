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
    task automatic comprobar(input logic condicion, input string mensaje);
        if (condicion !== 1'b1) $fatal(1, "%s", mensaje);
    endtask
    initial begin
        if (FINALIZAR) begin
    $dumpfile("pulso_tecla.vcd");
            $dumpvars(0, tb_pulso_tecla);
        end

        // 1. Reset y reposo: no hay eventos.
        ciclo();
        comprobar(!tecla_valida && tecla == 0, "Reset");
        @(negedge clk); rst = 0;
        ciclo(); comprobar(!tecla_valida, "Evento en reposo");
        // 2. Primera pulsacion: codigo capturado durante un ciclo.
        @(negedge clk); tecla_filtrada = 1;
        ciclo(); comprobar(tecla_valida && tecla == 5, "Primera pulsacion");
        // 3. Mantener la tecla no repite ni cambia el codigo capturado.
        @(negedge clk); codigo_tecla = 9;
        repeat (6) begin
            ciclo();
            comprobar(!tecla_valida && tecla == 5, "Repeticion por tecla sostenida");
        end
        // 4. Soltar no genera evento; volver a pulsar si.
        @(negedge clk); tecla_filtrada = 0;
        ciclo(); comprobar(!tecla_valida, "Evento al soltar");
        @(negedge clk); tecla_filtrada = 1;
        ciclo(); comprobar(tecla_valida && tecla == 9, "Segunda pulsacion");
        ciclo(); comprobar(!tecla_valida, "Pulso mayor a un ciclo");
        // 5. Reset tiene prioridad sobre una nueva pulsacion.
        @(negedge clk); tecla_filtrada = 0;
        ciclo();
        @(negedge clk); rst = 1; tecla_filtrada = 1;
        ciclo(); comprobar(!tecla_valida && tecla == 0, "Prioridad de reset");

        $display("PASS: tb_pulso_tecla");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
    initial begin
        #100000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end
endmodule

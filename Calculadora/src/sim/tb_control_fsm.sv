`timescale 1ns/1ps
module tb_control_fsm #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);
    logic clk = 0;
    always #18.5185 clk = ~clk; // Aproximadamente 27 MHz.

    logic rst = 1, tecla_valida = 0, resultado_valido = 0;
    logic [3:0] tecla = 0;
    logic [1:0] cantidad_a = 0, cantidad_b = 0;
    logic guardar_digito, seleccionar_b, limpiar, solicitar_resta;
    logic [1:0] seleccion_display;
    logic [2:0] estado_debug;

    control_fsm dut (.*);
    // Estimulos en flanco negativo; comprobaciones tras actualizar registros.
    task automatic ciclo;
        @(posedge clk); #1;
    endtask
    task automatic comprobar(input logic condicion, input string mensaje);
        if (condicion !== 1'b1) $fatal(1, "%s", mensaje);
    endtask
    initial begin
        if (FINALIZAR) begin
    $dumpfile("control_fsm.vcd");
            $dumpvars(0, tb_control_fsm);
        end

        // 1. Reset y rechazo de confirmacion sin operando.
        ciclo(); comprobar(estado_debug == 0 && limpiar, "Reset");
        @(negedge clk); rst = 0; tecla = 4'hA; tecla_valida = 1;
        ciclo(); comprobar(estado_debug == 0, "Acepta A vacio");
        // 2. Un digito habilita escritura; una cuarta cifra se rechaza.
        @(negedge clk); tecla = 5;
        #1; comprobar(guardar_digito && !seleccionar_b, "Ingreso A");
        ciclo();
        @(negedge clk); cantidad_a = 3;
        #1; comprobar(!guardar_digito, "Acepta cuarta cifra");
        // 3. Confirmar A pasa a B, pero B vacio no permite calcular.
        @(negedge clk); tecla = 4'hA;
        ciclo(); comprobar(estado_debug == 1 && seleccion_display == 1, "Paso a B");
        @(negedge clk); tecla = 4'hB;
        ciclo(); comprobar(estado_debug == 1 && !solicitar_resta, "Acepta B vacio");
        // 4. Solicitud de un ciclo y espera hasta resultado_valido.
        @(negedge clk); cantidad_b = 1;
        ciclo(); comprobar(estado_debug == 2 && solicitar_resta, "Solicitud ausente");
        @(negedge clk); tecla_valida = 0;
        ciclo(); comprobar(estado_debug == 3 && !solicitar_resta, "Solicitud repetida");
        repeat (3) begin
            ciclo(); comprobar(estado_debug == 3 && seleccion_display == 1, "No espera resultado");
        end
        @(negedge clk); resultado_valido = 1;
        ciclo(); comprobar(estado_debug == 4 && seleccion_display == 2, "No muestra resultado");
        // 5. C limpia y retorna al ingreso del primer operando.
        @(negedge clk); resultado_valido = 0; tecla = 4'hC; tecla_valida = 1;
        #1; comprobar(limpiar && !guardar_digito && !solicitar_resta, "Prioridad de C");
        ciclo(); comprobar(estado_debug == 0, "C no retorna a A");

        $display("PASS: tb_control_fsm");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
    initial begin
        #100000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end
endmodule

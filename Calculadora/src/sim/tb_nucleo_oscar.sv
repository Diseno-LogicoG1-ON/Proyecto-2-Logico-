`timescale 1ns/1ps
module tb_nucleo_oscar #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);
    logic clk = 0, rst = 1, tecla_valida = 0;
    logic [3:0] tecla = 0;
    logic [9:0] valor_mostrar, operando_a, operando_b;
    logic signo_mostrar, mostrando_resultado;
    logic [1:0] cantidad_a, cantidad_b;
    logic [2:0] estado_debug;
    always #18.5185 clk = ~clk;
    nucleo_oscar dut (.*);

    // Un pulso de un ciclo, seguido de un ciclo sin evento.
    task automatic pulsar(input logic [3:0] codigo);
        @(negedge clk); tecla = codigo; tecla_valida = 1;
        @(negedge clk); tecla_valida = 0;
    endtask
    task automatic esperar_resultado;
        integer ciclos;
        ciclos = 0;
        while ((mostrando_resultado !== 1'b1) && ciclos < 10) begin
            @(negedge clk);
            ciclos = ciclos + 1;
        end
        if (mostrando_resultado !== 1'b1)
            $fatal(1, "No se mostro resultado dentro de 10 ciclos");
    endtask
    task automatic verificar_resultado(input string nombre,
        input logic [9:0] magnitud_esperada, input logic signo_esperado);
        esperar_resultado();
        $display("[nucleo_oscar] %s | esperado: magnitud=%0d signo=%b estado=4 | obtenido: magnitud=%0d signo=%b estado=%0d",
                 nombre, magnitud_esperada, signo_esperado,
                 valor_mostrar, signo_mostrar, estado_debug);
        if (valor_mostrar !== magnitud_esperada ||
            signo_mostrar !== signo_esperado || estado_debug !== 3'd4)
            $fatal(1, "%s: valor=%0d signo=%b estado=%0d", nombre,
                   valor_mostrar, signo_mostrar, estado_debug);
        $display("[PASS][nucleo_oscar] %s", nombre);
    endtask
    task automatic nueva;
        pulsar(4'hC);
        repeat (2) @(negedge clk);
        if (operando_a !== 0 || operando_b !== 0 ||
            cantidad_a !== 0 || cantidad_b !== 0 ||
            valor_mostrar !== 0 || signo_mostrar !== 0 ||
            mostrando_resultado !== 0 || estado_debug !== 0)
            $fatal(1, "C no limpio el nucleo");
    endtask

    initial begin
        if (FINALIZAR) begin
    $dumpfile("nucleo_oscar.vcd");
            $dumpvars(0, tb_nucleo_oscar);
        end
        repeat (2) @(negedge clk); rst = 0;

        // Caso 1: 123 - 045. Incluye despliegue durante el ingreso.
        pulsar(1); pulsar(2); pulsar(3);
        repeat (2) @(negedge clk);
        if (valor_mostrar !== 123 || signo_mostrar !== 0 || mostrando_resultado !== 0)
            $fatal(1, "No se muestra A durante el ingreso");
        pulsar(4'hA); pulsar(0); pulsar(4); pulsar(5);
        repeat (2) @(negedge clk);
        if (valor_mostrar !== 45 || operando_a !== 123 || mostrando_resultado !== 0)
            $fatal(1, "No se muestra B o se altero A");
        pulsar(4'hB);
        verificar_resultado("1. 123 - 045 = 78", 78, 0);

        // Caso 2: resultado negativo.
        nueva();
        pulsar(4); pulsar(5); pulsar(4'hA);
        pulsar(1); pulsar(2); pulsar(3); pulsar(4'hB);
        verificar_resultado("2. 45 - 123 = -78", 78, 1);

        // Caso 3: resultado cero, sin signo negativo.
        nueva();
        pulsar(5); pulsar(0); pulsar(0); pulsar(4'hA);
        pulsar(5); pulsar(0); pulsar(0); pulsar(4'hB);
        verificar_resultado("3. 500 - 500 = 0", 0, 0);

        // Caso 4: confirmar vacio y cuarta cifra no deben afectar la cuenta.
        nueva();
        pulsar(4'hA);
        if (estado_debug !== 0) $fatal(1, "Se acepto A vacio");
        pulsar(9); pulsar(9); pulsar(9); pulsar(8); pulsar(4'hD);
        if (operando_a !== 999 || cantidad_a !== 3)
            $fatal(1, "Fallo el limite de tres cifras");
        pulsar(4'hA); pulsar(4'hB);
        if (estado_debug !== 1) $fatal(1, "Se acepto B vacio");
        pulsar(0); pulsar(4'hB);
        verificar_resultado("4. Limites: 999 - 0 = 999", 999, 0);

        // Caso 5: C cancela una resta en curso sin mostrar un resultado viejo.
        nueva(); pulsar(9); pulsar(4'hA); pulsar(1); pulsar(4'hB);
        // Se aplica C mientras la FSM pasa de SOLICITAR a ESPERAR.
        pulsar(4'hC);
        repeat (6) begin
            @(negedge clk);
            if (estado_debug !== 0 || mostrando_resultado !== 0 ||
                valor_mostrar !== 0 || signo_mostrar !== 0 ||
                operando_a !== 0 || operando_b !== 0)
                $fatal(1, "Resultado obsoleto despues de cancelar");
        end
        // Confirmar que una nueva operacion funciona despues de cancelar.
        pulsar(2); pulsar(4'hA); pulsar(1); pulsar(4'hB);
        verificar_resultado("5. Cancelacion y nueva operacion 2 - 1", 1, 0);
        $display("PASS: 5 escenarios dirigidos del nucleo");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
    initial begin
        #100000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end
endmodule

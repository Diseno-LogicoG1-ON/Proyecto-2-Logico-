
`timescale 1ns/1ps

module tb_generador_pulsos #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);

    // Parametros reducidos para acelerar simulacion
    localparam integer CLK_HZ     = 100;
    localparam integer BARRIDO_HZ = 10;
    localparam integer CICLOS_POR_PULSO =
        CLK_HZ / BARRIDO_HZ;

    logic clk;
    logic rst;
    logic pulso_barrido;

    integer ciclos;
    integer pulsos;
    integer errores;
    integer ultimo_pulso;

    // Instancia del modulo a probar
    generador_pulsos #(
        .CLK_HZ(CLK_HZ),
        .BARRIDO_HZ(BARRIDO_HZ)
    ) dut (
        .clk(clk),
        .rst(rst),
        .pulso_barrido(pulso_barrido)
    );

    // Reloj simulado
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        ciclos = 0;
        pulsos = 0;
        errores = 0;
        ultimo_pulso = 0;

        $display("================================");
        $display(" TESTBENCH GENERADOR DE PULSOS");
        $display("================================");

        // PRUEBA 1: RESET
        repeat (3) @(negedge clk);

        if (pulso_barrido === 1'b0)
            $display("[PASS] Reset: salida en 0");
        else begin
            $display("[FAIL] Reset: salida incorrecta");
            errores = errores + 1;
        end

        rst = 0;

        $display("--------------------------------");
        $display("PRUEBA 2: GENERACION DE PULSOS");
        $display("Se espera un pulso cada %0d ciclos",
                 CICLOS_POR_PULSO);

        // PRUEBA 2 Y 3:
        // Verificar frecuencia y duracion del pulso
        repeat (50) begin
            @(negedge clk);
            ciclos = ciclos + 1;

            if (pulso_barrido === 1'b1) begin
                pulsos = pulsos + 1;

                $display("Pulso %0d detectado en ciclo %0d",
                         pulsos, ciclos);

                if ((ciclos - ultimo_pulso)
                    != CICLOS_POR_PULSO) begin
                    $display("[FAIL] Intervalo incorrecto");
                    errores = errores + 1;
                end
                else
                    $display("[PASS] Intervalo correcto");

                ultimo_pulso = ciclos;
            end
        end

        if (pulsos == 5)
            $display("[PASS] Cantidad de pulsos correcta");
        else begin
            $display("[FAIL] Se esperaban 5 pulsos");
            errores = errores + 1;
        end

        // PRUEBA 4: RESET DURANTE CONTEO
        $display("--------------------------------");
        $display("PRUEBA 4: RESET DURANTE CONTEO");

        rst = 1;
        repeat (3) @(negedge clk);

        if (pulso_barrido === 1'b0)
            $display("[PASS] Reset durante conteo");
        else begin
            $display("[FAIL] Reset durante conteo");
            errores = errores + 1;
        end

        rst = 0;

        // Verificar primer pulso despues del reset
        repeat (CICLOS_POR_PULSO - 1)
            @(negedge clk);

        if (pulso_barrido === 1'b0)
            $display("[PASS] Sin pulso prematuro");
        else begin
            $display("[FAIL] Pulso prematuro");
            errores = errores + 1;
        end

        @(negedge clk);

        if (pulso_barrido === 1'b1)
            $display("[PASS] Primer pulso despues del reset");
        else begin
            $display("[FAIL] Primer pulso incorrecto");
            errores = errores + 1;
        end

        // RESULTADOS FINALES
        $display("================================");
        $display("RESULTADOS FINALES");
        $display("Pulsos detectados: %0d", pulsos);
        $display("Errores: %0d", errores);

        if (errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $display("SE DETECTARON ERRORES");

        $display("================================");

        if (errores != 0) $fatal(1, "Fallo tb_generador_pulsos");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end

endmodule


`timescale 1ns/1ps

module tb_barrido_teclado #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);

    // ==============================================
    // 1. SEÑALES DEL TESTBENCH
    // ==============================================

    logic clk;
    logic rst_n;
    logic pulso_barrido;
    logic [3:0] columnas_entrada;

    logic [3:0] filas_activas;
    logic tecla_presionada;
    logic [1:0] fila_detectada;
    logic [1:0] columna_detectada;

    // Simula las teclas presionadas en cada fila
    logic [3:0] teclas_sim_fila0;
    logic [3:0] teclas_sim_fila1;
    logic [3:0] teclas_sim_fila2;
    logic [3:0] teclas_sim_fila3;

    integer pruebas_correctas = 0;
    integer pruebas_fallidas = 0;

    // ==============================================
    // 2. INSTANCIA DEL MODULO
    // ==============================================

    barrido_teclado dut (
        .clk(clk),
        .rst_n(rst_n),
        .pulso_barrido(pulso_barrido),
        .columnas_entrada(columnas_entrada),
        .filas_activas(filas_activas),
        .tecla_presionada(tecla_presionada),
        .fila_detectada(fila_detectada),
        .columna_detectada(columna_detectada)
    );

    // ==============================================
    // 3. GENERACION DE CLOCK
    // ==============================================

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Periodo = 10 ns

    // ==============================================
    // 4. SIMULACION DEL TECLADO FISICO
    // ==============================================
    // Los bits en 1 representan teclas pulsadas.
    // Las entradas del DUT son activas en bajo.
    //
    // La fila activa determina que columnas
    // puede detectar el barrido.

    always_comb begin
        case (filas_activas)
            4'b1110:
                columnas_entrada = ~teclas_sim_fila0;

            4'b1101:
                columnas_entrada = ~teclas_sim_fila1;

            4'b1011:
                columnas_entrada = ~teclas_sim_fila2;

            4'b0111:
                columnas_entrada = ~teclas_sim_fila3;

            default:
                columnas_entrada = 4'b1111;
        endcase
    end

    // ==============================================
    // 5. TAREA: GENERAR UN PULSO DE BARRIDO
    // ==============================================
    // Se utiliza siempre el flanco positivo.
    // El pulso dura un ciclo de reloj.
    //
    // Se espera entre pulsos para permitir
    // la sincronizacion de las columnas.

    task automatic avanzar_fila;
        begin
            repeat (4) @(posedge clk);
            #1;
            pulso_barrido = 1'b1;

            @(posedge clk);
            #1;
            pulso_barrido = 1'b0;

            repeat (3) @(posedge clk);
            #1;
        end
    endtask

    // ==============================================
    // 6. TAREA: BARRIDO COMPLETO
    // ==============================================

    task automatic barrido_completo;
        begin
            repeat (4) begin
                avanzar_fila();
            end
        end
    endtask

    // ==============================================
    // 7. TAREA: COMPROBAR FILA ACTIVA
    // ==============================================

    task automatic verificar_fila(
        input string nombre,
        input logic [3:0] esperado
    );
        begin
            if (filas_activas === esperado) begin
                pruebas_correctas++;
                $display(
                    "[PASS] %s | Esperado=%b Obtenido=%b",
                    nombre, esperado, filas_activas
                );
            end
            else begin
                pruebas_fallidas++;
                $display(
                    "[FAIL] %s | Esperado=%b Obtenido=%b",
                    nombre, esperado, filas_activas
                );
            end
        end
    endtask

    // ==============================================
    // 8. TAREA: COMPROBAR TECLA
    // ==============================================

    task automatic verificar_tecla(
        input string nombre,
        input logic esperado_presionada,
        input logic [1:0] esperado_fila,
        input logic [1:0] esperado_columna
    );
        logic correcto;

        begin
            // Cuando no hay tecla, las coordenadas
            // no son validas y no se comprueban.
            correcto =
                (tecla_presionada === esperado_presionada);

            if (esperado_presionada) begin
                correcto = correcto &&
                    (fila_detectada === esperado_fila) &&
                    (columna_detectada === esperado_columna);
            end

            if (correcto) begin
                pruebas_correctas++;
                $display("[PASS] %s", nombre);
            end
            else begin
                pruebas_fallidas++;
                $display("[FAIL] %s", nombre);
            end

            $display(
                "       Esperado: tecla=%b fila=%0d columna=%0d",
                esperado_presionada,
                esperado_fila,
                esperado_columna
            );

            $display(
                "       Obtenido: tecla=%b fila=%0d columna=%0d",
                tecla_presionada,
                fila_detectada,
                columna_detectada
            );

            $display("       Tiempo: %0t", $time);
        end
    endtask

    // ==============================================
    // 9. EJECUCION DE PRUEBAS
    // ==============================================

    initial begin
        pruebas_terminadas = 1'b0;

        rst_n = 1'b0;
        pulso_barrido = 1'b0;

        teclas_sim_fila0 = 4'b0000;
        teclas_sim_fila1 = 4'b0000;
        teclas_sim_fila2 = 4'b0000;
        teclas_sim_fila3 = 4'b0000;

        $display("");
        $display("====================================");
        $display(" TESTBENCH: BARRIDO DE TECLADO 4x4");
        $display("====================================");

        // ------------------------------------------
        // PRUEBA 1: RESET
        // ------------------------------------------

        repeat (3) @(posedge clk);
        #1;

        verificar_fila("Reset inicial", 4'b1110);
        verificar_tecla(
            "Sin tecla despues de reset",
            1'b0, 2'd0, 2'd0
        );

        rst_n = 1'b1;

        // ------------------------------------------
        // PRUEBA 2: CONTADOR DE ANILLO
        // ------------------------------------------

        $display("\n--- PRUEBA DE BARRIDO ---");

        avanzar_fila();
        verificar_fila("Fila 1", 4'b1101);

        avanzar_fila();
        verificar_fila("Fila 2", 4'b1011);

        avanzar_fila();
        verificar_fila("Fila 3", 4'b0111);

        avanzar_fila();
        verificar_fila("Regresa a fila 0", 4'b1110);

        // ------------------------------------------
        // PRUEBA 3: TECLA 1
        // ------------------------------------------

        $display("\n--- TECLA 1 ---");

        teclas_sim_fila0 = 4'b0001;

        barrido_completo();

        verificar_tecla(
            "Detectar tecla 1",
            1'b1, 2'd0, 2'd0
        );

        // ------------------------------------------
        // PRUEBA 4: TECLA MANTENIDA
        // ------------------------------------------

        $display("\n--- TECLA MANTENIDA ---");

        barrido_completo();

        verificar_tecla(
            "Tecla 1 mantenida",
            1'b1, 2'd0, 2'd0
        );

        // ------------------------------------------
        // PRUEBA 5: LIBERAR TECLA
        // ------------------------------------------

        $display("\n--- LIBERAR TECLA ---");

        teclas_sim_fila0 = 4'b0000;

        barrido_completo();

        verificar_tecla(
            "Tecla liberada",
            1'b0, 2'd0, 2'd0
        );

        // ------------------------------------------
        // PRUEBA 6: TECLA 5
        // ------------------------------------------

        $display("\n--- TECLA 5 ---");

        teclas_sim_fila1 = 4'b0010;

        barrido_completo();

        verificar_tecla(
            "Detectar tecla 5",
            1'b1, 2'd1, 2'd1
        );

        // ------------------------------------------
        // PRUEBA 7: TECLA 9
        // ------------------------------------------

        $display("\n--- TECLA 9 ---");

        teclas_sim_fila1 = 4'b0000;
        teclas_sim_fila2 = 4'b0100;

        barrido_completo();

        verificar_tecla(
            "Detectar tecla 9",
            1'b1, 2'd2, 2'd2
        );

        // ------------------------------------------
        // PRUEBA 8: DOS TECLAS SIMULTANEAS
        // ------------------------------------------

        $display("\n--- DOS TECLAS ---");

        teclas_sim_fila0 = 4'b0010;
        teclas_sim_fila2 = 4'b0100;

        barrido_completo();

        // La fila 0 tiene prioridad sobre fila 2.
        verificar_tecla(
            "Prioridad tecla 2 sobre tecla 9",
            1'b1, 2'd0, 2'd1
        );

        // ------------------------------------------
        // PRUEBA 9: LIBERAR TODAS
        // ------------------------------------------

        $display("\n--- LIBERAR TODAS ---");

        teclas_sim_fila0 = 4'b0000;
        teclas_sim_fila1 = 4'b0000;
        teclas_sim_fila2 = 4'b0000;
        teclas_sim_fila3 = 4'b0000;

        barrido_completo();

        verificar_tecla(
            "Sin teclas presionadas",
            1'b0, 2'd0, 2'd0
        );

        // ------------------------------------------
        // RESUMEN
        // ------------------------------------------

        $display("");
        $display("====================================");
        $display(" RESULTADOS BARRIDO DE TECLADO");
        $display("====================================");
        $display(" Correctas : %0d", pruebas_correctas);
        $display(" Fallidas  : %0d", pruebas_fallidas);
        $display(" Total     : %0d",
                 pruebas_correctas + pruebas_fallidas);
        $display("====================================");

        if (pruebas_fallidas != 0)
            $fatal(1, "Fallo el banco de barrido");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end

endmodule

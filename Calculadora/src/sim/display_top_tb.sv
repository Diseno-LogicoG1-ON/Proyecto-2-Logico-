`timescale 1ns/1ps

module display_top_tb #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);

    logic clk;
    logic reset;
    logic [9:0] valor_bin;
    logic signo;

    wire [3:0] dig_sel;
    wire [6:0] seg;

    integer pruebas;
    integer errores;
    integer i;

    logic [1:0] selector;
    logic [4:0] cuenta_referencia;
    logic [1:0] selector_registrado;
    logic [10:0] salida_anterior;

    // Modelo temporal independiente del contador interno del DUT.
    always @(posedge clk) begin
        if (reset) begin
            cuenta_referencia <= 0;
            selector_registrado <= 0;
        end else begin
            selector_registrado <= cuenta_referencia[4:3];
            cuenta_referencia <= cuenta_referencia + 1'b1;
        end
    end
    logic [3:0] simbolo_esperado;
    logic [3:0] seleccion_esperada;
    logic [6:0] segmentos_esperados;

    // Modulo completo de visualizacion
    display_top #(
        .REFRESH_N(5)
    ) dut (
        .clk(clk),
        .reset(reset),
        .valor_bin(valor_bin),
        .signo(signo),
        .dig_sel(dig_sel),
        .seg(seg)
    );

    // Reloj de periodo 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    // Patrones activos en alto para display
    // de catodo comun.
    // Se conserva el orden del codigo
    // seven_seg_defs.sv del profesor.
    function automatic [6:0] patron(
        input logic [3:0] simbolo
    );
        begin
            case (simbolo)
                4'h0: patron = ~7'b0000001;
                4'h1: patron = ~7'b1001111;
                4'h2: patron = ~7'b0010010;
                4'h3: patron = ~7'b0000110;
                4'h4: patron = ~7'b1001100;
                4'h5: patron = ~7'b0100100;
                4'h6: patron = ~7'b0100000;
                4'h7: patron = ~7'b0001111;
                4'h8: patron = ~7'b0000000;
                4'h9: patron = ~7'b0000100;

                // Signo negativo
                4'hA: patron = ~7'b1111110;

                // Blanco
                default: patron = 7'b0000000;
            endcase
        end
    endfunction

    // Prueba de un numero completo
    task automatic probar_numero(
        input logic [9:0] numero,
        input logic negativo,
        input logic [3:0] h3,
        input logic [3:0] h2,
        input logic [3:0] h1,
        input logic [3:0] h0
    );
        begin
            @(negedge clk);

            salida_anterior = {dig_sel, seg};
            valor_bin = numero;
            signo = negativo;
            // Cambiar el dato entre flancos no debe cambiar las salidas.
            #1;
            if ({dig_sel, seg} !== salida_anterior)
                $fatal(1, "Display cambio sin flanco de reloj");

            // Revisar un ciclo completo de barrido
            for (i = 0; i < 32; i = i + 1) begin

                @(negedge clk);
                #1;

                selector = selector_registrado;

                case (selector)
                    2'b00: begin
                        simbolo_esperado = h0;
                        seleccion_esperada = 4'b0001;
                    end

                    2'b01: begin
                        simbolo_esperado = h1;
                        seleccion_esperada = 4'b0010;
                    end

                    2'b10: begin
                        simbolo_esperado = h2;
                        seleccion_esperada = 4'b0100;
                    end

                    default: begin
                        simbolo_esperado = h3;
                        seleccion_esperada = 4'b1000;
                    end
                endcase

                segmentos_esperados =
                    patron(simbolo_esperado);

                pruebas = pruebas + 1;

                if (dig_sel !== seleccion_esperada ||
                    seg !== segmentos_esperados) begin

                    errores = errores + 1;

                    $display(
                        "ERROR numero=%0d signo=%b sel=%b dig=%b seg=%b",
                        numero, negativo, selector,
                        dig_sel, seg
                    );
                end
            end

            $display(
                "Probado: magnitud=%0d signo=%b",
                numero, negativo
            );

        end
    endtask

    initial begin

        if (FINALIZAR) begin
    $dumpfile("display_top_tb.vcd");
            $dumpvars(0, display_top_tb);
        end

        pruebas = 0;
        errores = 0;

        valor_bin = 0;
        signo = 0;

        reset = 1;
        repeat (3) @(negedge clk);
        reset = 0;

        // Numero positivo de tres cifras
        probar_numero(10'd123, 1'b0,
                     4'hF, 4'h1, 4'h2, 4'h3);

        // Numero positivo de dos cifras
        probar_numero(10'd45, 1'b0,
                     4'hF, 4'hF, 4'h4, 4'h5);

        // Resultado negativo
        probar_numero(10'd78, 1'b1,
                     4'hA, 4'hF, 4'h7, 4'h8);

        // Cero
        probar_numero(10'd0, 1'b0,
                     4'hF, 4'hF, 4'hF, 4'h0);

        // Mayor resultado negativo
        probar_numero(10'd999, 1'b1,
                     4'hA, 4'h9, 4'h9, 4'h9);

        // Mayor resultado positivo
        probar_numero(10'd999, 1'b0,
                     4'hF, 4'h9, 4'h9, 4'h9);

        // Reset aplicado fuera del flanco: conserva la salida hasta clk.
        @(negedge clk);
        salida_anterior = {dig_sel, seg};
        if (dig_sel === 4'b0000)
            $fatal(1, "La prueba de reset requiere un digito activo");
        reset = 1;
        #1;
        if ({dig_sel, seg} !== salida_anterior)
            $fatal(1, "Reset de display respondio asincronicamente");
        @(posedge clk); #1;
        if ({dig_sel, seg} !== 11'b0)
            $fatal(1, "Reset sincronico no apago el display");
        $display("[PASS][display_top] entradas estables entre flancos, latencia de un ciclo y reset sincronico");

        $display("----------------------------");
        $display("Verificaciones: %0d", pruebas);
        $display("Errores: %0d", errores);

        if (errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $fatal(1, "FALLARON PRUEBAS");

        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end

endmodule
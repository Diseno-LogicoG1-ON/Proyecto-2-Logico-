`timescale 1ns/1ps

module bcd_converter_tb #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);

    // Parametros para numeros de 0 a 999
    parameter IN_W  = 10;
    parameter OUT_W = 12;

    logic [IN_W-1:0] in;
    wire  [OUT_W-1:0] out;

    integer i;
    integer errores;
    integer pruebas;
    logic [11:0] esperado;

    // Conversor original 
    bcd_converter #(
        .N(IN_W),
        .M(OUT_W)
    ) dut (
        .input_bin(in),
        .output_bcd(out)
    );

    initial begin

        if (FINALIZAR) begin
    $dumpfile("bcd_converter_tb.vcd");
            $dumpvars(0, bcd_converter_tb);
        end

        in = 0;
        errores = 0;
        pruebas = 0;

        // Comprobar tods los numeros del 0 al 999
        for (i = 0; i < 1000; i = i + 1) begin

            in = i;

            // Valor BCD esperado
            esperado[11:8] = i / 100;
            esperado[7:4]  = (i / 10) % 10;
            esperado[3:0]  = i % 10;

            #10;

            pruebas = pruebas + 1;

            if (out !== esperado) begin
                $display(
                    "ERROR: decimal=%0d BCD=%h esperado=%h",
                    i, out, esperado
                );

                errores = errores + 1;
            end

            // Mostrar algunos valores de referencia
            if (i == 0   ||
                i == 9   ||
                i == 30  ||
                i == 31  ||
                i == 45  ||
                i == 78  ||
                i == 123 ||
                i == 500 ||
                i == 999) begin

                $display(
                    "[bcd_converter] decimal=%0d binario=%b | esperado BCD=%h | obtenido BCD=%h",
                    i, in, esperado, out
                );

            end

        end

        $display("---------------------------");
        $display("Pruebas realizadas: %0d", pruebas);
        $display("Errores encontrados: %0d", errores);

        if (errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $display("EXISTEN PRUEBAS FALLIDAS");

        if (errores != 0) $fatal(1, "Fallo bcd_converter_tb");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;

    end

endmodule
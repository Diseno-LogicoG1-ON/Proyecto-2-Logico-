`timescale 1ns/1ps
module tb_restador #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic entrada_valida = 1'b0;
    logic [9:0] operando_a = 0, operando_b = 0;
    logic salida_valida, negativo;
    logic signed [10:0] resultado;
    logic [9:0] magnitud;
    always #18.5185 clk = ~clk;
    restador dut (.*);

    task automatic caso(input string nombre,
                        input logic [9:0] a, b,
                        input integer esperado,
                        input logic signo,
                        input logic [9:0] absoluto);
        @(negedge clk);
        operando_a = a;
        operando_b = b;
        entrada_valida = 1'b1;
        @(posedge clk); #1;
        if (salida_valida !== 1'b0)
            $fatal(1, "%s: resultado prematuro", nombre);
        @(negedge clk);
        entrada_valida = 1'b0;
        @(posedge clk); #1;
        $display("[restador] %s | A=%0d B=%0d | esperado: resultado=%0d signo=%b magnitud=%0d valida=1 | obtenido: resultado=%0d signo=%b magnitud=%0d valida=%b",
                 nombre, a, b, esperado, signo, absoluto,
                 $signed(resultado), negativo, magnitud, salida_valida);
        if (salida_valida !== 1'b1 || resultado !== esperado[10:0] ||
            negativo !== signo || magnitud !== absoluto)
            $fatal(1, "%s: resultado=%0d signo=%b magnitud=%0d",
                   nombre, $signed(resultado), negativo, magnitud);
        @(posedge clk); #1;
        if (salida_valida !== 1'b0 || resultado !== esperado[10:0])
            $fatal(1, "%s: error al conservar resultado", nombre);
        $display("[PASS][restador] %s; latencia y conservacion correctas", nombre);
    endtask
    initial begin
        if (FINALIZAR) begin
    $dumpfile("restador.vcd");
            $dumpvars(0, tb_restador);
        end
        repeat (2) @(negedge clk);
        rst = 1'b0;
        // Cinco resultados esperados explicitos; sin barrido ni aleatoriedad.
        caso("1. Positivo",        123, 45,    78, 0, 78);
        caso("2. Negativo",         45,123,   -78, 1, 78);
        caso("3. Cero",            500,500,     0, 0, 0);
        caso("4. Maximo positivo", 999,  0,   999, 0,999);
        caso("5. Maximo negativo",   0,999,  -999, 1,999);
        $display("PASS: 5 casos dirigidos del restador");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
    initial begin
        #100000;
        if (!pruebas_terminadas) $fatal(1, "Tiempo limite excedido");
    end
endmodule

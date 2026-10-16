`timescale 1ns/1ps

`include "../sim/tb_debouncer.sv"
`include "../sim/tb_barrido_teclado.sv"

module top_tb;

    // ==========================================
    // TESTBENCH DEL ANTIRREBOTE
    // ==========================================

    tb_DeBounce prueba_debounce ();

    // ==========================================
    // TESTBENCH DEL BARRIDO DE TECLADO
    // ==========================================

    logic barrido_terminado;

    tb_barrido_teclado prueba_barrido (
        .pruebas_terminadas(barrido_terminado)
    );

    // ==========================================
    // FINALIZACION DE SIMULACION
    // ==========================================

    initial begin
        wait (barrido_terminado === 1'b1);

        #10;

        $display("");
        $display("======================================");
        $display(" TESTBENCH DE BARRIDO FINALIZADO");
        $display("======================================");

        $finish;
    end

    // ==========================================
    // PROTECCION CONTRA TIMEOUT
    // ==========================================

    initial begin
        #1000000;
        $fatal(1, "ERROR: Timeout de simulacion");
    end

endmodule


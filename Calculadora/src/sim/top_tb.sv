`timescale 1ns/1ps

// Compilar top_tb como unica raiz; incluye los bancos activos del grupo.
`include "tb_debouncer.sv"
`include "tb_barrido_teclado.sv"
`include "tb_generador_pulsos.sv"
`include "bcd_converter_tb.sv"
`include "disp_hex_mux_tb.sv"
`include "display_top_tb.sv"
`include "tb_registros_operandos.sv"
`include "tb_restador.sv"
`include "tb_control_fsm.sv"
`include "tb_selector_visualizacion.sv"
`include "tb_sincronizador_reset.sv"
`include "tb_pulso_tecla.sv"
`include "tb_nucleo_oscar.sv"

module top_tb;
    wire [12:0] terminadas;

    tb_DeBounce #(.FINALIZAR(0)) prueba_0 (
        .pruebas_terminadas(terminadas[0])
    );
    tb_barrido_teclado #(.FINALIZAR(0)) prueba_1 (
        .pruebas_terminadas(terminadas[1])
    );
    tb_generador_pulsos #(.FINALIZAR(0)) prueba_2 (
        .pruebas_terminadas(terminadas[2])
    );
    bcd_converter_tb #(.FINALIZAR(0)) prueba_3 (
        .pruebas_terminadas(terminadas[3])
    );
    disp_hex_mux_tb #(.FINALIZAR(0)) prueba_4 (
        .pruebas_terminadas(terminadas[4])
    );
    display_top_tb #(.FINALIZAR(0)) prueba_5 (
        .pruebas_terminadas(terminadas[5])
    );
    tb_registros_operandos #(.FINALIZAR(0)) prueba_6 (
        .pruebas_terminadas(terminadas[6])
    );
    tb_restador #(.FINALIZAR(0)) prueba_7 (
        .pruebas_terminadas(terminadas[7])
    );
    tb_control_fsm #(.FINALIZAR(0)) prueba_8 (
        .pruebas_terminadas(terminadas[8])
    );
    tb_selector_visualizacion #(.FINALIZAR(0)) prueba_9 (
        .pruebas_terminadas(terminadas[9])
    );
    tb_sincronizador_reset #(.FINALIZAR(0)) prueba_10 (
        .pruebas_terminadas(terminadas[10])
    );
    tb_pulso_tecla #(.FINALIZAR(0)) prueba_11 (
        .pruebas_terminadas(terminadas[11])
    );
    tb_nucleo_oscar #(.FINALIZAR(0)) prueba_12 (
        .pruebas_terminadas(terminadas[12])
    );

    initial begin
        $dumpfile("top_tb.vcd");
        $dumpvars(0, top_tb);
        wait ((&terminadas) === 1'b1);
        #1;
        $display("PASS GLOBAL: los 13 bancos finalizaron sin errores.");
        $finish;
    end;

    // Un banco bloqueado o que no termina hace fallar la ejecucion.
    initial begin
        #1000000; // 1 ms de tiempo simulado.
        $display("Bancos terminados (bits 12..0): %b", terminadas);
        $fatal(1, "Timeout del top de testbenches");
    end;
endmodule

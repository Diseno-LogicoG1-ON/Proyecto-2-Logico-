// Decodificador combinacional para teclado matricial 4x4.
// Distribucion visual:
//   1  2  3  A
//   4  5  6  B
//   7  8  9  C
//   *  0  #  D
//
// A = confirmar, B = calcular, C = limpiar (segun control_fsm).
// *, # y D se identifican pero no son comandos validos.
//
// NOTA: Este modulo NO hace antirrebote ni genera un pulso por pulsacion.
// La salida codigo_valido es un NIVEL, no debe conectarse directamente
// a tecla_valida de nucleo_oscar: primero debe generarse un evento unico
// y mantenerse estable el codigo correspondiente.

module decodificador_teclado (
    input  logic       tecla_presionada,
    input  logic [1:0] fila_detectada,
    input  logic [1:0] columna_detectada,

    output logic [3:0] tecla,
    output logic       codigo_valido
);

    always_comb begin
        // Valores por defecto: ninguna tecla aceptada.
        tecla         = 4'hF;
        codigo_valido = 1'b0;

        if (tecla_presionada) begin
            case ({fila_detectada, columna_detectada})
                // Fila 0: 1, 2, 3, A
                4'b00_00: begin tecla = 4'h1; codigo_valido = 1'b1; end
                4'b00_01: begin tecla = 4'h2; codigo_valido = 1'b1; end
                4'b00_10: begin tecla = 4'h3; codigo_valido = 1'b1; end
                4'b00_11: begin tecla = 4'hA; codigo_valido = 1'b1; end

                // Fila 1: 4, 5, 6, B
                4'b01_00: begin tecla = 4'h4; codigo_valido = 1'b1; end
                4'b01_01: begin tecla = 4'h5; codigo_valido = 1'b1; end
                4'b01_10: begin tecla = 4'h6; codigo_valido = 1'b1; end
                4'b01_11: begin tecla = 4'hB; codigo_valido = 1'b1; end

                // Fila 2: 7, 8, 9, C
                4'b10_00: begin tecla = 4'h7; codigo_valido = 1'b1; end
                4'b10_01: begin tecla = 4'h8; codigo_valido = 1'b1; end
                4'b10_10: begin tecla = 4'h9; codigo_valido = 1'b1; end
                4'b10_11: begin tecla = 4'hC; codigo_valido = 1'b1; end

                // Fila 3: *, 0, #, D
                4'b11_00: begin tecla = 4'hE; codigo_valido = 1'b0; end // *
                4'b11_01: begin tecla = 4'h0; codigo_valido = 1'b1; end
                4'b11_10: begin tecla = 4'hF; codigo_valido = 1'b0; end // #
                4'b11_11: begin tecla = 4'hD; codigo_valido = 1'b0; end // D

                default: begin
                    tecla         = 4'hF;
                    codigo_valido = 1'b0;
                end
            endcase
        end
    end

endmodule

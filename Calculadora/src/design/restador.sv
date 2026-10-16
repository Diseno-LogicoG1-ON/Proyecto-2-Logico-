// Calcula A - B mediante complemento a dos.
// Operandos sin signo entre 0 y 999.
// Flanco N: captura operandos si entrada_valida = 1.
// Flanco N+1: publica el resultado y activa salida_valida.

module restador (
    input  logic               clk,
    input  logic               rst,
    input  logic               entrada_valida,
    input  logic [9:0]         operando_a,
    input  logic [9:0]         operando_b,

    output logic               salida_valida,
    output logic signed [10:0] resultado,
    output logic               negativo,
    output logic [9:0]         magnitud
);

    logic [9:0] a_reg, b_reg;
    logic pendiente;

    logic [10:0] a_ext, b_ext;
    logic [10:0] diferencia_bits;
    logic [10:0] magnitud_ext;

    always_comb begin
        // Extender a 11 bits ANTES de complementar.
        a_ext = {1'b0, a_reg};
        b_ext = {1'b0, b_reg};

        // A + complemento a dos de B.
        diferencia_bits = a_ext + (~b_ext) + 11'd1;

        // Obtener la magnitud sin usar el operador de resta.
        if (diferencia_bits[10])
            magnitud_ext = (~diferencia_bits) + 11'd1;
        else
            magnitud_ext = diferencia_bits;
    end

    always_ff @(posedge clk) begin
        // Reset sincronico, activo en alto.
        if (rst) begin
            a_reg         <= 10'd0;
            b_reg         <= 10'd0;
            pendiente     <= 1'b0;
            salida_valida <= 1'b0;
            resultado     <= 11'sd0;
            negativo      <= 1'b0;
            magnitud      <= 10'd0;

        end else begin
            pendiente     <= entrada_valida;
            salida_valida <= pendiente;

            if (entrada_valida) begin
                a_reg <= operando_a;
                b_reg <= operando_b;
            end

            // Usa los operandos capturados en el flanco anterior.
            // Sin operacion pendiente, conserva el ultimo resultado.
            if (pendiente) begin
                resultado <= $signed(diferencia_bits);
                negativo  <= diferencia_bits[10];
                magnitud  <= magnitud_ext[9:0];
            end
        end
    end

endmodule
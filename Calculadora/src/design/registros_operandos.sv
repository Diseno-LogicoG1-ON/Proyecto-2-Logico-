module registros_operandos (
    input  logic       clk,
    input  logic       rst,
    input  logic       limpiar,
    input  logic       guardar_digito,
    input  logic       seleccionar_b,
    input  logic [3:0] digito,

    output logic [9:0] operando_a,
    output logic [9:0] operando_b,
    output logic [1:0] cantidad_a,
    output logic [1:0] cantidad_b
);

    always_ff @(posedge clk) begin
        if (rst || limpiar) begin
            operando_a <= 10'd0;
            operando_b <= 10'd0;
            cantidad_a <= 2'd0;
            cantidad_b <= 2'd0;

        end else if (guardar_digito && (digito <= 4'd9)) begin

            if (!seleccionar_b) begin
                // Ingreso del primer operando.
                if (cantidad_a < 2'd3) begin
                    operando_a <=
                        (operando_a * 10'd10)
                        + {6'b0, digito};

                    cantidad_a <= cantidad_a + 2'd1;
                end

            end else begin
                // Ingreso del segundo operando.
                if (cantidad_b < 2'd3) begin
                    operando_b <=
                        (operando_b * 10'd10)
                        + {6'b0, digito};

                    cantidad_b <= cantidad_b + 2'd1;
                end
            end
        end
    end

endmodule
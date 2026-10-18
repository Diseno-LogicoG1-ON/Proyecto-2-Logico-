module selector_visualizacion (
    input logic clk,
    input logic rst,
    input logic limpiar,

    input logic [1:0] seleccion,

    input logic [9:0] operando_a,
    input logic [9:0] operando_b,

    input logic [9:0] magnitud_resultado,
    input logic       negativo_resultado,

    output logic [9:0] valor_mostrar,
    output logic       signo_mostrar,
    output logic       mostrando_resultado
);

    logic [9:0] valor_siguiente;
    logic       signo_siguiente;
    logic       resultado_siguiente;

    // Selecciona el dato que se registrara.
    always_comb begin
        valor_siguiente     = 10'd0;
        signo_siguiente     = 1'b0;
        resultado_siguiente = 1'b0;

        case (seleccion)

            2'd0: begin
                valor_siguiente = operando_a;
            end

            2'd1: begin
                valor_siguiente = operando_b;
            end

            2'd2: begin
                valor_siguiente     = magnitud_resultado;
                signo_siguiente     = negativo_resultado;
                resultado_siguiente = 1'b1;
            end

            default: begin
                // Cero, sin signo y sin indicar resultado.
            end

        endcase
    end

    // Registra las salidas con el reloj del sistema.
    always_ff @(posedge clk) begin
        if (rst || limpiar) begin
            valor_mostrar       <= 10'd0;
            signo_mostrar       <= 1'b0;
            mostrando_resultado <= 1'b0;

        end else begin
            valor_mostrar       <= valor_siguiente;
            signo_mostrar       <= signo_siguiente;
            mostrando_resultado <= resultado_siguiente;
        end
    end

endmodule
module pulso_tecla (
    input  logic       clk,
    input  logic       rst, // Reset sincronico, activo en alto.

    // tecla_filtrada viene del antirrebote (1 = presionada).
    // codigo_tecla debe estar estable al reconocer la pulsacion.
    input  logic       tecla_filtrada,
    input  logic [3:0] codigo_tecla,

    // Salidas hacia nucleo_oscar.
    output logic       tecla_valida,
    output logic [3:0] tecla
);

    logic tecla_anterior;

    always_ff @(posedge clk) begin
        if (rst) begin
            tecla_anterior <= 1'b0;
            tecla_valida   <= 1'b0;
            tecla          <= 4'd0;
        end else begin
            tecla_anterior <= tecla_filtrada;

            // Por defecto, no hay una nueva pulsacion.
            tecla_valida <= 1'b0;

            // Detecta solamente el cambio de liberada a presionada.
            if (tecla_filtrada && !tecla_anterior) begin
                tecla_valida <= 1'b1;
                tecla        <= codigo_tecla;
            end
        end
    end

endmodule

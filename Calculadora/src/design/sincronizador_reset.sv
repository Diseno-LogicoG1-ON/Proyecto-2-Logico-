module sincronizador_reset (
    input  logic clk,
    input  logic reset_externo,

    output logic reset_sincronizado
);

    // Dos etapas consecutivas de sincronizacion.
    (* ASYNC_REG = "TRUE" *) logic reset_meta;
    (* ASYNC_REG = "TRUE" *) logic reset_sync;

    always_ff @(posedge clk) begin
        reset_meta <= reset_externo;
        reset_sync <= reset_meta;
    end

    assign reset_sincronizado = reset_sync;

endmodule
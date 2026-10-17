module control_fsm #(
    parameter logic [3:0] TECLA_CONFIRMAR = 4'hA,
    parameter logic [3:0] TECLA_CALCULAR  = 4'hB,
    parameter logic [3:0] TECLA_LIMPIAR   = 4'hC
) (
    input  logic clk,
    input  logic rst,

    input  logic       tecla_valida,
    input  logic [3:0] tecla,

    input  logic [1:0] cantidad_a,
    input  logic [1:0] cantidad_b,

    input  logic resultado_valido,

    output logic guardar_digito,
    output logic seleccionar_b,
    output logic limpiar,
    output logic solicitar_resta,

    output logic [1:0] seleccion_display,
    output logic [2:0] estado_debug
);

    // Los cinco estados de la calculadora.
    typedef enum logic [2:0] {
        INGRESO_A = 3'd0,
        INGRESO_B = 3'd1,
        SOLICITAR = 3'd2,
        ESPERAR   = 3'd3,
        MOSTRAR   = 3'd4
    } estado_t;

    estado_t estado;
    estado_t siguiente;

    // Registro del estado actual.
    always_ff @(posedge clk) begin
        if (rst)
            estado <= INGRESO_A;
        else
            estado <= siguiente;
    end

    // Proximo estado y señales de control.
    always_comb begin
        siguiente         = estado;
        guardar_digito    = 1'b0;
        seleccionar_b     = 1'b0;
        limpiar           = 1'b0;
        solicitar_resta   = 1'b0;
        seleccion_display = 2'd0;
        estado_debug      = estado;

        // Reset y tecla C tienen prioridad en cualquier estado.
        if (rst ||
            (tecla_valida && (tecla == TECLA_LIMPIAR))) begin

            limpiar   = 1'b1;
            siguiente = INGRESO_A;

        end else begin
            case (estado)

                INGRESO_A: begin
                    if (tecla_valida) begin
                        if ((tecla <= 4'd9) &&
                            (cantidad_a < 2'd3)) begin

                            guardar_digito = 1'b1;

                        end else if (
                            (tecla == TECLA_CONFIRMAR) &&
                            (cantidad_a != 2'd0)
                        ) begin
                            siguiente = INGRESO_B;
                        end
                    end
                end

                INGRESO_B: begin
                    seleccionar_b     = 1'b1;
                    seleccion_display = 2'd1;

                    if (tecla_valida) begin
                        if ((tecla <= 4'd9) &&
                            (cantidad_b < 2'd3)) begin

                            guardar_digito = 1'b1;

                        end else if (
                            (tecla == TECLA_CALCULAR) &&
                            (cantidad_b != 2'd0)
                        ) begin
                            siguiente = SOLICITAR;
                        end
                    end
                end

                SOLICITAR: begin
                    seleccion_display = 2'd1;
                    solicitar_resta   = 1'b1;
                    siguiente         = ESPERAR;
                end

                ESPERAR: begin
                    seleccion_display = 2'd1;

                    if (resultado_valido)
                        siguiente = MOSTRAR;
                end

                MOSTRAR: begin
                    seleccion_display = 2'd2;
                end

                default: begin
                    limpiar   = 1'b1;
                    siguiente = INGRESO_A;
                end

            endcase
        end
    end

endmodule
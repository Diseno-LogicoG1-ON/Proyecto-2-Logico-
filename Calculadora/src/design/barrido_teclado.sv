module barrido_teclado (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       pulso_barrido,
    input  logic [3:0] columnas_entrada,

    output logic [3:0] filas_activas,
    output logic       tecla_presionada,
    output logic [1:0] fila_detectada,
    output logic [1:0] columna_detectada
);

    // ==================================================
    // 1. SINCRONIZACION DE LAS COLUMNAS
    // ==================================================
    // Las entradas del teclado son asincronas.
    // Se utilizan dos flip-flops para sincronizarlas.

    logic [3:0] columnas_etapa1;
    logic [3:0] columnas_sincronizadas;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            columnas_etapa1        <= 4'b1111;
            columnas_sincronizadas <= 4'b1111;
        end
        else begin
            columnas_etapa1        <= columnas_entrada;
            columnas_sincronizadas <= columnas_etapa1;
        end
    end

    // ==================================================
    // 2. REGISTRO DE TECLAS POR FILA
    // ==================================================
    // Cada registro tiene 4 bits.
    // Un bit en 1 significa que una tecla de esa
    // fila esta presionada.
    //
    // Ejemplo:
    // teclas_fila1 = 4'b0010
    // Significa que la columna 1 de la fila 1
    // tiene una tecla presionada.

    logic [3:0] teclas_fila0;
    logic [3:0] teclas_fila1;
    logic [3:0] teclas_fila2;
    logic [3:0] teclas_fila3;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            filas_activas <= 4'b1110;

            teclas_fila0 <= 4'b0000;
            teclas_fila1 <= 4'b0000;
            teclas_fila2 <= 4'b0000;
            teclas_fila3 <= 4'b0000;
        end
        else if (pulso_barrido) begin

            // Guardar las teclas de la fila actual
            case (filas_activas)
                4'b1110: teclas_fila0 <= ~columnas_sincronizadas;
                4'b1101: teclas_fila1 <= ~columnas_sincronizadas;
                4'b1011: teclas_fila2 <= ~columnas_sincronizadas;
                4'b0111: teclas_fila3 <= ~columnas_sincronizadas;
                default: ;
            endcase

            // Cambiar a la siguiente fila
            case (filas_activas)
                4'b1110: filas_activas <= 4'b1101;
                4'b1101: filas_activas <= 4'b1011;
                4'b1011: filas_activas <= 4'b0111;
                4'b0111: filas_activas <= 4'b1110;
                default: filas_activas <= 4'b1110;
            endcase

        end
    end

    // ==================================================
    // 3. DETECCION DE FILA Y COLUMNA
    // ==================================================
    // Determina la posicion de una tecla presionada.
    // Si hay varias teclas, tiene prioridad la
    // fila de menor numero y luego la columna menor.

    logic [1:0] fila_seleccionada;
    logic [1:0] columna_seleccionada;

    logic [3:0] columnas_con_tecla;
    logic       hay_tecla;

    always_comb begin

        hay_tecla           = 1'b1;
        fila_seleccionada   = 2'd0;
        columnas_con_tecla  = teclas_fila0;

        // Buscar la fila con una tecla presionada
        if (teclas_fila0 != 4'b0000) begin
            fila_seleccionada  = 2'd0;
            columnas_con_tecla = teclas_fila0;
        end
        else if (teclas_fila1 != 4'b0000) begin
            fila_seleccionada  = 2'd1;
            columnas_con_tecla = teclas_fila1;
        end
        else if (teclas_fila2 != 4'b0000) begin
            fila_seleccionada  = 2'd2;
            columnas_con_tecla = teclas_fila2;
        end
        else if (teclas_fila3 != 4'b0000) begin
            fila_seleccionada  = 2'd3;
            columnas_con_tecla = teclas_fila3;
        end
        else begin
            hay_tecla = 1'b0;
        end

        // Buscar la columna con una tecla presionada
        if (columnas_con_tecla[0])
            columna_seleccionada = 2'd0;
        else if (columnas_con_tecla[1])
            columna_seleccionada = 2'd1;
        else if (columnas_con_tecla[2])
            columna_seleccionada = 2'd2;
        else
            columna_seleccionada = 2'd3;

    end

    // ==================================================
    // 4. REGISTROS DE SALIDA
    // ==================================================
    // Actualizar las salidas en el flanco positivo
    // del reloj.

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            tecla_presionada <= 1'b0;
            fila_detectada   <= 2'd0;
            columna_detectada <= 2'd0;
        end
        else begin
            tecla_presionada  <= hay_tecla;
            fila_detectada    <= fila_seleccionada;
            columna_detectada <= columna_seleccionada;
        end
    end

endmodule


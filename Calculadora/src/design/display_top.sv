module display_top #(
    parameter REFRESH_N = 18
)(
    input  logic       clk,
    input  logic       reset,
    input  logic [9:0] valor_bin,
    input  logic       signo,

    output logic [3:0] dig_sel,
    output logic [6:0] seg
);

    // ---------------------------------------
    // Senales internas
    // ---------------------------------------

    logic [11:0] valor_bcd;

    logic [3:0] centenas;
    logic [3:0] decenas;
    logic [3:0] unidades;

    logic [3:0] hex3;
    logic [3:0] hex2;
    logic [3:0] hex1;
    logic [3:0] hex0;

    logic [3:0] an_original;
    logic [7:0] sseg_original;

    // ---------------------------------------
    // CONVERSOR BINARIO A BCD
    // Codigo original
    // ---------------------------------------

    bcd_converter #(
        .N(10),
        .M(12)
    ) u_bcd (
        .input_bin(valor_bin),
        .output_bcd(valor_bcd)
    );

    // Separacion de los digitos BCD
    assign centenas = valor_bcd[11:8];
    assign decenas  = valor_bcd[7:4];
    assign unidades = valor_bcd[3:0];

    // ---------------------------------------
    // ADAPTACION DE LOS CUATRO DIGITOS
    // A = signo negativo
    // F = blanco
    // ---------------------------------------

    always_comb begin

        // Signo en el extremo izquierdo
        if (signo && valor_bin != 10'd0)
            hex3 = 4'hA;
        else
            hex3 = 4'hF;

        // Centenas
        if (centenas != 4'd0)
            hex2 = centenas;
        else
            hex2 = 4'hF;

        // Decenas
        if (centenas != 4'd0 ||
            decenas != 4'd0)
            hex1 = decenas;
        else
            hex1 = 4'hF;

        // Unidades siempre visibles
        hex0 = unidades;

    end

    // ---------------------------------------
    // MULTIPLEXOR ORIGINAL ADAPTADO
    // ---------------------------------------

    disp_hex_mux #(
        .N(REFRESH_N)
    ) u_mux (
        .clk(clk),
        .reset(reset),

        .hex3(hex3),
        .hex2(hex2),
        .hex1(hex1),
        .hex0(hex0),

        // Puntos decimales apagados
        .dp_in(4'b1111),

        .an(an_original),
        .sseg(sseg_original)
    );

    // ---------------------------------------
    // ADAPTACION DE POLARIDAD
    // Display catdo comun + NPN
    // ---------------------------------------

    // Registrar juntos seleccion y segmentos evita desalinearlos.
    // Se publica la decodificacion del ciclo anterior: latencia de un ciclo.
    // Durante reset se apagan todos los digitos y segmentos.
    always_ff @(posedge clk) begin
        if (reset) begin
            dig_sel <= 4'b0000;
            seg     <= 7'b0000000;
        end else begin
            dig_sel <= ~an_original;
            seg     <= ~sseg_original[6:0];
        end
    end

endmodule
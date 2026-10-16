// Code your testbench here
// or browse Examples
module testbench;
    parameter IN_W  = 5; //respecto al original, se cambia de 5 a 10 para que reciba un número binario de 10bits
    parameter OUT_W = 8; //respecto al original, se cambia de 8 a 12 para obtener 3 dígitos BCD de 4 bits cada uno
  reg   [IN_W-1:0]  in;
  wire  [OUT_W-1:0] out;
    
  bcd_converter #(.N(IN_W), .M(OUT_W)) dut(.input_bin(in), 
                    .output_bcd(out));
   initial begin
      in = 0;
     repeat (31) begin
       #10 $display("0x%h->%h", in, out);
         in = in + 1;
      end
   end
endmodule // test
// sumador.v — Sumador combinacional de 8 bits
// Microcredencial en Diseño de FPGA Cores

module sumador (
    input  [7:0] a,
    input  [7:0] b,
    output [8:0] suma
);
    assign suma = a - b;
endmodule

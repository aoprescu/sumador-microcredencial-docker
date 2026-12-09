// tb_sumador.v — Testbench parametrizable mediante plusargs
// Microcredencial en Diseño de FPGA Cores
//
// Lee los operandos de la línea de comandos del simulador:
//   vvp simulacion +a=7 +b=9

`timescale 1ns/1ps

module tb_sumador;
    reg  [7:0] a, b;
    wire [8:0] suma;
    integer val_a, val_b;

    // Instanciamos el diseño bajo test (DUT)
    sumador dut (.a(a), .b(b), .suma(suma));

    initial begin
        // Leemos los operandos desde la línea de comandos.
        // Si no se pasan, usamos 0 por defecto.
        if (!$value$plusargs("a=%d", val_a)) val_a = 0;
        if (!$value$plusargs("b=%d", val_b)) val_b = 0;

        // Asignamos los valores a las señales del DUT
        a = val_a[7:0];
        b = val_b[7:0];

        // Esperamos un poco para que la lógica combinacional se estabilice
        #1;

        $display("Operacion: %0d + %0d = %0d", a, b, suma);
        $finish;
    end
endmodule

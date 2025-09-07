
`timescale 1ns / 1ps




module alu_test_bench;
    reg [31:0] inp1,inp2;
    reg clk;
    reg [3:0] func;

    wire [31:0] fout;

    topmodule tp(inp1,inp2,func,clk,fout);

    initial begin
        clk=0;
        $monitor($time,"\tclk = %d \tinp1 = %d \tinp2 = %d \tfunc = %d \tfout=%d",clk,inp1,inp2,func,fout);

         
        
        #10 inp1=32'b00110000100010100011001101101001; inp2=32'b00110000100010100011001101101001;func=4'b0000;  clk=0;
        $display("addition\tfout= inp1+inp2\n");
      
        #20 inp1=25; inp2=50;func=4'b0000;  clk=0;
        $display("addition\tfout= inp1+inp2\n");

        
        #20 inp1=8'b11000010; inp2=8'b00000011;func=4'b0001;  clk=0;
        $display("subtraction\tfout= inp1-inp2\n");

        #20 inp1=8'b0011110; inp2=8'b00001011;func=4'b0010;  clk=0;
        $display("AND\tfout= inp1 AND inp2\n");

        #10 inp1=8'b11000010; inp2=8'b00000011;func=4'b0011;  clk=0;
        $display("OR\tfout= inp1 OR inp2\n");

        #10 inp1=8'b11000010; inp2=8'b00000011;func=4'b0100;  clk=0;
        $display("XOR\tfout= inp1 XOR inp2\n");

        #10 inp1=8'b11000010; inp2=8'b00000011;func=4'b0101;  clk=0;
        $display("NOT\tfout= ~inp1\n");

        #10 inp1=8'b0000110; inp2=8'b00000001;func=4'b0110;  clk=0;
        $display("right shift logical\tfout= inp1>>1\n");

        #10 inp1=8'b0000110; inp2=8'b00000001;func=4'b0111;  clk=0;
        $display("left shift arithmetic\tfout= inp1<<1\n");

        #10 inp1=8'b0000110; inp2=8'b00000001;func=4'b1000;  clk=0;
        $display("right shift arithmetic\tfout= inp1>>1\n");



        #10 $finish;
    end


    always
			#5 clk = !clk;

endmodule

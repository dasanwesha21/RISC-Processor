`timescale 1ns / 1ps


module carry_look_ahead(p, g, c, c_in, c_out);

    // Inputs and Outputs
    input [3:0] p, g;
    input c_in;
    output [3:0] c;
    output c_out;

    // Carry-bit computations (Carry-chain)
    assign c[0] = c_in;
    assign c[1] = g[0] | (p[0] & c_in);
    assign c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c_in);
    assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c_in);
    assign c_out = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]) | (p[3] & p[2] & p[1] & p[0] & c_in);

endmodule

module CLA_4_bit(a,b, cin, sum,cout);
    input [3:0] a,b;
    input cin;
    output [3:0] sum;
    output cout;
    
    wire [3:0] p,g,c;
    
    assign p=a^b;
    assign g=a&b;

    assign c[0]=cin;
    assign c[1]= g[0]|(p[0]&c[0]);
    assign c[2]= g[1] | (p[1]&g[0]) | p[1]&p[0]&c[0];
    assign c[3]= g[2] | (p[2]&g[1]) | p[2]&p[1]&g[0] | p[2]&p[1]&p[0]&c[0];
    assign cout= g[3] | (p[3]&g[2]) | p[3]&p[2]&g[1] | p[3]&p[2]&p[1]&g[0] | p[3]&p[2]&p[1]&p[0]&c[0];
    assign sum=p^c;

endmodule

module CLA_16_bit(a,b, cin, sum,cout);
    input [15:0] a,b;
    input cin;
    output [15:0] sum;
    output cout;
    wire c1,c2,c3;
    
    CLA_4_bit cla1 (.a(a[3:0]), .b(b[3:0]), .cin(cin), .sum(sum[3:0]), .cout(c1));
    CLA_4_bit cla2 (.a(a[7:4]), .b(b[7:4]), .cin(c1), .sum(sum[7:4]), .cout(c2));
    CLA_4_bit cla3(.a(a[11:8]), .b(b[11:8]), .cin(c2), .sum(sum[11:8]), .cout(c3));
    CLA_4_bit cla4(.a(a[15:12]), .b(b[15:12]), .cin(c3), .sum(sum[15:12]), .cout(cout));
  
endmodule

module adder_32_bit (a, b, sum);

    input [31:0] a, b;
    wire c,cout;
    output [31:0] sum;

    wire carry;

    CLA_16_bit cla1 (.a(a[15:0]), .b(b[15:0]), .cin(0), .sum(sum[15:0]), .cout(c));
  CLA_16_bit cla2 (.a(a[31:16]), .b(b[31:16]), .cin(c), .sum(sum[31:16]), .cout(cout));

endmodule

//complementer
module complement(inp1,fout);
    input [31:0] inp1;
    output [31:0] fout;
    assign   fout=~inp1;
endmodule


//OR implementation
module get_or(inp1,inp2,fout);
    input [31:0] inp1,inp2;
    output [31:0] fout;
    assign fout = inp1 | inp2;
endmodule

//XOR implementation
module get_xor(inp1,inp2,fout);
    input [31:0] inp1,inp2;
    output [31:0] fout;
    assign fout = inp1 ^ inp2;
endmodule

//AND module
module get_and(inp1,inp2,fout);
    input [31:0] inp1,inp2;
    output [31:0] fout;
    assign fout = inp1 & inp2;
endmodule

module left_shift_arithmetic(inp1,shamt,fout);
    input [31:0] inp1;
    input shamt;
    output [31:0] fout;
    assign fout = inp1 << shamt;
endmodule

module right_shift_arithmetic(inp1,shamt,fout);
    input [31:0] inp1;
    input shamt;
    output [31:0] fout;
    assign fout = inp1 >> shamt;
    assign fout[31]=inp1[31];
endmodule

module right_shift_logical(inp1,shamt,fout);
    input [31:0] inp1;
    input shamt;
    output [31:0] fout;
    assign fout = inp1 >> shamt;
endmodule

//subtractor using complement and adder
module sub(inp1,inp2,fout);
    input [31:0] inp1,inp2;
    output [31:0] fout;
    wire[31:0] cmp_inp2,cmptwo;
    wire cout;
    parameter ONE=1;

    complement cp(inp2,cmp_inp2);
    adder_32_bit addone(1,cmp_inp2,cmptwo);
    adder_32_bit add_complement(inp1,cmptwo,fout);

endmodule



module topmodule (inp1,inp2,func,clk,fout);
    input [31:0] inp1,inp2;
    input clk;
    input [3:0] func;
    output [31:0] fout; reg [31:0] fout;

    wire [31:0] add_result,complement_result,or_result,xor_result,and_result,left_shift_arithmetic_result,sub_result,right_shift_arithmetic_result,right_shift_logical_result;

    complement CP(.inp1(inp1),.fout(complement_result));
    adder_32_bit A(inp1,inp2,add_result);
    sub S(inp1,inp2,sub_result);
    get_or OR(inp1,inp2,or_result);
    get_xor XOR(inp1,inp2,xor_result);
    get_and AND(inp1,inp2,and_result);
    left_shift_arithmetic LS(inp1,inp2[0],left_shift_arithmetic_result);
    right_shift_arithmetic RS(inp1,inp2[0],right_shift_arithmetic_result);
    right_shift_logical RSL(inp1,inp2[0],right_shift_logical_result);


    always @(posedge clk)
        begin
            case (func)
                4'b0000: fout = add_result;
                4'b0001: fout = sub_result;
                4'b0010: fout = and_result;
                4'b0011: fout = or_result;
                4'b0100: fout = xor_result;
                4'b0101: fout = complement_result;
                4'b0110: fout = right_shift_logical_result;
                4'b0111: fout = left_shift_arithmetic_result;
                4'b1000: fout = right_shift_arithmetic_result;
            endcase
        end
    

endmodule
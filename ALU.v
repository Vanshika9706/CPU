// ALU for RV32I CPU (combinational)
// Inputs : a, b      - 32-bit operands (b is rs2 or the immediate, chosen outside)
//          alu_op    - 4-bit control code from the decoder
// Output : result    - 32-bit result
module alu (
    input  [31:0] a,
    input  [31:0] b,
    input  [3:0]  alu_op,
    output reg [31:0] result
);

    // ALU operation codes (the decoder must use the same values)
    localparam [3:0] ALU_ADD   = 4'b0000;
    localparam [3:0] ALU_SUB   = 4'b0001;
    localparam [3:0] ALU_XOR   = 4'b0010;
    localparam [3:0] ALU_OR    = 4'b0011;
    localparam [3:0] ALU_AND   = 4'b0100;
    localparam [3:0] ALU_SLL   = 4'b0101;
    localparam [3:0] ALU_SRL   = 4'b0110;
    localparam [3:0] ALU_SRA   = 4'b0111;
    localparam [3:0] ALU_SLT   = 4'b1000;
    localparam [3:0] ALU_SLTU  = 4'b1001;
    localparam [3:0] ALU_PASSB = 4'b1010;   // used by LUI

    always_comb begin
        case (alu_op)
            ALU_ADD:   result = a + b;
            ALU_SUB:   result = a - b;
            ALU_XOR:   result = a ^ b;
            ALU_OR:    result = a | b;
            ALU_AND:   result = a & b;
            ALU_SLL:   result = a << b[4:0];
            ALU_SRL:   result = a >> b[4:0];
            ALU_SRA:   result = $signed(a) >>> b[4:0];
            ALU_SLT:   result = {31'b0, $signed(a) < $signed(b)};
            ALU_SLTU:  result = {31'b0, a < b};
            ALU_PASSB: result = b;
            default:   result = 32'b0;
        endcase
    end

endmodule
module id_ex_dual (
    input  logic clk, reset,

    // ===== Dados =====
    input  logic [31:0] RD0_1D, RD0_2D,
    input  logic [31:0] RD1_1D, RD1_2D,
    input  logic [31:0] ImmExt0D, ImmExt1D,
    input  logic [31:0] PCD, PCPlus4D,

    // DESTINOS
    input  logic [4:0]  rd0D, rd1D,

    // SOURCE REGISTERS
    input  logic [4:0]  rs0_1D, rs0_2D,
    input  logic [4:0]  rs1_1D, rs1_2D,

    // ===== Controle =====
    input  logic [3:0]  ALUControl0D, ALUControl1D,  
    input  logic        ALUSrc0D, ALUSrc1D,
    input  logic        RegWrite0D, RegWrite1D,
    input  logic [1:0]  ResultSrc0D, ResultSrc1D,
    input  logic        MemWrite0D, MemWrite1D,
	input logic         Branch0D, Jump0D,
	input logic [2:0] funct3D,
	input flush,

    // ===== Saídas =====
    output logic [31:0] RD0_1E, RD0_2E,
    output logic [31:0] RD1_1E, RD1_2E,
    output logic [31:0] ImmExt0E, ImmExt1E,
    output logic [31:0] PCE, PCPlus4E,

    output logic [4:0]  rd0E, rd1E,

    // SOURCE REGISTERS PIPELINED
    output logic [4:0]  rs0_1E, rs0_2E,
    output logic [4:0]  rs1_1E, rs1_2E,

    output logic [3:0]  ALUControl0E, ALUControl1E,  
    output logic        ALUSrc0E, ALUSrc1E,
    output logic        RegWrite0E, RegWrite1E,
    output logic [1:0]  ResultSrc0E, ResultSrc1E,
    output logic        MemWrite0E, MemWrite1E,
	output logic Branch0E, Jump0E,
	output logic [2:0] funct3E
);

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        RD0_1E <= 32'b0; RD0_2E <= 32'b0;
        RD1_1E <= 32'b0; RD1_2E <= 32'b0;
        ImmExt0E <= 32'b0; ImmExt1E <= 32'b0;
        PCE <= 32'b0; PCPlus4E <= 32'b0;

        rd0E <= 5'b0; rd1E <= 5'b0;

        rs0_1E <= 5'b0; rs0_2E <= 5'b0;
        rs1_1E <= 5'b0; rs1_2E <= 5'b0;

        ALUControl0E <= 4'b0; ALUControl1E <= 4'b0;  
        ALUSrc0E <= 1'b0; ALUSrc1E <= 1'b0;
        RegWrite0E <= 1'b0; RegWrite1E <= 1'b0;
        ResultSrc0E <= 2'b0; ResultSrc1E <= 2'b0;
        MemWrite0E <= 1'b0; MemWrite1E <= 1'b0;
		Branch0E <= 1'b0; Jump0E <= 1'b0;
		funct3E <= 3'b0;
    end
	else if (flush) begin
        RD0_1E <= 32'b0; RD0_2E <= 32'b0;
        RD1_1E <= 32'b0; RD1_2E <= 32'b0;
        ImmExt0E <= 32'b0; ImmExt1E <= 32'b0;
        PCE <= 32'b0; PCPlus4E <= 32'b0;

        rd0E <= 5'b0; rd1E <= 5'b0;

        rs0_1E <= 5'b0; rs0_2E <= 5'b0;
        rs1_1E <= 5'b0; rs1_2E <= 5'b0;

        ALUControl0E <= 4'b0; ALUControl1E <= 4'b0;  
        ALUSrc0E <= 1'b0; ALUSrc1E <= 1'b0;
        RegWrite0E <= 1'b0; RegWrite1E <= 1'b0;
        ResultSrc0E <= 2'b0; ResultSrc1E <= 2'b0;
        MemWrite0E <= 1'b0; MemWrite1E <= 1'b0;
		Branch0E <= 1'b0; Jump0E <= 1'b0;
		funct3E <= 3'b0;
    end
    else begin
        RD0_1E <= RD0_1D; RD0_2E <= RD0_2D;
        RD1_1E <= RD1_1D; RD1_2E <= RD1_2D;
        ImmExt0E <= ImmExt0D; ImmExt1E <= ImmExt1D;
        PCE <= PCD; PCPlus4E <= PCPlus4D;

        rd0E <= rd0D; rd1E <= rd1D;

        rs0_1E <= rs0_1D; rs0_2E <= rs0_2D;
        rs1_1E <= rs1_1D; rs1_2E <= rs1_2D;

        ALUControl0E <= ALUControl0D;
        ALUControl1E <= ALUControl1D;
        ALUSrc0E <= ALUSrc0D; ALUSrc1E <= ALUSrc1D;
        RegWrite0E <= RegWrite0D; RegWrite1E <= RegWrite1D;
        ResultSrc0E <= ResultSrc0D; ResultSrc1E <= ResultSrc1D;
        MemWrite0E <= MemWrite0D; MemWrite1E <= MemWrite1D;
		Branch0E <= Branch0D; Jump0E <= Jump0D;
		funct3E <= funct3D;
    end
end

endmodule
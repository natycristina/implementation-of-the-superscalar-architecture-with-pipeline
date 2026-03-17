module ex_mem_dual (
    input  logic clk, reset,

    input  logic [31:0] ALUResult0E, ALUResult1E,
    input  logic [31:0] WriteData0E, WriteData1E,
    input  logic [31:0] PCPlus4E,

    input  logic [4:0]  rd0E, rd1E,

    input  logic        RegWrite0E, RegWrite1E,
    input  logic [1:0]  ResultSrc0E, ResultSrc1E,
    input  logic        MemWrite0E, MemWrite1E,

    output logic [31:0] ALUResult0M, ALUResult1M,
    output logic [31:0] WriteData0M, WriteData1M,
    output logic [31:0] PCPlus4M,

    output logic [4:0]  rd0M, rd1M,

    output logic        RegWrite0M, RegWrite1M,
    output logic [1:0]  ResultSrc0M, ResultSrc1M,
    output logic        MemWrite0M, MemWrite1M
);

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        ALUResult0M <= 0; ALUResult1M <= 0;
        WriteData0M <= 0; WriteData1M <= 0;
        PCPlus4M <= 0;
        rd0M <= 0; rd1M <= 0;
        RegWrite0M <= 0; RegWrite1M <= 0;
        ResultSrc0M <= 0; ResultSrc1M <= 0;
        MemWrite0M <= 0; MemWrite1M <= 0;
    end else begin
        ALUResult0M <= ALUResult0E; ALUResult1M <= ALUResult1E;
        WriteData0M <= WriteData0E; WriteData1M <= WriteData1E;
        PCPlus4M <= PCPlus4E;
        rd0M <= rd0E; rd1M <= rd1E;
        RegWrite0M <= RegWrite0E; RegWrite1M <= RegWrite1E;
        ResultSrc0M <= ResultSrc0E; ResultSrc1M <= ResultSrc1E;
        MemWrite0M <= MemWrite0E; MemWrite1M <= MemWrite1E;
    end
end

endmodule
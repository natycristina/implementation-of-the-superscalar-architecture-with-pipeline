module mem_wb_dual (
    input  logic clk, reset,

    input  logic [31:0] ReadData0M, ReadData1M,
    input  logic [31:0] ALUResult0M, ALUResult1M,
    input  logic [31:0] PCPlus4M,

    input  logic [4:0]  rd0M, rd1M,

    input  logic        RegWrite0M, RegWrite1M,
    input  logic [1:0]  ResultSrc0M, ResultSrc1M,

    output logic [31:0] ReadData0W, ReadData1W,
    output logic [31:0] ALUResult0W, ALUResult1W,
    output logic [31:0] PCPlus4W,

    output logic [4:0]  rd0W, rd1W,

    output logic        RegWrite0W, RegWrite1W,
    output logic [1:0]  ResultSrc0W, ResultSrc1W
);

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        ReadData0W <= 0; ReadData1W <= 0;
        ALUResult0W <= 0; ALUResult1W <= 0;
        PCPlus4W <= 0;
        rd0W <= 0; rd1W <= 0;
        RegWrite0W <= 0; RegWrite1W <= 0;
        ResultSrc0W <= 0; ResultSrc1W <= 0;
    end else begin
        ReadData0W <= ReadData0M; ReadData1W <= ReadData1M;
        ALUResult0W <= ALUResult0M; ALUResult1W <= ALUResult1M;
        PCPlus4W <= PCPlus4M;
        rd0W <= rd0M; rd1W <= rd1M;
        RegWrite0W <= RegWrite0M; RegWrite1W <= RegWrite1M;
        ResultSrc0W <= ResultSrc0M; ResultSrc1W <= ResultSrc1M;
    end
end

endmodule
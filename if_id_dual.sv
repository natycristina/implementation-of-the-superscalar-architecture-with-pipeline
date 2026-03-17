module if_id_dual (
    input  logic clk, reset,
    input  logic enable,
    input  logic flush,

    input  logic [31:0] PCF,
    input  logic [31:0] PCPlus4F,
    input  logic [31:0] PCPlus8F,
    input  logic [31:0] Instr0F,
    input  logic [31:0] Instr1F,

    output logic [31:0] PCD,
    output logic [31:0] PCPlus4D,
    output logic [31:0] PCPlus8D,
    output logic [31:0] Instr0D,
    output logic [31:0] Instr1D
);

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        PCD       <= 0;
        PCPlus4D  <= 0;
        PCPlus8D  <= 0;
        Instr0D   <= 32'h00000013;
        Instr1D   <= 32'h00000013;
    end
    else if (flush) begin
        PCD       <= 0;
        PCPlus4D  <= 0;
        PCPlus8D  <= 0;
        Instr0D   <= 32'h00000013;
        Instr1D   <= 32'h00000013;
    end
    else if (enable) begin
        PCD       <= PCF;
        PCPlus4D  <= PCPlus4F;
        PCPlus8D  <= PCPlus8F;
        Instr0D   <= Instr0F;
        Instr1D   <= Instr1F;
    end
end

endmodule
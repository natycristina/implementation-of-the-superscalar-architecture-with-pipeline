module datapath_dual_pipeline(
    input  logic clk, reset,

    // Sinais de Controle (Decode)
    input  logic [1:0] ResultSrc0, ImmSrc0,
    input  logic ALUSrc0, RegWrite0,
    input  logic [3:0] ALUControl0,
	input logic        MemWrite0,

    input  logic [1:0] ResultSrc1, ImmSrc1,
    input  logic ALUSrc1, RegWrite1,
    input  logic [3:0] ALUControl1,
	input logic       MemWrite1,
	input Branch0,
	input Jump0,
	

    output logic [31:0] PC,

    input  logic [31:0] Instr0F, Instr1F,
    input  logic [31:0] ReadData0, ReadData1,

    output logic [31:0] ALUResult0, ALUResult1,
    output logic [31:0] WriteData0, WriteData1,
	output logic MemWrite0_out, MemWrite1_out,
	output logic [31:0] Instr0D_out,
    output logic [31:0] Instr1D_out,
	output logic [1:0] ResultSrc0M_out,
    output logic [1:0] ResultSrc1M_out
	
);

////////////////////////////////////////////////////
// FETCH & PC LOGIC
////////////////////////////////////////////////////
logic [31:0] PCF, PCNext, PCPlus4F, PCPlus8F;
assign PC = PCF;

assign PCPlus4F = PCF + 32'd4;
assign PCPlus8F = PCF + 32'd8;

// O PCTarget no pipeline vem do estágio Execute (E)

always_ff @(posedge clk or posedge reset) begin
    if (reset) PCF <= 0;
    else       PCF <= PCNext;
end

////////////////////////////////////////////////////
// HAZARD UNIT 
////////////////////////////////////////////////////
logic dual_ok, stall1, flush1;
assign stall1 = ~dual_ok;

hazard_unit hu(
    .inst1_op (Instr0F[6:0]),
    .inst1_rs1(Instr0F[19:15]),
    .inst1_rs2(Instr0F[24:20]),
    .inst1_rd (Instr0F[11:7]),
    .inst1_is_muldiv_op(1'b0),

    .inst2_op (Instr1F[6:0]),
    .inst2_rs1(Instr1F[19:15]),
    .inst2_rs2(Instr1F[24:20]),
    .inst2_rd (Instr1F[11:7]),
    .inst2_is_muldiv_op(1'b0),

    .dual_ok(dual_ok),
    .flush_instr2(flush1)
);

////////////////////////////////////////////////////
// HOLDING REGISTER & INSTR1 SELECTION
////////////////////////////////////////////////////
logic hold_valid;
logic [31:0] hold_instr;
localparam logic [31:0] NOP = 32'h00000013;

logic [31:0] Instr1Eff;

// Seleção da Instrução 1
always_comb begin
    if (flush1)
        Instr1Eff = NOP;
    else if (stall1)
        Instr1Eff = NOP;
    else if (hold_valid)
        Instr1Eff = hold_instr;
    else
        Instr1Eff = Instr1F;
end

//Holding Register
always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        hold_valid <= 0;
        hold_instr <= 0;
    end else begin
        if (flush1) begin
            hold_valid <= 1'b0;
            hold_instr <= 32'b0;
        end else if (stall1) begin
            hold_valid <= 1'b1;
            hold_instr <= Instr1F;
        end else if (hold_valid) begin
            hold_valid <= 1'b0;
        end
    end
end

////////////////////////////////////////////////////
// IF / ID
////////////////////////////////////////////////////
logic [31:0] PCD, PCPlus4D, PCPlus8D;
logic [31:0] Instr0D, Instr1D;

if_id_dual ifid (
    .clk(clk),
    .reset(reset),
    .enable(1'b1),
    .flush(PCSrc0E),

    .PCF(PCF),
    .PCPlus4F(PCPlus4F),
    .PCPlus8F(PCPlus8F),

    .Instr0F(Instr0F),
    .Instr1F(Instr1Eff),

    .PCD(PCD),
    .PCPlus4D(PCPlus4D),
    .PCPlus8D(PCPlus8D),
    .Instr0D(Instr0D),
    .Instr1D(Instr1D)
);

assign Instr0D_out = Instr0D;
assign Instr1D_out = Instr1D;

////////////////////////////////////////////////////
// DECODE
////////////////////////////////////////////////////
logic [31:0] RD0_1D, RD0_2D, RD1_1D, RD1_2D;
logic [31:0] ImmExt0D, ImmExt1D;

regfile_dual rf(
    .clk(clk),
    .we1(RegWriteW0),
    .we2(RegWriteW1),

    .a1(Instr0D[19:15]),
    .a2(Instr0D[24:20]),
    .a3(Instr1D[19:15]),
    .a4(Instr1D[24:20]),

    .wdA(rdW0),
    .wdB(rdW1),
    .wd1(ResultW0),
    .wd2(ResultW1),

    .rd1(RD0_1D),
    .rd2(RD0_2D),
    .rd3(RD1_1D),
    .rd4(RD1_2D)
);

extend ext0 (Instr0D[31:7], ImmSrc0, ImmExt0D);
extend ext1 (Instr1D[31:7], ImmSrc1, ImmExt1D);

////////////////////////////////////////////////////
// ID / EX
////////////////////////////////////////////////////
logic [3:0] ALUControl0D, ALUControl1D;
logic ALUSrc0D, RegWrite0D;
logic ALUSrc1D, RegWrite1D;
logic [1:0] ResultSrc0D, ResultSrc1D;
logic Branch0D, Jump0D;

logic [31:0] RD0_1E, RD0_2E, RD1_1E, RD1_2E;
logic [31:0] ImmExt0E, ImmExt1E;
logic [31:0] PCE, PCPlus4E;
logic PCSrc0E;

logic [4:0] rd0E, rd1E;
logic [4:0] rs0_1E, rs0_2E;
logic [4:0] rs1_1E, rs1_2E;

logic [3:0] ALUControl0E, ALUControl1E;
logic ALUSrc0E, ALUSrc1E;
logic RegWrite0E, RegWrite1E;
logic [1:0] ResultSrc0E, ResultSrc1E;
logic MemWrite0E, MemWrite1E;
logic Branch0E, Jump0E;
logic [2:0] funct3E;

assign ALUControl0D = ALUControl0;
assign ALUControl1D = ALUControl1;

assign ALUSrc0D = ALUSrc0;
assign ALUSrc1D = ALUSrc1;

assign RegWrite0D = RegWrite0;
assign RegWrite1D = RegWrite1;
assign Branch0D = Branch0;
assign Jump0D = Jump0;

assign ResultSrc0D = ResultSrc0;
assign ResultSrc1D = ResultSrc1;

assign PCSrc0E = Jump0E || (Branch0E & ((funct3E == 3'b000 && Zero0E)  ||  // beq
                                   (funct3E == 3'b001 && ~Zero0E) || // bne
                                   (funct3E == 3'b100 && LT0E)    || // blt
                                   (funct3E == 3'b101 && ~LT0E)));   // bge


id_ex_dual idex (
    .clk(clk),
    .reset(reset),

    .RD0_1D(RD0_1D),
    .RD0_2D(RD0_2D),
    .RD1_1D(RD1_1D),
    .RD1_2D(RD1_2D),

    .ImmExt0D(ImmExt0D),
    .ImmExt1D(ImmExt1D),

    .PCD(PCD),
    .PCPlus4D(PCPlus4D),

    .rd0D(Instr0D[11:7]),
    .rd1D(Instr1D[11:7]),

    .rs0_1D(Instr0D[19:15]),
    .rs0_2D(Instr0D[24:20]),
    .rs1_1D(Instr1D[19:15]),
    .rs1_2D(Instr1D[24:20]),

    .ALUControl0D(ALUControl0D),
    .ALUControl1D(ALUControl1D),

    .ALUSrc0D(ALUSrc0D),
    .ALUSrc1D(ALUSrc1D),

    .RegWrite0D(RegWrite0D),
    .RegWrite1D(RegWrite1D),

    .ResultSrc0D(ResultSrc0D),
    .ResultSrc1D(ResultSrc1D),

    .MemWrite0D(MemWrite0),
    .MemWrite1D(MemWrite1),
	.Branch0D(Branch0D), 
	.Jump0D(Jump0D),
	.funct3D(Instr0D[14:12]),
	.flush(PCSrc0E),

    .RD0_1E(RD0_1E),
    .RD0_2E(RD0_2E),
    .RD1_1E(RD1_1E),
    .RD1_2E(RD1_2E),

    .ImmExt0E(ImmExt0E),
    .ImmExt1E(ImmExt1E),

    .PCE(PCE),
    .PCPlus4E(PCPlus4E),

    .rd0E(rd0E),
    .rd1E(rd1E),

    .rs0_1E(rs0_1E),
    .rs0_2E(rs0_2E),
    .rs1_1E(rs1_1E),
    .rs1_2E(rs1_2E),

    .ALUControl0E(ALUControl0E),
    .ALUControl1E(ALUControl1E),

    .ALUSrc0E(ALUSrc0E),
    .ALUSrc1E(ALUSrc1E),

    .RegWrite0E(RegWrite0E),
    .RegWrite1E(RegWrite1E),

    .ResultSrc0E(ResultSrc0E),
    .ResultSrc1E(ResultSrc1E),

    .MemWrite0E(MemWrite0E),
    .MemWrite1E(MemWrite1E),
	.Branch0E(Branch0E), 
	.Jump0E(Jump0E),
	.funct3E(funct3E)
);

////////////////////////////////////////////////////
// FORWARDING
////////////////////////////////////////////////////
logic [2:0] ForwardA0, ForwardB0, ForwardA1, ForwardB1;

forwarding_unit_dual fwd(

    // SLOT 0
    .rs1E0(rs0_1E),
    .rs2E0(rs0_2E),

    .rdM0(rdM0),
    .RegWriteM0(RegWriteM0),

    .rdW0(rdW0),
    .RegWriteW0(RegWriteW0),

    .rdM1(rdM1),
    .RegWriteM1(RegWriteM1),

    .rdW1(rdW1),
    .RegWriteW1(RegWriteW1),

    // SLOT 1
    .rs1E1(rs1_1E),
    .rs2E1(rs1_2E),

    // OUTPUTS
    .ForwardA0(ForwardA0),
    .ForwardB0(ForwardB0),
    .ForwardA1(ForwardA1),
    .ForwardB1(ForwardB1)
);

////////////////////////////////////////////////////
// EXECUTE MUXES
////////////////////////////////////////////////////
logic [31:0] SrcA0, SrcB0, SrcA1, SrcB1;
logic [31:0] WriteData0E, WriteData1E;

always_comb begin
    ////////////////////////////
    // SLOT 0 - A
    ////////////////////////////
    case (ForwardA0)
        3'b000: SrcA0 = RD0_1E;
        3'b001: SrcA0 = ResultM0;
		3'b010: SrcA0 = ResultM1;
        3'b011: SrcA0 = ResultW0;
        3'b100: SrcA0 = ResultW1;
        default: SrcA0 = RD0_1E;
    endcase

    ////////////////////////////
    // SLOT 0 - B (WriteData)
    ////////////////////////////
    case (ForwardB0)
        3'b000: WriteData0E = RD0_2E;
        3'b001: WriteData0E = ResultM0;
        3'b010: WriteData0E = ResultM1;
        3'b011: WriteData0E = ResultW0;
        3'b100: WriteData0E = ResultW1;
        default: WriteData0E = RD0_2E;
    endcase

    SrcB0 = ALUSrc0E ? ImmExt0E : WriteData0E;
end

always_comb begin
    case (ForwardA1)
        3'b000: SrcA1 = RD1_1E;
        3'b001: SrcA1 = ResultM0;
        3'b010: SrcA1 = ResultM1;
        3'b011: SrcA1 = ResultW0;
        3'b100: SrcA1 = ResultW1;
        default: SrcA1 = RD1_1E;
    endcase

    //////////////////////////////////////////////////
    // SLOT 1 - B (WriteData)
    //////////////////////////////////////////////////
    case (ForwardB1)
        3'b000: WriteData1E = RD1_2E;
        3'b001: WriteData1E = ResultM0;
        3'b010: WriteData1E = ResultM1;
        3'b011: WriteData1E = ResultW0;
        3'b100: WriteData1E = ResultW1;
        default: WriteData1E = RD1_2E;
    endcase

    SrcB1 = ALUSrc1E ? ImmExt1E : WriteData1E;
end

logic [31:0] ALUResult0E, ALUResult1E;
////////////////////////////////////////////////////
// EXECUTE
////////////////////////////////////////////////////
logic Zero0E, LT0E;
logic Zero1E, LT1E;
alu alu0(SrcA0, SrcB0, ALUControl0E, ALUResult0E, Zero0E, LT0E);
alu alu1(SrcA1, SrcB1, ALUControl1E, ALUResult1E, Zero1E, LT1E);

////////////////////////////////////////////////////
// EX / MEM
////////////////////////////////////////////////////
logic [31:0] ALUResultM0, ALUResultM1;
logic [31:0] WriteData0M, WriteData1M;
logic [31:0] PCPlus4M;
logic [4:0] rdM0, rdM1;
logic RegWriteM0, RegWriteM1;
logic [1:0] ResultSrc0M, ResultSrc1M;
logic MemWrite0M, MemWrite1M;

ex_mem_dual exmem(
    .clk(clk),
    .reset(reset),

    .ALUResult0E(ALUResult0E),
    .ALUResult1E(ALUResult1E),
    .WriteData0E(WriteData0E),
    .WriteData1E(WriteData1E),
    .PCPlus4E(PCPlus4E),

    .rd0E(rd0E),
    .rd1E(rd1E),

    .RegWrite0E(RegWrite0E),
    .RegWrite1E(RegWrite1E),

    .ResultSrc0E(ResultSrc0E),
    .ResultSrc1E(ResultSrc1E),

    .MemWrite0E(MemWrite0E),
    .MemWrite1E(MemWrite1E),

    .ALUResult0M(ALUResultM0),
    .ALUResult1M(ALUResultM1),
    .WriteData0M(WriteData0M),
    .WriteData1M(WriteData1M),
    .PCPlus4M(PCPlus4M),

    .rd0M(rdM0),
    .rd1M(rdM1),

    .RegWrite0M(RegWriteM0),
    .RegWrite1M(RegWriteM1),

    .ResultSrc0M(ResultSrc0M),
    .ResultSrc1M(ResultSrc1M),

    .MemWrite0M(MemWrite0M),
    .MemWrite1M(MemWrite1M)
);

assign ALUResult0 = ALUResultM0;
assign ALUResult1 = ALUResultM1;

assign WriteData0 = WriteData0M;
assign WriteData1 = WriteData1M;

assign MemWrite0_out = MemWrite0M;
assign MemWrite1_out = MemWrite1M;

assign ResultSrc0M_out = ResultSrc0M;
assign ResultSrc1M_out = ResultSrc1M;

////////////////////////////////////////////////////
// MEM / WB
////////////////////////////////////////////////////
logic [31:0] ReadData0W, ReadData1W;
logic [31:0] ALUResult0W, ALUResult1W;
logic [31:0] PCPlus4W;
logic [4:0] rdW0, rdW1;
logic RegWriteW0, RegWriteW1;
logic [1:0] ResultSrc0W, ResultSrc1W;
logic [31:0] ReadData0M, ReadData1M;

assign ReadData0M = ReadData0;
assign ReadData1M = ReadData1;

logic [31:0] ResultM0, ResultM1;

assign ResultM0 = ResultSrc0M ? ReadData0M : ALUResultM0;
assign ResultM1 = ResultSrc1M ? ReadData1M : ALUResultM1;

mem_wb_dual memwb(
    .clk(clk),
    .reset(reset),

    .ReadData0M(ReadData0M),
    .ReadData1M(ReadData1M),

    .ALUResult0M(ALUResultM0),
    .ALUResult1M(ALUResultM1),
    .PCPlus4M(PCPlus4M),

    .rd0M(rdM0),
    .rd1M(rdM1),

    .RegWrite0M(RegWriteM0),
    .RegWrite1M(RegWriteM1),

    .ResultSrc0M(ResultSrc0M),
    .ResultSrc1M(ResultSrc1M),

    .ReadData0W(ReadData0W),
    .ReadData1W(ReadData1W),

    .ALUResult0W(ALUResult0W),
    .ALUResult1W(ALUResult1W),
    .PCPlus4W(PCPlus4W),

    .rd0W(rdW0),
    .rd1W(rdW1),

    .RegWrite0W(RegWriteW0),
    .RegWrite1W(RegWriteW1),

    .ResultSrc0W(ResultSrc0W),
    .ResultSrc1W(ResultSrc1W)
);

////////////////////////////////////////////////////

// WRITEBACK
////////////////////////////////////////////////////
logic [31:0] ResultW0, ResultW1;

assign ResultW0 =
    (ResultSrc0W == 2'b00) ? ALUResult0W :
    (ResultSrc0W == 2'b01) ? ReadData0W :
                              PCPlus4W;

assign ResultW1 =
    (ResultSrc1W == 2'b00) ? ALUResult1W :
    (ResultSrc1W == 2'b01) ? ReadData1W :
                              PCPlus4W;
							  
////////////////////////////////////////////////////
// PC LOGIC
////////////////////////////////////////////////////
logic [31:0] PCTarget;
assign PCTarget = PCE + ImmExt0E;

always_comb begin
    if (PCSrc0E)
        PCNext = PCTarget;

    else if (dual_ok)
        PCNext = PCPlus8F;   // duas instruções emitidas

    else
        PCNext = PCPlus4F;   // apenas uma
end

endmodule
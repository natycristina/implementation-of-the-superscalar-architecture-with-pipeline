module riscvsingle_dual (
    input  logic        clk, reset,

    output logic [31:0] PC,
    input  logic [31:0] Instr0, Instr1,
    output logic        MemWrite0, MemWrite1,
    output logic [31:0] ALUResult0, WriteData0, ALUResult1, WriteData1,
    input  logic [31:0] ReadData0, ReadData1,
	output logic [1:0] ResultSrc0M_out,
	output logic [1:0] ResultSrc1M_out
);

  // sinais de controle instr0
  logic [1:0] ResultSrc0, ImmSrc0;
  logic       ALUSrc0, RegWrite0, Jump0;
  logic [3:0] ALUControl0;

  // sinais de controle instr1
  logic [1:0] ResultSrc1, ImmSrc1;
  logic       ALUSrc1, RegWrite1;
  logic [3:0] ALUControl1;
  
  logic MemWrite0D, MemWrite1D, Branch0;
  logic MemWrite0M, MemWrite1M;
  
logic [31:0] Instr0D;
logic [31:0] Instr1D;

  // === Controladores ===
  controller c0(
      .op        (Instr0D[6:0]),
      .funct3    (Instr0D[14:12]),
      .funct7b5  (Instr0D[30]),
      .funct7    (Instr0D[31:25]),
      .ResultSrc (ResultSrc0),
      .MemWrite  (MemWrite0D),
	  .Branch    (Branch0),
      .ALUSrc    (ALUSrc0),
      .RegWrite  (RegWrite0),
      .Jump      (Jump0),
      .ImmSrc    (ImmSrc0),
      .ALUControl(ALUControl0)
  );

  controller c1(
      .op        (Instr1D[6:0]),
      .funct3    (Instr1D[14:12]),
      .funct7b5  (Instr1D[30]),
      .funct7    (Instr1D[31:25]),
      .ResultSrc (ResultSrc1),
      .MemWrite  (MemWrite1D),
	  .Branch    (),
      .ALUSrc    (ALUSrc1),
      .RegWrite  (RegWrite1),
      .Jump      (),
      .ImmSrc    (ImmSrc1),
      .ALUControl(ALUControl1)
  );

  // === Datapath Dual ===
  datapath_dual_pipeline dp(
      .clk(clk), .reset(reset),

      // instr0
      .ResultSrc0(ResultSrc0),
      .ImmSrc0(ImmSrc0),
      .ALUSrc0(ALUSrc0),
      .RegWrite0(RegWrite0),
      .ALUControl0(ALUControl0),
	  .MemWrite0 (MemWrite0D),

      // instr1
      .ResultSrc1(ResultSrc1),
      .ImmSrc1(ImmSrc1),
      .ALUSrc1(ALUSrc1),
      .RegWrite1(RegWrite1),
      .ALUControl1(ALUControl1),
	  .MemWrite1 (MemWrite1D),
	  .Branch0 (Branch0),
	  .Jump0 (Jump0),


      // outputs
      .PC(PC),
      .Instr0F(Instr0), .Instr1F(Instr1),

      // data memory
      .ReadData0(ReadData0), .ReadData1(ReadData1),
      .ALUResult0(ALUResult0), .ALUResult1(ALUResult1),
      .WriteData0(WriteData0), .WriteData1(WriteData1),
	  .MemWrite0_out(MemWrite0M), .MemWrite1_out(MemWrite1M),
	  .Instr0D_out(Instr0D), .Instr1D_out(Instr1D), 
	  .ResultSrc0M_out(ResultSrc0M_out),
      .ResultSrc1M_out(ResultSrc1M_out)
  );
  
  assign MemWrite0 = MemWrite0M;
  assign MemWrite1 = MemWrite1M;

endmodule
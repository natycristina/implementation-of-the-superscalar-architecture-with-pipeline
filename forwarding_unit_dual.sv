module forwarding_unit_dual (

    // SLOT 0
    input  logic [4:0] rs1E0,
    input  logic [4:0] rs2E0,

    input  logic [4:0] rdM0,
    input  logic       RegWriteM0,
    input  logic [4:0] rdW0,
    input  logic       RegWriteW0,

    input  logic [4:0] rdM1,
    input  logic       RegWriteM1,
    input  logic [4:0] rdW1,
    input  logic       RegWriteW1,

    // SLOT 1
    input  logic [4:0] rs1E1,
    input  logic [4:0] rs2E1,

    // SAÍDAS
    output logic [2:0] ForwardA0,
    output logic [2:0] ForwardB0,
    output logic [2:0] ForwardA1,
    output logic [2:0] ForwardB1
);

//////////////////////////////////////////////////////////
// SLOT 0
//////////////////////////////////////////////////////////

always_comb begin
    // defaults
    ForwardA0 = 3'b000;
    ForwardB0 = 3'b000;

    // ========= A0 =========
    if (RegWriteM0 && rdM0 != 0 && rdM0 == rs1E0)
        ForwardA0 = 3'b001;        // M0
    else if (RegWriteM1 && rdM1 != 0 && rdM1 == rs1E0)
        ForwardA0 = 3'b010;        // M1
    else if (RegWriteW0 && rdW0 != 0 && rdW0 == rs1E0)
        ForwardA0 = 3'b011;        // W0
    else if (RegWriteW1 && rdW1 != 0 && rdW1 == rs1E0)
        ForwardA0 = 3'b100;        // W1

    // ========= B0 =========
    if (RegWriteM0 && rdM0 != 0 && rdM0 == rs2E0)
        ForwardB0 = 3'b001;
    else if (RegWriteM1 && rdM1 != 0 && rdM1 == rs2E0)
        ForwardB0 = 3'b010;
    else if (RegWriteW0 && rdW0 != 0 && rdW0 == rs2E0)
        ForwardB0 = 3'b011;
    else if (RegWriteW1 && rdW1 != 0 && rdW1 == rs2E0)
        ForwardB0 = 3'b100;
end

//////////////////////////////////////////////////////////
// SLOT 1
//////////////////////////////////////////////////////////

always_comb begin
    ForwardA1 = 3'b000;
    ForwardB1 = 3'b000;

    // ========= A1 =========
    if (RegWriteM0 && rdM0 != 0 && rdM0 == rs1E1)
        ForwardA1 = 3'b001;
    else if (RegWriteM1 && rdM1 != 0 && rdM1 == rs1E1)
        ForwardA1 = 3'b010;
    else if (RegWriteW0 && rdW0 != 0 && rdW0 == rs1E1)
        ForwardA1 = 3'b011;
    else if (RegWriteW1 && rdW1 != 0 && rdW1 == rs1E1)
        ForwardA1 = 3'b100;

    // ========= B1 =========
    if (RegWriteM0 && rdM0 != 0 && rdM0 == rs2E1)
        ForwardB1 = 3'b001;
    else if (RegWriteM1 && rdM1 != 0 && rdM1 == rs2E1)
        ForwardB1 = 3'b010;
    else if (RegWriteW0 && rdW0 != 0 && rdW0 == rs2E1)
        ForwardB1 = 3'b011;
    else if (RegWriteW1 && rdW1 != 0 && rdW1 == rs2E1)
        ForwardB1 = 3'b100;
end

endmodule
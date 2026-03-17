module regfile_dual(
    input  logic        clk,
    input  logic        we1, we2,
    input  logic [4:0]  a1, a2, a3, a4,   // 4 leituras
    input  logic [4:0]  wdA, wdB,         // 2 destinos
    input  logic [31:0] wd1, wd2,         // 2 dados
    output logic [31:0] rd1, rd2, rd3, rd4
);

logic [31:0] rf[31:0];

//////////////////////////////////////////////////////////
// ESCRITA
//////////////////////////////////////////////////////////
initial begin
    integer i;
    for(i=0;i<32;i=i+1)
        rf[i] = 0;
end

always_ff @(posedge clk) begin
    if (we1 && wdA != 0)
        rf[wdA] <= wd1;

    if (we2 && wdB != 0 && wdB != wdA)
        rf[wdB] <= wd2;
end

//////////////////////////////////////////////////////////
// LEITURA COM BYPASS WB → DECODE
//////////////////////////////////////////////////////////

assign rd1 =
    (a1 == 0) ? 32'b0 :
    (we1 && wdA == a1) ? wd1 :
    (we2 && wdB == a1) ? wd2 :
    rf[a1];

assign rd2 =
    (a2 == 0) ? 32'b0 :
    (we1 && wdA == a2) ? wd1 :
    (we2 && wdB == a2) ? wd2 :
    rf[a2];

assign rd3 =
    (a3 == 0) ? 32'b0 :
    (we1 && wdA == a3) ? wd1 :
    (we2 && wdB == a3) ? wd2 :
    rf[a3];

assign rd4 =
    (a4 == 0) ? 32'b0 :
    (we1 && wdA == a4) ? wd1 :
    (we2 && wdB == a4) ? wd2 :
    rf[a4];

endmodule
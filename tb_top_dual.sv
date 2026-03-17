
// Testebench para top_dual, Processador RISC-V Superscalar

module tb_top_dual();
	logic        clk, reset;
	logic [31:0] PC_DBG;
	logic [31:0] Instr0_DBG, Instr1_DBG;
    logic [31:0] WriteData0, DataAdr0, WriteData1, DataAdr1;
    logic        MemWrite0, MemWrite1;
	
	// Instanciar processaodor RISC-V a ser testado (top_dual):
	top_dual dut(clk, reset, PC_DBG, Instr0_DBG, Instr1_DBG, WriteData0, DataAdr0, WriteData1, DataAdr1, MemWrite0, MemWrite1);
	
	// Reset inicial
	initial
	begin
		reset <= 1; # 10; reset <= 0;
	end
	
	// Gerar pulsos de Clock
	always
	begin
		clk <= 1; # 5; clk <= 0; # 5;
	end
	
	 // ---> GERAR VCD (apenas 1 vez!) <---
    initial begin
        $dumpfile("riscv-superscalar.vcd");   // cria o arquivo
        $dumpvars(0, tb_top_dual);     // registra todos os sinais deste módulo pra baixo
    end

	
	
	// ---> CONTAGEM DE CICLOS <---
    integer ciclos = 0;
    parameter NUM_CICLOS = 100;

    always @(negedge clk) begin
        ciclos <= ciclos + 1;
        if (ciclos == NUM_CICLOS) begin
            // $display("Simulacao encerrada apos %0d ciclos.", NUM_CICLOS);
            $finish;
        end
    end
	
	// Verificar resultados
	//always @(negedge clk)
	//begin
	//	// $display("clock tick");
	//	if(MemWrite) begin
	//		if(DataAdr == 100 & WriteData == 25) begin
	//			$display("\n ====> SIMULACAO CORRETA \n ");
	//		end 
	//		else if (DataAdr != 96) begin
	//				$display("SIMULACAO FALHOU");
	//			end
	//	end
	//end
	
endmodule
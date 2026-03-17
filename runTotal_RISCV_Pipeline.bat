@echo off
REM Script de automação para Icarus Verilog e GTKWave

set DESIGN_FILES=adder.sv alu.sv aludec.sv aluExtraInst.sv controller.sv ^
datapath_dual_pipeline.sv ^
if_id_dual.sv id_ex_dual.sv ex_mem_dual.sv mem_wb_dual.sv forwarding_unit_dual.sv ^
dmem.sv extend.sv flopr.sv hazard_unit.sv imem_dual.sv maindec.sv mux2.sv mux3.sv ^
regfile_dual.sv riscvsingle_dual.sv top_dual.sv tb_top_dual.sv

set SIM_OUTPUT=riscv-superscalar_sim
set VCD_FILE=riscv-superscalar.vcd
set GTKW_FILE=riscv-superscalar.gtkw  


cls
echo ========================================
echo 0. Limpeza de Arquivos Anteriores...
echo ========================================
if exist %SIM_OUTPUT% del %SIM_OUTPUT%
if exist %VCD_FILE% del %VCD_FILE%
echo [OK] Arquivos temporarios (executavel de simulacao e VCD) removidos, se existirem.

echo.
echo ========================================
echo 1. Compilando o Projeto Verilog...
echo ========================================

REM opção -g2012 para compilar System Verilog

iverilog -g2012 -o %SIM_OUTPUT% %DESIGN_FILES%

REM Verifica se a compilação foi bem-sucedida
if errorlevel 1 (
    echo.
    echo [ERRO FATAL] ERRO DE COMPILACAO. Verifique os arquivos Verilog.
    goto :end
)
echo [OK] Compilacao concluida com sucesso. O executavel de simulacao (%SIM_OUTPUT%) foi gerado.


REM Remover comentário abaixo p/ executar apenas compilação:
REM goto :end


echo.
echo ========================================
echo 2. Executando a Simulacao...
echo ========================================
vvp %SIM_OUTPUT%

timeout /t 1 >nul

if exist %VCD_FILE% (
	echo .
    echo [OK] Simulacao concluida com sucesso. O arquivo VCD %VCD_FILE% foi gerado.
) else (
    echo.
    echo [ERRO FATAL] O arquivo de formas de onda %VCD_FILE% nao foi gerado. Verifique a diretiva $dumpfile no seu testbench.
    goto :end
)

REM Remover comentário abaixo p/ executar apenas até a simulação:
REM goto :end

echo.
echo ========================================
echo 3. Abrindo Formas de Onda no GTKWave...
echo ========================================

REM Usar um ou outro abaixo:
REM Usar o GTKW_FILE para abrir com as formas de onda salvas anteriormente, após a primeira vez:

REM C:\iverilog\gtkwave\bin\gtkwave %VCD_FILE%
C:\iverilog\gtkwave\bin\gtkwave %GTKW_FILE%

echo [INFO] Abrindo o GTKWave. Feche a janela do GTKWave para finalizar o script.

:end
echo.
echo ========================================
echo Fim do script.
pause
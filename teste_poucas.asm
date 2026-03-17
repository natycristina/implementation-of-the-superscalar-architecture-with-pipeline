addi x2, x0, 5         # x2 = 5
addi x3, x0, 12        # x3 = 12
addi x7, x3, -1        # x7 = x3 - 1 = 11
or   x4, x7, x2        #x4 = 15
and  x5, x3, x4        # x5 = 12
andi x6, x3, 7         # x6 = x3 AND 7 = 12 & 7 = 4  

bne x5, x3, end       

add  x3, x3, x4   #x3= 27
     
beq  x5, x6, end       

end:
addi x1, x0, 5         # x1 = x0 + 5 = 5
add  x2, x2, x6        # x2 = 5 + 4 = 9
beq  x1, x6, end
mul  x2, x2, x7        # x2 = 9 * 11 = 99
add x7, x7, x6 # x7= 15
sw x7, 4(x5) #mem[16] = 15
lw x2, 16(x0)  #x2= 15
div x2, x2, x1 #x2= 15/5 = 3
add x25, x7, x5  #x25= 27

done: beq x2, x2, done

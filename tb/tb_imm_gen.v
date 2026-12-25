`timescale 1ns/1ps

// Testbench cho imm_gen: so imm_out voi gia tri mong doi cua tung lenh mau.
// Ma may cua lenh mau duoc tao bang script ma hoa doc lap, khong tinh tay.

module tb_imm_gen;

    reg  [31:0] instr;
    reg  [2:0]  imm_sel_i;
    wire [31:0] imm_out;

    integer errors;
    integer total;

    imm_gen dut (
        .instr_i   (instr[31:7]),
        .imm_sel_i (imm_sel_i),
        .imm_out   (imm_out)
    );

    task check;
        input [31:0]  t_instr;
        input [2:0]   t_sel;
        input [31:0]  expected;
        input [8*24:1] name;
        begin
            instr     = t_instr;
            imm_sel_i = t_sel;
            #10;
            total = total + 1;
            if (imm_out !== expected) begin
                errors = errors + 1;
                $display("FAIL t=%0t %0s: instr=%h sel=%b imm_out=%h, mong doi %h",
                         $time, name, t_instr, t_sel, imm_out, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("tb_imm_gen.vcd");
        $dumpvars(0, tb_imm_gen);

        errors    = 0;
        total     = 0;
        instr     = 32'd0;
        imm_sel_i = 3'd0;

        check(32'hFFF30293, 3'd0, 32'hFFFFFFFF, "addi x5,x6,-1");
        check(32'h7FF00093, 3'd0, 32'h000007FF, "addi x1,x0,2047");
        check(32'h80012183, 3'd0, 32'hFFFFF800, "lw x3,-2048(x2)");
        check(32'hFE512C23, 3'd1, 32'hFFFFFFF8, "sw x5,-8(x2)");
        check(32'h06120223, 3'd1, 32'h00000064, "sb x1,100(x4)");
        check(32'hFE000EE3, 3'd2, 32'hFFFFFFFC, "beq x0,x0,-4");
        check(32'h00209463, 3'd2, 32'h00000008, "bne x1,x2,+8");
        check(32'h8020C063, 3'd2, 32'hFFFFF000, "blt x1,x2,-4096");
        check(32'h123450B7, 3'd3, 32'h12345000, "lui x1,0x12345");
        check(32'hFFFFF117, 3'd3, 32'hFFFFF000, "auipc x2,0xFFFFF");
        check(32'hFF1FF0EF, 3'd4, 32'hFFFFFFF0, "jal x1,-16");
        check(32'h0010006F, 3'd4, 32'h00000800, "jal x0,+2048");
        check(32'h800000EF, 3'd4, 32'hFFF00000, "jal x1,-1048576");
        check(32'hFFF30293, 3'd5, 32'h00000000, "sel 101 -> 0");
        check(32'hFF1FF0EF, 3'd7, 32'h00000000, "sel 111 -> 0");

        if (errors == 0)
            $display("PASS: All %0d imm_gen tests passed.", total);
        else
            $display("FAIL: %0d/%0d checks failed.", errors, total);

        #10;
        $stop;
        $finish;
    end

endmodule

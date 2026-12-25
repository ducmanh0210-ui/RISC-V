`timescale 1ns/1ps
`default_nettype none

module imm_gen (
    input  wire [31:7] instr_i,     
    input  wire [2:0]  imm_sel_i,   
    output reg  [31:0] imm_out      
);

    localparam [2:0]
        IMM_I = 3'b000,
        IMM_S = 3'b001,
        IMM_B = 3'b010,
        IMM_U = 3'b011,
        IMM_J = 3'b100;

    always @(*) begin
        case (imm_sel_i)
            // I: imm[11:0] = instr[31:20]
            IMM_I: imm_out = {{20{instr_i[31]}}, instr_i[31:20]};

            // S: imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
            IMM_S: imm_out = {{20{instr_i[31]}}, instr_i[31:25], instr_i[11:7]};

            // B: imm[12|10:5|4:1|11] = instr[31|30:25|11:8|7], imm[0] = 0
            IMM_B: imm_out = {{19{instr_i[31]}}, instr_i[31], instr_i[7],
                              instr_i[30:25], instr_i[11:8], 1'b0};

            // U: imm[31:12] = instr[31:12], imm[11:0] = 0
            IMM_U: imm_out = {instr_i[31:12], 12'b0};

            // J: imm[20|10:1|11|19:12] = instr[31|30:21|20|19:12], imm[0] = 0
            IMM_J: imm_out = {{11{instr_i[31]}}, instr_i[31], instr_i[19:12],
                              instr_i[20], instr_i[30:21], 1'b0};

            // R-type va gia tri du phong: khong co immediate
            default: imm_out = 32'd0;
        endcase
    end

endmodule

`default_nettype wire

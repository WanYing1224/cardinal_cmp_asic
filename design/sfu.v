////////////////////////////////////////////////////////////////////////////
// Module: sfu
// Description: Special Function Unit (SFU) for Cardinal CPU
//              - Executes VDIV (op=14), VMOD (op=15), VSQRT (op=18)
//              - Variable-width execution based on WW (8b, 16b, 32b, 64b)
//              - Unsigned integer operations
//              - Big-Endian indexing [0:63]
////////////////////////////////////////////////////////////////////////////

module sfu (
    input  [0:4]  alu_op,     // 14: VDIV, 15: VMOD, 18: VSQRT
    input  [0:1]  ww,         // 00: 8b, 01: 16b, 10: 32b, 11: 64b
    input  [0:63] rA_data,    // Dividend / Sqrt Radicand
    input  [0:63] rB_data,    // Divisor
    output reg [0:63] sfu_out
);

// -----------------------------------------------------------------
// Width-Specialized Unsigned Integer Square Root Functions
// -----------------------------------------------------------------
function [0:63] sqrt64;
    input [0:63] rad;
    reg [0:63] q;
    reg [0:65] rem;
    reg [0:65] trial;
    integer j;
    begin
        q   = 64'd0;
        rem = 66'd0;
        for (j = 31; j >= 0; j = j - 1) begin
            rem   = (rem << 2) | {64'd0, ((rad >> (2 * j)) & 64'd3)};
            trial = {q, 2'b01};
            if (rem >= trial) begin
                rem = rem - trial;
                q   = (q << 1) | 64'd1;
            end 
            else begin
                q   = q << 1;
            end
        end
        sqrt64 = q;
    end
endfunction

function [0:31] sqrt32;
    input [0:31] rad;
    reg [0:31] q;
    reg [0:33] rem;
    reg [0:33] trial;
    integer j;
    begin
        q   = 32'd0;
        rem = 34'd0;
        for (j = 15; j >= 0; j = j - 1) begin
            rem   = (rem << 2) | {32'd0, ((rad >> (2 * j)) & 32'd3)};
            trial = {q, 2'b01};
            if (rem >= trial) begin
                rem = rem - trial;
                q   = (q << 1) | 32'd1;
            end 
            else begin
                q   = q << 1;
            end
        end
        sqrt32 = q;
    end
endfunction

function [0:15] sqrt16;
    input [0:15] rad;
    reg [0:15] q;
    reg [0:17] rem;
    reg [0:17] trial;
    integer j;
    begin
        q   = 16'd0;
        rem = 18'd0;
        for (j = 7; j >= 0; j = j - 1) begin
            rem   = (rem << 2) | {16'd0, ((rad >> (2 * j)) & 16'd3)};
            trial = {q, 2'b01};
            if (rem >= trial) begin
                rem = rem - trial;
                q   = (q << 1) | 16'd1;
            end 
            else begin
                q   = q << 1;
            end
        end
        sqrt16 = q;
    end
endfunction

function [0:7] sqrt8;
    input [0:7] rad;
    reg [0:7] q;
    reg [0:9] rem;
    reg [0:9] trial;
    integer j;
    begin
        q   = 8'd0;
        rem = 10'd0;
        for (j = 3; j >= 0; j = j - 1) begin
            rem   = (rem << 2) | {8'd0, ((rad >> (2 * j)) & 8'd3)};
            trial = {q, 2'b01};
            if (rem >= trial) begin
                rem = rem - trial;
                q   = (q << 1) | 8'd1;
            end 
            else begin
                q   = q << 1;
            end
        end
        sqrt8 = q;
    end
endfunction

// -----------------------------------------------------------------
// Shared Lane Operands & Results
//   Unit 0 (64b): Lane 0 in 8b/16b/32b/64b modes
//   Unit 4 (32b): Lane 4 in 8b/16b/32b modes
//   Unit 2 (16b): Lane 2 in 8b/16b modes
//   Unit 6 (16b): Lane 6 in 8b/16b modes
//   Units 1, 3, 5, 7 (8b): Lanes 1, 3, 5, 7 in 8b mode
// -----------------------------------------------------------------
reg  [0:63] inA_u0, inB_u0;
reg  [0:31] inA_u4, inB_u4;
reg  [0:15] inA_u2, inB_u2;
reg  [0:15] inA_u6, inB_u6;
wire [0:7]  inA_u1, inB_u1;
wire [0:7]  inA_u3, inB_u3;
wire [0:7]  inA_u5, inB_u5;
wire [0:7]  inA_u7, inB_u7;

assign inA_u1 = rA_data[8:15];
assign inB_u1 = rB_data[8:15];
assign inA_u3 = rA_data[24:31];
assign inB_u3 = rB_data[24:31];
assign inA_u5 = rA_data[40:47];
assign inB_u5 = rB_data[40:47];
assign inA_u7 = rA_data[56:63];
assign inB_u7 = rB_data[56:63];

// Zero-extend active sub-word slices for shared units
always @(*) begin
    case (ww)
        2'b00: begin
            inA_u0 = {56'd0, rA_data[0:7]};
            inB_u0 = {56'd0, rB_data[0:7]};
            inA_u4 = {24'd0, rA_data[32:39]};
            inB_u4 = {24'd0, rB_data[32:39]};
            inA_u2 = {8'd0,  rA_data[16:23]};
            inB_u2 = {8'd0,  rB_data[16:23]};
            inA_u6 = {8'd0,  rA_data[48:55]};
            inB_u6 = {8'd0,  rB_data[48:55]};
        end
        2'b01: begin
            inA_u0 = {48'd0, rA_data[0:15]};
            inB_u0 = {48'd0, rB_data[0:15]};
            inA_u4 = {16'd0, rA_data[32:47]};
            inB_u4 = {16'd0, rB_data[32:47]};
            inA_u2 = rA_data[16:31];
            inB_u2 = rB_data[16:31];
            inA_u6 = rA_data[48:63];
            inB_u6 = rB_data[48:63];
        end
        2'b10: begin
            inA_u0 = {32'd0, rA_data[0:31]};
            inB_u0 = {32'd0, rB_data[0:31]};
            inA_u4 = rA_data[32:63];
            inB_u4 = rB_data[32:63];
            inA_u2 = 16'd0;
            inB_u2 = 16'd1;
            inA_u6 = 16'd0;
            inB_u6 = 16'd1;
        end
        2'b11: begin
            inA_u0 = rA_data[0:63];
            inB_u0 = rB_data[0:63];
            inA_u4 = 32'd0;
            inB_u4 = 32'd1;
            inA_u2 = 16'd0;
            inB_u2 = 16'd1;
            inA_u6 = 16'd0;
            inB_u6 = 16'd1;
        end
        default: begin
            inA_u0 = 64'd0;
            inB_u0 = 64'd1;
            inA_u4 = 32'd0;
            inB_u4 = 32'd1;
            inA_u2 = 16'd0;
            inB_u2 = 16'd1;
            inA_u6 = 16'd0;
            inB_u6 = 16'd1;
        end
    endcase
end

// Shared Division & Modulo Datapaths (1x64b, 1x32b, 2x16b, 4x8b)
reg [0:63] div_u0, mod_u0;
reg [0:31] div_u4, mod_u4;
reg [0:15] div_u2, mod_u2;
reg [0:15] div_u6, mod_u6;
reg [0:7]  div_u1, mod_u1;
reg [0:7]  div_u3, mod_u3;
reg [0:7]  div_u5, mod_u5;
reg [0:7]  div_u7, mod_u7;

reg        z_u0, z_u4, z_u2, z_u6, z_u1, z_u3, z_u5, z_u7;
reg [0:63] b_safe_u0;
reg [0:31] b_safe_u4;
reg [0:15] b_safe_u2, b_safe_u6;
reg [0:7]  b_safe_u1, b_safe_u3, b_safe_u5, b_safe_u7;

always @(*) begin
    z_u0      = (inB_u0 == 64'd0);
    b_safe_u0 = z_u0 ? 64'd1 : inB_u0;
    div_u0    = z_u0 ? 64'hFFFF_FFFF_FFFF_FFFF : (inA_u0 / b_safe_u0);
    mod_u0    = z_u0 ? inA_u0 : (inA_u0 % b_safe_u0);

    z_u4      = (inB_u4 == 32'd0);
    b_safe_u4 = z_u4 ? 32'd1 : inB_u4;
    div_u4    = z_u4 ? 32'hFFFF_FFFF : (inA_u4 / b_safe_u4);
    mod_u4    = z_u4 ? inA_u4 : (inA_u4 % b_safe_u4);

    z_u2      = (inB_u2 == 16'd0);
    b_safe_u2 = z_u2 ? 16'd1 : inB_u2;
    div_u2    = z_u2 ? 16'hFFFF : (inA_u2 / b_safe_u2);
    mod_u2    = z_u2 ? inA_u2 : (inA_u2 % b_safe_u2);

    z_u6      = (inB_u6 == 16'd0);
    b_safe_u6 = z_u6 ? 16'd1 : inB_u6;
    div_u6    = z_u6 ? 16'hFFFF : (inA_u6 / b_safe_u6);
    mod_u6    = z_u6 ? inA_u6 : (inA_u6 % b_safe_u6);

    z_u1      = (inB_u1 == 8'd0);
    b_safe_u1 = z_u1 ? 8'd1 : inB_u1;
    div_u1    = z_u1 ? 8'hFF : (inA_u1 / b_safe_u1);
    mod_u1    = z_u1 ? inA_u1 : (inA_u1 % b_safe_u1);

    z_u3      = (inB_u3 == 8'd0);
    b_safe_u3 = z_u3 ? 8'd1 : inB_u3;
    div_u3    = z_u3 ? 8'hFF : (inA_u3 / b_safe_u3);
    mod_u3    = z_u3 ? inA_u3 : (inA_u3 % b_safe_u3);

    z_u5      = (inB_u5 == 8'd0);
    b_safe_u5 = z_u5 ? 8'd1 : inB_u5;
    div_u5    = z_u5 ? 8'hFF : (inA_u5 / b_safe_u5);
    mod_u5    = z_u5 ? inA_u5 : (inA_u5 % b_safe_u5);

    z_u7      = (inB_u7 == 8'd0);
    b_safe_u7 = z_u7 ? 8'd1 : inB_u7;
    div_u7    = z_u7 ? 8'hFF : (inA_u7 / b_safe_u7);
    mod_u7    = z_u7 ? inA_u7 : (inA_u7 % b_safe_u7);
end

// Shared Square-Root Datapaths (1x64b, 1x32b, 2x16b, 4x8b)
wire [0:63] sqrt_u0;
wire [0:31] sqrt_u4;
wire [0:15] sqrt_u2, sqrt_u6;
wire [0:7]  sqrt_u1, sqrt_u3, sqrt_u5, sqrt_u7;

assign sqrt_u0 = sqrt64(inA_u0);
assign sqrt_u4 = sqrt32(inA_u4);
assign sqrt_u2 = sqrt16(inA_u2);
assign sqrt_u6 = sqrt16(inA_u6);
assign sqrt_u1 = sqrt8(inA_u1);
assign sqrt_u3 = sqrt8(inA_u3);
assign sqrt_u5 = sqrt8(inA_u5);
assign sqrt_u7 = sqrt8(inA_u7);

// Output Assembly
always @(*) begin
    sfu_out = 64'h0000_0000_0000_0000;

    case (alu_op)
        // VDIV: Unsigned Integer Division (rA / rB)
        5'd14: begin
            case (ww)
                2'b00: begin
                    sfu_out[0:7]   = div_u0[56:63];
                    sfu_out[8:15]  = div_u1;
                    sfu_out[16:23] = div_u2[8:15];
                    sfu_out[24:31] = div_u3;
                    sfu_out[32:39] = div_u4[24:31];
                    sfu_out[40:47] = div_u5;
                    sfu_out[48:55] = div_u6[8:15];
                    sfu_out[56:63] = div_u7;
                end
                2'b01: begin
                    sfu_out[0:15]  = div_u0[48:63];
                    sfu_out[16:31] = div_u2;
                    sfu_out[32:47] = div_u4[16:31];
                    sfu_out[48:63] = div_u6;
                end
                2'b10: begin
                    sfu_out[0:31]  = div_u0[32:63];
                    sfu_out[32:63] = div_u4;
                end
                2'b11: begin
                    sfu_out[0:63]  = div_u0;
                end
                default: begin
                    sfu_out = 64'h0000_0000_0000_0000;
                end
            endcase
        end

        // VMOD: Unsigned Integer Modulo (rA % rB)
        5'd15: begin
            case (ww)
                2'b00: begin
                    sfu_out[0:7]   = mod_u0[56:63];
                    sfu_out[8:15]  = mod_u1;
                    sfu_out[16:23] = mod_u2[8:15];
                    sfu_out[24:31] = mod_u3;
                    sfu_out[32:39] = mod_u4[24:31];
                    sfu_out[40:47] = mod_u5;
                    sfu_out[48:55] = mod_u6[8:15];
                    sfu_out[56:63] = mod_u7;
                end
                2'b01: begin
                    sfu_out[0:15]  = mod_u0[48:63];
                    sfu_out[16:31] = mod_u2;
                    sfu_out[32:47] = mod_u4[16:31];
                    sfu_out[48:63] = mod_u6;
                end
                2'b10: begin
                    sfu_out[0:31]  = mod_u0[32:63];
                    sfu_out[32:63] = mod_u4;
                end
                2'b11: begin
                    sfu_out[0:63]  = mod_u0;
                end
                default: begin
                    sfu_out = 64'h0000_0000_0000_0000;
                end
            endcase
        end

        // VSQRT: Unsigned Integer Square Root floor(sqrt(rA))
        5'd18: begin
            case (ww)
                2'b00: begin
                    sfu_out[0:7]   = sqrt_u0[56:63];
                    sfu_out[8:15]  = sqrt_u1;
                    sfu_out[16:23] = sqrt_u2[8:15];
                    sfu_out[24:31] = sqrt_u3;
                    sfu_out[32:39] = sqrt_u4[24:31];
                    sfu_out[40:47] = sqrt_u5;
                    sfu_out[48:55] = sqrt_u6[8:15];
                    sfu_out[56:63] = sqrt_u7;
                end
                2'b01: begin
                    sfu_out[0:15]  = sqrt_u0[48:63];
                    sfu_out[16:31] = sqrt_u2;
                    sfu_out[32:47] = sqrt_u4[16:31];
                    sfu_out[48:63] = sqrt_u6;
                end
                2'b10: begin
                    sfu_out[0:31]  = sqrt_u0[32:63];
                    sfu_out[32:63] = sqrt_u4;
                end
                2'b11: begin
                    sfu_out[0:63]  = sqrt_u0;
                end
                default: begin
                    sfu_out = 64'h0000_0000_0000_0000;
                end
            endcase
        end

        default: begin
            sfu_out = 64'h0000_0000_0000_0000;
        end
    endcase
end

endmodule

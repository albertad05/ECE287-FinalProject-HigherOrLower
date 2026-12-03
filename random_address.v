module random_address (
    input clk,
    input rst,
    input en,
    output reg [5:0] rand_out,
    output reg valid
);

    reg [5:0] lfsr;
    wire feedback = lfsr[5] ^ lfsr[4];
    wire [5:0] next_lfsr = {lfsr[4:0], feedback};

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            lfsr     <= 6'h1D;
            rand_out <= 6'd1;
            valid    <= 1'b0;
        end else begin
            lfsr <= next_lfsr;
				
				valid    <= 1'b0;
				if (en) begin
					if (next_lfsr >= 6'd0 && next_lfsr <= 6'd51) begin
						 rand_out <= next_lfsr;
						 valid    <= 1'b1;
					end
				end
        end
    end

endmodule
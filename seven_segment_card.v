module seven_segment_card(
	input wire[3:0]i,
	output reg[6:0]o
);

// HEX out - rewire DE1
//  ---0---
// |       |
// 5       1
// |       |
//  ---6---
// |       |
// 4       2
// |       |
//  ---3---

always @(*)
begin
	case (i)	     // 6543210
		4'd0:  o = 7'b0001000;
		4'd1:  o = 7'b0100100;
		4'd2:  o = 7'b0110000;
		4'd3:  o = 7'b0011001;
		4'd4:  o = 7'b0010010;
		4'd5:  o = 7'b0000010;
		4'd6:  o = 7'b1111000;
		4'd7:  o = 7'b0000000;
		4'd8:  o = 7'b0011000;
		4'd9:  o = 7'b1000000;
		4'd10: o = 7'b1100001;
		4'd11: o = 7'b1000110;
		4'd12: o = 7'b0001001;
		default: o = 7'b1111111;
	endcase
end

endmodule
module seven_segment_suit(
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
	case (i)	    // abcdefg
		4'd0: o = 7'b0010010;
		4'd1: o = 7'b1000110;
		4'd2: o = 7'b0001001;
		4'd3: o = 7'b0100001;
		default: o = 7'b1111111;
	endcase
end

endmodule
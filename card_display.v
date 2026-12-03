module card_display (
input [7:0]val,
output [6:0]seg7_dig0,
output [6:0]seg7_dig1
);

reg [3:0] card_digit;
reg [3:0] suit_digit;

/* convert the binary value into 4 signals */
always @(*)
begin
	card_digit = val[3:0];
	suit_digit = val[5:4];
end

/* instantiate the modules for each of the seven seg decoders including the negative one */
seven_segment_suit dig1(suit_digit, seg7_dig1);
seven_segment_card dig0(card_digit, seg7_dig0);

endmodule
module two_dig_display (
input [7:0]val,
output [6:0]seg7_dig0,
output [6:0]seg7_dig1
);

reg [3:0] result_one_digit;
reg [3:0] result_ten_digit;

/* convert the binary value into 4 signals */
always @(*)
begin
	result_one_digit = val[7:0] % 10;
	result_ten_digit = val[7:0] / 10;
end

/* instantiate the modules for each of the seven seg decoders including the negative one */
seven_segment dig1(result_ten_digit, seg7_dig1);
seven_segment dig0(result_one_digit, seg7_dig0);

endmodule
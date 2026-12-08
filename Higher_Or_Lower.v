// c: Andrew Albert, Brayden Beckman. 2026

module Higher_Or_Lower (

	//////////// ADC //////////
	//output		          		ADC_CONVST,
	//output		          		ADC_DIN,
	//input 		          		ADC_DOUT,
	//output		          		ADC_SCLK,

	//////////// Audio //////////
	//input 		          		AUD_ADCDAT,
	//inout 		          		AUD_ADCLRCK,
	//inout 		          		AUD_BCLK,
	//output		          		AUD_DACDAT,
	//inout 		          		AUD_DACLRCK,
	//output		          		AUD_XCK,

	//////////// CLOCK //////////
	//input 		          		CLOCK2_50,
	//input 		          		CLOCK3_50,
	//input 		          		CLOCK4_50,
	input 		          		CLOCK_50,

	//////////// SDRAM //////////
	//output		    [12:0]		DRAM_ADDR,
	//output		     [1:0]		DRAM_BA,
	//output		          		DRAM_CAS_N,
	//output		          		DRAM_CKE,
	//output		          		DRAM_CLK,
	//output		          		DRAM_CS_N,
	//inout 		    [15:0]		DRAM_DQ,
	//output		          		DRAM_LDQM,
	//output		          		DRAM_RAS_N,
	//output		          		DRAM_UDQM,
	//output		          		DRAM_WE_N,

	//////////// I2C for Audio and Video-In //////////
	//output		          		FPGA_I2C_SCLK,
	//inout 		          		FPGA_I2C_SDAT,

	//////////// SEG7 //////////
	output		     [6:0]		HEX0,
	output		     [6:0]		HEX1,
	output		     [6:0]		HEX2,
//	output		     [6:0]		HEX3,
	output		     [6:0]		HEX4,
	output		     [6:0]		HEX5,

	//////////// IR //////////
	//input 		          		IRDA_RXD,
	//output		          		IRDA_TXD,

	//////////// KEY //////////
	input 		     [3:0]		KEY,

	//////////// LED //////////
	output		     [9:0]		LEDR,

	//////////// PS2 //////////
	//inout 		          		PS2_CLK,
	//inout 		          		PS2_CLK2,
	//inout 		          		PS2_DAT,
	//inout 		          		PS2_DAT2,

	//////////// SW //////////
	input 		     [9:0]		SW

	//////////// Video-In //////////
	//input 		          		TD_CLK27,
	//input 		     [7:0]		TD_DATA,
	//input 		          		TD_HS,
	//output		          		TD_RESET_N,
	//input 		          		TD_VS,

	//////////// VGA //////////
	//output		          		VGA_BLANK_N,
	//output		     [7:0]		VGA_B,
	//output		          		VGA_CLK,
	//output		     [7:0]		VGA_G,
	//output		          		VGA_HS,
	//output		     [7:0]		VGA_R,
	//output		          		VGA_SYNC_N,
	//output		          		VGA_VS,

	//////////// GPIO_0, GPIO_0 connect to GPIO Default //////////
	//inout 		    [35:0]		GPIO_0,

	//////////// GPIO_1, GPIO_1 connect to GPIO Default //////////
	//inout 		    [35:0]		GPIO_1
);

//	Turn on all display
	//assign	HEX0		=	7'h00;
	//assign	HEX1		=	7'h00;
	//assign	HEX2		=	7'h00;
	//assign	HEX3		=	7'h00;
	//assign	HEX4		=	7'h00;
	//assign	HEX5		=	7'h00;
	//assign	GPIO_0		=	36'hzzzzzzzzz;
	//assign	GPIO_1		=	36'hzzzzzzzzz;
	//assign LEDR[9:0] = 10'd0;

/* backend displays */
reg done;
assign LEDR[9:0] = 10'b1111111111;

/* clock controls */
wire clk;
assign clk = CLOCK_50;
wire rst;
assign rst = KEY[3];
wire start;
assign start = ~KEY[2];
wire tick;
assign tick = KEY[1];
reg tick_d;

/* display controls */
wire display;
assign display = KEY[0];

/* game control */
wire higher;
assign higher = SW[0];

/* game variables */
reg [7:0] prevCard;
reg gameOver;

/* shuffle variables */
wire [5:0] randAddr;
reg [5:0] currAddr;
wire valid;
reg [7:0] cardOne;
reg [7:0] cardTwo;
reg enableRand;
reg [9:0] shuffleCount;

/* memory signals */
reg [5:0] mem_addr;
wire [7:0] mem_out;
reg [7:0] mem_in;
reg mem_wren;

/* Seven seg signals */
reg [7:0]seven_seg_in;

/* FSM signals and parameters */
reg [5:0] S;
reg [5:0] NS;
localparam [5:0] START        = 5'd0,
                 READFIRST    = 5'd1,
                 WAITFIRST1   = 5'd2,
                 WAITFIRST2   = 5'd3,
                 READSECOND   = 5'd4,
                 WAITSECOND1  = 5'd5,
                 WAITSECOND2  = 5'd6,
                 WRITEFIRST   = 5'd7,
                 WRITESECOND  = 5'd8,
                 STARTGAME    = 5'd9,
					  WAITSTART1	= 5'd10,
					  WAITSTART2	= 5'd11,
                 WAIT         = 5'd12,
					  WAIT2        = 5'd13,
                 SCORE        = 5'd14,
                 READ         = 5'd15,
					  END				= 5'd16,
                 ERROR        = 5'd17;

/* players */
reg playerTurn;
reg [5:0] player1Score;
reg [5:0] player2Score;
reg [1:0] winner;

/* display helpers*/
wire [6:0] cardig0, cardig1;
wire [6:0] turndig0, turndig1;
wire [6:0] score1dig0, score1dig1;
wire [6:0] score2dig0, score2dig1;
wire [6:0] winnerdig0, winnerdig1;

/* display modules */
card_display cd(seven_seg_in, cardig0, cardig1);
two_dig_display pd((2'd1 + playerTurn), turndig0, turndig1);
two_dig_display pd2((winner), winnerdig0, winnerdig1);

two_dig_display score1(player1Score, score1dig0, score1dig1);
two_dig_display score2(player2Score, score2dig0, score2dig1);

/* display */
wire [6:0]seg7_dig0 = (gameOver) ? 7'b0101011 : ((display) ? cardig0 : score2dig0);
wire [6:0]seg7_dig1 = (gameOver) ? 7'b1001001 : ((display) ? cardig1 : score2dig1);
wire [6:0]seg7_dig2 = (gameOver) ? 7'b1000011 : 7'b1111111;
wire [6:0]seg7_dig4 = (gameOver) ? winnerdig0 : ((display) ? turndig0 : score1dig0);
wire [6:0]seg7_dig5 = (gameOver) ? 7'b0001100 : ((display) ? 7'b0001100 : score1dig1);

assign HEX0 = seg7_dig0;
assign HEX1 = seg7_dig1;
assign HEX2 = seg7_dig2;
assign HEX4 = seg7_dig4;
assign HEX5 = seg7_dig5;

/* instantiate IP memory for the deck */
Deck deck(mem_addr, clk, mem_in, mem_wren, mem_out);

/* randomizer module */
random_address Random(clk, rst, enableRand, randAddr, valid);

/* Detect tick_pressed posedge*/
always @(posedge clk or negedge rst) begin
	if (!rst)
		tick_d <= 1'b1;
	else
		tick_d <= tick;
end

wire tick_pressed = (tick_d && !tick);
	
/* S update always block */
always @(posedge clk or negedge rst)
begin
	if (rst == 1'b0)
		S <= ERROR;
	else if (start == 1'b1)
		S <= START;
	else if (S == READ)
		if (tick_pressed)
			S <= NS;
		else 
			S <= READ;
	else
		S <= NS;
end

/* NS transitions always block */
always @(*) begin
    NS = ERROR;
    case (S)
        START:       NS = READFIRST;
        READFIRST:   NS = WAITFIRST1;
        WAITFIRST1:  NS = WAITFIRST2;
        WAITFIRST2:  NS = (valid) ? READSECOND : WAITFIRST2;
        READSECOND:  NS = WAITSECOND1;
        WAITSECOND1: NS = WAITSECOND2;
        WAITSECOND2: NS = WRITEFIRST;
        WRITEFIRST:  NS = WRITESECOND;
        WRITESECOND: NS = STARTGAME;
        STARTGAME:   NS = (shuffleCount >= 10'd1000 && currAddr >= 6'd51) ? WAITSTART1 : READFIRST;
		  WAITSTART1:	NS = WAITSTART2;
		  WAITSTART2:	NS = READ;
        READ:        NS = (done) ? END : WAIT;
        WAIT:        NS = WAIT2;
		  WAIT2:			NS = SCORE;
        SCORE:       NS = READ;
		  END:			NS = END;
        ERROR:       NS = ERROR;
        default:     NS = ERROR;
    endcase
end

/* clocked control signals always block */
always @(posedge clk or negedge rst)
begin
	if (rst == 1'b0)
	begin
		mem_addr <= 8'b0;
		mem_wren <= 1'b0;
		mem_in <= 8'b0;
		done <= 1'b0;
		playerTurn <= 1'b0;
		player1Score <= 6'b0;
		player2Score <= 6'b0;
		gameOver 	<= 1'b0;
	end
	else
	begin
		case (S)
			START: begin
				 mem_addr   <= 6'd0;
				 currAddr   <= 6'd0;
				 mem_wren   <= 1'b0;
				 mem_in     <= 8'd0;
				 done       <= 1'b0;
				 enableRand <= 1'b0;
				 gameOver 	<= 1'b0;
				 shuffleCount <= 10'd0;
			end

			READFIRST: begin
				 // Clock 1: present currAddr to RAM
				 mem_addr   <= currAddr;
				 mem_wren   <= 1'b0;
				 enableRand <= 1'b1;
			end

			WAITFIRST1: begin
				 // Clock 2: RAM registers address; keep stepping LFSR if needed
				 mem_wren <= 1'b0;
				 if (valid)
					  enableRand <= 1'b0;
			end

			WAITFIRST2: begin
				 // Clock 3: 2-cycle latency complete; mem_out is now deck[currAddr]
				 cardOne  <= mem_out;
				 mem_wren <= 1'b0;
				 if (valid)
					  enableRand <= 1'b0;
				 else
					  enableRand <= 1'b1;
			end

			READSECOND: begin
				 // Clock 1: present valid randAddr to RAM
				 mem_addr   <= randAddr;
				 mem_wren   <= 1'b0;
				 enableRand <= 1'b0;
			end

			WAITSECOND1: begin
				 // Clock 2: RAM registers randAddr
				 mem_wren <= 1'b0;
			end

			WAITSECOND2: begin
				 // Clock 3: 2-cycle latency complete; mem_out is now deck[randAddr]
				 cardTwo  <= mem_out;
				 mem_wren <= 1'b0;
			end

			WRITEFIRST: begin
				 mem_addr <= currAddr;
				 mem_in   <= cardTwo;
				 mem_wren <= 1'b1;
			end

			WRITESECOND: begin
				 mem_addr <= randAddr;
				 mem_in   <= cardOne;
				 mem_wren <= 1'b1;
			end
			STARTGAME:
				begin
					mem_wren <= 1'b0;
					
					if (currAddr >= 6'd51)
						begin
							if (shuffleCount >= 10'd1000)
							begin
								mem_addr <= 8'b0;
								currAddr <= 8'b0;
								mem_in <= 8'b0;
								
								playerTurn <= 1'b0;
								player1Score <= 6'b0;
								player2Score <= 6'b0;
							end else begin
								shuffleCount <= shuffleCount + 10'b1;
								currAddr <= 8'b0;
							end
						end
					else currAddr <= currAddr + 6'd1;
				end
			WAITSTART1: begin
				mem_wren <= 1'b0;
			end

			WAITSTART2: begin
				seven_seg_in <= mem_out;
				prevCard     <= mem_out;
			end

			/* Game States Below*/
			READ:
				begin
					if (mem_addr < 8'd51) begin
						if (tick_pressed) begin
							mem_addr <= mem_addr + 1'b1;
						end
					end else begin
						done <= 1'b1;
					end
				end
			WAIT:
				begin
					
				end
			SCORE: 
				begin
					if (higher == 1'b1) begin
						if (prevCard[3:0] <= mem_out[3:0]) begin
							if (playerTurn == 1'b0) player1Score <= player1Score + 1'b1;
							else player2Score <= player2Score + 1'b1;
						end else begin
							if (playerTurn == 1'b0) playerTurn <= 1'b1;
							else playerTurn <= 1'b0;
						end
					end else begin
						if (prevCard[3:0] >= mem_out[3:0]) begin
							if (playerTurn == 1'b0) player1Score <= player1Score + 1'b1;
							else player2Score <= player2Score + 1'b1;
						end else begin
							if (playerTurn == 1'b0) playerTurn <= 1'b1;
							else playerTurn <= 1'b0;
						end
					end
					prevCard <= mem_out;
					seven_seg_in <= mem_out;
				end
			END:
				begin
					if (player1Score > player2Score) begin
						winner = 2'd1;
					end else if (player1Score < player2Score) begin
						winner = 2'd2;
					end else begin
						winner = 2'd0;
					end
					gameOver <= 1'b1;
				end
			ERROR:
				begin
					mem_addr <= 8'b0;
					mem_wren <= 8'b0;
					mem_in <= 8'b0;
					done <= 1'b0;
				end
		endcase
	end
end

endmodule

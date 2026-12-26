module comparator_2bit(
	input [1:0]a,b,
	output reg smaller,equal,greater);

	always@(*) begin
	       smaller=0;
		equal=0;
	 	greater=0;	

		if(a>b)
			greater=1;
		else if(a==b)
			equal=1;
		else
			smaller=1;
	end
endmodule

module comparator_2bit_tb();
	reg [1:0]a,b;
	wire smaller,equal,greater;

	comparator_2bit dut(a,b,smaller,equal,greater);
	initial begin

		$monitor("a=%0b, b=%0b ,smaller=%0b, equal=%0b, greater=%0b",a,b,smaller,equal,greater);
		a=2'b00;b=2'b01;
		#10;
		a=2'b01;b=2'b10;
		#10;
		a=2'b11;b=2'b00;
		#100;
		$finish;
	end
endmodule

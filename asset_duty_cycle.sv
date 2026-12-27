//write a assertion to check whether a clk is working at 50% duty cycle or not
module check_50_dc;
	bit clk;//this is for generating normal clock
	real clock_period=10.0;//this is for checking the output clock period

	property check_clock(real clock_period);
		realtime t1,t2,t3;
		@(posedge clk) (1,t1=$realtime) |-> @(negedge clk)(1,t2=$realtime) |-> @(posedge clk)(1,t3=$realtime) |-> ((t2-t1)==(clock_period/2.0)) && ((t3-t2)==(clock_period/2.0));
	endproperty

	CHECK_DC:assert property (@(posedge clk)check_clock(clock_period))
			$display("assertion passed");
		else
			$error("%0t,assertion failed",$realtime);
	COVER:cover property (@(posedge clk)check_clock(clock_period));

	initial begin
		clk=0;
		forever #5 clk=~clk;
	end

	initial 
		#200 $finish;
endmodule

************************************************************************************************
//write a assertion whether a clock is working at 75% duty cycle
`timescale 1ns/1ps //here we have to take timesclae bacause, Floating point calculations can introduce small precision differences
module check_75_dc;
	bit clk;
	real clk_period=10.0;

	property check_clock_75_dc(real clk_period);
		realtime t1,t2,t3;
		@(posedge clk)(1,t1=$realtime) |-> @(negedge clk)(1,t2=$realtime) |-> @(posedge clk)(1,t3=$realtime) |-> ((t2-t1)==clk_period*0.75) && ((t3-t2)==clk_period*0.25);//(1,t1=$realtime), here 1 means it evaluates 1 always,i.e true statement and $realtime returns current sumulation time as a real value, when the sequence matches, the 1 evaluates true.
	endproperty

	CHECK:assert property(@(posedge clk)check_clock_75_dc(clk_period))
				$display("assertion passed");
			else
				$display("time=%0t,assertion failed",$realtime);
	COVER:cover property(@(posedge clk)check_clock_75_dc(clk_period));
	
	initial begin
		clk=1'b1;
		forever begin
		#7.5 clk=1'b0;
		#2.5 clk=1'b1;
		end
	end

	initial 
		#200 $finish;
endmodule

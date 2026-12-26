module assert_fifo;
	logic clk;
	logic rst;
	logic wen;
	logic ren;
	logic wr_ptr;
	logic rd_ptr;
	logic full;
	logic empty;

	property reset;
		@(posedge clk) rst |-> !full && empty;
	endproperty

	property write;
		@(posedge clk) disable iff(rst) wen && !full |-> wr_ptr==$past(wr_ptr,1)+1'b1;
	endproperty

	property read;
		@(posedge clk) disable iff(rst) ren && !empty |-> rd_ptr==$past(rd_ptr,1)+1'b1;
	endproperty

	property no_write;
		@(posedge clk) disable iff(rst) wen && full |-> wr_ptr==$past(wr_ptr,1);
	endproperty

	property no_read;
		@(posedge clk) disable iff(rst) ren && empty |-> rd_ptr==$past(rd_ptr,1);
	endproperty

	RESET: assert property(reset)
			$display("reset is successfull");
		else
			$display("reset is unsuccessfull");

	WRITE: assert property(write)
			$display("write is successfull");
		else
			$display("write is unsuccessfull");

	READ:assert property(read)
			$display("read is successfull");
		else
			$display("read is unsuccessfull");
	
	NO_WRITE: assert property(no_write)
			$display("no_write is successfull");
		else
			$display("no_write is unsuccessfull");

	NO_READ: assert property(no_read)
			$display("no_read is successfull");
		else
			$display("no_read is unsuccessfull");		

endmodule

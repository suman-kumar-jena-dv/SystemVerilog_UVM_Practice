module axi_assert;
	logic clk;
	logic areset;
	logic awready;
	logic awvalid;
	logic awid;
	logic awaddr;
	logic awlen;
	logic awsize;
	logic awburst;
	logic wvalid,wready,wdata,wstrb,wlast;
	logic bid,bresp,bvalid,bready;
	logic arid,araddr,arlen,arsize,arburst,arvalid,arready;
	logic rid,rdata,rresp,rlast,rvalid,rready;

	property wraddr_stable;
		@(posedge clk) disable iff(areset) awvalid && !awready |-> $stable(awid) && $stable(awaddr) && $stable(awlen) && $stable(awsize) && $stable(awburst) until awready[->1];
	endproperty

	property awvalid_stability;
		@(posedge clk) disable iff(areset) awvalid |-> $stable(awvalid) until awready[->1]; 
	endproperty

	property wrdata_stable;
		@(posedge clk) disable iff(areset) wvalid && !wready |-> $stable(wdata) && $stable(wstrb) && $stable(wlast) until wready[->1];
	endproperty

	property wvalid_stability;
		@(posedge clk) disable iff(areset) wvalid && !wready |-> $stable(wvalid) until wready[->1];
	endproperty

	property bresp_stable;
		@(posedge clk) disable iff(areset) bvalid && !bready |-> $stable(bvalid) && $stable(bid) && $stable(bresp) until bready[->1];
	endproperty

	property rdaddr_stable;
		@(posedge clk) disable iff(areset) arvalid && !arready |-> $stable(arid) && $stable(araddr) && $stable(arlen) && $stable(arsize) && $stable(arburst) until arready[->1];
	endproperty

	property rdata_stable;
		@(posedge clk) disable iff(areset) rvalid && !rready |-> $stable(rid) && $stable(rdata) && $stable(rresp) && $stable(rlast) until rready[->1];
	endproperty

	//if after write transation awid=4 then after write operation completed bid=4
	property bid_equality;
		@(posedge clk) disable iff(areset) (awvalid && awready && awid==4) ##[1:$] (bvalid && bready) |-> bid==4;
	endproperty

	//if for write operation awlen=3 so it will give 4 transactions, so at the 4th transaction wlast should go high
	property wlast_check;
		@(posedge clk) disable iff(areset) (wvalid && wready && !wlast) ##3 (wvalid && wready) |-> wlast;
	endproperty

	//if for read operation arlen=4 then it will give 4 transaction so when 4th transaction then rlast should go high
	property rlast_check;
		@(posedge clk) disable iff(areset) (rvalid && rready && !rlast) ##3 (rvalid && rready) |-> rlast;
	endproperty

	WRITE_ADDR_STABLE:assert property(wraddr_stable)
				$display("write addr stability successfull");
			else
				$display("write addr stability unsuccessfull");
	WADDR_HANDSHAKE:assert property(awvalid_stability)
				$display("write valid handshake successfull");
			else
				$display("write valid handshake successfull");
	
	WRITE_DATA_STABLE:assert property(wrdata_stable)
				$display("write addr stability successfull");
			else
				$display("write addr stability unsuccessfull");
	WDATA_HANDSHAKE:assert property(wvalid_stability)
				$display("write valid handshake successfull");
			else
				$display("write valid handshake successfull");
	BRESP_STABLE:assert property (bresp_stable)
				$display("bresp stable is successful");
			else
				$display("bresp stable is unsuccessful");
	RADDR_STABLE:assert property(rdaddr_stable)
				$display("raddr stability successfull");
			else
				$display("raddr stability unsuccessfull");

	RDATA_STABLE:assert property(rdata_stable)
				$display("rdata stability successfull");
			else
				$display("rdata stability unsuccessfull");
	BID_EQUALITY:assert property(bid_equality)
				$display("bid stability successfull");
			else
				$display("bid stability unsuccessfull");
	WLAST_CHECK:assert property(rlast_check)	
				$display("rlast stability successfull");
			else
				$display("rlast stability unsuccessfull");
	RLAST_CHECK:assert property(rlast_check)	
				$display("rdata stability successfull");
			else
				$display("rdata stability unsuccessfull");

endmodule

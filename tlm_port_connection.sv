
//connection between two component by tlm port when both component are initiator
`include "uvm_macros.svh"
import uvm_pkg::*;

//transaction class
class transaction extends uvm_sequence_item;

	rand bit [7:0]data;

	`uvm_object_utils_begin(transaction)
		`uvm_field_int(data,UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name="transaction");
		super.new(name);
	endfunction
endclass

//generator class
class generator extends uvm_component;
	`uvm_component_utils(generator)

	uvm_blocking_put_port #(transaction)put_port;
	function new(string name="generator",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		put_port=new("put_port",this);
	endfunction

	task run_phase(uvm_phase phase);
		transaction tr;
		phase.raise_objection(this);
		repeat(10)
		begin
			tr=transaction::type_id::create("tr");
			assert(tr.randomize());
			$display("generator generated transactions=%0d",tr.data);
			put_port.put(tr);
		end
		phase.drop_objection(this);
	endtask
endclass


//receiver class
class receiver extends uvm_component;
	`uvm_component_utils(receiver)

	uvm_blocking_get_port #(transaction)get_port;

	function new(string name="receiver",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		get_port=new("get_port",this);
	endfunction

	task run_phase(uvm_phase phase);
		transaction tr;
		phase.raise_objection(this);
		repeat(10)
		begin	
			get_port.get(tr);
			$display("receiver get transactions=%0d",tr.data);
		end
		phase.drop_objection(this);
	endtask
endclass

//env class
class tlm_env extends uvm_env;
	`uvm_component_utils(tlm_env)

	generator gen;
	receiver rec;

	uvm_tlm_fifo #(transaction)fifo;

	function new(string name="tlm_env",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		gen=generator::type_id::create("generator",this);
		rec=receiver::type_id::create("receiver",this);

		fifo=new("fifo",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		gen.put_port.connect(fifo.put_export);
		rec.get_port.connect(fifo.get_export);
	endfunction
endclass

//test class
class test extends uvm_test;
	`uvm_component_utils(test)

	tlm_env env;

	function new(string name="test",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		env=tlm_env::type_id::create("env",this);
	endfunction
endclass

//top module
module top;
	initial begin
		run_test("test");
	end
endmodule
//***************************************************************************************************************************

//connection between two producer and consumer when inside producer and consumer multiple number of components are present
`include "uvm_macros.svh"
import uvm_pkg::*;

class transaction extends uvm_sequence_item;	

	rand bit [7:0]data;

	`uvm_object_utils_begin(transaction)
		`uvm_field_int(data,UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name="transaction");
		super.new(name);
	endfunction

endclass

//stim class
class stim extends uvm_component;
	`uvm_component_utils(stim)

	uvm_blocking_put_port #(transaction)put_port;

	function new(string name="stim",uvm_component parent);
		super.new(name,parent);
		put_port=new("put_port",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction

	task run_phase(uvm_phase phase);
		transaction tr;
		//tr=transaction::type_id::create("tr");
		//here we are creating object inside the loop means for each iteration it will create one memory which will hold the
		//generated data and send it to the fifo so according to that fifo retrives the data from each handle.If for all
		//transaction we will create one memory then at the end all the data will override and fifo will point to the same last
		//generated data so we will get the same value for all.
		phase.raise_objection(this);
		repeat(10) begin	
			tr=transaction::type_id::create("tr");
			assert(tr.randomize);
			$display("stim generated transaction =%0d",tr.data);
			put_port.put(tr);
		end
		phase.drop_objection(this);
	endtask
endclass

//conv class
class conv extends uvm_component;
	`uvm_component_utils(conv)

	uvm_blocking_get_port #(transaction)get_port;
	uvm_blocking_put_port #(transaction)put_port;

	function new(string name="conv",uvm_component parent);
		super.new(name,parent);
		get_port=new("get_port",this);
		put_port=new("put_port",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction

	task run_phase(uvm_phase phase);
		transaction tr;
		phase.raise_objection(this);
		repeat(10) begin
			get_port.get(tr);
			$display("conv get transactions=%0d",tr.data);
			put_port.put(tr);
		end
		phase.drop_objection(this);
	endtask
endclass

//producer class
class producer extends uvm_component;
	`uvm_component_utils(producer)

	stim sth;
	conv cvh;

	uvm_blocking_put_port #(transaction)put_port;
	uvm_tlm_fifo #(transaction)fifo;

	function new(string name="producer",uvm_component parent);
		super.new(name,parent);
		put_port=new("put_port",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		sth=stim::type_id::create("sth",this);
		cvh=conv::type_id::create("cvh",this);
		fifo=new("fifo",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		sth.put_port.connect(fifo.put_export);
		cvh.get_port.connect(fifo.get_export);
		cvh.put_port.connect(this.put_port);
	endfunction
endclass

//class drive
class drive extends uvm_component;
	`uvm_component_utils(drive)

	uvm_blocking_get_port #(transaction)get_port;

	int received;

	function new(string name="drive",uvm_component parent);
		super.new(name,parent);
		get_port=new("get_port",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction

	task run_phase(uvm_phase phase);
		transaction tr;
		phase.raise_objection(this);
		repeat(10) begin
			get_port.get(tr);
			received++;
			$display("drive get transactions=%0d",tr.data);
		end
		phase.drop_objection(this);
	endtask
endclass

//consumer class
class consumer extends uvm_component;
	`uvm_component_utils(consumer)

	uvm_blocking_put_export #(transaction)put_export;
	uvm_tlm_fifo #(transaction)fifo;

	drive drvh;

	function new(string name="consumer",uvm_component parent);
		super.new(name,parent);
		put_export=new("put_export",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		drvh=drive::type_id::create("drvh",this);
		fifo=new("fifo",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		drvh.get_port.connect(fifo.get_export);
		this.put_export.connect(fifo.put_export);
	endfunction
endclass

//env class
class tlm_env extends uvm_env;
	`uvm_component_utils(tlm_env)

	producer ph;
	consumer ch;

	function new(string name="tlm_env",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		ph=producer::type_id::create("ph",this);
		ch=consumer::type_id::create("ch",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		ph.put_port.connect(ch.put_export);
	endfunction
endclass

//test class
class base_test extends uvm_test;
	`uvm_component_utils(base_test)

	tlm_env envh;

	function new(string name="base_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		envh=tlm_env::type_id::create("tlm_env",this);
	endfunction
endclass

//top module
module top;
	initial begin
		run_test("base_test");
	end
endmodule












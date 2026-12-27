
//factory override method by using set_type_override_by_type
`include "uvm_macros.svh"
import uvm_pkg::*;

class write_xtn extends uvm_sequence_item;
	rand bit [4:0]data;
	rand bit [4:0]addr;
	rand bit [4:0]burst_len;

	constraint data_range{data inside{[0:15]};}
	constraint addr_range{addr inside{[0:15]};}
	constraint burst_range{burst_len inside{[0:8]};}

	`uvm_object_utils_begin(write_xtn)
		`uvm_field_int(data,UVM_ALL_ON)
		`uvm_field_int(addr,UVM_ALL_ON)
		`uvm_field_int(burst_len,UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name="write_xtn");
		super.new(name);
	endfunction

endclass

class short_xtn extends write_xtn;
	rand bit [4:0]burst_size;
	rand bit [4:0]burst_type;

	constraint size_range{burst_size inside{[0:15]};}
	constraint type_range{burst_type inside{[0:2]};}

	`uvm_object_utils_begin(short_xtn)
		`uvm_field_int(burst_size,UVM_ALL_ON)
		`uvm_field_int(burst_type,UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name="short_xtn");
		super.new(name);
	endfunction
endclass

module top;
	write_xtn write_xtnh;
	
	function void build();
			write_xtnh=write_xtn::type_id::create("write_xtnh");
			assert(write_xtnh.randomize());
			write_xtnh.print(uvm_default_table_printer);
	endfunction

	initial begin
		repeat(5)
			build();

			uvm_factory::get().set_type_override_by_type(write_xtn::get_type(),short_xtn::get_type(),0);

			repeat(5)
				build();
	end
endmodule

********************************************************************************************************
//considere a scernario where there is one transaction class which is write_xtn and from that class short_xtn and long_xtn are extended as child class
//from the write_xtn. there are two agents, agent A and agent B, so that show that inside agent A short transaction will work an agent B long transaction will work,
//demonostrate using set_inst_override_by_type

`include "uvm_macros.svh"
import uvm_pkg::*;
class write_xtn extends uvm_sequence_item;
	`uvm_object_utils(write_xtn)

	function new(string name="write_xtn");
		super.new(name);
	endfunction

endclass

class short_xtn extends write_xtn;
	`uvm_object_utils(short_xtn)

	function new(string name="short_xtn");
		super.new(name);
	endfunction
endclass

class long_xtn extends write_xtn;
	`uvm_object_utils(long_xtn)

	function new(string name="long_xtn");
		super.new(name);
	endfunction
endclass

class agenta extends uvm_component;
	`uvm_component_utils(agenta)

	write_xtn xtn;
	function new(string name="agenta",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void buid();
		xtn=write_xtn::type_id::create("xtn",this);
		$display("agenta=%s",xtn.get_type_name());
	endfunction

endclass

class agentb extends uvm_component;
	`uvm_component_utils(agentb)

	write_xtn xtn;
	function new(string name="agentb",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build();
		xtn=write_xtn::type_id::create("xtn",this);
		$display("agentb=%s",xtn.get_type_name());
	endfunction
endclass

class test extends uvm_component;
	`uvm_component_utils(test)

	agenta a;
	agentb b;

	function new(string name="test",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build();
		a=agenta::type_id::create("a",this);
		b=agentb::type_id::create("b",this);
	endfunction
endclass

module top;

	initial begin
		factory.set_inst_override_by_type(write_xtn::get_type(),short_xtn::get_type(),"uvm_test_top.a.xtn");
		factory.set_inst_override_by_type(write_xtn::get_type(),long_xtn::get_type(),"uvm_test_top.b.xtn");
		run_test("test");
	end
endmodule


















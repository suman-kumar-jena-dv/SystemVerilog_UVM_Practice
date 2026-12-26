
//considere a screnario where there are 3 sequences(seqs1,seqs2,seqs3) has to start to a sequencer through virtual sequence 
//and seqs2 will start first and then after completing the 3 transactions it will go to the seq3 and then seq1 will exhecute.
//if there is lock() and un_lock() inside any seqs, then this seq have more priority and if not then if we are using grab() and un_grab(), then this seqs having 
//more priority.if we want to set any arbitration for the exhecution of seqs then we have to call set_arbitration(UVM_SEQ_ARB_WEIGHTED)like
//this because the builtin method set_arbitration is implemented with the defalult type UVM_SEQ_ARB_FIFO.

import uvm_pkg::*;
`include "uvm_macros.svh"

class transaction extends uvm_sequence_item;
	//`uvm_object_utils(transaction)

	rand bit [7:0]data;

	constraint c1{data inside {[0:128]};}

	`uvm_object_utils_begin(transaction)
		`uvm_field_int(data,UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name="transaction");
		super.new(name);
	endfunction
endclass

class base_seqs extends uvm_sequence #(transaction);
	`uvm_object_utils(base_seqs)

	function new(string name="base_Seqs");
		super.new(name);
	endfunction

endclass
class sequence1 extends base_seqs;
	`uvm_object_utils(sequence1)

	function new(string name="sequence1");
		super.new(name);
	endfunction

	task body();
		repeat(5) begin
			req=transaction::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {data inside {[0:50]};});
			finish_item(req);
		end
	endtask
endclass

class sequence3 extends base_seqs;
        `uvm_object_utils(sequence3)

        function new(string name="sequence3");
                super.new(name);
        endfunction

        task body();
                repeat(5)
                begin
                        req=transaction::type_id::create("req");
                        start_item(req);
                        assert(req.randomize() with {data inside {[101:150]};});
                        finish_item(req);
                end
        endtask
endclass

class sequence2 extends base_seqs;
	`uvm_object_utils(sequence2)

	sequence3 s3;
	int count=0;
	function new(string name="sequence2");
		super.new(name);
	endfunction

	task body();
		count=0;
		m_sequencer.lock(this);
		repeat(5)
		begin
			req=transaction::type_id::create("req");
			start_item(req);
			assert(req.randomize() with {data inside {[51:100]};});
			finish_item(req);
			count++;
			if(count==3)
			begin
				s3=sequence3::type_id::create("s3");
				s3.start(m_sequencer,this);//by this way, seqs3 will start directly, no need of grab() and ungrab() method.
			end
		end
		m_sequencer.unlock(this);
	endtask
endclass

class sequencer extends uvm_sequencer#(transaction);
	`uvm_component_utils(sequencer)

	function new(string name="sequencer",uvm_component parent);
		super.new(name,parent);
	endfunction
endclass

class virtual_sequencer extends uvm_sequencer#(uvm_sequence_item);
	`uvm_component_utils(virtual_sequencer)

	sequencer seqrh;
	function new(string name="virtual_Sequencer",uvm_component parent);
		super.new(name,parent);
	endfunction
endclass

class virtual_seqs_base extends uvm_sequence #(uvm_sequence_item);
	`uvm_object_utils(virtual_seqs_base)

	virtual_sequencer v_seqrh;
	sequencer seqrh;
	
	function new(string name="virtual_seqs_base");
		super.new(name);
	endfunction

	task body();
		begin
			if(!$cast(v_seqrh,m_sequencer))
				`uvm_fatal(get_type_name(),"cast is failed")
			seqrh=v_seqrh.seqrh;
		end
	endtask
endclass

class random_virtual_seqs extends virtual_seqs_base;
	`uvm_object_utils(random_virtual_seqs)
	
	sequence1 s1;
	sequence2 s2;
	//sequence3 s3;

	function new(string name="random_virtual_seqs");
		super.new(name);
	endfunction

	task body();
		super.body();
		s1=sequence1::type_id::create("s1");
		s2=sequence2::type_id::create("s2");
		//s3=sequence3::type_id::create("s3");
		repeat(3)
			fork
				s1.start(seqrh);
				s2.start(seqrh);
				//s3.start(seqrh);
			join
	endtask
endclass

class driver extends uvm_driver#(transaction);
	`uvm_component_utils(driver)

	function new(string name="driver",uvm_component parent);
		super.new(name,parent);
	endfunction

	task run_phase(uvm_phase phase);
		forever
			begin
				seq_item_port.get_next_item(req);
				`uvm_info(get_type_name(),$sformatf("driver received data=%0d",req.data),UVM_LOW)
				seq_item_port.item_done();
			end
	endtask
endclass

class agent extends uvm_agent;
	`uvm_component_utils(agent)

	sequencer seqrh;
	driver drvh;

	function new(string name="agent",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		seqrh=sequencer::type_id::create("seqrh",this);
		drvh=driver::type_id::create("drvh",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		drvh.seq_item_port.connect(seqrh.seq_item_export);
	endfunction
endclass

class env extends uvm_env;
	`uvm_component_utils(env)

	agent agth;
	virtual_sequencer v_seqrh;

	function new(string name="env",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		agth=agent::type_id::create("agth",this);
		v_seqrh=virtual_sequencer::type_id::create("v_seqrh",this);
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		v_seqrh.seqrh=agth.seqrh;
	endfunction
endclass

class test extends uvm_test;
	`uvm_component_utils(test)

	env envh;
	random_virtual_seqs v_seqs;

	function new(string name="test",uvm_component parent);
		super.new(name,parent);
		envh=env::type_id::create("envh",this);
	endfunction

	task run_phase(uvm_phase phase);
		v_seqs=random_virtual_seqs::type_id::create("v_seqs");
		phase.raise_objection(this);
		v_seqs.start(envh.v_seqrh);
		phase.drop_objection(this);
	endtask
endclass

module top;
	initial begin
		run_test("test");
	end
endmodule















































































//copy,clone,compare,print method 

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

module top;
	write_xtn write_xtnh[];

	write_xtn write_copy_xtnh,write_clone_xtnh;

	int no_of_xtns=10;

	initial begin
		write_xtnh=new[no_of_xtns];
		foreach(write_xtnh[i])
		begin
			write_xtnh[i]=write_xtn::type_id::create($sformatf("write_xtnh[%0d]",i));
			assert(write_xtnh[i].randomize());
			write_xtnh[i].print(uvm_default_table_printer);
		end

		//copy the 3rd transaction to the 5th transaction of write_xtn
		write_xtnh[5].copy(write_xtnh[3]);
		write_xtnh[5].print(uvm_default_table_printer);

		//copy the 5th transaction to the write_copy_xtnh
		write_copy_xtnh=write_xtn::type_id::create("write_copy_xtnh");
		write_copy_xtnh.copy(write_xtnh[5]);
		write_copy_xtnh.print(uvm_default_table_printer);

		//compare the 3rd and 5th transaction of write_xtnh
		if(write_xtnh[5].compare(write_xtnh[3]))
			$display("copare successfull");
		else
			$display("compare mismatch");

		//copy the 5th transaction to the write_clone_xtnh by using
		//clone method, clone will create and perform deep copy
		$cast(write_clone_xtnh,write_xtnh[5].clone());
		write_clone_xtnh.print(uvm_default_table_printer);
	end
endmodule






















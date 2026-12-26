module random;
	integer rand_num;
	initial  begin
		repeat(10)
		begin
			rand_num=5+$random % 20;
			$display("random number=%0d",rand_num);
		end
	end
endmodule

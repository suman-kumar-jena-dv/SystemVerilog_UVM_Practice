
//generate patten 0,1,1,0,0,1,1,1,0,0,0,1,1,1,1..........................
class pattern_gen;
	rand int unsigned num_run;//to check what will be the size means till what value it will continue
	rand bit run_val[];//to check what is the actual value will come
	rand int unsigned run_len[];//to check the after what length the value will toggle
	bit pattern[$];//to store the generated value

	constraint num_size{num_run inside {[6:12]};}

	constraint alt_val{run_val.size()==num_run;//for toggle like 0,1,0,1,0.....
			foreach(run_val[i])
			{
				if(i==0)
					run_val[i]==0;
				else
					run_val[i]==~run_val[i-1];
			}
			}

	constraint alt_len{run_len.size()==num_run;//1,2,2,3,3,4,4,5,5
				foreach(run_len[i])
				{
					if(i%2==0)
						run_len[i]==(i/2)+1;
					else
						run_len[i]==run_len[i-1]+1;
				}
		}

	function void post_randomize();	
		pattern.delete();
		foreach(run_len[i]) begin
			repeat(run_len[i]) begin
			pattern.push_back(run_val[i]);
		end
		end
			$display("pattern=%0p",pattern);
	endfunction

endclass

module tb;
	pattern_gen p;
	initial begin
		p=new();
		if(p.randomize()) begin
			$display("num_run=%0p",p.num_run);
			$display("run_val=%0p",p.run_val);
			$display("run_len=%0p",p.run_len);
			end
		else
			$error("randomization failed");
	end
endmodule

//*****************************************************************************************************
//generate pattern 0,1,1,2,2,2,3,3,3,3,4,4,4,4,4,...............
class pattern_gen;
	rand int unsigned num_run;//upto what value this sequence will continue
	rand int unsigned run_val[];//the value, this sequence should come
	rand int unsigned run_len[];//after how many bits the values are changing
	int unsigned pattern[$];//to store the values

	constraint num_len{num_run inside {[6:12]};}

	constraint alt_val{run_val.size()==num_run;pattern 0,1,2,3,4,5,.........
				foreach(run_val[i])
				{
					if(i==0)
						run_val[i]==0;
					else
						run_val[i]==run_val[i-1]+1;
				}
				}

	constraint alt_len{run_len.size()==num_run;
				foreach(run_len[i])//pattern is 1,2,3,4,5,.........
				{
					if(i==0)
						run_len[i]==1;
					else
						run_len[i]==run_len[i-1]+1;
				}
				}

	function void post_randomize();
		pattern.delete();
		foreach(run_len[i]) begin
			repeat(run_len[i]) begin
				pattern.push_back(run_val[i]);
			end
		end
		$display("pattern=%0p",pattern);
	endfunction

endclass

module test;
	pattern_gen p;
	initial begin
		p=new();
		if(p.randomize()) begin
			$display("num_run=%0p",p.num_run);
			$display("run_val=%0p",p.run_val);
			$display("run_len=%0p",p.run_len);
		end
		else
			$error("randomization failed");
	end
endmodule
































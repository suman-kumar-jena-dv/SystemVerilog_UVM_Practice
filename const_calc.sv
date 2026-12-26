//Take queue and randomize the elements of the queue according to the following conditions, after this print the original queue, sorted queue,
//calculate sum,avarage of the elements of that queue and print the prime numbers from that queue

class example;
	rand int unsigned qa[$];
	int unsigned original[$];
	int unsigned sorted[$];
	int prime[$];
	real avarage;
	int sum;

	constraint c1{qa.size() inside {[5:10]};}
	constraint c2{foreach(qa[i])
			{
			qa[i] inside {[1:100]}
			};}

	constraint c3{qa.sum with (int'(item==3))==5;}	

	constraint c4{qa.sum with (int'(item))<200;}

	function int prime_check(int n);
	
		if(n<2)
			return 0;
		for(int i=2;i*i<=n;i++) begin
			if(n%i==0)
				return 0;
		end
		return 1;
	endfunction	

	function void process();
		original=qa;

		sum=original.sum();
		avarage=real'(sum)/qa.size();

		sorted=qa;
		sorted.sort();

		prime.delete();
		foreach(qa[i]) begin
			if(prime_check(qa[i]))
				prime.push_back(qa[i]);
		end
	endfunction

	function void display();
		$display("original=%0p",original);
		$display("sorted=%0p",sorted);
		$display("prime=%0p",prime);
		$display("sum=%0d",sum);
		$display("avarage=%0.2f",avarage);
	endfunction
endclass
module top;
	example e;
	initial begin
		e=new();
		if(e.randomize())
		begin
			e.process();
			e.display();
		end
		else
			$display("randomization failed");
	end
endmodule



























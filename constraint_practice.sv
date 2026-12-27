//generate unique elements using unique constructor
class example;
	rand bit [7:0]da[];

	constraint size{da.size()==10;}
	constraint value{foreach(da[i])
			{
				da[i] inside{[1:20]}
			}
	;}

	constraint val{unique{da};}
endclass
****************************************************************************
//without using unique construct
class example;
	rand bit [7:0]da[];
	constraint c1{da.size()==10;}
	constraint c2{foreach(da[i])
			{
				da[i] inside{[1:20]}
			}
	;}

	constraint c3{foreach(da[i])
			foreach(da[j])
				if(i!=j)
					da[i]!=da[j]
		;}
endclass
module test;
	example e;
	initial begin
		e=new();
		if(e.randomize())
			$display("array=%0p",e.da);
	end
endmodule
*******************************************************************************
//Half of the array elements should be in ascending order and another half of the array elements should be in descending order
class example;
	rand bit [7:0]da[];

	constraint c1{da.size() ==10;}
	constraint c2{foreach(da[i])
			da[i] inside{[1:100]}
			;}

	constraint c3{foreach(da[i]){
			if((i>=0) && (i<=(da.size()/2)-1))
				da[i]<da[i+1];
			if((i>=da.size()/2) && (i<da.size()-1))
				da[i]>da[i+1];
		}
		}
endclass

module test;
	example e;
	initial begin
		e=new();
		if(e.randomize())
			$display("array=%0p",e.da);
	end
endmodule
***********************************************************************
//generate the numbers which are are power of 2
class example;
	randc bit unsigned [4:0]a;
	constraint c1{a inside{[1:30]};}
	constraint c2{a!=0;
		(a & (a-1))==0;}
endclass

module test;
	example e;
	initial begin
		e=new();
		repeat(5) begin
		if(e.randomize())
			$display("a=%0d",e.a);
		end
	end
endmodule
*********************************************************************
//generate the power of 3 values
class example;
	randc bit unsigned [7:0]a;
	bit valid;

	function bit power_of_3(int num);
		if(num<1)
			return 0;
		while(num%3==0)
			num=num/3;
			return (num==1);
	endfunction

	constraint c1{a inside {[1:30]};}

	function void post_randomize();
		valid=power_of_3(a);
	endfunction
endclass

module test;
	example e;
	initial begin
		e=new();
		repeat(5) begin
			if(e.randomize()) 
					$display("a=%0d,valid=%0d",e.a,e.valid);
				else
					$display("randomization failed");

				end
		end
endmodule

*****************************************************************
//generate a matrix in which even values in even indices and odd values in odd indices
class example;
	rand bit [7:0]a[4][4];

	constraint c1{foreach(a[i,j]){
			if((i+j)%2==0)
				a[i][j]%2==0;
			else
				a[i][j]%2==1;
			}
		}
endclass

module test;
	example e;
	initial begin
		e=new();
		repeat(16) begin
			if(e.randomize()) begin
				$display("generated matrix");
				foreach(e.a[i,j]) begin
					$write("%4d",e.a[i][j]);

				if(j==3)
					$display(" ");
				end
			end
			else
				$display("randomization failed");
		end
	end
endmodule
***************************************************************************
//write a constraint for generating prime numbers
class example;
	randc bit [7:0]a;
	int number;
	function bit is_prime(int num);
		if(num<2)
			return 0;
		for(int i=2;i*i<=num;i++) begin
			if(num%i==0)
				return 0;
		end
		return 1;
	endfunction
	
	constraint c1{a inside {[1:100]};}
	function void post_randomize();
		number=is_prime(a);
	endfunction
endclass

module test;
	example e;
	initial begin
		e=new();
		repeat(25) begin
			do begin
				if(!e.randomize()) begin
					$display("randomization failed");
					break;
				end
			end
			while(e.number==0);
				$display("a=%0d",e.a);
			end
		end
endmodule


























































































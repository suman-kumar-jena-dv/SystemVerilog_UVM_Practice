//constraints for generating the array elements for fixed number of time
class example;
	rand int da[];
	
	constraint c1{da.size()==20;}
	constraint c2{foreach(da[i])
			da[i] inside {2,5,10};}

	constraint c3{da.sum with (int'(item==5))==5;
			da.sum with (int'(item==10))==10;
			da.sum with (int'(item==2))==5;}
endclass
****************************************************************
//constraint for getting the sum of a array elements
class example;
	rand bit [9:0][7:0]pa;

	function int get_sum();
		int total=0;

		for(int i=0;i<10;i++)
			total=total+int'(pa[i]);
			return total;
	endfunction

	constraint c1{get_sum()==100;}
endclass
***********************************************************
//calculate the factorial of a number
class example;
	rand int fact[];

	constraint c1{fact.size()==5;}
	constraint c2{fact[0]==1;
			foreach(fact[i])
			{
				if(i>0)
				fact[i]==fact[i-1]*i;
			}
		}
endclass
********************************************************************
//generate palindrome number
class example;
	rand int pa[];
	constraint c1{pa.size()==9;}
	constraint c2{foreach(pa[i])
			pa[i] inside {[0:9]};}
	constraint c3{foreach(pa[i])
		pa[i]==pa[8-i];}
endclass

**********************************************************************
//write a constraint to generate the array elements so that half of the elements in ascending order and half of the elements in descending order
class example;
	rand bit [3:0]da[];
	constraint c1{da.size()==10;}
	constraint c2{foreach(da[i])
			{
			if(i>=0 && i<(da.size()/2))
				da[i]>da[i+1];
			if(i>=(da.size()/2) && i<da.size()-1)
				da[i]<da[i+1];
			}
		}

endclass
************************************************************************		
//numbers in even positions are divisible by 3 and number in odd positions are divisible by 7
class example;
	randc bit [4:0]da[];
	constraint c1{da.size()==20;}
	constraint c2{foreach(da[i])
			{
			if(i%2==0)
				da[i]%3==0;
			else
				da[i]%7==0;}
		}
endclass

***************************************************************************
//check a given array elements are in fibonacci series or not
class example;
	rand int unsigned da[];
	constraint c1{da.size()==10;}
	constraint c2{
			da[0]==0;
			da[1]==1;
			foreach(da[i])
			{
				if(i>=2)
				da[i]==da[i-1]+da[i-2];
			}}
endclass
module test;
	example e1;
	initial begin
		e1=new();
		e1.da={0,1,1,2,3,5,8,13,21,34};
		if(e1.randomize())
			$display("given array is in fibonacci series");
		else
			$display("given array is not in fibonacci series");
	end
endmodule

****************************************************************************
//check a array elements are in palindrome or not
class example;
	rand int unsigned da[];
	constraint c1{da.size()==6;}
	constraint c2{	
			da[0]==1;
			foreach(da[i])
			{
				da[i]==da[5-i];
			}}
endclass

module test;
	example e;
	initial begin
		e=new();
		e.da={0,1,2,2,1,0};
		if(e.randomize())
			$display("array values are in palindrome number");
		else
			$display("array values are not in palindrome number");
	end
endmodule

****************************************************************************
//generate a array and randomize its elemets and check which elements are greater than 30 by using array locator method
class example;
	rand bit [5:0]da[];
	bit [5:0]result[$];
	constraint c1{da.size()==20;}

	function void find_greater_value();
		result=da.find() with(item>30);//the result should be stored in to a queue
	endfunction
endclass

module test;
	example e;
	initial begin
		e=new();
		assert(e.randomize());
		e.find_greater_value();
		//foreach(e.da[i])
		$display("data=%0p",e.da);
		$display("greater values=%0p",e.result);
	end
endmodule




































module atm(amount_in,hundred,two_hundred,five_hundred,amount_out,rst,inf,lock,insert_card,a,b,c,d,alarm,enter);
input [11:0]amount_in;
input insert_card;
input [3:0]a,b,c,d;
input enter;
output reg [2:0]hundred;
output reg [1:0]two_hundred;
output reg [3:0]five_hundred;
output reg [11:0]amount_out;
output reg [40*8:0]inf;
output reg lock,alarm;
input rst;
reg [1:0]try_count;
reg [2:0]state=0; 
reg [450:0]mem[4000:0];
parameter INSERT_CARD=3'b000;
parameter ENTER_PIN=3'b001;
parameter ALARM=3'b010;
parameter ENTER_MONEY=3'b011;
parameter COLLECT_MONEY=3'b100;
always@(rst,amount_in,insert_card,enter)begin
	if(rst==1)begin
		inf="PLEASE INSERT YOUR CARD";
		state=INSERT_CARD;
		hundred=0;
		two_hundred=0;
		five_hundred=0;
		amount_out=0;
		lock=1;
try_count=0;
	end
	if(rst==0)begin
		case(state)
			INSERT_CARD:begin
				if(insert_card==1)begin
inf="PLEASE ENTER UR PIN";
							state=ENTER_PIN;
			end
			if(insert_card==0)begin
				inf="PLEASE INSERT CARD";
				state=INSERT_CARD;
			end
		end
		ENTER_PIN:begin
			if(a==1 && b==2  && c==6 && d==7)begin
				inf=" ENTER YOUR AMOUNT";
				lock=0;
				alarm=0;
				state=ENTER_MONEY;
			end 
			else begin
				try_count=try_count+1;
				if(try_count==3)begin
					inf="WRONG PASSWORD";
					state=ALARM;
				end
				else
					state=ENTER_PIN;
			end
		end
		ALARM: begin
		    alarm=1;
                    lock=1;
		    state=INSERT_CARD;
	    end
	    ENTER_MONEY:begin
 amount_out=1;
		    mem[enter]={amount_in};
		    {amount_out}=mem[enter];

		    if(amount_in==12'b000000000000)begin
			    hundred=0;
			    two_hundred=0;
			    five_hundred=0;
			    inf="PLEASE TAKE UR 0 RS";
                            state=COLLECT_MONEY;
			    		    end
		    if(amount_in==12'b000001100100)begin
			    hundred=1;
			    two_hundred=0;
			    five_hundred=0;
			     inf="PLEASE TAKE UR RS";
                            
		    end
		    if(amount_in==12'b000011001000)begin
			     hundred=0;
			    two_hundred=1;
			    five_hundred=0;
			     inf="PLEASE TAKE UR RS";
 state=COLLECT_MONEY;

			     

		    end
		    if(amount_in==12'b000100101100)begin
			     hundred=1;
			    two_hundred=1;
			    five_hundred=0;
			     inf="PLEASE TAKE UR RS";
			     state=COLLECT_MONEY;

		    end
                    if(amount_in==12'b000110010000)begin
			     hundred=0;
			    two_hundred=2;
			    five_hundred=0;
			     inf="PLEASE TAKE UR RS";
			     state=COLLECT_MONEY;

		    end
		    if(amount_in==12'b000111110100)begin
			     inf="PLEASE TAKE UR RS";

			     hundred=0;
			    two_hundred=0;
			    five_hundred=1;
 state=COLLECT_MONEY;

			   		    end
                    if(amount_in==12'b001001011000)begin
			     inf="PLEASE TAKE UR UNDRED RS";

			     hundred=1;
			    two_hundred=0;
			    five_hundred=1;
 state=COLLECT_MONEY;

			   		    end
	            if(amount_in==12'b001010111100)begin
			     inf="PLEASE TAKE UR  RS";
			     hundred=0;
			    two_hundred=1;
			    five_hundred=1;
 state=COLLECT_MONEY;

			    
		    end
		    if(amount_in==12'b001111101000)begin
			     inf="PLEASE TAKE UR  RS";

			     hundred=0;
			    two_hundred=0;
			    five_hundred=2;
 state=COLLECT_MONEY;

			    		    end
		    if(amount_in==12'b011111010000)begin
			     inf="COLLECT YOUR AMOUNT";

			     hundred=0;
			    two_hundred=0;
			    five_hundred=4;
 state=COLLECT_MONEY;

			   
		    end
		    if(amount_in==12'b101110111000)begin
			     inf="PLEASE TAKE UR  RS";

			     hundred=0;
			    two_hundred=0;
			    five_hundred=6;
 state=COLLECT_MONEY;

			   

		    end
		    if(amount_in==12'b100011111100)begin
			     inf="COLLECT YOUR AMOUNT";

			     hundred=1;
			    two_hundred=1;
			    five_hundred=4;
 state=COLLECT_MONEY;

			   
		    end

		    if(amount_in==12'b111110100000)begin
			     inf="PLEASE COLLECT UR MONEY";
			     hundred=0;
			    two_hundred=0;
			    five_hundred=8;
 state=COLLECT_MONEY;

		    end
                  	    end
	    COLLECT_MONEY:begin
 		                       inf="COLLECT YOUR AMOUNT";
	    end
    endcase
    end
    end
endmodule


//TB

module top;
reg [11:0]amount_in;
reg insert_card;
reg [3:0]a,b,c,d;
wire [2:0]hundred;
reg enter;
wire [1:0]two_hundred;
wire [3:0]five_hundred;
wire [11:0]amount_out;
wire [40*8:0]inf;
wire lock,alarm;
reg rst;

atm xyz (.amount_in(amount_in),.hundred(hundred),.two_hundred(two_hundred),.five_hundred(five_hundred),.amount_out(amount_out),.rst(rst),.inf(inf),.lock(lock),.insert_card(insert_card),.a(a),.b(b),.c(c),.d(d),.alarm(alarm),.enter(enter));

initial begin
	rst=1;#10;
	rst=0;
insert_card=1;#10; a=1; b=2; c=6; d=7;#10;
amount_in=12'b100011111100;#10;
enter=1;#10;
end
initial begin
	$monitor("amount_in=%d  inf=%s amount_out=%d hundred=%d two_hundred=%d five_hundred=%d",amount_in,inf,amount_out,hundred,two_hundred,five_hundred);
end
endmodule

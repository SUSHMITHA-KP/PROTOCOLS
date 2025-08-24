module apb(pwrite,pclk,presetn,pwdata,prdata,paddr,penable,psel1,psel2,pready,pslerr);
input pwrite,penable,psel1,psel2;
input pclk,presetn;
input [31:0]pwdata;
input [31:0]paddr;
output reg [31:0]prdata;
output reg pready;
output reg pslerr;

reg [31:0] mem[1000:0];//1001 request generates in thiscs ase
integer i;

always @(*)begin
	if(presetn ==0)begin
		prdata=0;
		pslerr=0;
		pready=0;
		for (i=0;i<=1000;i=i+1) begin//ideal state
			mem[paddr]=0;
		end
	end
	if (presetn==1) begin
		if (pwrite==1)begin
			if (psel1==1)begin
				if(penable==1)begin #20;
					pready=1;
					if(paddr>0 && paddr<10)begin
						pslerr=0;
					end
					else begin
						pslerr=1;
						prdata=0;
					end
					mem[paddr]=pwdata;
				end
				else begin
					pready=0;
				end
			end
			if(psel2==1)begin
				if(penable==1)begin
					pready=1;
					if(paddr>9 && paddr<20)begin
						pslerr=0;
					end
					else begin
						pslerr=1;
						prdata=0;
					end
					mem[paddr]=pwdata;
				end
				else begin
					pready=0;
				end
			end
		end

		if (pwrite==0)begin
			if(psel1==1)begin
			if(penable==1)begin #20;
				pready=1;
				if (paddr>0 && paddr<10)begin
					prdata=mem[paddr];
					pslerr=0;
				end
				else begin
					pslerr=1;
					prdata=0;
				end
			end
			else
				pready=0;
		end

		if(psel2==1) begin
			if(penable==1)begin
				pready=1;
				if(paddr>9 && paddr<20)begin
					prdata=mem[paddr];
					pslerr=0;
				end
				else begin
					pslerr=1;
					prdata=0;
				end
			end
			else 
				pready=0;
		end
	end
end
end
endmodule

module top;
reg pwrite;
reg pclk,presetn;
reg [31:0] pwdata;
reg [31:0] paddr;
wire [31:0] prdata;
reg penable ,psel1 ,psel2;
wire pready, pslerr;
integer i;

apb xyz(.pwrite(pwrite),.pclk(pclk),.presetn( presetn),.pwdata( pwdata) , .prdata(prdata),.paddr(paddr),.penable(penable) , .psel1(psel1),.pready(pready),.pslerr(pslerr),.psel2(psel2));

initial begin 
	pclk=0;
	forever #5 pclk=~pclk;
end

initial begin #5;
presetn=0; #10;

presetn=1;psel1=1;psel2=0;write();

presetn=0;paddr=0;pwdata=0;pwrite=0;psel1=0;psel2=0;#10;
presetn=1;psel1=0;psel2=1;write();

presetn=0;paddr=0;pwdata=0;pwrite=0;psel1=0;psel2=0;penable=0;#10;
presetn=1;psel1=1;psel2=0;read();

presetn=0;paddr=0;pwdata=0;pwrite=0;psel1=0;psel2=0;#10;
presetn=1;psel1=0;psel2=1;read();

end

task write();
	begin
		for(i=0;i<=16;i=i+1)begin
			@(posedge pclk) begin
				paddr=i+1;
				pwdata=i+1;
				penable=0;
				pwrite=1;

			@(posedge pclk)begin
				penable=1;
				wait(pready==1);
			end end
		end
	end
endtask

task read();
	begin
		for(i=0;i<=16;i=i+1)begin
			@(posedge pclk) begin
				paddr=i+1;
				pwrite=0;
				penable=0;
			@(posedge pclk)begin
				penable=1;
				wait(pready==1);
			end
		end
	end
end
endtask
initial begin #3000;
$finish();
end

endmodule

module wishbone (
    input wire clk,
    input wire rst,
    output reg [31:0] wb_data_o,
    input wire [31:0] wb_data_i,
    output reg wb_err_o,
    output reg wb_stb_o,
    output reg wb_cyc_o,
    input wb_we,
input master,slave,
input wb_cyc_i,
input [31:0] wb_stb_i,
input [31:0]wb_adr_i,
output reg wb_ack_o=0
);
parameter DEFAULT =2'b00;
parameter WRITE =2'b01;
parameter READ=2'b10;
reg [200:0] memory [0:1000];
reg [2:0]state=0; 
 always @(posedge clk or posedge rst) begin
	    if (rst) begin
            state = DEFAULT;
            wb_data_o = 32'b0;
            wb_stb_o = 1'b0;
            wb_cyc_o = 1'b0;
        end
       	else begin
         if(master==1 && slave==0)begin
case (state)	
         DEFAULT: begin
            wb_data_o = 32'b0;
                wb_stb_o = 1'b0;
                wb_cyc_o = 1'b0;
                if (wb_we==1) begin
                    state = WRITE;
                end else if (wb_we==0) begin
                    state = READ;
                end
            end
            WRITE: begin
               memory[wb_adr_i]=wb_data_i;
                wb_stb_o = 1'b1;
                wb_cyc_o = 1'b1;
		if( wb_stb_o  && wb_cyc_o)begin
			wb_ack_o=1;
		end
                if (wb_ack_o) begin
			wb_err_o=0;
                    state = DEFAULT;
                end
		else
			wb_err_o=1;
            end
            READ: begin
                wb_data_o=memory[wb_adr_i];
                wb_stb_o = 1'b1;
                wb_cyc_o = 1'b1;
		if( wb_stb_o && wb_cyc_o)begin
			wb_ack_o=1;
		end
                 if (wb_ack_o) begin
                    state = DEFAULT;
		    wb_err_o=0;
                end
		else
			wb_err_o=1;
            end
        endcase
	    end
    end
    end
    always @(posedge clk or posedge rst) begin
	    if(master==0 && slave==1)begin
        if (rst) begin
            wb_ack_o = 1'b0;
        end else begin  
            if (wb_cyc_i && wb_stb_i) begin
                wb_ack_o = 1'b1;
                if (wb_we==1) begin
                    memory[wb_adr_i] = wb_data_i;
                end else begin
                    wb_data_o = memory[wb_adr_i];
                end
            end
        end
    end
end
endmodule


//tb
module top;
    reg clk;
    reg rst;
    wire [31:0] wb_data_o;
    reg [31:0] wb_data_i;
    wire wb_stb_o;
    wire wb_cyc_o;
    wire wb_err_o;
    reg wb_we;
reg master,slave;
reg wb_cyc_i;
reg [31:0] wb_stb_i;
reg [31:0]wb_adr_i;
wire wb_ack_o;
wishbone uut ( .clk(clk),.rst(rst),.wb_data_o(wb_data_o),.wb_data_i(wb_data_i),.wb_stb_o(wb_stb_o),.wb_cyc_o(wb_cyc_o),.wb_err_o(wb_err_o),
        .wb_we(wb_we),.master(master),.slave(slave),.wb_cyc_i(wb_cyc_i),.wb_stb_i(wb_stb_i),.wb_adr_i(wb_adr_i),.wb_ack_o(wb_ack_o)  );
    // Clock generation
    always #10 clk = ~clk;
    initial begin
        // Initialize signals
        clk = 0;
        rst = 1;

        wb_data_i = 32'b0;     
        #10 rst = 0;
        // Write 
        #10;
	master=1;slave=0;#10;
	wb_we=1;#10;
	wb_adr_i=32'b11110000;#10;
	wb_data_i=32'b00100101;#10;
        // Read 
        #10;slave=1;master=0;#10;
	wb_we=0;#10;
	wb_cyc_i=1;wb_stb_i=1;#10;
	wb_adr_i=32'b11110000;#20;

        //write
	master=1;slave=0;#10;
	wb_we=1;#10;
	wb_adr_i=32'b11111110;#10;
	wb_data_i=32'b11111111;#10;
        // Read 
        #10;slave=1;master=0;#10;
	wb_we=0;#10;
	wb_cyc_i=1;wb_stb_i=1;#10;
	wb_adr_i=32'b11111110;#20;


         $finish;
    end
    initial begin
	    $monitor("clk=%d rst=%d wb_data_i=%d wb_data_o=%d   wb_stb_o=%d   wb_cyc_o=%d  wb_err_o=%d   wb_we=%d  master=%d   slave=%d   wb_cyc_i=%d   wb_stb_i=%d   wb_adr_i=%d   wb_ack_o=%d ",clk,rst,wb_data_i,wb_data_o,wb_stb_o, wb_cyc_o,wb_err_o,wb_we,master,slave,wb_cyc_i,wb_stb_i,wb_adr_i,wb_ack_o);
    end
endmodule




























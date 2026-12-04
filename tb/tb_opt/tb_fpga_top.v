
`define  TRACE  1
//`define DBG_READ_MEMORY 1
//`define DBG_CONTROL_CPU 1

`timescale  1 ns / 1 ps

module tb_top;

localparam CLK_FREQ            = 50000000;
localparam UART_BAUD_RATE      = 115200;
localparam UART_PARITY         = "NONE";

reg clk125mhz;
initial
begin
	clk125mhz = 0;
    forever
    begin 
        clk125mhz = #4 ~clk125mhz;  // 125Mhz board clock
    end
end

reg  clk; //  = u_board.clk_i;
initial
begin
	clk = 0;
    forever
	begin
		clk = #10 ~clk;  // 50Mhz
	end
end

reg  rst;


reg [7:0] mem[131072:0];
integer i;
integer f;
integer file_size;


initial
begin
    $display("Starting bench");

`ifdef TRACE
    begin
        $dumpfile("waveform.vcd");
        //$dumpvars(0, tb_top);
		$dumpvars(0, u_fpga_top);
    end
`endif

    // Reset
    rst = 1;
    repeat (10) @(posedge clk);
    rst = 0;

	$display("Load program into memory");
    for (i=0;i<131072;i=i+1)
        mem[i] = 0;
	//$readmemh("inst.data", u_fpga_top.axi_ram.mem);
    //f = $fopen("./build/hello_world.bin", "rb");
    f = $fopen("inst.data", "rb");
    //f = $fopen("../sw/apps/hello_world/build.riscv.hello_world/hello_world.bin", "rb");
    //f = $fopen("../../../../../../../sw/build.riscv.hello_world/hello_world.bin", "rb");
    //f = $fopen("../../../../../../../sw/apps/dhrystone/build.riscv.dhrystone/dhrystone.bin", "rb");
    //f = $fopen("../../../../../../../sw/apps/coremark_xheep/build.riscv.coremark/coremark.bin", "rb");
    file_size = $fread(mem, f);
    $fclose(f);
	$display("read size:%8x\n", file_size);
    for (i=0;i<file_size;i=i+4)
	begin
        u_fpga_top.axi_ram.mem[i>>2] = {mem[i+3],mem[i+2],mem[i+1],mem[i]};
		//$display("write mem[%08x]=%08x, byte:%02x_%02x_%02x_%02x\n", i, u_fpga_top.axi_ram.mem[i>>2], mem[i+3],mem[i+2],mem[i+1],mem[i]);
	end
	//file_size = $fread(u_fpga_top.axi_ram.mem, f);
	//$display("read size2:%8x\n", file_size);

end



wire  [3:0]   led;

wire uart_from_dut;
wire uart_to_dut;

wire        en_from_dut;
wire [ 7:0] byte_from_dut;

reg         en_to_dut   = 1'b0;
reg  [ 7:0] byte_to_dut = 8'h0;


integer file_log;

initial begin
    file_log=0;
	file_log = $fopen("./uart.log", "w");  // 文本方式写log //
end

always @ (posedge clk)
begin
    if (en_from_dut)
	begin
        $write("received byte: %02x\n", byte_from_dut);
		$fwrite(file_log, "%c", byte_from_dut);
	end
end

//-----------------------------------------------------------------------------------------------------------------------------
// generate data to DUT
//-----------------------------------------------------------------------------------------------------------------------------
initial begin
    while  (rst) @(posedge clk);
    repeat (100) @(posedge clk);

`ifdef DBG_READ_MEMORY
    // read memory to check $readmem read .bin ok
    $write("check the fist instruction:\n");
    @(posedge clk) en_to_dut   <= 1'b1;
                   byte_to_dut <= 8'h11;
    @(posedge clk) byte_to_dut <= 8'h04;
    @(posedge clk) byte_to_dut <= 8'h00;  // memory add:0x0
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) en_to_dut   <= 1'b0;
    repeat (10000) @(posedge clk);
`endif

`ifdef DBG_CONTROL_CPU  // 从dbg_bridge发送脱离复位命令启动CPU工作 //
    // write 1 to de-reset u_cpu, cpu脱离复位，开始取指令执行 //
    @(posedge clk) en_to_dut   <= 1'b1;
                   byte_to_dut <= 8'h10;
    @(posedge clk) byte_to_dut <= 8'h04;
    @(posedge clk) byte_to_dut <= 8'hF0;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h01;  // 1-de-reset u_cpu
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) en_to_dut   <= 1'b0;
    repeat (10000) @(posedge clk);
    
`else  // 强行驱动cpu脱离复位
    force u_fpga_top.u_soc.rst_cpu_i = 1'b0;
`endif

/*
    // write gpio
    @(posedge clk) en_to_dut   <= 1'b1;
                   byte_to_dut <= 8'h10;
    @(posedge clk) byte_to_dut <= 8'h04;
    @(posedge clk) byte_to_dut <= 8'hF0;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h55;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) en_to_dut   <= 1'b0;
    repeat (10000) @(posedge clk);

    // read gpio
    @(posedge clk) en_to_dut   <= 1'b1;
                   byte_to_dut <= 8'h11;
    @(posedge clk) byte_to_dut <= 8'h04;
    @(posedge clk) byte_to_dut <= 8'hF0;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) en_to_dut   <= 1'b0;
    repeat (10000) @(posedge clk);

    // write memory
    @(posedge clk) en_to_dut   <= 1'b1;
                   byte_to_dut <= 8'h10;
    @(posedge clk) byte_to_dut <= 8'h04;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h04;
    @(posedge clk) byte_to_dut <= 8'h12;
    @(posedge clk) byte_to_dut <= 8'h34;
    @(posedge clk) byte_to_dut <= 8'h56;
    @(posedge clk) byte_to_dut <= 8'h78;
    @(posedge clk) en_to_dut   <= 1'b0;
    repeat (10000) @(posedge clk);
*/

/*
    // write 0x00 reset cpu
    @(posedge clk) en_to_dut   <= 1'b1;
                   byte_to_dut <= 8'h10;
    @(posedge clk) byte_to_dut <= 8'h04;
    @(posedge clk) byte_to_dut <= 8'hF0;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) byte_to_dut <= 8'h00;
    @(posedge clk) en_to_dut   <= 1'b0;
    repeat (10000) @(posedge clk);
*/

    repeat (10000000) @(posedge clk);
    
    // close file
    if (file_log) begin
        $fclose(file_log);
    end
    $stop;
end

/////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////

// 根据测试程序更新的x26，x27的值判断case是否执行成功(参考了tinyriscv) //
wire [31:0] x3   = u_fpga_top.u_soc.u_core.u_core.u_issue.u_regfile.reg_r3_q;
wire [31:0] x26  = u_fpga_top.u_soc.u_core.u_core.u_issue.u_regfile.reg_r26_q;
wire [31:0] x27  = u_fpga_top.u_soc.u_core.u_core.u_issue.u_regfile.reg_r27_q;
//wire [31:0] x3   = u_fpga_top.u_soc.u_core.u_core.u_issue.u_regfile.get_register(3);
//wire [31:0] x26  = u_fpga_top.u_soc.u_core.u_core.u_issue.u_regfile.get_register(26);
//wire [31:0] x27  = u_fpga_top.u_soc.u_core.u_core.u_issue.u_regfile.get_register(27);



/*
initial begin
    wait (u_fpga_top.u_soc.rst_cpu_i == 1'b0);  // 等待cpu脱离复位 //
    repeat (100) @(posedge clk);

    wait(x26 == 32'b1);   // wait sim end, when x26 == 1
    repeat (100) @(posedge clk);

    if (x27 == 32'b1) begin
        $display("~~~~~~~~~~~~~~~~~~~ TEST_PASS ~~~~~~~~~~~~~~~~~~~");
    end else begin
        $display("~~~~~~~~~~~~~~~~~~~ TEST_FAIL ~~~~~~~~~~~~~~~~~~~~");
        $display("fail testnum = %2d", x3);
        //for (r = 0; r < 32; r = r + 1)
        //    $display("x%2d = 0x%x", r, tinyriscv_soc_top_0.u_tinyriscv.u_regs.regs[r]);
    end

    repeat (1000) @(posedge clk);
    $finish();

end
*/

/////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////



// stop simulation
// 自循环指令 //
localparam [31:0] INST_JAL_X0_0 = 32'h0000_006f;
localparam [31:0] INST_JAL_X1_0 = 32'h0000_00ef;
wire [31:0] inst_if = u_fpga_top.u_soc.u_core.u_core.u_fetch.fetch_instr_o;
wire inst_valid = u_fpga_top.u_soc.u_core.u_core.u_fetch.fetch_valid_o;
wire is_self_jal = inst_valid & (inst_if == INST_JAL_X0_0) || (inst_if == INST_JAL_X1_0);

`ifdef ABC
always @ (posedge clk)
begin
    if (is_self_jal)
	begin
        $write("Stop sim at self jal instruction\n");
        // cycles
        $display("run cycles = :%d\n", u_fpga_top.u_soc.u_core.u_core.u_csr.u_csrfile.csr_mcycle_r);
        
        // instrets
        $display("retired instructions = :%d\n", u_fpga_top.u_soc.u_core.u_core.u_csr.u_csrfile.csr_minstret_r);
        
        // close file
        if (file_log) begin
            $fclose(file_log);
        end
        //$stop;
        $finish;
	end
end
`endif

// 
initial begin
    wait (u_fpga_top.u_soc.rst_cpu_i == 1'b0);  // 等待cpu脱离复位 //
    repeat (10) @(posedge clk);
    fork
        begin : wait_jal
            wait (is_self_jal);
            $display("[SELF_JAL] self jal instruction detected");
            repeat (1000) @(posedge clk);
        end
        begin : wait_result
            wait(x26 == 32'b1);   // wait sim end, when x26 == 1
            repeat (10) @(posedge clk);
            if (x27 == 32'b1) begin
                $display("[RESULT]~~~~~~~~~~~~~~~~~~~ TEST_PASS ~~~~~~~~~~~~~~~~~~~");
            end else begin
                $display("[RESULT]~~~~~~~~~~~~~~~~~~~ TEST_FAIL ~~~~~~~~~~~~~~~~~~~~");
                $display("fail testnum = %2d", x3);
                //for (r = 0; r < 32; r = r + 1)
                //    $display("x%2d = 0x%x", r, tinyriscv_soc_top_0.u_tinyriscv.u_regs.regs[r]);
            end
            repeat (10) @(posedge clk);
            $finish;
        end
        begin : wait_timeout
            repeat (10000) @(posedge clk);
            $display("[TIMEOUT]");
            repeat (10) @(posedge clk);
        end
    join;

    //disable fork;   // 终止其余仍在等待的分支
    $finish;
end


// 统计指令 //


wire dbg_txd_w;
wire uart_txd_w;
wire [31:0] gpio_output_w;
assign led[3:0] = gpio_output_w[3:0];

fpga_top
#(
    .CLK_FREQ(CLK_FREQ)  // 50Mhz
    ,.BAUDRATE(UART_BAUD_RATE)
    ,.C_SCK_RATIO(50)
)
u_fpga_top
(
    .clk_i(clk),
    .rst_i(rst),      // (rst_sys_w),

    // GPIO
    .gpio_input_i ({30'b0, 2'b01}),
    .gpio_output_o(gpio_output_w),
    .gpio_output_enable_o(),

    // UART
    .dbg_rxd_o(dbg_txd_w),
    .dbg_txd_i(uart_to_dut),

    .uart_rxd_o(uart_txd_w),
    .uart_txd_i(uart_to_dut),

    // SPI
    .spi_miso_i(1'b0),
    .spi_clk_o(),
    .spi_mosi_o(),
    .spi_cs_o()
);

reg txd_q;

always @ (posedge clk or posedge rst)
if (rst)
    txd_q <= 1'b1;
else
    txd_q <= dbg_txd_w & uart_txd_w;

// 'OR' two UARTs together
assign uart_from_dut  = txd_q;

uart_tx #(
    .CLK_FREQ                  ( CLK_FREQ             ),
    .BAUD_RATE                 ( UART_BAUD_RATE       ),
    .PARITY                    ( "NONE"               ),
    .STOP_BITS                 ( 1                    ),
    .BYTE_WIDTH                ( 1                    ),
    .FIFO_EA                   ( 18                   ),
    .EXTRA_BYTE_AFTER_TRANSFER ( ""                   ),
    .EXTRA_BYTE_AFTER_PACKET   ( ""                   )
) u_uart_tx (
    .rstn                      ( !rst                 ),
    .clk                       ( clk                  ),
    .i_tready                  (                      ),
    .i_tvalid                  ( en_to_dut            ),
    .i_tdata                   ( byte_to_dut          ),
    .i_tkeep                   ( 1'b1                 ),
    .i_tlast                   ( 1'b0                 ),
    .o_uart_tx                 ( uart_to_dut          )
);

uart_rx #(
    .CLK_FREQ                  ( CLK_FREQ             ),
    .BAUD_RATE                 ( UART_BAUD_RATE       ),
    .PARITY                    ( "NONE"               ),
    .FIFO_EA                   ( 0                    )
) u_uart_rx (
    .rstn                      ( !rst                 ),
    .clk                       ( clk                  ),
    .i_uart_rx                 ( uart_from_dut        ),
    .o_tready                  ( 1'b1                 ),
    .o_tvalid                  ( en_from_dut          ),
    .o_tdata                   ( byte_from_dut        ),
    .o_overflow                (                      )
);


endmodule
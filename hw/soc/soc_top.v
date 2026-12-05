

module soc_top
#(
     parameter CLK_FREQ         = 50000000  // 
    ,parameter BAUDRATE         = 115200    // 
    ,parameter C_SCK_RATIO      = 50
)
(
    // Inputs
     input           clk_i
    ,input           rst_i
    ,input  [ 31:0]  reset_vector_i
    ,input           inport_awvalid_i
    ,input  [ 31:0]  inport_awaddr_i
    ,input           inport_wvalid_i
    ,input  [ 31:0]  inport_wdata_i
    ,input  [  3:0]  inport_wstrb_i
    ,input           inport_bready_i
    ,input           inport_arvalid_i
    ,input  [ 31:0]  inport_araddr_i
    ,input           inport_rready_i
    ,input           rst_cpu_i
    ,input           spi_miso_i
    ,input           uart_txd_i
    ,input  [ 31:0]  gpio_input_i
    ,input           mem_awready_i
    ,input           mem_wready_i
    ,input           mem_bvalid_i
    ,input  [  1:0]  mem_bresp_i
    ,input  [  3:0]  mem_bid_i
    ,input           mem_arready_i
    ,input           mem_rvalid_i
    ,input  [ 31:0]  mem_rdata_i
    ,input  [  1:0]  mem_rresp_i
    ,input  [  3:0]  mem_rid_i
    ,input           mem_rlast_i

    // Outputs
    ,output          inport_awready_o
    ,output          inport_wready_o
    ,output          inport_bvalid_o
    ,output [  1:0]  inport_bresp_o
    ,output          inport_arready_o
    ,output          inport_rvalid_o
    ,output [ 31:0]  inport_rdata_o
    ,output [  1:0]  inport_rresp_o
    ,output          spi_clk_o
    ,output          spi_mosi_o
    ,output          spi_cs_o
    ,output          uart_rxd_o
    ,output [ 31:0]  gpio_output_o
    ,output [ 31:0]  gpio_output_enable_o
    ,output          mem_awvalid_o
    ,output [ 31:0]  mem_awaddr_o
    ,output [  3:0]  mem_awid_o
    ,output [  7:0]  mem_awlen_o
    ,output [  1:0]  mem_awburst_o
    ,output          mem_wvalid_o
    ,output [ 31:0]  mem_wdata_o
    ,output [  3:0]  mem_wstrb_o
    ,output          mem_wlast_o
    ,output          mem_bready_o
    ,output          mem_arvalid_o
    ,output [ 31:0]  mem_araddr_o
    ,output [  3:0]  mem_arid_o
    ,output [  7:0]  mem_arlen_o
    ,output [  1:0]  mem_arburst_o
    ,output          mem_rready_o
);

wire           irq_w;

// Parameters
localparam S_COUNT = 3;
localparam M_COUNT = 2;
localparam DATA_WIDTH = 32;
localparam ADDR_WIDTH = 32;
localparam STRB_WIDTH = (DATA_WIDTH/8);
localparam ID_WIDTH = 4;
localparam AWUSER_ENABLE = 0;
localparam AWUSER_WIDTH = 1;
localparam WUSER_ENABLE = 0;
localparam WUSER_WIDTH = 1;
localparam BUSER_ENABLE = 0;
localparam BUSER_WIDTH = 1;
localparam ARUSER_ENABLE = 0;
localparam ARUSER_WIDTH = 1;
localparam RUSER_ENABLE = 0;
localparam RUSER_WIDTH = 1;
localparam FORWARD_ID = 1;
localparam M_REGIONS = 1;
//localparam M_BASE_ADDR = {32'h03000000, 32'h02000000, 32'h01000000, 32'h00000000};
localparam M_BASE_ADDR = {32'h90000000, 32'h00000000};
localparam M_ADDR_WIDTH = {M_COUNT{{M_REGIONS{32'd28}}}};
localparam M_CONNECT_READ = {M_COUNT{{S_COUNT{1'b1}}}};
localparam M_CONNECT_WRITE = {M_COUNT{{S_COUNT{1'b1}}}};
localparam M_SECURE = {M_COUNT{1'b0}};

// 定义M和S的INDEX
localparam INST_IDX  = 0; //指令master //
localparam DATA_IDX  = 1; //数据master //
localparam DBG_IDX   = 2; // dbg_uart master //

localparam MEM_IDX   = 0; // mem slave //
localparam PERI_IDX  = 1; // peri slave // 


wire [S_COUNT*ID_WIDTH-1:0]     s_axi_awid;
wire [S_COUNT*ADDR_WIDTH-1:0]   s_axi_awaddr;
wire [S_COUNT*8-1:0]            s_axi_awlen;
wire [S_COUNT*3-1:0]            s_axi_awsize;
wire [S_COUNT*2-1:0]            s_axi_awburst;
wire [S_COUNT-1:0]              s_axi_awlock;
wire [S_COUNT*4-1:0]            s_axi_awcache;
wire [S_COUNT*3-1:0]            s_axi_awprot;
wire [S_COUNT*4-1:0]            s_axi_awqos;
wire [S_COUNT*AWUSER_WIDTH-1:0] s_axi_awuser;
wire [S_COUNT-1:0]              s_axi_awvalid;
wire [S_COUNT*DATA_WIDTH-1:0]   s_axi_wdata;
wire [S_COUNT*STRB_WIDTH-1:0]   s_axi_wstrb;
wire [S_COUNT-1:0]              s_axi_wlast;
wire [S_COUNT*WUSER_WIDTH-1:0]  s_axi_wuser;
wire [S_COUNT-1:0]              s_axi_wvalid;
wire [S_COUNT-1:0]              s_axi_bready;
wire [S_COUNT*ID_WIDTH-1:0]     s_axi_arid;
wire [S_COUNT*ADDR_WIDTH-1:0]   s_axi_araddr;
wire [S_COUNT*8-1:0]            s_axi_arlen;
wire [S_COUNT*3-1:0]            s_axi_arsize;
wire [S_COUNT*2-1:0]            s_axi_arburst;
wire [S_COUNT-1:0]              s_axi_arlock;
wire [S_COUNT*4-1:0]            s_axi_arcache;
wire [S_COUNT*3-1:0]            s_axi_arprot;
wire [S_COUNT*4-1:0]            s_axi_arqos;
wire [S_COUNT*ARUSER_WIDTH-1:0] s_axi_aruser;
wire [S_COUNT-1:0]              s_axi_arvalid;
wire [S_COUNT-1:0]              s_axi_rready;
wire [M_COUNT-1:0]              m_axi_awready;
wire [M_COUNT-1:0]              m_axi_wready;
wire [M_COUNT*ID_WIDTH-1:0]     m_axi_bid;
wire [M_COUNT*2-1:0]            m_axi_bresp;
wire [M_COUNT*BUSER_WIDTH-1:0]  m_axi_buser;
wire [M_COUNT-1:0]              m_axi_bvalid;
wire [M_COUNT-1:0]              m_axi_arready;
wire [M_COUNT*ID_WIDTH-1:0]     m_axi_rid;
wire [M_COUNT*DATA_WIDTH-1:0]   m_axi_rdata;
wire [M_COUNT*2-1:0]            m_axi_rresp;
wire [M_COUNT-1:0]              m_axi_rlast;
wire [M_COUNT*RUSER_WIDTH-1:0]  m_axi_ruser;
wire [M_COUNT-1:0]              m_axi_rvalid;

// Outputs
wire [S_COUNT-1:0]              s_axi_awready;
wire [S_COUNT-1:0]              s_axi_wready;
wire [S_COUNT*ID_WIDTH-1:0]     s_axi_bid;
wire [S_COUNT*2-1:0]            s_axi_bresp;
wire [S_COUNT*BUSER_WIDTH-1:0]  s_axi_buser;
wire [S_COUNT-1:0]              s_axi_bvalid;
wire [S_COUNT-1:0]              s_axi_arready;
wire [S_COUNT*ID_WIDTH-1:0]     s_axi_rid;
wire [S_COUNT*DATA_WIDTH-1:0]   s_axi_rdata;
wire [S_COUNT*2-1:0]            s_axi_rresp;
wire [S_COUNT-1:0]              s_axi_rlast;
wire [S_COUNT*RUSER_WIDTH-1:0]  s_axi_ruser;
wire [S_COUNT-1:0]              s_axi_rvalid;

wire [M_COUNT*ID_WIDTH-1:0]     m_axi_awid;
wire [M_COUNT*ADDR_WIDTH-1:0]   m_axi_awaddr;
wire [M_COUNT*8-1:0]            m_axi_awlen;
wire [M_COUNT*3-1:0]            m_axi_awsize;
wire [M_COUNT*2-1:0]            m_axi_awburst;
wire [M_COUNT-1:0]              m_axi_awlock;
wire [M_COUNT*4-1:0]            m_axi_awcache;
wire [M_COUNT*3-1:0]            m_axi_awprot;
wire [M_COUNT*4-1:0]            m_axi_awqos;
wire [M_COUNT*4-1:0]            m_axi_awregion;
wire [M_COUNT*AWUSER_WIDTH-1:0]  m_axi_awuser;
wire [M_COUNT-1:0]              m_axi_awvalid;
wire [M_COUNT*DATA_WIDTH-1:0]   m_axi_wdata;
wire [M_COUNT*STRB_WIDTH-1:0]   m_axi_wstrb;
wire [M_COUNT-1:0]              m_axi_wlast;
wire [M_COUNT*WUSER_WIDTH-1:0]  m_axi_wuser;
wire [M_COUNT-1:0]              m_axi_wvalid;
wire [M_COUNT-1:0]              m_axi_bready;
wire [M_COUNT*ID_WIDTH-1:0]     m_axi_arid;
wire [M_COUNT*ADDR_WIDTH-1:0]   m_axi_araddr;
wire [M_COUNT*8-1:0]            m_axi_arlen;
wire [M_COUNT*3-1:0]            m_axi_arsize;
wire [M_COUNT*2-1:0]            m_axi_arburst;
wire [M_COUNT-1:0]              m_axi_arlock;
wire [M_COUNT*4-1:0]            m_axi_arcache;
wire [M_COUNT*3-1:0]            m_axi_arprot;
wire [M_COUNT*4-1:0]            m_axi_arqos;
wire [M_COUNT*4-1:0]            m_axi_arregion;
wire [M_COUNT*ARUSER_WIDTH-1:0]  m_axi_aruser;
wire [M_COUNT-1:0]              m_axi_arvalid;
wire [M_COUNT-1:0]              m_axi_rready;

// axi connect
axi_interconnect #(
    .S_COUNT(S_COUNT),
    .M_COUNT(M_COUNT),
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH),
    .STRB_WIDTH(STRB_WIDTH),
    .ID_WIDTH(ID_WIDTH),
    .AWUSER_ENABLE(AWUSER_ENABLE),
    .AWUSER_WIDTH(AWUSER_WIDTH),
    .WUSER_ENABLE(WUSER_ENABLE),
    .WUSER_WIDTH(WUSER_WIDTH),
    .BUSER_ENABLE(BUSER_ENABLE),
    .BUSER_WIDTH(BUSER_WIDTH),
    .ARUSER_ENABLE(ARUSER_ENABLE),
    .ARUSER_WIDTH(ARUSER_WIDTH),
    .RUSER_ENABLE(RUSER_ENABLE),
    .RUSER_WIDTH(RUSER_WIDTH),
    .FORWARD_ID(FORWARD_ID),
    .M_REGIONS(M_REGIONS),
    .M_BASE_ADDR(M_BASE_ADDR),
    .M_ADDR_WIDTH(M_ADDR_WIDTH),
    .M_CONNECT_READ(M_CONNECT_READ),
    .M_CONNECT_WRITE(M_CONNECT_WRITE),
    .M_SECURE(M_SECURE)
)
axi_con (
    .clk(clk_i),
    .rst(rst_i),
    .s_axi_awid   (s_axi_awid),
    .s_axi_awaddr (s_axi_awaddr),
    .s_axi_awlen  (s_axi_awlen),
    .s_axi_awsize (s_axi_awsize),
    .s_axi_awburst(s_axi_awburst),
    .s_axi_awlock (s_axi_awlock),
    .s_axi_awcache(s_axi_awcache),
    .s_axi_awprot (s_axi_awprot),
    .s_axi_awqos  (s_axi_awqos),
    .s_axi_awuser (s_axi_awuser),
    .s_axi_awvalid(s_axi_awvalid),
    .s_axi_awready(s_axi_awready),
    .s_axi_wdata  (s_axi_wdata),
    .s_axi_wstrb  (s_axi_wstrb),
    .s_axi_wlast  (s_axi_wlast),
    .s_axi_wuser  (s_axi_wuser),
    .s_axi_wvalid (s_axi_wvalid),
    .s_axi_wready (s_axi_wready),
    .s_axi_bid    (s_axi_bid),
    .s_axi_bresp  (s_axi_bresp),
    .s_axi_buser  (s_axi_buser),
    .s_axi_bvalid (s_axi_bvalid),
    .s_axi_bready (s_axi_bready),
    .s_axi_arid   (s_axi_arid),
    .s_axi_araddr (s_axi_araddr),
    .s_axi_arlen  (s_axi_arlen),
    .s_axi_arsize (s_axi_arsize),
    .s_axi_arburst(s_axi_arburst),
    .s_axi_arlock (s_axi_arlock),
    .s_axi_arcache(s_axi_arcache),
    .s_axi_arprot (s_axi_arprot),
    .s_axi_arqos  (s_axi_arqos),
    .s_axi_aruser (s_axi_aruser),
    .s_axi_arvalid(s_axi_arvalid),
    .s_axi_arready(s_axi_arready),
    .s_axi_rid    (s_axi_rid),
    .s_axi_rdata  (s_axi_rdata),
    .s_axi_rresp  (s_axi_rresp),
    .s_axi_rlast  (s_axi_rlast),
    .s_axi_ruser  (s_axi_ruser),
    .s_axi_rvalid (s_axi_rvalid),
    .s_axi_rready (s_axi_rready),

    .m_axi_awid    (m_axi_awid),
    .m_axi_awaddr  (m_axi_awaddr),
    .m_axi_awlen   (m_axi_awlen),
    .m_axi_awsize  (m_axi_awsize),
    .m_axi_awburst (m_axi_awburst),
    .m_axi_awlock  (m_axi_awlock),
    .m_axi_awcache (m_axi_awcache),
    .m_axi_awprot  (m_axi_awprot),
    .m_axi_awqos   (m_axi_awqos),
    .m_axi_awregion(m_axi_awregion),
    .m_axi_awuser  (m_axi_awuser),
    .m_axi_awvalid (m_axi_awvalid),
    .m_axi_awready (m_axi_awready),
    .m_axi_wdata   (m_axi_wdata),
    .m_axi_wstrb   (m_axi_wstrb),
    .m_axi_wlast   (m_axi_wlast),
    .m_axi_wuser   (m_axi_wuser),
    .m_axi_wvalid  (m_axi_wvalid),
    .m_axi_wready  (m_axi_wready),
    .m_axi_bid     (m_axi_bid),
    .m_axi_bresp   (m_axi_bresp),
    .m_axi_buser   (m_axi_buser),
    .m_axi_bvalid  (m_axi_bvalid),
    .m_axi_bready  (m_axi_bready),
    .m_axi_arid    (m_axi_arid),
    .m_axi_araddr  (m_axi_araddr),
    .m_axi_arlen   (m_axi_arlen),
    .m_axi_arsize  (m_axi_arsize),
    .m_axi_arburst (m_axi_arburst),
    .m_axi_arlock  (m_axi_arlock),
    .m_axi_arcache (m_axi_arcache),
    .m_axi_arprot  (m_axi_arprot),
    .m_axi_arqos   (m_axi_arqos),
    .m_axi_arregion(m_axi_arregion),
    .m_axi_aruser  (m_axi_aruser),
    .m_axi_arvalid (m_axi_arvalid),
    .m_axi_arready (m_axi_arready),
    .m_axi_rid     (m_axi_rid),
    .m_axi_rdata   (m_axi_rdata),
    .m_axi_rresp   (m_axi_rresp),
    .m_axi_rlast   (m_axi_rlast),
    .m_axi_ruser   (m_axi_ruser),
    .m_axi_rvalid  (m_axi_rvalid),
    .m_axi_rready  (m_axi_rready)
);

wire         axi_l_awvalid_w;
wire [31:0]  axi_l_awaddr_w;
wire         axi_l_wvalid_w;
wire [31:0]  axi_l_wdata_w;
wire [3:0]   axi_l_wstrb_w;
wire         axi_l_bready_w;
wire         axi_l_arvalid_w;
wire [31:0]  axi_l_araddr_w;
wire         axi_l_rready_w;
wire         axi_l_awready_w;
wire         axi_l_wready_w;
wire         axi_l_bvalid_w;
wire [1:0]   axi_l_bresp_w;
wire         axi_l_arready_w;
wire         axi_l_rvalid_w;
wire [31:0]  axi_l_rdata_w;
wire [1:0]   axi_l_rresp_w;


// bridge axi4 to axi4lite
axi_axil_adapter #(
    .ADDR_WIDTH(32),
    .AXI_DATA_WIDTH(32),
    .AXI_STRB_WIDTH(32/8),
    .AXI_ID_WIDTH(4),
    .AXIL_DATA_WIDTH(32),
    .AXIL_STRB_WIDTH(32/8),
    .CONVERT_BURST(1),
    .CONVERT_NARROW_BURST(1)
)
axi2axil (
    .clk(clk_i),
    .rst(rst_i),
    .s_axi_awid   (   m_axi_awid[PERI_IDX*ID_WIDTH+:ID_WIDTH]),
    .s_axi_awaddr ( m_axi_awaddr[PERI_IDX*ADDR_WIDTH+:ADDR_WIDTH]),
    .s_axi_awlen  (  m_axi_awlen[PERI_IDX*8+:8]),
    .s_axi_awsize ( m_axi_awsize[PERI_IDX*3+:3]),
    .s_axi_awburst(m_axi_awburst[PERI_IDX*2+:2]),
    .s_axi_awlock ( m_axi_awlock[PERI_IDX*1+:1]),
    .s_axi_awcache(m_axi_awcache[PERI_IDX*4+:4]),
    .s_axi_awprot ( m_axi_awprot[PERI_IDX*3+:3]),
    .s_axi_awvalid(m_axi_awvalid[PERI_IDX*1+:1]),
    .s_axi_awready(m_axi_awready[PERI_IDX*1+:1]),
    .s_axi_wdata  (  m_axi_wdata[PERI_IDX*DATA_WIDTH+:DATA_WIDTH]),
    .s_axi_wstrb  (  m_axi_wstrb[PERI_IDX*STRB_WIDTH+:STRB_WIDTH]),
    .s_axi_wlast  (  m_axi_wlast[PERI_IDX*1+:1]),
    .s_axi_wvalid ( m_axi_wvalid[PERI_IDX*1+:1]),
    .s_axi_wready ( m_axi_wready[PERI_IDX*1+:1]),
    .s_axi_bid    (    m_axi_bid[PERI_IDX*ID_WIDTH+:ID_WIDTH]),
    .s_axi_bresp  (  m_axi_bresp[PERI_IDX*2+:2]),
    .s_axi_bvalid ( m_axi_bvalid[PERI_IDX*1+:1]),
    .s_axi_bready ( m_axi_bready[PERI_IDX*1+:1]),
    .s_axi_arid   (   m_axi_arid[PERI_IDX*ID_WIDTH+:ID_WIDTH]),
    .s_axi_araddr ( m_axi_araddr[PERI_IDX*ADDR_WIDTH+:ADDR_WIDTH]),
    .s_axi_arlen  (  m_axi_arlen[PERI_IDX*8+:8]),
    .s_axi_arsize ( m_axi_arsize[PERI_IDX*3+:3]),
    .s_axi_arburst(m_axi_arburst[PERI_IDX*2+:2]),
    .s_axi_arlock ( m_axi_arlock[PERI_IDX*1+:1]),
    .s_axi_arcache(m_axi_arcache[PERI_IDX*4+:4]),
    .s_axi_arprot ( m_axi_arprot[PERI_IDX*3+:3]),
    .s_axi_arvalid(m_axi_arvalid[PERI_IDX*1+:1]),
    .s_axi_arready(m_axi_arready[PERI_IDX*1+:1]),
    .s_axi_rid    (    m_axi_rid[PERI_IDX*ID_WIDTH+:ID_WIDTH]),
    .s_axi_rdata  (  m_axi_rdata[PERI_IDX*DATA_WIDTH+:DATA_WIDTH]),
    .s_axi_rresp  (  m_axi_rresp[PERI_IDX*2+:2]),
    .s_axi_rlast  (  m_axi_rlast[PERI_IDX*1+:1]),
    .s_axi_rvalid ( m_axi_rvalid[PERI_IDX*1+:1]),
    .s_axi_rready ( m_axi_rready[PERI_IDX*1+:1]),

    .m_axil_awaddr (axi_l_awaddr_w ),
    .m_axil_awprot ( ),  //
    .m_axil_awvalid(axi_l_awvalid_w),
    .m_axil_awready(axi_l_awready_w),
    .m_axil_wdata  (axi_l_wdata_w  ),
    .m_axil_wstrb  (axi_l_wstrb_w  ),
    .m_axil_wvalid (axi_l_wvalid_w ),
    .m_axil_wready (axi_l_wready_w ),
    .m_axil_bresp  (axi_l_bresp_w  ),
    .m_axil_bvalid (axi_l_bvalid_w ),
    .m_axil_bready (axi_l_bready_w ),
    .m_axil_araddr (axi_l_araddr_w ),
    .m_axil_arprot ( ),  // 
    .m_axil_arvalid(axi_l_arvalid_w),
    .m_axil_arready(axi_l_arready_w),
    .m_axil_rdata  (axi_l_rdata_w  ),
    .m_axil_rresp  (axi_l_rresp_w  ),
    .m_axil_rvalid (axi_l_rvalid_w ),
    .m_axil_rready (axi_l_rready_w )
);


// to memory
assign m_axi_awready[MEM_IDX*1+:1]  = mem_awready_i;
assign  m_axi_wready[MEM_IDX*1+:1]  = mem_wready_i;
assign  m_axi_bvalid[MEM_IDX*1+:1]  = mem_bvalid_i;
assign   m_axi_bresp[MEM_IDX*2+:2]  = mem_bresp_i;
assign     m_axi_bid[MEM_IDX*ID_WIDTH+:ID_WIDTH]  = mem_bid_i;
assign m_axi_arready[MEM_IDX*1+:1]  = mem_arready_i;
assign  m_axi_rvalid[MEM_IDX*1+:1]  = mem_rvalid_i;
assign   m_axi_rdata[MEM_IDX*DATA_WIDTH+:DATA_WIDTH]  = mem_rdata_i;
assign   m_axi_rresp[MEM_IDX*2+:2]  = mem_rresp_i;
assign     m_axi_rid[MEM_IDX*ID_WIDTH+:ID_WIDTH]  = mem_rid_i;
assign   m_axi_rlast[MEM_IDX*1+:1]  = mem_rlast_i;

assign  mem_awvalid_o    = m_axi_awvalid[MEM_IDX*1+:1];
assign  mem_awaddr_o     =  m_axi_awaddr[MEM_IDX*ADDR_WIDTH+:ADDR_WIDTH];
assign  mem_awid_o       =    m_axi_awid[MEM_IDX*ID_WIDTH+:ID_WIDTH];
assign  mem_awlen_o      =   m_axi_awlen[MEM_IDX*8+:8];
assign  mem_awburst_o    = m_axi_awburst[MEM_IDX*2+:2];
assign  mem_wvalid_o     =  m_axi_wvalid[MEM_IDX*1+:1];
assign  mem_wdata_o      =   m_axi_wdata[MEM_IDX*DATA_WIDTH+:DATA_WIDTH];
assign  mem_wstrb_o      =   m_axi_wstrb[MEM_IDX*STRB_WIDTH+:STRB_WIDTH];
assign  mem_wlast_o      =   m_axi_wlast[MEM_IDX*1+:1];
assign  mem_bready_o     =  m_axi_bready[MEM_IDX*1+:1];
assign  mem_arvalid_o    = m_axi_arvalid[MEM_IDX*1+:1];
assign  mem_araddr_o     =  m_axi_araddr[MEM_IDX*ADDR_WIDTH+:ADDR_WIDTH];
assign  mem_arid_o       =    m_axi_arid[MEM_IDX*ID_WIDTH+:ID_WIDTH];
assign  mem_arlen_o      =   m_axi_arlen[MEM_IDX*8+:8];
assign  mem_arburst_o    = m_axi_arburst[MEM_IDX*2+:2];
assign  mem_rready_o     =  m_axi_rready[MEM_IDX*1+:1];

// 没用这些信号 //
//m_axi_awsize[MEM_IDX*3+:3])
//m_axi_awlock[MEM_IDX*1+:1])
//m_axi_awcache[MEM_IDX*4+:4])
//m_axi_awprot[MEM_IDX*3+:3])
//m_axi_arsize[MEM_IDX*3+:3])
//m_axi_arlock[MEM_IDX*1+:1])
//m_axi_arcache[MEM_IDX*4+:4])
//m_axi_arprot[MEM_IDX*3+:3])


`ifdef ABC
// 少了一个信号 //
wire  [  1:0]  axi_i_bresp_w;
wire  [  3:0]  axi_i_wstrb_w;
wire  [  1:0]  axi_i_rresp_w;
wire           axi_i_wlast_w;
wire  [  3:0]  axi_i_bid_w;
wire  [  1:0]  axi_i_awburst_w;
wire           axi_i_rvalid_w;
wire  [  1:0]  axi_i_arburst_w;
wire  [  7:0]  axi_i_arlen_w;
wire  [ 31:0]  axi_i_rdata_w;
wire           axi_i_rlast_w;
wire  [  3:0]  axi_i_awid_w;
wire           axi_i_wready_w;
wire  [  3:0]  axi_i_rid_w;
wire  [  7:0]  axi_i_awlen_w;
wire           axi_i_arvalid_w;
wire  [ 31:0]  axi_i_awaddr_w;
wire           axi_i_bready_w;
wire  [ 31:0]  axi_i_wdata_w;
wire  [  3:0]  axi_i_arid_w;
wire           axi_i_bvalid_w;
wire           axi_i_rready_w;
wire           axi_i_wvalid_w;
wire           axi_i_awready_w;
wire           axi_i_awvalid_w;
wire  [ 31:0]  axi_i_araddr_w;

wire         axi_l_awvalid_w;
wire [31:0]  axi_l_awaddr_w;
wire         axi_l_wvalid_w;
wire [31:0]  axi_l_wdata_w;
wire [3:0]   axi_l_wstrb_w;
wire         axi_l_bready_w;
wire         axi_l_arvalid_w;
wire [31:0]  axi_l_araddr_w;
wire         axi_l_rready_w;
wire         axi_l_awready_w;
wire         axi_l_wready_w;
wire         axi_l_bvalid_w;
wire [1:0]   axi_l_bresp_w;
wire         axi_l_arready_w;
wire         axi_l_rvalid_w;
wire [31:0]  axi_l_rdata_w;
wire [1:0]   axi_l_rresp_w;

axi4_axi4lite_conv
u_conv
(
     .clk_i(clk_i)
    ,.rst_i(rst_i)

    ,.inport_awvalid_i (axi_i_awvalid_w)
    ,.inport_awaddr_i  (axi_i_awaddr_w )
    ,.inport_awid_i    (axi_i_awid_w   )
    ,.inport_awlen_i   (axi_i_awlen_w  )
    ,.inport_awburst_i (axi_i_awburst_w)
    ,.inport_wvalid_i  (axi_i_wvalid_w )
    ,.inport_wdata_i   (axi_i_wdata_w  )
    ,.inport_wstrb_i   (axi_i_wstrb_w  )
    ,.inport_wlast_i   (axi_i_wlast_w  )
    ,.inport_bready_i  (axi_i_bready_w )
    ,.inport_arvalid_i (axi_i_arvalid_w)
    ,.inport_araddr_i  (axi_i_araddr_w )
    ,.inport_arid_i    (axi_i_arid_w   )
    ,.inport_arlen_i   (axi_i_arlen_w  )
    ,.inport_arburst_i (axi_i_arburst_w)
    ,.inport_rready_i  (axi_i_rready_w )
    ,.inport_awready_o (axi_i_awready_w)
    ,.inport_wready_o  (axi_i_wready_w )
    ,.inport_bvalid_o  (axi_i_bvalid_w )
    ,.inport_bresp_o   (axi_i_bresp_w  )
    ,.inport_bid_o     (axi_i_bid_w    )
    ,.inport_arready_o (axi_i_arready_w)
    ,.inport_rvalid_o  (axi_i_rvalid_w )
    ,.inport_rdata_o   (axi_i_rdata_w  )
    ,.inport_rresp_o   (axi_i_rresp_w  )
    ,.inport_rid_o     (axi_i_rid_w    )
    ,.inport_rlast_o   (axi_i_rlast_w  )

    ,.outport_awready_i(axi_l_awready_w)
    ,.outport_wready_i (axi_l_wready_w )
    ,.outport_bvalid_i (axi_l_bvalid_w )
    ,.outport_bresp_i  (axi_l_bresp_w  )
    ,.outport_arready_i(axi_l_arready_w)
    ,.outport_rvalid_i (axi_l_rvalid_w )
    ,.outport_rdata_i  (axi_l_rdata_w  )
    ,.outport_rresp_i  (axi_l_rresp_w  )
    ,.outport_awvalid_o(axi_l_awvalid_w)
    ,.outport_awaddr_o (axi_l_awaddr_w )
    ,.outport_wvalid_o (axi_l_wvalid_w )
    ,.outport_wdata_o  (axi_l_wdata_w  )
    ,.outport_wstrb_o  (axi_l_wstrb_w  )
    ,.outport_bready_o (axi_l_bready_w )
    ,.outport_arvalid_o(axi_l_arvalid_w)
    ,.outport_araddr_o (axi_l_araddr_w )
    ,.outport_rready_o (axi_l_rready_w )
);
`endif


axi4lite_axi4_conv u_conv
(
    // Inputs
     .clk_i(clk_i)
    ,.rst_i(rst_i)
    ,.inport_awvalid_i(inport_awvalid_i)
    ,.inport_awaddr_i (inport_awaddr_i)
    ,.inport_wvalid_i (inport_wvalid_i)
    ,.inport_wdata_i  (inport_wdata_i)
    ,.inport_wstrb_i  (inport_wstrb_i)
    ,.inport_bready_i (inport_bready_i)
    ,.inport_arvalid_i(inport_arvalid_i)
    ,.inport_araddr_i (inport_araddr_i)
    ,.inport_rready_i (inport_rready_i)
    // Outputs
    ,.inport_awready_o(inport_awready_o)
    ,.inport_wready_o (inport_wready_o)
    ,.inport_bvalid_o (inport_bvalid_o)
    ,.inport_bresp_o  (inport_bresp_o)
    ,.inport_arready_o(inport_arready_o)
    ,.inport_rvalid_o (inport_rvalid_o)
    ,.inport_rdata_o  (inport_rdata_o)
    ,.inport_rresp_o  (inport_rresp_o)

    ,.outport_awready_i(s_axi_awready[DBG_IDX*1+:1])
    ,.outport_wready_i ( s_axi_wready[DBG_IDX*1+:1])
    ,.outport_bvalid_i ( s_axi_bvalid[DBG_IDX*1+:1])
    ,.outport_bresp_i  (  s_axi_bresp[DBG_IDX*2+:2])
    ,.outport_bid_i    (    s_axi_bid[DBG_IDX*ID_WIDTH+:ID_WIDTH])
    ,.outport_arready_i(s_axi_arready[DBG_IDX*1+:1])
    ,.outport_rvalid_i ( s_axi_rvalid[DBG_IDX*1+:1])
    ,.outport_rdata_i  (  s_axi_rdata[DBG_IDX*DATA_WIDTH+:DATA_WIDTH])
    ,.outport_rresp_i  (  s_axi_rresp[DBG_IDX*2+:2])
    ,.outport_rid_i    (    s_axi_rid[DBG_IDX*ID_WIDTH+:ID_WIDTH])
    ,.outport_rlast_i  (  s_axi_rlast[DBG_IDX*1+:1])
    ,.outport_awvalid_o(s_axi_awvalid[DBG_IDX*1+:1])
    ,.outport_awaddr_o ( s_axi_awaddr[DBG_IDX*ADDR_WIDTH+:ADDR_WIDTH])
    ,.outport_awid_o   (   s_axi_awid[DBG_IDX*ID_WIDTH+:ID_WIDTH])
    ,.outport_awlen_o  (  s_axi_awlen[DBG_IDX*8+:8])
    ,.outport_awburst_o(s_axi_awburst[DBG_IDX*2+:2])
    ,.outport_wvalid_o ( s_axi_wvalid[DBG_IDX*1+:1])
    ,.outport_wdata_o  (  s_axi_wdata[DBG_IDX*DATA_WIDTH+:DATA_WIDTH])
    ,.outport_wstrb_o  (  s_axi_wstrb[DBG_IDX*STRB_WIDTH+:STRB_WIDTH])
    ,.outport_wlast_o  (  s_axi_wlast[DBG_IDX*1+:1])
    ,.outport_bready_o ( s_axi_bready[DBG_IDX*1+:1])
    ,.outport_arvalid_o(s_axi_arvalid[DBG_IDX*1+:1])
    ,.outport_araddr_o ( s_axi_araddr[DBG_IDX*ADDR_WIDTH+:ADDR_WIDTH])
    ,.outport_arid_o   (   s_axi_arid[DBG_IDX*ID_WIDTH+:ID_WIDTH])
    ,.outport_arlen_o  (  s_axi_arlen[DBG_IDX*8+:8])
    ,.outport_arburst_o(s_axi_arburst[DBG_IDX*2+:2])
    ,.outport_rready_o ( s_axi_rready[DBG_IDX*1+:1])
);


// 额外的信号 //
assign s_axi_awsize  = 0;
assign s_axi_awburst = 0;
assign s_axi_awlock  = 0;
assign s_axi_awcache = 0;
assign s_axi_awprot  = 0;
assign s_axi_awqos   = 0;
assign s_axi_awuser  = 0;
assign s_axi_wuser   = 0;

// s_axi_buser
// s_axi_arsize
// s_axi_arburst
// s_axi_arlock
// s_axi_arcache
// s_axi_arprot
// s_axi_arqos
// s_axi_aruser
// s_axi_ruser


riscv_top
#(
     .CORE_ID            (0)
    ,.MEM_CACHE_ADDR_MIN (32'h80000000)
    ,.MEM_CACHE_ADDR_MAX (32'h8FFFFFFF)
)
u_core
(
    // Inputs
     .clk_i(clk_i)
    ,.rst_i(rst_cpu_i)

    ,.axi_i_awready_i(s_axi_awready[INST_IDX*1+:1])
    ,.axi_i_wready_i ( s_axi_wready[INST_IDX*1+:1])
    ,.axi_i_bvalid_i ( s_axi_bvalid[INST_IDX*1+:1])
    ,.axi_i_bresp_i  (  s_axi_bresp[INST_IDX*2+:2])
    ,.axi_i_bid_i    (    s_axi_bid[INST_IDX*ID_WIDTH+:ID_WIDTH])
    ,.axi_i_arready_i(s_axi_arready[INST_IDX*1+:1])
    ,.axi_i_rvalid_i ( s_axi_rvalid[INST_IDX*1+:1])
    ,.axi_i_rdata_i  (  s_axi_rdata[INST_IDX*DATA_WIDTH+:DATA_WIDTH])
    ,.axi_i_rresp_i  (  s_axi_rresp[INST_IDX*2+:2])
    ,.axi_i_rid_i    (    s_axi_rid[INST_IDX*ID_WIDTH+:ID_WIDTH])
    ,.axi_i_rlast_i  (  s_axi_rlast[INST_IDX*1+:1])
    ,.axi_i_awvalid_o(s_axi_awvalid[INST_IDX*1+:1])
    ,.axi_i_awaddr_o ( s_axi_awaddr[INST_IDX*ADDR_WIDTH+:ADDR_WIDTH])
    ,.axi_i_awid_o   (   s_axi_awid[INST_IDX*ID_WIDTH+:ID_WIDTH])
    ,.axi_i_awlen_o  (  s_axi_awlen[INST_IDX*8+:8])
    ,.axi_i_awburst_o(s_axi_awburst[INST_IDX*2+:2])
    ,.axi_i_wvalid_o ( s_axi_wvalid[INST_IDX*1+:1])
    ,.axi_i_wdata_o  (  s_axi_wdata[INST_IDX*DATA_WIDTH+:DATA_WIDTH])
    ,.axi_i_wstrb_o  (  s_axi_wstrb[INST_IDX*STRB_WIDTH+:STRB_WIDTH])
    ,.axi_i_wlast_o  (  s_axi_wlast[INST_IDX*1+:1])
    ,.axi_i_bready_o ( s_axi_bready[INST_IDX*1+:1])
    ,.axi_i_arvalid_o(s_axi_arvalid[INST_IDX*1+:1])
    ,.axi_i_araddr_o ( s_axi_araddr[INST_IDX*ADDR_WIDTH+:ADDR_WIDTH])
    ,.axi_i_arid_o   (   s_axi_arid[INST_IDX*ID_WIDTH+:ID_WIDTH])
    ,.axi_i_arlen_o  (  s_axi_arlen[INST_IDX*8+:8])
    ,.axi_i_arburst_o(s_axi_arburst[INST_IDX*2+:2])
    ,.axi_i_rready_o ( s_axi_rready[INST_IDX*1+:1])

    ,.axi_d_awready_i(s_axi_awready[DATA_IDX*1+:1])
    ,.axi_d_wready_i ( s_axi_wready[DATA_IDX*1+:1])
    ,.axi_d_bvalid_i ( s_axi_bvalid[DATA_IDX*1+:1])
    ,.axi_d_bresp_i  (  s_axi_bresp[DATA_IDX*2+:2])
    ,.axi_d_bid_i    (    s_axi_bid[DATA_IDX*ID_WIDTH+:ID_WIDTH])
    ,.axi_d_arready_i(s_axi_arready[DATA_IDX*1+:1])
    ,.axi_d_rvalid_i ( s_axi_rvalid[DATA_IDX*1+:1])
    ,.axi_d_rdata_i  (  s_axi_rdata[DATA_IDX*DATA_WIDTH+:DATA_WIDTH])
    ,.axi_d_rresp_i  (  s_axi_rresp[DATA_IDX*2+:2])
    ,.axi_d_rid_i    (    s_axi_rid[DATA_IDX*ID_WIDTH+:ID_WIDTH])
    ,.axi_d_rlast_i  (  s_axi_rlast[DATA_IDX*1+:1])
    ,.axi_d_awvalid_o(s_axi_awvalid[DATA_IDX*1+:1])
    ,.axi_d_awaddr_o ( s_axi_awaddr[DATA_IDX*ADDR_WIDTH+:ADDR_WIDTH])
    ,.axi_d_awid_o   (   s_axi_awid[DATA_IDX*ID_WIDTH+:ID_WIDTH])
    ,.axi_d_awlen_o  (  s_axi_awlen[DATA_IDX*8+:8])
    ,.axi_d_awburst_o(s_axi_awburst[DATA_IDX*2+:2])
    ,.axi_d_wvalid_o ( s_axi_wvalid[DATA_IDX*1+:1])
    ,.axi_d_wdata_o  (  s_axi_wdata[DATA_IDX*DATA_WIDTH+:DATA_WIDTH])
    ,.axi_d_wstrb_o  (  s_axi_wstrb[DATA_IDX*STRB_WIDTH+:STRB_WIDTH])
    ,.axi_d_wlast_o  (  s_axi_wlast[DATA_IDX*1+:1])
    ,.axi_d_bready_o ( s_axi_bready[DATA_IDX*1+:1])
    ,.axi_d_arvalid_o(s_axi_arvalid[DATA_IDX*1+:1])
    ,.axi_d_araddr_o ( s_axi_araddr[DATA_IDX*ADDR_WIDTH+:ADDR_WIDTH])
    ,.axi_d_arid_o   (   s_axi_arid[DATA_IDX*ID_WIDTH+:ID_WIDTH])
    ,.axi_d_arlen_o  (  s_axi_arlen[DATA_IDX*8+:8])
    ,.axi_d_arburst_o(s_axi_arburst[DATA_IDX*2+:2])
    ,.axi_d_rready_o ( s_axi_rready[DATA_IDX*1+:1])

    ,.intr_i(irq_w)
    ,.reset_vector_i(reset_vector_i)
);




// 
//peripherals_top
wire [6:0]  spi_cs_w;
core_soc
#(
     .CLK_FREQ(CLK_FREQ)
    ,.BAUDRATE(BAUDRATE)
    ,.C_SCK_RATIO(C_SCK_RATIO)
)
u_peri
(
    // Inputs
     .clk_i(clk_i)
    ,.rst_i(rst_i)

    ,.inport_awvalid_i(axi_l_awvalid_w)
    ,.inport_awaddr_i (axi_l_awaddr_w )
    ,.inport_wvalid_i (axi_l_wvalid_w )
    ,.inport_wdata_i  (axi_l_wdata_w  )
    ,.inport_wstrb_i  (axi_l_wstrb_w  )
    ,.inport_bready_i (axi_l_bready_w )
    ,.inport_arvalid_i(axi_l_arvalid_w)
    ,.inport_araddr_i (axi_l_araddr_w )
    ,.inport_rready_i (axi_l_rready_w )
    ,.inport_awready_o(axi_l_awready_w)
    ,.inport_wready_o (axi_l_wready_w )
    ,.inport_bvalid_o (axi_l_bvalid_w )
    ,.inport_bresp_o  (axi_l_bresp_w  )
    ,.inport_arready_o(axi_l_arready_w)
    ,.inport_rvalid_o (axi_l_rvalid_w )
    ,.inport_rdata_o  (axi_l_rdata_w  )
    ,.inport_rresp_o  (axi_l_rresp_w  )

    ,.spi_miso_i      (spi_miso_i)
    ,.spi_clk_o       (spi_clk_o)
    ,.spi_mosi_o      (spi_mosi_o)
    ,.spi_cs_o        ({spi_cs_w, spi_cs_o})

    ,.uart_rx_i       (uart_txd_i)
    ,.uart_tx_o       (uart_rxd_o)

    ,.gpio_input_i    (gpio_input_i)
    ,.gpio_output_o   (gpio_output_o)
    ,.gpio_output_enable_o(gpio_output_enable_o)

    // Outputs
    ,.intr_o          (irq_w)

    ,.ext1_cfg_awready_i(1'b0)
    ,.ext1_cfg_wready_i(1'b0)
    ,.ext1_cfg_bvalid_i(1'b0)
    ,.ext1_cfg_bresp_i(2'h0)
    ,.ext1_cfg_arready_i(1'b0)
    ,.ext1_cfg_rvalid_i(1'b0)
    ,.ext1_cfg_rdata_i('h0)
    ,.ext1_cfg_rresp_i(2'h0)
    ,.ext1_irq_i(1'b0)
    ,.ext2_cfg_awready_i(1'b0)
    ,.ext2_cfg_wready_i(1'b0)
    ,.ext2_cfg_bvalid_i(1'b0)
    ,.ext2_cfg_bresp_i(2'h0)
    ,.ext2_cfg_arready_i(1'b0)
    ,.ext2_cfg_rvalid_i(1'b0)
    ,.ext2_cfg_rdata_i('h0)
    ,.ext2_cfg_rresp_i(2'h0)
    ,.ext2_irq_i(1'b0)
    ,.ext3_cfg_awready_i(1'b0)
    ,.ext3_cfg_wready_i(1'b0)
    ,.ext3_cfg_bvalid_i(1'b0)
    ,.ext3_cfg_bresp_i(2'h0)
    ,.ext3_cfg_arready_i(1'b0)
    ,.ext3_cfg_rvalid_i(1'b0)
    ,.ext3_cfg_rdata_i('h0)
    ,.ext3_cfg_rresp_i(2'h0)
    ,.ext3_irq_i(1'b0)

    // 其它输出信号 //
);


endmodule

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/02/2025 01:15:38 PM
// Design Name: 
// Module Name: Eq
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Eq #
    (parameter C_S_AXI_ADDR_WIDTH = 6, C_S_AXI_DATA_WIDTH = 32, H_LENGTH = 279, BAND_NUM = 13, RAM_WIDTH = 16, RAM_ADDR_WIDTH = 9, BITS = 6 )
    (
        // Axi4Lite Bus
        input  logic  S_AXI_ACLK,
        input  logic  S_AXI_ARESETN,
        input  logic  [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR,
        input  logic  S_AXI_AWVALID,
        output logic  S_AXI_AWREADY,
        input  logic  [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA,
        input  logic  [3:0] S_AXI_WSTRB,
        input  logic  S_AXI_WVALID,
        output logic  S_AXI_WREADY,
        input  logic  [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR,
        input  logic  S_AXI_ARVALID,
        output logic  S_AXI_ARREADY,
        output logic  [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA,
        output logic  [1:0] S_AXI_RRESP,
        output logic  S_AXI_RVALID,
        input  logic  S_AXI_RREADY,
        output logic  [1:0] S_AXI_BRESP,
        output logic  S_AXI_BVALID,
        input  logic  S_AXI_BREADY,
        // SPI Signals
        input  logic  SDO,
        output logic  SDI,
        output logic  CONV,
        output logic  SCK,
        input  logic  SDO2,
        output logic  SDI2,
        output logic  CONV2,
        output logic  SCK2
    );
    
    ////////////////////////////////////////////////////////////////
    // Axi4Lite Supporter instantiation
    ////////////////////////////////////////////////////////////////
    logic   [C_S_AXI_ADDR_WIDTH-1:0] wrAddr ;
    logic   [C_S_AXI_DATA_WIDTH-1:0] wrData ;
    logic   wr ;
    logic   [C_S_AXI_ADDR_WIDTH-1:0] rdAddr ;
    logic   [C_S_AXI_DATA_WIDTH-1:0] rdData ;
    logic   rd ;
    
    Axi4LiteSupporter #(.C_S_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH),.C_S_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH)) Axi4LiteSupporter1 (
        // Simple Bus
        .wrAddr(wrAddr),                    // output   [C_S_AXI_ADDR_WIDTH-1:0]
        .wrData(wrData),                    // output   [C_S_AXI_DATA_WIDTH-1:0]
        .wr(wr),                            // output
        .rdAddr(rdAddr),                    // output   [C_S_AXI_ADDR_WIDTH-1:0]
        .rdData(rdData),                    // input    [C_S_AXI_ADDR_WIDTH-1:0]
        .rd(rd),                            // output   
        // Axi4Lite Bus
        .S_AXI_ACLK(S_AXI_ACLK),            // input
        .S_AXI_ARESETN(S_AXI_ARESETN),      // input
        .S_AXI_AWADDR(S_AXI_AWADDR),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
        .S_AXI_AWVALID(S_AXI_AWVALID),      // input
        .S_AXI_AWREADY(S_AXI_AWREADY),      // output
        .S_AXI_WDATA(S_AXI_WDATA),          // input    [C_S_AXI_DATA_WIDTH-1:0]
        .S_AXI_WSTRB(S_AXI_WSTRB),          // input    [3:0]
        .S_AXI_WVALID(S_AXI_WVALID),        // input
        .S_AXI_WREADY(S_AXI_WREADY),        // output        
        .S_AXI_ARADDR(S_AXI_ARADDR),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
        .S_AXI_ARVALID(S_AXI_ARVALID),      // input
        .S_AXI_ARREADY(S_AXI_ARREADY),      // output
        .S_AXI_RDATA(S_AXI_RDATA),          // output   [C_S_AXI_DATA_WIDTH-1:0]
        .S_AXI_RRESP(S_AXI_RRESP),          // output   [1:0]
        .S_AXI_RVALID(S_AXI_RVALID),        // output    
        .S_AXI_RREADY(S_AXI_RREADY),        // input
        .S_AXI_BRESP(S_AXI_BRESP),          // output   [1:0]
        .S_AXI_BVALID(S_AXI_BVALID),        // output
        .S_AXI_BREADY(S_AXI_BREADY)         // input
        ) ;
    
    
    ////////////////////////////////////////////////////////////////
    // Axi4Lite Manager x3
    ////////////////////////////////////////////////////////////////
    
    // Axi4Lite signals
    logic   [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR_M [0:2] ;
    logic                           S_AXI_AWVALID_M [0:2] ;
    logic                           S_AXI_AWREADY_M [0:2] ;
    logic   [C_S_AXI_DATA_WIDTH-1:0]  S_AXI_WDATA_M [0:2] ;
    logic   [3:0]                     S_AXI_WSTRB_M [0:2] ;
    logic                            S_AXI_WVALID_M [0:2] ;
    logic                            S_AXI_WREADY_M [0:2] ;
    logic   [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR_M [0:2] ;
    logic                           S_AXI_ARVALID_M [0:2] ;
    logic                           S_AXI_ARREADY_M [0:2] ;
    logic   [C_S_AXI_DATA_WIDTH-1:0]  S_AXI_RDATA_M [0:2] ;
    logic   [1:0]                     S_AXI_RRESP_M [0:2] ;
    logic                            S_AXI_RVALID_M [0:2] ;
    logic                            S_AXI_RREADY_M [0:2] ;
    logic   [1:0]                     S_AXI_BRESP_M [0:2] ;
    logic                            S_AXI_BVALID_M [0:2] ;
    logic                            S_AXI_BREADY_M [0:2] ;
    // Simple Bus signals
    logic   [C_S_AXI_ADDR_WIDTH-1:0] wrAddrM [0:2] ;
    logic   [C_S_AXI_DATA_WIDTH-1:0] wrDataM [0:2] ;
    logic                                wrM [0:2] ;
    logic                            wrDoneM [0:2] ;
    logic   [C_S_AXI_ADDR_WIDTH-1:0] rdAddrM [0:2] ;
    logic   [C_S_AXI_DATA_WIDTH-1:0] rdDataM [0:2] ;
    logic                                rdM [0:2] ;
    logic                            rdDoneM [0:2] ;
    
    
    genvar j;
    generate
        for (j=0; j<3; j++) begin     
            Axi4LiteManager #(.C_M_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH), .C_M_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH)) Axi4LiteManager1
                (
                    // Simple Bus
                    .wrAddr(wrAddrM[j]),                    // input    [C_M_AXI_ADDR_WIDTH-1:0]
                    .wrData(wrDataM[j]),                    // input    [C_M_AXI_DATA_WIDTH-1:0]
                    .wr(wrM[j]),                            // input    
                    .wrDone(wrDoneM[j]),                    // output
                    .rdAddr(rdAddrM[j]),                    // input    [C_M_AXI_ADDR_WIDTH-1:0]
                    .rdData(rdDataM[j]),                    // output   [C_M_AXI_DATA_WIDTH-1:0]
                    .rd(rdM[j]),                            // input
                    .rdDone(rdDoneM[j]),                    // output
                    // Axi4Lite Bus
                    .M_AXI_ACLK(S_AXI_ACLK),                 // input
                    .M_AXI_ARESETN(S_AXI_ARESETN),           // input
                    .M_AXI_AWADDR(S_AXI_AWADDR_M[j]),        // output   [C_M_AXI_ADDR_WIDTH-1:0] 
                    .M_AXI_AWVALID(S_AXI_AWVALID_M[j]),      // output
                    .M_AXI_AWREADY(S_AXI_AWREADY_M[j]),      // input
                    .M_AXI_WDATA(S_AXI_WDATA_M[j]),          // output   [C_M_AXI_DATA_WIDTH-1:0]
                    .M_AXI_WSTRB(S_AXI_WSTRB_M[j]),          // output   [3:0]
                    .M_AXI_WVALID(S_AXI_WVALID_M[j]),        // output
                    .M_AXI_WREADY(S_AXI_WREADY_M[j]),        // input
                    .M_AXI_ARADDR(S_AXI_ARADDR_M[j]),        // output   [C_M_AXI_ADDR_WIDTH-1:0]
                    .M_AXI_ARVALID(S_AXI_ARVALID_M[j]),      // output
                    .M_AXI_ARREADY(S_AXI_ARREADY_M[j]),      // input
                    .M_AXI_RDATA(S_AXI_RDATA_M[j]),          // input    [C_M_AXI_DATA_WIDTH-1:0]
                    .M_AXI_RRESP(S_AXI_RRESP_M[j]),          // input    [1:0]
                    .M_AXI_RVALID(S_AXI_RVALID_M[j]),        // input
                    .M_AXI_RREADY(S_AXI_RREADY_M[j]),        // output
                    .M_AXI_BRESP(S_AXI_BRESP_M[j]),          // input    [1:0]
                    .M_AXI_BVALID(S_AXI_BVALID_M[j]),        // input
                    .M_AXI_BREADY(S_AXI_BREADY_M[j])         // output
                );
        end 
    endgenerate
        
    Axi4LiteEQ #(.C_S_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH),.C_S_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH)) Axi4LiteEQ1 (
            // Axi4Lite Bus
            .S_AXI_ACLK(S_AXI_ACLK),                 // input
            .S_AXI_ARESETN(S_AXI_ARESETN),           // input
            .S_AXI_AWADDR(S_AXI_AWADDR_M[2]),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
            .S_AXI_AWVALID(S_AXI_AWVALID_M[2]),      // input
            .S_AXI_AWREADY(S_AXI_AWREADY_M[2]),      // output
            .S_AXI_WDATA(S_AXI_WDATA_M[2]),          // input    [C_S_AXI_DATA_WIDTH-1:0]
            .S_AXI_WSTRB(S_AXI_WSTRB_M[2]),          // input    [3:0]
            .S_AXI_WVALID(S_AXI_WVALID_M[2]),        // input
            .S_AXI_WREADY(S_AXI_WREADY_M[2]),        // output        
            .S_AXI_ARADDR(S_AXI_ARADDR_M[2]),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
            .S_AXI_ARVALID(S_AXI_ARVALID_M[2]),      // input
            .S_AXI_ARREADY(S_AXI_ARREADY_M[2]),      // output
            .S_AXI_RDATA(S_AXI_RDATA_M[2]),          // output   [C_S_AXI_DATA_WIDTH-1:0]
            .S_AXI_RRESP(S_AXI_RRESP_M[2]),          // output   [1:0]
            .S_AXI_RVALID(S_AXI_RVALID_M[2]),        // output    
            .S_AXI_RREADY(S_AXI_RREADY_M[2]),        // input
            .S_AXI_BRESP(S_AXI_BRESP_M[2]),          // output   [1:0]
            .S_AXI_BVALID(S_AXI_BVALID_M[2]),        // output
            .S_AXI_BREADY(S_AXI_BREADY_M[2])         // input
            );
            
    
    AXI4LiteSPI #(.C_S_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH),.C_S_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH),.BITS(BITS)) ADCSPI (
            //SPI BUS
            .SDO(SDO),                  //input
            .SDI(SDI),                  //output
            .CONV(CONV),                 //output
            .SCK(SCK),                  //output
            // Axi4LiteRegs Bus
            .S_AXI_ACLK(S_AXI_ACLK),                 // input
            .S_AXI_ARESETN(S_AXI_ARESETN),           // input
            .S_AXI_AWADDR(S_AXI_AWADDR_M[0]),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
            .S_AXI_AWVALID(S_AXI_AWVALID_M[0]),      // input
            .S_AXI_AWREADY(S_AXI_AWREADY_M[0]),      // output
            .S_AXI_WDATA(S_AXI_WDATA_M[0]),          // input    [C_S_AXI_DATA_WIDTH-1:0]
            .S_AXI_WSTRB(S_AXI_WSTRB_M[0]),          // input    [3:0]
            .S_AXI_WVALID(S_AXI_WVALID_M[0]),        // input
            .S_AXI_WREADY(S_AXI_WREADY_M[0]),        // output        
            .S_AXI_ARADDR(S_AXI_ARADDR_M[0]),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
            .S_AXI_ARVALID(S_AXI_ARVALID_M[0]),      // input
            .S_AXI_ARREADY(S_AXI_ARREADY_M[0]),      // output
            .S_AXI_RDATA(S_AXI_RDATA_M[0]),          // output   [C_S_AXI_DATA_WIDTH-1:0]
            .S_AXI_RRESP(S_AXI_RRESP_M[0]),          // output   [1:0]
            .S_AXI_RVALID(S_AXI_RVALID_M[0]),        // output    
            .S_AXI_RREADY(S_AXI_RREADY_M[0]),        // input
            .S_AXI_BRESP(S_AXI_BRESP_M[0]),          // output   [1:0]
            .S_AXI_BVALID(S_AXI_BVALID_M[0]),        // output
            .S_AXI_BREADY(S_AXI_BREADY_M[0])         // input
    ) ;

    AXI4LiteSPI #(.C_S_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH),.C_S_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH), .BITS(BITS)) DACSPI (
            //SPI BUS
            .SDO(SDO2),                  //input
            .SDI(SDI2),                  //output
            .CONV(CONV2),                 //output
            .SCK(SCK2),                  //output
            // Axi4LiteRegs Bus
            .S_AXI_ACLK(S_AXI_ACLK),            // input
            .S_AXI_ARESETN(S_AXI_ARESETN),      // input
            .S_AXI_AWADDR(S_AXI_AWADDR_M[1]),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
            .S_AXI_AWVALID(S_AXI_AWVALID_M[1]),      // input
            .S_AXI_AWREADY(S_AXI_AWREADY_M[1]),      // output
            .S_AXI_WDATA(S_AXI_WDATA_M[1]),          // input    [C_S_AXI_DATA_WIDTH-1:0]
            .S_AXI_WSTRB(S_AXI_WSTRB_M[1]),          // input    [3:0]
            .S_AXI_WVALID(S_AXI_WVALID_M[1]),        // input
            .S_AXI_WREADY(S_AXI_WREADY_M[1]),        // output        
            .S_AXI_ARADDR(S_AXI_ARADDR_M[1]),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
            .S_AXI_ARVALID(S_AXI_ARVALID_M[1]),      // input
            .S_AXI_ARREADY(S_AXI_ARREADY_M[1]),      // output
            .S_AXI_RDATA(S_AXI_RDATA_M[1]),          // output   [C_S_AXI_DATA_WIDTH-1:0]
            .S_AXI_RRESP(S_AXI_RRESP_M[1]),          // output   [1:0]
            .S_AXI_RVALID(S_AXI_RVALID_M[1]),        // output    
            .S_AXI_RREADY(S_AXI_RREADY_M[1]),        // input
            .S_AXI_BRESP(S_AXI_BRESP_M[1]),          // output   [1:0]
            .S_AXI_BVALID(S_AXI_BVALID_M[1]),        // output
            .S_AXI_BREADY(S_AXI_BREADY_M[1])         // input
    ) ;
    
    // flip-flops for attenuation coefficients
    integer i, k;
    logic signed [15:0] attenD [BAND_NUM-1:0], attenQ [BAND_NUM-1:0];
    
    always_comb begin
        for (i=0; i<13; i++) begin
            attenD[i] = attenQ[i];
            if(wrAddr == 4*(i+2) && wr) begin
                attenD[i] = wrData;
            end
        end
    end
    
    always_ff @(posedge S_AXI_ACLK) begin
        for (k=0; k<13; k++) begin
            if (!S_AXI_ARESETN) begin
                attenQ[k] <= 0;
            end else begin
                attenQ[k] <= attenD[k];
            end
        end
    end
    
    
    // flip-flops for calculation
    logic [3:0] atten_counter_D, atten_counter_Q, band_counter_D, band_counter_Q;
    logic [8:0] h_counter_D, h_counter_Q ;
    logic [15:0] ADC_data_D, ADC_data_Q, FIR_result_D, FIR_result_Q ;
    logic [23:0] DAC_data_D, DAC_data_Q ;
    logic        channel_D, channel_Q ;
    
    // Sequential Logic
     always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            currState <= IDLE;
            atten_counter_Q <= 0;
            band_counter_Q <= 0;
            h_counter_Q <= 0;
            ADC_data_Q <= 0;
            FIR_result_Q <= 0;
            DAC_data_Q <= 0;
            channel_Q <= 0;
            
        end else begin
            currState <= nextState;
            atten_counter_Q <= atten_counter_D;
            band_counter_Q <= band_counter_D;
            h_counter_Q <= h_counter_D;
            ADC_data_Q <= ADC_data_D;
            FIR_result_Q <= FIR_result_D;
            DAC_data_Q <= DAC_data_D;
            channel_Q <= channel_D;
        end
    end
    
    // FSM Logic
    typedef enum logic [4:0] {IDLE, INIT1, INIT2, INIT3, INIT31, INIT32, INIT4, INIT5, INIT6, INIT61, INIT62,
                              ATTEN1, ATTEN2, ATTEN3, ATTEN4, ATTEN5, CALC23,
                              RAM1, RAM2, RAM3, CALC1, CALC2, CALC21, CALC22, CALC3, CALC4, CALC5, CALC6} statetype;    
    statetype nextState, currState;
    
    // combinational logic
    always_comb begin
    
        wrM[0] = 0;
        wrM[1] = 0;
        wrM[2] = 0;
        rdM[0] = 0;
        rdM[1] = 0;
        rdM[2] = 0;
        
        wrAddrM[0] = 0;
        wrDataM[0] = 0;
        rdAddrM[0] = 0;
        wrDataM[1] = 0;
        wrAddrM[2] = 0;
        wrDataM[2] = 0;
        
        atten_counter_D = atten_counter_Q ;
        band_counter_D = band_counter_Q ;
        h_counter_D = h_counter_Q ;
        ADC_data_D = ADC_data_Q;
        FIR_result_D = FIR_result_Q;
        DAC_data_D = DAC_data_Q;
        channel_D = channel_Q;
        nextState = currState;
    
        case (currState)
        
            IDLE: begin
                if (wr && wrAddr == 0) begin
                    wrAddrM[2] = 'h0;
                    wrM[2] = 1;
                    wrDataM[2] = wrData;
                    nextState = RAM1;
                end else begin
                    nextState = IDLE;
                end
            end
            
            RAM1: begin
                h_counter_D = h_counter_Q + 1 ;
                nextState = RAM2;
            end
            
            RAM2: begin
                if (h_counter_Q == H_LENGTH) begin
                    h_counter_D = 0;
                    band_counter_D = band_counter_Q + 1;
                end
                nextState = RAM3;
            end
            
            RAM3: begin
                if (band_counter_Q < BAND_NUM) begin
                    if (wr && wrAddr == 0) begin
                        wrAddrM[2] = 'h0;
                        wrM[2] = 1;
                        wrDataM[2] = wrData;
                        nextState = RAM1;
                    end
                end else begin
                    nextState = INIT1;
                end
            end
            
            INIT1: begin
                wrM[0] = 1;
                wrM[1] = 1;
                wrDataM[0] = 300;
                wrDataM[1] = 300;
                wrAddrM[0] = 'h0;
                wrAddrM[1] = 'h0;
                nextState = INIT2;
            end
            
            INIT2: begin
                nextState = INIT3;
            end
            
            INIT3: begin
                nextState = INIT31;
            end
            
            INIT31: begin
                nextState = INIT32;
            end
            
            INIT32: begin
                nextState = INIT4;
            end
            
            INIT4: begin
                wrM[0] = 1;
                wrM[1] = 1;
                wrDataM[0] = 16;
                wrDataM[1] = 24;
                wrAddrM[0] = 'h4;
                wrAddrM[1] = 'h4;
                nextState = INIT5;
            end
            
            INIT5: begin
                nextState = INIT6;
            end
            
            INIT6: begin
                nextState = INIT61;
            end
            
            INIT61: begin
                nextState = INIT62;
            end
            
            INIT62: begin
                nextState = CALC4;
            end
                      
            ATTEN1: begin
                wrM[2] = 1;
                wrAddrM[2] = 4*(atten_counter_Q + 2);
                wrDataM[2] = attenQ[atten_counter_Q];
                atten_counter_D = atten_counter_Q + 1;
                nextState = ATTEN2;
            end
            
            ATTEN2: begin
                nextState = ATTEN3;
            end
            
            ATTEN3: begin
                nextState = ATTEN4;
            end
            
            ATTEN4: begin
                nextState = ATTEN5;
            end
            
            ATTEN5: begin
                if (atten_counter_Q == BAND_NUM) begin
                    atten_counter_D = 0;
                    nextState = CALC3;
                end else begin
                    nextState = ATTEN1;
                end
            end
            
            CALC1: begin
                wrM[0] = 1;
                wrAddrM[0] = 'h8;
                wrDataM[0][15:0] = channel_Q? 'h8000 : 'hC000;
                
                wrM[1] = 1;
                wrAddrM[1] = 'h8;
                wrDataM[1][23:0] = DAC_data_Q;
                
                wrM[2] = 1;
                wrAddrM[2] = 'h4;
                wrDataM[2][15:0] = ADC_data_Q;
                
                nextState = CALC2;
            end
            
            CALC2: begin
                nextState = CALC21;
            end
            
            CALC21: begin
                nextState = CALC22;
            end
            
            CALC22: begin
                nextState = CALC23;
            end
            
            CALC23: begin
                nextState = ATTEN1;
            end
            
            CALC3: begin
                if (rdDataM[1][16] == 1) begin
                    ADC_data_D = rdDataM[0][15:0];
                    FIR_result_D = rdDataM[2][15:0];
                    nextState = CALC6;
                end else begin
                    nextState = CALC4;
                end
            end
            
            CALC4: begin
                if (rdDataM[1][16] == 1) begin
                    ADC_data_D = rdDataM[0][15:0];
                    FIR_result_D = rdDataM[2][15:0];
                    nextState = CALC6;
                end else begin
                    rdM[1] = 1;
                    rdAddrM[1] = 'h0;
                    rdM[0] = 1;
                    rdAddrM[0] = 'h0;
                    rdM[2] = 1;
                    rdAddrM[2] = 'h0;
                    nextState = CALC5;
                end
            end
            
            CALC5: begin
                if (rdDataM[1][16] == 0) begin
                    nextState = CALC3;
                end else begin
                    ADC_data_D = rdDataM[0][15:0];
                    FIR_result_D = rdDataM[2][15:0];
                    nextState = CALC6;
                end
            end
            
            CALC6: begin
                // unsigned to signed
                ADC_data_D = ADC_data_Q ^ 16'h8000;
                
                // signed to unsigned
                FIR_result_D = FIR_result_Q ^ 16'h8000;
                
                DAC_data_D = channel_Q ? ('h300000 | 'h000000 | FIR_result_D) :('h300000 | 'h010000 | FIR_result_D) ;
                channel_D = !channel_Q;
                nextState = CALC1;
            end
                
            default: begin
                nextState = IDLE;
            end
            
        endcase
    end
    
        
endmodule

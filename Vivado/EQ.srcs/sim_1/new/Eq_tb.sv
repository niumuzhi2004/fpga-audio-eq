`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2025 08:19:00 PM
// Design Name: 
// Module Name: Eq_tb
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


module Eq_tb(); 
    parameter C_S_AXI_ADDR_WIDTH = 6;
    parameter C_S_AXI_DATA_WIDTH = 32;
    parameter CLK_PERIOD = 33.33;
    parameter PAUSE = 5;
    parameter CLK_PERIOD_2 = CLK_PERIOD / 2;
    parameter int h_length = 279;
    parameter int x_length = 1000;
    parameter int band_num = 13;
    
    // Axi4Lite signals
    logic   S_AXI_ACLK ;
    logic   S_AXI_ARESETN ;
    logic   [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR ;
    logic   S_AXI_AWVALID ;
    logic   S_AXI_AWREADY ;
    logic   [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA ;
    logic   [3:0] S_AXI_WSTRB ;
    logic   S_AXI_WVALID ;
    logic   S_AXI_WREADY ;
    logic   [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR ;
    logic   S_AXI_ARVALID ;
    logic   S_AXI_ARREADY ;
    logic   [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA ;
    logic   [1:0] S_AXI_RRESP ;
    logic   S_AXI_RVALID ;
    logic   S_AXI_RREADY ;
    logic   [1:0] S_AXI_BRESP ;
    logic   S_AXI_BVALID ;
    logic   S_AXI_BREADY ;
    // Simple Bus signals
    logic   [C_S_AXI_ADDR_WIDTH-1:0]    wrAddr ;
    logic   [C_S_AXI_DATA_WIDTH-1:0]    wrData ;
    logic                               wr ;
    logic                               wrDone ;
    logic   [C_S_AXI_ADDR_WIDTH-1:0]    rdAddr ;
    logic   [C_S_AXI_DATA_WIDTH-1:0]    rdData ;
    logic                               rd ;
    logic                               rdDone ;
    // Signals to Convolute
    logic [C_S_AXI_DATA_WIDTH-1:0] y [0:x_length-1];
    logic [C_S_AXI_DATA_WIDTH-1:0] h [0:band_num-1][0:h_length-1];
    logic [C_S_AXI_DATA_WIDTH-1:0] xL [0:x_length-1];
    logic [C_S_AXI_DATA_WIDTH-1:0] xR [0:x_length-1];
    // SPI Signals
    logic                               SDO;
    logic                               SDI;
    logic                               CONV;
    logic                               SCK;
    logic                               SDO2;
    logic                               SDI2;
    logic                               CONV2;
    logic                               SCK2;

Axi4LiteManager #(.C_M_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH), .C_M_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH)) Axi4LiteManager1
        (
            // Simple Bus
            .wrAddr(wrAddr),                    // input    [C_M_AXI_ADDR_WIDTH-1:0]
            .wrData(wrData),                    // input    [C_M_AXI_DATA_WIDTH-1:0]
            .wr(wr),                            // input    
            .wrDone(wrDone),                    // output
            .rdAddr(rdAddr),                    // input    [C_M_AXI_ADDR_WIDTH-1:0]
            .rdData(rdData),                    // output   [C_M_AXI_DATA_WIDTH-1:0]
            .rd(rd),                            // input
            .rdDone(rdDone),                    // output
            // Axi4Lite Bus
            .M_AXI_ACLK(S_AXI_ACLK),            // input
            .M_AXI_ARESETN(S_AXI_ARESETN),      // input
            .M_AXI_AWADDR(S_AXI_AWADDR),        // output   [C_M_AXI_ADDR_WIDTH-1:0] 
            .M_AXI_AWVALID(S_AXI_AWVALID),      // output
            .M_AXI_AWREADY(S_AXI_AWREADY),      // input
            .M_AXI_WDATA(S_AXI_WDATA),          // output   [C_M_AXI_DATA_WIDTH-1:0]
            .M_AXI_WSTRB(S_AXI_WSTRB),          // output   [3:0]
            .M_AXI_WVALID(S_AXI_WVALID),        // output
            .M_AXI_WREADY(S_AXI_WREADY),        // input
            .M_AXI_ARADDR(S_AXI_ARADDR),        // output   [C_M_AXI_ADDR_WIDTH-1:0]
            .M_AXI_ARVALID(S_AXI_ARVALID),      // output
            .M_AXI_ARREADY(S_AXI_ARREADY),      // input
            .M_AXI_RDATA(S_AXI_RDATA),          // input    [C_M_AXI_DATA_WIDTH-1:0]
            .M_AXI_RRESP(S_AXI_RRESP),          // input    [1:0]
            .M_AXI_RVALID(S_AXI_RVALID),        // input
            .M_AXI_RREADY(S_AXI_RREADY),        // output
            .M_AXI_BRESP(S_AXI_BRESP),          // input    [1:0]
            .M_AXI_BVALID(S_AXI_BVALID),        // input
            .M_AXI_BREADY(S_AXI_BREADY)         // output
        );
        
        
Eq #(.C_M_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH), .C_M_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH), .H_LENGTH(h_length), .BAND_NUM(band_num)) Eq1
        (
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
            .S_AXI_BREADY(S_AXI_BREADY),        // input
             //SPI BUS
            .SDO(SDO),                  //input
            .SDI(SDI),                  //output
            .CONV(CONV),                 //output
            .SCK(SCK),                  //output
            .SDO2(SDO2),                  //input
            .SDI2(SDI2),                  //output
            .CONV2(CONV2),                 //output
            .SCK2(SCK2)                   //output
        );
        
    AdcTester ADCTester1 (.SCK(SCK), .SDI(SDI), .CS_(CONV), .SDO(SDO));
    DacTester DACTester1 (.SCK(SCK2), .SDI(SDI2), .CS_(CONV2), .SDO(SDO2));

always begin
    # (CLK_PERIOD_2) S_AXI_ACLK = ~S_AXI_ACLK;
end 

int n, i, j;
    
initial begin

    // INITIALIZE SIGNALS
    S_AXI_ARESETN = 0;
    S_AXI_ACLK = 0;
    wr = 0;
    wrAddr = 'h0;
    wrData = 'h0;
    rdAddr = 'h0;
    rd = 0;
    
    // READ IN FILE
    $readmemh("coefficients_hex.txt", h);
    
    #(CLK_PERIOD_2 + 2) S_AXI_ARESETN = 1;
    #(CLK_PERIOD*20);
    
    // SETUP ATTENUATION COEFFICIENTS
    for (n = 0; n < band_num; n++) begin
        wrAddr = 4*(n+2);
        wrData = 'h4000;
        wr = 1;
        #(CLK_PERIOD);
        wr = 0;
        #(CLK_PERIOD*4);
    end
    
    // INITIALIZE H
    for (i = 0; i < band_num; i++) begin
        for (j = 0; j < h_length; j++) begin
            wrAddr = 'h0;
            wrData =  h[i][j];
            wr = 1;
            #(CLK_PERIOD);
            wr = 0;
            #(CLK_PERIOD*6);
        end
    end

    $display("DSP Completed!");
    $stop;
end
    
    
endmodule

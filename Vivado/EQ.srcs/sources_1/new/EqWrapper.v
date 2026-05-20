`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/06/2025 04:14:40 PM
// Design Name: 
// Module Name: EqWrapper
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


module EqWrapper # (parameter C_S_AXI_ADDR_WIDTH = 6, C_S_AXI_DATA_WIDTH = 32, BITS = 6, H_LENGTH = 279, BAND_NUM = 13)(
        // SPI signals
        input   SDO,
        output  SDI,
        output  CONV,
        output  SCK,
        input   SDO2,
        output  SDI2,
        output  CONV2,
        output  SCK2,
        input   S_AXI_ACLK,
        input   S_AXI_ARESETN,
        input   [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR,
        input   S_AXI_AWVALID,
        output  S_AXI_AWREADY,
        input   [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA,
        input   [3:0] S_AXI_WSTRB,
        input   S_AXI_WVALID,
        output  S_AXI_WREADY,
        input   [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR,
        input   S_AXI_ARVALID,
        output  S_AXI_ARREADY,
        output  [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA,
        output  [1:0] S_AXI_RRESP,
        output  S_AXI_RVALID,
        input   S_AXI_RREADY,
        output  [1:0] S_AXI_BRESP,
        output  S_AXI_BVALID,
        input   S_AXI_BREADY
    );
    
       Eq #(.C_S_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH), .C_S_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH), .H_LENGTH(H_LENGTH), .BAND_NUM(BAND_NUM)) Eq1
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
endmodule
